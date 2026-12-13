--[[
 adapters/terminal_ui.lua  -  REFERENCE UI adapter for plain/standard Lua.

 It renders console frames as text (optionally ANSI-coloured) and maps typed
 commands onto the controller actions. It exists to
   * prove the adapter contract works end-to-end without any GUI toolkit, and
   * show a complete, small example for people writing a real widget adapter.

 It is NOT a graphical interface. For a GUI, implement the same contract with
 your environment's widgets (see adapters/ui_adapter_template.lua).

 Options:
   out    function(string)  where text goes            (default io.write)
   color  boolean           ANSI colours               (default false)
   width  number            viewport width in columns  (default 100)
   height number            viewport height            (default 30)
   clear  boolean           emit ANSI clear before each frame (default false)

 Usage:
   local ui = require("adapters.terminal_ui").new({ color = true })
   local console = DebugConsole.new({ adapters = { ui = ui } })
   console:open()
   ui:handleCommand("search timeout")   -- or ui:runInteractive()
]]

local M = {}
M.__index = M

local COLORS = {
  DEBUG = "90", INFO = "37", ACTION = "36", SUCCESS = "32", WARNING = "33", ERROR = "31",
}

function M.new(options)
  options = options or {}
  local self = setmetatable({}, M)
  self.out = options.out or function(s) io.write(s) end
  self.color = options.color == true
  self.width = options.width or 100
  self.height = options.height or 30
  self.clear = options.clear == true
  self.controller = nil
  self.visible = false
  self.lastFrame = nil
  self.renderCount = 0
  return self
end

-- Contract -------------------------------------------------------------------

function M:mount(controller) self.controller = controller end
function M:show() self.visible = true end
function M:hide() self.visible = false end
function M:destroy() self.visible = false self.controller = nil end
function M:getViewport() return self.width, self.height end

function M:showText(title, text)
  self.out("---- " .. tostring(title) .. " ----\n" .. tostring(text) .. "\n---- end ----\n")
end

local function paint(self, level, s)
  if not self.color then return s end
  return "\27[" .. (COLORS[level] or "37") .. "m" .. s .. "\27[0m"
end

function M:render(frame)
  self.lastFrame = frame
  self.renderCount = self.renderCount + 1
  if not self.visible then return end
  local layout = frame.layout
  local o = {}
  if self.clear then o[#o + 1] = "\27[2J\27[H" end

  local state = frame.paused and string.format("PAUSED(+%d new)", frame.pending) or "LIVE"
  o[#o + 1] = string.format("== Debug Console | rows %d-%d of %d | %s | %s | history %d/%d (evicted %d) ==",
    frame.windowStart, frame.windowEnd, frame.matching, state,
    frame.autoScroll and "autoscroll" or "scrolled", frame.history, frame.capacity, frame.dropped)

  local lv = {}
  for _, l in ipairs(frame.levelOrder) do
    lv[#lv + 1] = string.format("%s:%s(%d)", l, frame.levels[l] and "on" or "off", frame.levelCounts[l])
  end
  o[#o + 1] = "filters: " .. table.concat(lv, " ") .. (frame.search ~= "" and ('  search="' .. frame.search .. '"') or "")

  for _, r in ipairs(frame.rows) do
    local marker = r.hasDetails and (r.expanded and "[-]" or "[+]") or "   "
    local line
    if layout.compact then
      line = string.format("%s %s %-3.3s %s", marker, r.timeText, r.level, r.summary)
    else
      line = string.format("%s #%d %s %-7s [%s] (%s) %s", marker, r.id, r.timeText, r.level, r.category, r.source, r.summary)
    end
    o[#o + 1] = paint(self, r.level, line)
    if r.expanded and r.details then
      for dl in r.details:gmatch("[^\n]+") do o[#o + 1] = paint(self, r.level, "      | " .. dl) end
    end
  end
  if frame.status then o[#o + 1] = "status: " .. frame.status end
  self.out(table.concat(o, "\n") .. "\n")
end

-- Command layer (what a real UI does with buttons/inputs) ---------------------

local HELP = [[
commands: pause | resume | search <text> | level <NAME> [on|off] | only <NAME[,NAME]>
          all | expand <id> | collapse | clear (view) | wipe (history)
          up [n] | down [n] | top | bottom | copy | copyerrors | export
          help | quit]]

--- Execute one command line. Returns false when the user asked to quit.
function M:handleCommand(line)
  local c = self.controller
  if not c then return true end
  line = tostring(line or ""):gsub("^%s+", ""):gsub("%s+$", "")
  local cmd, rest = line:match("^(%S+)%s*(.-)$")
  if not cmd then return true end
  cmd = cmd:lower()
  if cmd == "pause" then c:setPaused(true)
  elseif cmd == "resume" then c:setPaused(false)
  elseif cmd == "search" then c:setSearch(rest)
  elseif cmd == "level" then
    local name, onoff = rest:match("^(%S+)%s*(%S*)$")
    if name then
      if onoff == "on" then c:setLevelEnabled(name, true)
      elseif onoff == "off" then c:setLevelEnabled(name, false)
      else c:toggleLevel(name) end
    end
  elseif cmd == "only" then
    local list = {}
    for n in rest:gmatch("[^,%s]+") do list[#list + 1] = n end
    c:setLevels(list)
  elseif cmd == "all" then c:showAllLevels()
  elseif cmd == "expand" then c:toggleExpanded(tonumber(rest))
  elseif cmd == "collapse" then c:collapseAll()
  elseif cmd == "clear" then c:clearView()
  elseif cmd == "wipe" then c:clearHistory()
  elseif cmd == "up" then c:scrollBy(-(tonumber(rest) or 10))
  elseif cmd == "down" then c:scrollBy(tonumber(rest) or 10)
  elseif cmd == "top" then c:scrollToTop()
  elseif cmd == "bottom" then c:scrollToBottom()
  elseif cmd == "copy" then c:copyAll()
  elseif cmd == "copyerrors" then c:copyErrors()
  elseif cmd == "export" then c:showExport("all")
  elseif cmd == "help" then self.out(HELP .. "\n")
  elseif cmd == "quit" or cmd == "q" then return false
  else self.out("unknown command '" .. cmd .. "' (try: help)\n") end
  -- No background loop exists, so commands force an immediate refresh.
  c:pump()
  return true
end

--- Blocking stdin loop for manual use (this is the DEMO's loop, not the
--- component's: the console itself never loops).
function M:runInteractive(input)
  input = input or io.read
  self.out(HELP .. "\n")
  while true do
    self.out("> ")
    local line = input("*l")
    if not line or not self:handleCommand(line) then break end
  end
end

return M
