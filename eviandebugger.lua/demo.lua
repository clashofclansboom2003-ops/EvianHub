--[[
 tests/demo.lua - visible walkthrough of the component working on its own.
 Run from the project root:   lua tests/demo.lua [--color]

 Uses the terminal REFERENCE adapter and an in-memory clipboard stand-in.
 No real GUI and no real OS clipboard are involved (see README "Testing").
]]
local root = (arg and arg[0] or ""):match("^(.*)[/\\]tests[/\\][^/\\]*$") or "."
package.path = root .. "/?.lua;" .. package.path

local DebugConsole = require("DebugConsole")
local TerminalUi = require("adapters.terminal_ui")

local useColor = false
for _, a in ipairs(arg or {}) do if a == "--color" then useColor = true end end

local console
local function step(title)
  if console then console:pump() end   -- show what the previous step produced
  print("\n##### " .. title)
end

local ui = TerminalUi.new({ color = useColor, width = 110 })
local clip = DebugConsole.adapters.memoryClipboard()
console = DebugConsole.new({
  maxEntries = 40,                          -- small on purpose: shows eviction
  flushInterval = 3600,                     -- demo: render only on explicit pump()/commands
  adapters = { ui = ui, clipboard = clip },
})
console:open()

step("1. Successful entries of every level (with category/source/context)")
console:debug("cache warmed", { category = "perf", source = "cache" })
console:info("service started", { category = "boot", source = "main", context = { port = 8080 } })
console:action("user opened settings", { category = "ui", source = "settings" })
console:success("settings saved", { category = "ui", source = "settings" })

step("2. Warning + controlled error with stack trace")
console:warning("disk space low", { category = "sys", source = "monitor", context = { freeMB = 120 } })
local function parseConfig(text)
  if not text:find("=") then error("malformed config line: " .. text) end
  return true
end
local ok, info = console:protect(parseConfig, "garbage")
print(("protect returned ok=%s, location=%s, entryId=%s"):format(tostring(ok), info.location, info.entryId))

step("3. Expand the error (stack trace, function info, line number)")
ui:handleCommand("expand " .. info.entryId)

step("4. Filtering: only ERROR and WARNING")
ui:handleCommand("only ERROR,WARNING")

step("5. Searching: 'settings' (all levels back on first)")
ui:handleCommand("all")
ui:handleCommand("search settings")
ui:handleCommand("search")

step("6. Pause: new entries are recorded but the display stays frozen")
ui:handleCommand("pause")
console:info("arrives while paused 1"); console:info("arrives while paused 2")
console:pump()   -- display stays frozen: shows "+2 new"
ui:handleCommand("resume")

step("7. Clear display (history is kept) ...")
ui:handleCommand("clear")
print("history still holds " .. console:getStats().count .. " entries")

step("8. Maximum capacity (40): logging 100 more entries")
for i = 1, 100 do console:info("bulk " .. i, { category = "bulk" }) end
local s = console:getStats()
print(("count=%d capacity=%d evicted=%d totalLogged=%d"):format(s.count, s.capacity, s.dropped, s.totalLogged))

step("9. Copy errors (+ surrounding entries) via the clipboard adapter")
console:error("second failure", { category = "net", source = "client" })
console:copyErrors()
print(clip.get())

step("10. Clipboard unavailable -> text is still retrievable and shown")
console:setAdapter("clipboard", nil)
local copied, text, detail = console:copy({ scope = "errors", contextBefore = 0, contextAfter = 0 })
print(("copied=%s reason=%s (returned %d characters)"):format(tostring(copied), detail.reason, #text))

step("11. Export to a plain-text file")
local path = os.tmpname()
print("exportToFile ->", console:exportToFile(path), path)
os.remove(path)

step("12. Clear history")
console:clear()
print("history entries now:", console:getStats().count)

step("13. High-volume logging (100,000 calls, UI open)")
console:configure({ flushInterval = 0.1, maxEntries = 2000 })
local t0 = os.clock()
for i = 1, 100000 do console:info("burst " .. i) end
console:pump()
local dt = os.clock() - t0
local st = console:getStats()
print(("100000 logs in %.2fs CPU; history=%d; UI refreshes=%d"):format(dt, st.count, console:getController():getState().flushCount))
