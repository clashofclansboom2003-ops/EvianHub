--[[ EVIAN DEBUGGER - ONE self-contained script for Delta.
Engine (DebugConsole.lua, unchanged) + Roblox graphical adapter, combined.
From your other script:   local d = getgenv().EvianDebugger
  d:info("msg", {category="Feature"})  d:warning(...)  d:error(...)  d:success(...)  d:action(...)  d:debug(...)
  d:protect(function() ... end)        -- runs code, records any error with trace
  local f = d:wrap(fn, {category="Feature"})
]]
local DebugConsole = (function()
--[[
================================================================================
 DebugConsole.lua  -  standalone live debugging console for Lua
================================================================================
 Version : 1.0.0
 Targets : Lua 5.1, 5.2, 5.3, 5.4 and LuaJIT (no goto, no bit operators, no
           integer division, no external dependencies, no globals created).

 This file is the whole component. It is made of five layers that only talk to
 each other through small, documented interfaces:

   1. Engine      - log storage (bounded history), subscribers, statistics.
   2. Errors      - protected execution and error-information capture.
   3. Exporter    - plain-text formatting / summaries (no I/O).
   4. ViewModel   - all console *behaviour* (filters, search, pause, scrolling,
                    expansion, windowing, throttled rendering). No widgets.
   5. Console     - the public API that glues the layers together.

 Everything that differs between Lua environments is behind an ADAPTER that
 you pass in `config.adapters`:

   time      { now() , clock() , format(ts, full) }        (defaults: os.*)
   errors    { traceback(msg, level) , getinfo(level) }    (defaults: debug.*)
   fs        { write(path, text) }                         (default: io.open)
   clipboard { copy(text) [, isAvailable()] }              (default: none)
   ui        object with :mount :render [:show :hide :showText
                         :getViewport :defer :destroy]     (default: none)

 No adapter is required. Without a `ui` adapter the console is a pure logger
 (history, export, error capture all work). The component never assumes any
 host API, never creates timers or loops, and never touches globals.

 Minimal use:

     local DebugConsole = require("DebugConsole")
     local console = DebugConsole.new({ adapters = { ui = myUiAdapter } })
     console:info("started", { category = "boot", source = "main" })
     local ok, result = console:protect(function() return riskyThing() end)
     console:open()

 See README.md for the complete API reference and the adapter contracts.
================================================================================
]]

local DebugConsole = {}
DebugConsole.VERSION = "1.0.0"

local type, tostring, pairs, ipairs, pcall, xpcall, select = type, tostring, pairs, ipairs, pcall, xpcall, select
local setmetatable, getmetatable, rawget, next, tonumber = setmetatable, getmetatable, rawget, next, tonumber
local sfmt, ssub, sfind, slower, srep, sgsub, smatch =
  string.format, string.sub, string.find, string.lower, string.rep, string.gsub, string.match
local tconcat, tsort, tremove = table.concat, table.sort, table.remove
local mfloor, mmax, mmin, mhuge = math.floor, math.max, math.min, math.huge
local unpack_ = table.unpack or unpack

-- Optional standard libraries. They may be missing in sandboxed environments;
-- every use below is guarded.
local debug_ = type(debug) == "table" and debug or nil
local os_ = type(os) == "table" and os or nil
local io_ = type(io) == "table" and io or nil

local function pack_(...)
  return { n = select("#", ...), ... }
end

--------------------------------------------------------------------------------
-- Levels
--------------------------------------------------------------------------------

-- Ordered by severity (lowest first). This order is also the UI order.
local LEVELS = { "DEBUG", "INFO", "ACTION", "SUCCESS", "WARNING", "ERROR" }
local LEVEL_VALUE = { DEBUG = 10, INFO = 20, ACTION = 30, SUCCESS = 40, WARNING = 50, ERROR = 60 }

DebugConsole.LEVELS = { unpack_(LEVELS) }
DebugConsole.LEVEL_VALUE = {}
for k, v in pairs(LEVEL_VALUE) do DebugConsole.LEVEL_VALUE[k] = v end

local function normalizeLevel(level)
  if type(level) == "string" then
    local u = level:upper()
    if LEVEL_VALUE[u] then return u end
  elseif type(level) == "number" then
    for name, v in pairs(LEVEL_VALUE) do
      if v == level then return name end
    end
  end
  return nil
end

--------------------------------------------------------------------------------
-- Utilities (pure functions)
--------------------------------------------------------------------------------

local function safeToString(v)
  local ok, s = pcall(tostring, v)
  if ok and type(s) == "string" then return s end
  return "<unprintable " .. type(v) .. ">"
end

local function truncate(s, max)
  if max and #s > max then
    return ssub(s, 1, max) .. sfmt("... [truncated %d chars]", #s - max)
  end
  return s
end

local function keyLess(a, b)
  local ta, tb = type(a), type(b)
  if ta ~= tb then return ta < tb end
  if ta == "number" or ta == "string" then return a < b end
  return safeToString(a) < safeToString(b)
end

local function isIdentifier(s)
  return type(s) == "string" and smatch(s, "^[%a_][%w_]*$") ~= nil
end

-- Bounded, cycle-safe, deterministic serialisation of any Lua value.
-- Never invokes __index/__pairs; may raise on exotic metatables, so callers
-- wrap it in pcall.
local function serialize(value, maxChars, maxDepth)
  maxChars = maxChars or 2000
  maxDepth = maxDepth or 4
  local parts, size, seen, cut = {}, 0, {}, false

  local function emit(s)
    if cut then return end
    if size + #s > maxChars then
      local room = maxChars - size
      if room > 0 then parts[#parts + 1] = ssub(s, 1, room) end
      size = maxChars
      cut = true
      return
    end
    parts[#parts + 1] = s
    size = size + #s
  end

  local ser
  ser = function(v, depth)
    if cut then return end
    local t = type(v)
    if t == "string" then
      local s = v
      if #s > 500 then s = ssub(s, 1, 500) .. "..." end
      s = sgsub(sfmt("%q", s), "\\\n", "\\n")
      emit(s)
    elseif t == "table" then
      local mt = getmetatable(v)
      if type(mt) == "table" and mt.__tostring then
        emit(safeToString(v))
        return
      end
      if seen[v] then emit("<cycle>") return end
      if depth >= maxDepth then emit("{...}") return end
      seen[v] = true
      local keys, n, more = {}, 0, false
      for k in next, v do
        if n >= 64 then more = true break end
        n = n + 1
        keys[n] = k
      end
      tsort(keys, keyLess)
      emit("{")
      local nextIndex, first = 1, true
      for i = 1, #keys do
        if cut then break end
        local k = keys[i]
        if not first then emit(", ") end
        first = false
        if k == nextIndex then
          nextIndex = nextIndex + 1
        elseif isIdentifier(k) then
          emit(k .. "=")
        else
          emit("[")
          ser(k, depth + 1)
          emit("]=")
        end
        ser(rawget(v, k), depth + 1)
      end
      if more then emit(", ...") end
      emit("}")
      seen[v] = nil
    else
      emit(safeToString(v))
    end
  end

  ser(value, 0)
  return tconcat(parts) .. (cut and "..." or "")
end

-- Human-readable description of an arbitrary value (used for messages/errors).
local function describeValue(v, maxChars)
  local t = type(v)
  if t == "string" then return v end
  if v == nil then return "nil" end
  if t == "table" then
    local mt = getmetatable(v)
    if type(mt) == "table" and mt.__tostring then
      local ok, s = pcall(tostring, v)
      if ok and type(s) == "string" then return s end
    end
    local ok, s = pcall(serialize, v, maxChars or 500, 3)
    if ok then return s end
  end
  return safeToString(v)
end

local function describeError(err, maxChars)
  if err == nil then return "nil error value" end
  if type(err) == "table" then
    return "(table error) " .. describeValue(err, maxChars or 500)
  end
  return describeValue(err, maxChars)
end

-- Search: whitespace separated terms, ALL must occur (case-insensitive, plain).
local function parseTerms(text)
  local terms = {}
  if type(text) == "string" then
    for word in text:gmatch("%S+") do terms[#terms + 1] = slower(word) end
  end
  return terms
end

local function entryBlob(e)
  return slower(e.message .. "\n" .. e.level .. "\n" .. e.category .. "\n" .. e.source .. "\n"
    .. (e.context or "") .. "\n" .. (e.error and e.error.message or ""))
end

local function entryMatchesTerms(e, terms)
  if #terms == 0 then return true end
  local blob = entryBlob(e)
  for i = 1, #terms do
    if not sfind(blob, terms[i], 1, true) then return false end
  end
  return true
end

local function copyEntry(e)
  local c = {}
  for k, v in pairs(e) do c[k] = v end
  if e.error then
    local ec = {}
    for k, v in pairs(e.error) do ec[k] = v end
    if e.error.func then
      local fc = {}
      for k, v in pairs(e.error.func) do fc[k] = v end
      ec.func = fc
    end
    c.error = ec
  end
  return c
end

--------------------------------------------------------------------------------
-- Default adapters (standard Lua only; each part degrades gracefully)
--------------------------------------------------------------------------------

local function defaultTimeAdapter()
  local t = {}
  -- Wall-clock seconds. Standard Lua only offers 1 s resolution; supply your
  -- own `now` returning fractional seconds for sub-second timestamps.
  function t.now()
    if os_ and os_.time then return os_.time() end
    return 0
  end
  -- Monotonic-ish clock used ONLY to throttle UI refreshes.
  function t.clock()
    if os_ and os_.clock then return os_.clock() end
    return 0
  end
  function t.format(ts, full)
    if type(ts) ~= "number" then return "??:??:??" end
    local whole = mfloor(ts)
    local frac = ts - whole
    local s
    if os_ and os_.date then
      local ok, r = pcall(os_.date, full and "%Y-%m-%d %H:%M:%S" or "%H:%M:%S", whole)
      if ok and type(r) == "string" then s = r end
    end
    if not s then return sfmt("%.3f", ts) end
    if frac > 0 then s = s .. sfmt(".%03d", mfloor(frac * 1000)) end
    return s
  end
  return t
end

-- Level contract for the `errors` adapter: level 1 = the function that CALLS
-- the adapter function. (The defaults add one to skip their own frame.)
local function defaultErrorsAdapter()
  local e = {}
  function e.traceback(msg, level)
    if debug_ and debug_.traceback then
      -- Lua 5.1/LuaJIT return nil for a nil message, so pass "" and strip the
      -- leading newline it produces.
      local tb = debug_.traceback(msg or "", (level or 1) + 1)
      if msg == nil and type(tb) == "string" then tb = sgsub(tb, "^\n", "") end
      return tb
    end
    return nil
  end
  function e.getinfo(level)
    if debug_ and debug_.getinfo then
      local i = debug_.getinfo((level or 1) + 1, "nSl")
      if i then
        return {
          name = i.name,
          namewhat = i.namewhat,
          what = i.what,
          short_src = i.short_src,
          linedefined = i.linedefined,
          currentline = i.currentline,
        }
      end
    end
    return nil
  end
  return e
end

local function defaultFsAdapter()
  local f = {}
  function f.write(path, text)
    if not (io_ and io_.open) then return false, "io.open is not available in this environment" end
    local fh, err = io_.open(path, "w")
    if not fh then return false, err or "cannot open file" end
    local wrote, werr = fh:write(text)
    fh:close()
    if not wrote then return false, werr or "write failed" end
    return true
  end
  return f
end

local function proxyAdapter(user, defaults)
  if type(user) ~= "table" then user = nil end
  return setmetatable({}, {
    __index = function(_, k)
      if user then
        local v = user[k]
        if v ~= nil then return v end
      end
      return defaults[k]
    end,
  })
end

DebugConsole.adapters = {}

--- A clipboard adapter that just remembers the last copied text (testing,
--- or hosts that expose clipboard contents some other way).
function DebugConsole.adapters.memoryClipboard()
  local last
  return {
    copy = function(text) last = text return true end,
    get = function() return last end,
    isAvailable = function() return true end,
  }
end

--- Wrap a host function `fn(text)` (any function that places text on the
--- clipboard) as a clipboard adapter. Not throwing counts as success.
function DebugConsole.adapters.clipboardFromFunction(fn)
  return {
    copy = function(text)
      local ok, err = pcall(fn, text)
      if ok then return true end
      return false, safeToString(err)
    end,
    isAvailable = function() return type(fn) == "function" end,
  }
end

--------------------------------------------------------------------------------
-- Configuration
--------------------------------------------------------------------------------

local DEFAULTS = {
  maxEntries = 2000,
  minLevel = "DEBUG",
  enabled = true,
  defaultCategory = "general",
  defaultSource = "default",
  maxMessageLength = 4000,
  maxContextLength = 2000,
  maxTracebackLength = 6000,
  contextDepth = 4,
  maxExportChars = 500000,
  exportContextBefore = 3,
  exportContextAfter = 3,
  maxVisibleRows = 150,
  flushInterval = 0.1,
  compactBelowWidth = 640,
  startOpen = false,
}

local SPEC = {
  maxEntries = { "number", 1, 1000000, true },
  minLevel = { "level" },
  enabled = { "boolean" },
  defaultCategory = { "string" },
  defaultSource = { "string" },
  maxMessageLength = { "number", 16, 1000000, true },
  maxContextLength = { "number", 0, 1000000, true },
  maxTracebackLength = { "number", 0, 1000000, true },
  contextDepth = { "number", 1, 10, true },
  maxExportChars = { "number", 1000, 100000000, true },
  exportContextBefore = { "number", 0, 100, true },
  exportContextAfter = { "number", 0, 100, true },
  maxVisibleRows = { "number", 5, 1000, true },
  flushInterval = { "number", 0, 60 },
  compactBelowWidth = { "number", 0, 100000 },
  startOpen = { "boolean" },
}

-- Applies valid updates to `cfg`; returns a list of human-readable problems
-- for rejected keys (never throws).
local function applyConfig(cfg, updates)
  local problems = {}
  if type(updates) ~= "table" then return problems end
  for k, v in pairs(updates) do
    local spec = SPEC[k]
    if k == "adapters" then
      -- handled by the constructor
    elseif not spec then
      problems[#problems + 1] = "unknown setting '" .. safeToString(k) .. "'"
    elseif spec[1] == "level" then
      local n = normalizeLevel(v)
      if n then cfg[k] = n else problems[#problems + 1] = k .. ": invalid level" end
    elseif spec[1] == "number" then
      if type(v) ~= "number" or v ~= v or v < spec[2] or v > spec[3] then
        problems[#problems + 1] = sfmt("%s: expected a number in [%s, %s]", k, tostring(spec[2]), tostring(spec[3]))
      else
        cfg[k] = spec[4] and mfloor(v) or v
      end
    elseif type(v) ~= spec[1] then
      problems[#problems + 1] = sfmt("%s: expected %s", k, spec[1])
    else
      cfg[k] = v
    end
  end
  return problems
end

--------------------------------------------------------------------------------
-- 1. ENGINE: bounded history + subscribers (knows nothing about UI)
--------------------------------------------------------------------------------

local Engine = {}
Engine.__index = Engine

function Engine.new(capacity)
  local self = setmetatable({}, Engine)
  self.items = {}        -- items[id] = entry, ids are contiguous in [first, last]
  self.first = 1
  self.last = 0
  self.capacity = capacity
  self.dropped = 0       -- entries evicted because of capacity
  self.totalLogged = 0
  self.byLevel = {}
  for _, l in ipairs(LEVELS) do self.byLevel[l] = 0 end
  self.subs = {}
  self.subsDirty = false
  self.busy = false
  self.reentrantDropped = 0
  self.internalCount = 0
  self.internalErrors = {}
  return self
end

function Engine:count()
  return self.last - self.first + 1
end

-- Internal failures are kept OUT of the main history on purpose: logging them
-- there could recurse. They are bounded and available via getInternalErrors().
function Engine:internalError(where, err)
  self.internalCount = self.internalCount + 1
  local list = self.internalErrors
  if #list >= 20 then tremove(list, 1) end
  list[#list + 1] = { index = self.internalCount, where = where, message = truncate(safeToString(err), 500) }
end

function Engine:subscribe(fn)
  local rec = { fn = fn, failures = 0, dead = false }
  self.subs[#self.subs + 1] = rec
  return function()
    rec.dead = true
    self.subsDirty = true
  end
end

function Engine:_notify(event, data)
  local subs = self.subs
  if self.subsDirty then
    local live = {}
    for i = 1, #subs do
      if not subs[i].dead then live[#live + 1] = subs[i] end
    end
    self.subs = live
    subs = live
    self.subsDirty = false
  end
  for i = 1, #subs do
    local rec = subs[i]
    if not rec.dead then
      local ok, err = pcall(rec.fn, event, data)
      if ok then
        rec.failures = 0
      else
        rec.failures = rec.failures + 1
        self:internalError("subscriber", err)
        if rec.failures >= 20 then
          rec.dead = true
          self.subsDirty = true
          self:internalError("subscriber", "disabled after 20 consecutive failures")
        end
      end
    end
  end
end

function Engine:_trim()
  local items, byLevel = self.items, self.byLevel
  while self.last - self.first + 1 > self.capacity do
    local old = items[self.first]
    if old then
      byLevel[old.level] = byLevel[old.level] - 1
      items[self.first] = nil
    end
    self.first = self.first + 1
    self.dropped = self.dropped + 1
  end
end

function Engine:_add(entry)
  local id = self.last + 1
  entry.id = id
  self.items[id] = entry
  self.last = id
  self.totalLogged = self.totalLogged + 1
  self.byLevel[entry.level] = self.byLevel[entry.level] + 1
  self:_trim()
  self:_notify("add", entry)
  return entry
end

-- Re-entrancy guard: anything that tries to log while a log call is being
-- processed (e.g. from a subscriber or a UI callback) is dropped and counted
-- instead of recursing.
function Engine:add(entry)
  if self.busy then
    self.reentrantDropped = self.reentrantDropped + 1
    return nil, "re-entrant log call dropped"
  end
  self.busy = true
  local ok, res = pcall(self._add, self, entry)
  self.busy = false
  if not ok then
    self:internalError("add", res)
    return nil, "internal error"
  end
  return res
end

function Engine:setCapacity(n)
  self.capacity = n
  self:_trim()
end

function Engine:clear()
  local removed = self:count()
  self.items = {}
  self.first = self.last + 1
  for _, l in ipairs(LEVELS) do self.byLevel[l] = 0 end
  self:_notify("clear")
  return removed
end

--------------------------------------------------------------------------------
-- 3. EXPORTER: plain-text formatting (no I/O, no UI)
--------------------------------------------------------------------------------

local Exporter = {}

local function fmtTime(timeAd, ts, full)
  local ok, s = pcall(timeAd.format, ts, full)
  if ok and type(s) == "string" then return s end
  return safeToString(ts)
end

local function funcDescription(f)
  local nm
  if f.name then
    local nw = (f.namewhat and f.namewhat ~= "") and (f.namewhat .. " ") or ""
    nm = sfmt("%s'%s'", nw, f.name)
  else
    nm = "<anonymous>"
  end
  local s = sfmt("%s (%s) %s:%s", nm, f.what or "?", f.short_src or "?", tostring(f.currentline or "?"))
  if f.linedefined and f.linedefined > 0 then
    s = s .. ", defined at line " .. tostring(f.linedefined)
  end
  return s
end

--- Detail lines (context + error info) for one entry, or nil if none.
-- opts: indent, message (include full message), context, traceback
function Exporter.details(entry, opts)
  opts = opts or {}
  local ind = opts.indent or ""
  local lines = {}
  local function add(label, text)
    text = sgsub(tostring(text), "\n", "\n" .. ind .. "  ")
    lines[#lines + 1] = ind .. label .. text
  end
  if opts.message then add("message: ", entry.message) end
  if opts.context ~= false and entry.context then add("context: ", entry.context) end
  local err = entry.error
  if err then
    if err.message and err.message ~= entry.message then add("error: ", err.message) end
    if err.kind and err.kind ~= "caught" then add("kind: ", err.kind) end
    if err.location then add("location: ", err.location) end
    if err.func then add("function: ", funcDescription(err.func)) end
    if opts.traceback ~= false and err.traceback then
      lines[#lines + 1] = ind .. "traceback:"
      for line in tostring(err.traceback):gmatch("[^\n]+") do
        lines[#lines + 1] = ind .. "  " .. line
      end
    end
  end
  if #lines == 0 then return nil end
  return tconcat(lines, "\n")
end

function Exporter.formatEntry(entry, timeAd, opts)
  local msg = sgsub(entry.message, "\n", "\n    ")
  local head = sfmt("[%s] [%-7s] #%d [%s] (%s) %s",
    fmtTime(timeAd, entry.time, true), entry.level, entry.id, entry.category, entry.source, msg)
  local det = Exporter.details(entry, {
    indent = "    ",
    traceback = opts.includeTraceback,
    context = opts.includeContext,
  })
  if det then return head .. "\n" .. det end
  return head
end

-- Builds the export. `selectIds` decides which ids are included.
function Exporter.build(console, opts)
  opts = type(opts) == "table" and opts or {}
  local engine, cfg, timeAd = console.engine, console.cfg, console.adapters.time
  local scope = opts.scope or "all"
  local fopts = {
    includeTraceback = opts.includeTraceback ~= false,
    includeContext = opts.includeContext ~= false,
  }
  local first, last, items = engine.first, engine.last, engine.items
  local selected, gaps = {}, {}
  local before, after = cfg.exportContextBefore, cfg.exportContextAfter
  local scopeText = scope

  if scope == "errors" then
    if type(opts.contextBefore) == "number" then before = mmax(0, mfloor(opts.contextBefore)) end
    if type(opts.contextAfter) == "number" then after = mmax(0, mfloor(opts.contextAfter)) end
    scopeText = sfmt("errors (+%d before / +%d after each)", before, after)
    local ranges = {}
    for id = first, last do
      local e = items[id]
      if e and e.level == "ERROR" then
        local s, f = mmax(first, id - before), mmin(last, id + after)
        local prev = ranges[#ranges]
        if prev and s <= prev[2] + 1 then
          if f > prev[2] then prev[2] = f end
        else
          ranges[#ranges + 1] = { s, f }
        end
      end
    end
    for ri = 1, #ranges do
      local r = ranges[ri]
      if ri > 1 then gaps[r[1]] = r[1] - ranges[ri - 1][2] - 1 end
      for id = r[1], r[2] do selected[#selected + 1] = id end
    end
  elseif scope == "filtered" then
    for id = first, last do
      local e = items[id]
      if e and console.view:matchesFilters(e) then selected[#selected + 1] = id end
    end
  elseif scope == "all" then
    for id = first, last do
      if items[id] then selected[#selected + 1] = id end
    end
  else
    return nil, "unknown export scope '" .. safeToString(scope) .. "' (use all, errors or filtered)"
  end

  -- Blocks (entries + gap markers) in chronological order.
  local blocks, byLevel, withTb = {}, {}, 0
  for _, l in ipairs(LEVELS) do byLevel[l] = 0 end
  local firstTime, lastTime
  for i = 1, #selected do
    local id = selected[i]
    local e = items[id]
    if gaps[id] and gaps[id] > 0 then
      blocks[#blocks + 1] = sfmt("    ... %d entries omitted ...", gaps[id])
    end
    blocks[#blocks + 1] = Exporter.formatEntry(e, timeAd, fopts)
    byLevel[e.level] = byLevel[e.level] + 1
    if e.error and e.error.traceback then withTb = withTb + 1 end
    firstTime = firstTime or e.time
    lastTime = e.time
  end

  -- Size cap: keep the newest blocks.
  local maxChars, size, startAt = cfg.maxExportChars, 0, 1
  for i = #blocks, 1, -1 do
    size = size + #blocks[i] + 1
    if size > maxChars and i < #blocks then startAt = i + 1 break end
  end
  local omittedForSize = 0
  if startAt > 1 then
    for i = 1, startAt - 1 do
      if ssub(blocks[i], 1, 7) ~= "    ..." then omittedForSize = omittedForSize + 1 end
    end
  end
  local body = {}
  for i = startAt, #blocks do body[#body + 1] = blocks[i] end

  local summary = {
    generatedAt = nil,
    scope = scope,
    exported = #selected - omittedForSize,
    historySize = engine:count(),
    capacity = engine.capacity,
    droppedByCapacity = engine.dropped,
    totalLogged = engine.totalLogged,
    byLevel = byLevel,
    firstTime = firstTime,
    lastTime = lastTime,
    withStackTrace = withTb,
    omittedForSize = omittedForSize,
  }
  local okNow, now = pcall(timeAd.now)
  summary.generatedAt = okNow and now or nil

  local levelParts = {}
  for _, l in ipairs(LEVELS) do levelParts[#levelParts + 1] = l .. "=" .. byLevel[l] end
  local header = {
    "=== DebugConsole log export ===",
    "Generated  : " .. (summary.generatedAt and fmtTime(timeAd, summary.generatedAt, true) or "unknown"),
    "Scope      : " .. scopeText,
    sfmt("Entries    : %d exported, %d in history (capacity %d)", summary.exported, summary.historySize, summary.capacity),
    sfmt("Total      : %d logged since start, %d evicted by capacity", summary.totalLogged, summary.droppedByCapacity),
    "Time range : " .. (firstTime and (fmtTime(timeAd, firstTime, true) .. " .. " .. fmtTime(timeAd, lastTime, true)) or "n/a"),
    "Levels     : " .. tconcat(levelParts, " "),
    sfmt("Stack traces in export: %d", withTb),
  }
  if omittedForSize > 0 then
    header[#header + 1] = sfmt("NOTE: %d older entries omitted to respect maxExportChars=%d", omittedForSize, maxChars)
  end
  header[#header + 1] = "==============================="

  local text = tconcat(header, "\n") .. "\n" .. tconcat(body, "\n") .. (#body > 0 and "\n" or "")
  return text, summary
end

--------------------------------------------------------------------------------
-- 4. VIEWMODEL: all console behaviour, zero widgets
--------------------------------------------------------------------------------
-- A UI adapter renders `frame` tables and forwards user input to the action
-- methods below (togglePause, setSearch, toggleLevel, ...). Rendering is
-- windowed (at most `maxVisibleRows` rows per frame) and throttled, so cost
-- does not grow with history size or log rate.

local ViewModel = {}
ViewModel.__index = ViewModel

local function newLevelSet()
  local s = {}
  for _, l in ipairs(LEVELS) do s[l] = true end
  return s
end

function ViewModel.new(console)
  local self = setmetatable({}, ViewModel)
  self.console = console
  self.engine = console.engine
  self.levels = newLevelSet()
  self.search = ""
  self.terms = {}
  self.paused = false
  self.frozenId = nil
  self.autoScroll = true
  self.anchorId = nil
  self.floor = 0
  self.expanded = {}
  self.vitems, self.vFirst, self.vLast = {}, 1, 0
  self.needRebuild = true
  self.isOpen = false
  self.mounted = false
  self.dirty = false
  self.scheduled = false
  self.lastFlush = -mhuge
  self.status = nil
  self.windowOverride = nil
  self.flushCount = 0
  self.unsubscribe = console.engine:subscribe(function(ev, data) self:_onEvent(ev, data) end)
  return self
end

function ViewModel:_clock()
  local ok, v = pcall(self.console.adapters.time.clock)
  if ok and type(v) == "number" then return v end
  return 0
end

-- Status messages are shown for a few frames, then expire on their own.
function ViewModel:_setStatus(text)
  self.status = text
  self.statusTtl = 3
end

function ViewModel:matchesFilters(entry)
  if not self.levels[entry.level] then return false end
  return entryMatchesTerms(entry, self.terms)
end

function ViewModel:_append(id)
  self.vLast = self.vLast + 1
  self.vitems[self.vLast] = id
end

function ViewModel:_prune()
  local vitems, first = self.vitems, self.engine.first
  while self.vFirst <= self.vLast and vitems[self.vFirst] < first do
    vitems[self.vFirst] = nil
    self.vFirst = self.vFirst + 1
  end
  for id in next, self.expanded do
    if id < first then self.expanded[id] = nil end
  end
end

function ViewModel:_rebuild()
  self.vitems, self.vFirst, self.vLast = {}, 1, 0
  local items = self.engine.items
  for id = mmax(self.engine.first, self.floor + 1), self.engine.last do
    local e = items[id]
    if e and self:matchesFilters(e) then self:_append(id) end
  end
  self.needRebuild = false
end

function ViewModel:_countUpTo(id)
  local lo, hi = 0, self.vLast - self.vFirst + 1
  while lo < hi do
    local mid = mfloor((lo + hi + 1) / 2)
    if self.vitems[self.vFirst + mid - 1] <= id then lo = mid else hi = mid - 1 end
  end
  return lo
end

function ViewModel:_onEvent(ev, data)
  if ev == "add" then
    if not self.isOpen then
      self.needRebuild = true
      return
    end
    if not self.needRebuild and data.id > self.floor and self:matchesFilters(data) then
      self:_append(data.id)
    end
    self:markDirty()
  elseif ev == "clear" then
    self.vitems, self.vFirst, self.vLast = {}, 1, 0
    self.expanded = {}
    self.anchorId = nil
    self.autoScroll = true
    if self.isOpen then self:markDirty() else self.needRebuild = true end
  end
end

function ViewModel:getLayout()
  local ui = self.console.adapters.ui
  local w, h
  if ui and type(ui.getViewport) == "function" then
    local ok, a, b = pcall(ui.getViewport, ui)
    if ok and type(a) == "number" then w, h = a, b end
  end
  local compact = (w ~= nil) and (w < self.console.cfg.compactBelowWidth)
  return {
    compact = compact,
    width = w,
    height = h,
    showCategory = not compact,
    showSource = not compact,
    shortTime = compact,
    touchTarget = compact and 44 or 24,
  }
end

function ViewModel:_row(e)
  local msg = e.message
  local multi = sfind(msg, "\n", 1, true) ~= nil or #msg > 200
  local hasDetails = (e.context ~= nil) or (e.error ~= nil) or multi
  local expanded = hasDetails and self.expanded[e.id] == true
  local summary = msg
  local nl = sfind(summary, "\n", 1, true)
  if nl then summary = ssub(summary, 1, nl - 1) end
  if #summary > 200 then summary = ssub(summary, 1, 200) .. "..." end
  local timeAd = self.console.adapters.time
  return {
    id = e.id,
    time = e.time,
    timeText = fmtTime(timeAd, e.time, false),
    level = e.level,
    levelValue = e.levelValue,
    category = e.category,
    source = e.source,
    summary = summary,
    message = msg,
    isError = e.level == "ERROR",
    hasDetails = hasDetails,
    expanded = expanded,
    details = expanded and Exporter.details(e, { message = multi, indent = "" }) or nil,
  }
end

function ViewModel:buildFrame()
  if self.needRebuild then self:_rebuild() end
  self:_prune()
  local engine = self.engine
  local W = self.windowOverride or self.console.cfg.maxVisibleRows
  local total = self.vLast - self.vFirst + 1
  local limitPos = total
  if self.paused and self.frozenId then limitPos = self:_countUpTo(self.frozenId) end
  local endPos = limitPos
  if not self.autoScroll and self.anchorId then
    endPos = mmin(self:_countUpTo(self.anchorId), limitPos)
    endPos = mmax(endPos, mmin(W, limitPos))
  end
  local startPos = mmax(1, endPos - W + 1)
  local rows = {}
  for pos = startPos, endPos do
    local e = engine.items[self.vitems[self.vFirst + pos - 1]]
    if e then rows[#rows + 1] = self:_row(e) end
  end
  local counts, levels = {}, {}
  for _, l in ipairs(LEVELS) do
    counts[l] = engine.byLevel[l]
    levels[l] = self.levels[l]
  end
  local status = self.status
  if status then
    self.statusTtl = (self.statusTtl or 1) - 1
    if self.statusTtl <= 0 then self.status = nil end
  end
  return {
    rows = rows,
    windowStart = (#rows > 0) and startPos or 0,
    windowEnd = (#rows > 0) and endPos or 0,
    matching = limitPos,
    pending = self.paused and (total - limitPos) or 0,
    history = engine:count(),
    capacity = engine.capacity,
    dropped = engine.dropped,
    totalLogged = engine.totalLogged,
    levelCounts = counts,
    levels = levels,
    levelOrder = { unpack_(LEVELS) },
    search = self.search,
    paused = self.paused,
    autoScroll = self.autoScroll,
    atBottom = endPos >= limitPos,
    windowSize = W,
    layout = self:getLayout(),
    status = status,
  }
end

-- Rendering is coalesced: at most one scheduled flush at a time (via the UI
-- adapter's optional `defer`), or interval-throttled when no `defer` exists.
-- No background loop is ever created by this component.
function ViewModel:markDirty()
  self.dirty = true
  if not self.isOpen or self.scheduled then return end
  local ui = self.console.adapters.ui
  if ui and type(ui.defer) == "function" then
    self.scheduled = true
    local ok = pcall(ui.defer, ui, function()
      self.scheduled = false
      self:flush()
    end, self.console.cfg.flushInterval)
    if not ok then
      self.scheduled = false
      self.engine:internalError("ui.defer", "defer failed; falling back to throttled flush")
    else
      return
    end
  end
  if self:_clock() - self.lastFlush >= self.console.cfg.flushInterval then
    self:flush()
  end
end

function ViewModel:flush()
  if not self.isOpen or not self.dirty then return false end
  self.dirty = false
  self.lastFlush = self:_clock()
  local ok, frame = pcall(self.buildFrame, self)
  if not ok then
    self.engine:internalError("buildFrame", frame)
    return false
  end
  local ui = self.console.adapters.ui
  if ui then
    local rok, rerr = pcall(ui.render, ui, frame)
    if not rok then self.engine:internalError("ui.render", rerr) end
  end
  self.flushCount = self.flushCount + 1
  return true
end

--- Force a pending refresh now. Call from a periodic callback you already own
--- when your UI adapter has no `defer`.
function ViewModel:pump()
  self.scheduled = false
  return self:flush()
end

function ViewModel:detachUi()
  local ui = self.console.adapters.ui
  if self.isOpen and ui and type(ui.hide) == "function" then pcall(ui.hide, ui) end
  if ui and type(ui.destroy) == "function" then pcall(ui.destroy, ui) end
  self.isOpen, self.mounted, self.scheduled = false, false, false
end

function ViewModel:open()
  if self.isOpen then return true end
  local ui = self.console.adapters.ui
  if not ui then return false, "no UI adapter configured" end
  if type(ui.mount) ~= "function" or type(ui.render) ~= "function" then
    return false, "UI adapter must implement mount(controller) and render(frame)"
  end
  if not self.mounted then
    local ok, err = pcall(ui.mount, ui, self)
    if not ok then
      self.engine:internalError("ui.mount", err)
      return false, "ui.mount failed: " .. safeToString(err)
    end
    self.mounted = true
  end
  if type(ui.show) == "function" then
    local ok, err = pcall(ui.show, ui)
    if not ok then
      self.engine:internalError("ui.show", err)
      return false, "ui.show failed: " .. safeToString(err)
    end
  end
  self.isOpen = true
  self.needRebuild = true
  self.dirty = true
  self:flush()
  return true
end

function ViewModel:close()
  if not self.isOpen then return true end
  local ui = self.console.adapters.ui
  self.isOpen = false
  self.scheduled = false
  if ui and type(ui.hide) == "function" then
    local ok, err = pcall(ui.hide, ui)
    if not ok then self.engine:internalError("ui.hide", err) end
  end
  return true
end

-- User actions (wrapped so a UI event handler can never raise into the host).
local function action(name, fn)
  ViewModel[name] = function(self, ...)
    local ok, a, b = pcall(fn, self, ...)
    if not ok then
      self.engine:internalError("view." .. name, a)
      return nil
    end
    return a, b
  end
end

action("refresh", function(self) self.dirty = true self:markDirty() return true end)

action("setPaused", function(self, p)
  p = p and true or false
  if p == self.paused then return p end
  self.paused = p
  self.frozenId = p and self.engine.last or nil
  self:_setStatus(p and "Paused (logging continues in history)" or "Resumed")
  self:markDirty()
  return p
end)

action("togglePause", function(self) return self:setPaused(not self.paused) end)

action("setAutoScroll", function(self, on)
  on = on and true or false
  self.autoScroll = on
  if on then
    self.anchorId = nil
  else
    local limitPos = self.vLast - self.vFirst + 1
    if self.paused and self.frozenId then limitPos = self:_countUpTo(self.frozenId) end
    self.anchorId = (limitPos > 0) and self.vitems[self.vFirst + limitPos - 1] or nil
  end
  self:markDirty()
  return on
end)

-- rows > 0 scrolls toward newer entries, rows < 0 toward older ones.
action("scrollBy", function(self, rows)
  rows = mfloor(tonumber(rows) or 0)
  if self.needRebuild then self:_rebuild() end
  self:_prune()
  local W = self.windowOverride or self.console.cfg.maxVisibleRows
  local total = self.vLast - self.vFirst + 1
  local limitPos = total
  if self.paused and self.frozenId then limitPos = self:_countUpTo(self.frozenId) end
  local cur = limitPos
  if not self.autoScroll and self.anchorId then cur = mmin(self:_countUpTo(self.anchorId), limitPos) end
  local target = mmax(mmin(W, limitPos), mmin(cur + rows, limitPos))
  if target >= limitPos then
    self.autoScroll, self.anchorId = true, nil
  else
    self.autoScroll = false
    self.anchorId = self.vitems[self.vFirst + target - 1]
  end
  self:markDirty()
  return target
end)

action("scrollToBottom", function(self) return self:setAutoScroll(true) end)
action("scrollToTop", function(self) return self:scrollBy(-mhuge) end)

action("setSearch", function(self, text)
  self.search = type(text) == "string" and text or ""
  self.terms = parseTerms(self.search)
  self.needRebuild = true
  self:markDirty()
  return self.search
end)

action("setLevelEnabled", function(self, level, on)
  local l = normalizeLevel(level)
  if not l then return nil, "invalid level" end
  self.levels[l] = on and true or false
  self.needRebuild = true
  self:markDirty()
  return self.levels[l]
end)

action("toggleLevel", function(self, level)
  local l = normalizeLevel(level)
  if not l then return nil, "invalid level" end
  return self:setLevelEnabled(l, not self.levels[l])
end)

-- list = array of level names to keep visible (all others hidden)
action("setLevels", function(self, list)
  local set = {}
  if type(list) == "table" then
    for _, v in pairs(list) do
      local l = normalizeLevel(v)
      if l then set[l] = true end
    end
  end
  for _, l in ipairs(LEVELS) do self.levels[l] = set[l] == true end
  self.needRebuild = true
  self:markDirty()
  return true
end)

action("showAllLevels", function(self)
  self.levels = newLevelSet()
  self.needRebuild = true
  self:markDirty()
  return true
end)

--- Hide everything currently shown. History is NOT touched (export still has it).
action("clearView", function(self)
  self.floor = self.engine.last
  self.vitems, self.vFirst, self.vLast = {}, 1, 0
  self.expanded = {}
  self.anchorId = nil
  self.autoScroll = true
  self:_setStatus("View cleared (history kept)")
  self:markDirty()
  return true
end)

--- Delete the stored history (same as console:clear()).
action("clearHistory", function(self)
  local n = self.console:clear()
  self:_setStatus(sfmt("History cleared (%d entries)", n or 0))
  self:markDirty()
  return n
end)

action("setExpanded", function(self, id, on)
  if type(id) ~= "number" then return nil end
  self.expanded[id] = on and true or nil
  self:markDirty()
  return on and true or false
end)

action("toggleExpanded", function(self, id)
  return self:setExpanded(id, not self.expanded[id])
end)

action("collapseAll", function(self)
  self.expanded = {}
  self:markDirty()
  return true
end)

action("setWindowSize", function(self, n)
  if type(n) ~= "number" or n < 5 or n > 1000 then return nil, "expected 5..1000" end
  self.windowOverride = mfloor(n)
  self:markDirty()
  return self.windowOverride
end)

local function copyStatus(self, ok, detail, what)
  if ok then
    self:_setStatus(sfmt("Copied %s (%d entries) to clipboard", what, detail.exported or 0))
  else
    self:_setStatus("Clipboard unavailable: " .. safeToString(detail and detail.reason or "unknown") .. " - export text shown instead")
  end
  self:markDirty()
end

action("copyAll", function(self)
  local ok, _, detail = self.console:copy({ scope = "all" })
  copyStatus(self, ok, detail, "full log")
  return ok
end)

action("copyErrors", function(self)
  local ok, _, detail = self.console:copy({ scope = "errors" })
  copyStatus(self, ok, detail, "errors + context")
  return ok
end)

action("copyView", function(self)
  local ok, _, detail = self.console:copy({ scope = "filtered" })
  copyStatus(self, ok, detail, "filtered view")
  return ok
end)

--- Show the export text through the UI adapter (:showText) without copying.
action("showExport", function(self, scope)
  local text = self.console:export({ scope = scope or "all" })
  local ui = self.console.adapters.ui
  if text and ui and type(ui.showText) == "function" then
    pcall(ui.showText, ui, "Log export", text)
  end
  return text
end)

action("getState", function(self)
  local levels = {}
  for _, l in ipairs(LEVELS) do levels[l] = self.levels[l] end
  return {
    paused = self.paused, autoScroll = self.autoScroll, search = self.search,
    levels = levels, open = self.isOpen, floor = self.floor, flushCount = self.flushCount,
  }
end)

--------------------------------------------------------------------------------
-- 5. CONSOLE: public API
--------------------------------------------------------------------------------

local Console = {}
Console.__index = Console

--- Create a console instance.
-- @param config table|nil  settings (see README) and `adapters`
-- @return console, problems  (problems = list of rejected setting messages)
function DebugConsole.new(config)
  config = type(config) == "table" and config or {}
  local self = setmetatable({}, Console)
  self.cfg = {}
  for k, v in pairs(DEFAULTS) do self.cfg[k] = v end
  local problems = applyConfig(self.cfg, config)

  local a = type(config.adapters) == "table" and config.adapters or {}
  self.adapters = {
    time = proxyAdapter(a.time, defaultTimeAdapter()),
    errors = proxyAdapter(a.errors, defaultErrorsAdapter()),
    fs = proxyAdapter(a.fs, defaultFsAdapter()),
    clipboard = type(a.clipboard) == "table" and a.clipboard or nil,
    ui = type(a.ui) == "table" and a.ui or nil,
  }
  self.engine = Engine.new(self.cfg.maxEntries)
  self.skipped = 0
  self.lastExport = nil
  self.destroyed = false
  self.view = ViewModel.new(self)
  if self.cfg.startOpen then self.view:open() end
  return self, problems
end

--- Change settings at runtime. Returns true, or false + list of problems for
--- the rejected keys (valid keys in the same call are still applied).
function Console:configure(settings)
  local ok, problems = pcall(applyConfig, self.cfg, settings)
  if not ok then
    self.engine:internalError("configure", problems)
    return false, { "internal error" }
  end
  if settings and settings.maxEntries then self.engine:setCapacity(self.cfg.maxEntries) end
  if self.view.isOpen then self.view.needRebuild = true self.view:markDirty() end
  return #problems == 0, problems
end

function Console:getConfig()
  local c = {}
  for k, v in pairs(self.cfg) do c[k] = v end
  return c
end

--- Replace an adapter at runtime: kind = "ui"|"clipboard"|"time"|"errors"|"fs".
function Console:setAdapter(kind, adapter)
  if adapter ~= nil and type(adapter) ~= "table" then return false, "adapter must be a table or nil" end
  if kind == "ui" then
    self.view:detachUi()
    self.adapters.ui = adapter
  elseif kind == "clipboard" then
    self.adapters.clipboard = adapter
  elseif kind == "time" then
    self.adapters.time = proxyAdapter(adapter, defaultTimeAdapter())
  elseif kind == "errors" then
    self.adapters.errors = proxyAdapter(adapter, defaultErrorsAdapter())
  elseif kind == "fs" then
    self.adapters.fs = proxyAdapter(adapter, defaultFsAdapter())
  else
    return false, "unknown adapter kind '" .. safeToString(kind) .. "'"
  end
  return true
end

-- UI lifecycle ---------------------------------------------------------------

function Console:open() return self.view:open() end
function Console:close() return self.view:close() end
function Console:toggle()
  if self.view.isOpen then return self.view:close() end
  return self.view:open()
end
function Console:isOpen() return self.view.isOpen end
--- UI controller (what UI adapters receive in :mount).
function Console:getController() return self.view end
--- Force a pending refresh now (see ViewModel:pump).
function Console:pump() return self.view:pump() end

--- Stop listening, hide and destroy the UI. Logging calls afterwards are ignored.
function Console:destroy()
  if self.destroyed then return true end
  self.destroyed = true
  self.cfg.enabled = false
  pcall(self.view.detachUi, self.view)
  if self.view.unsubscribe then self.view.unsubscribe() end
  return true
end

-- Logging --------------------------------------------------------------------

local function textField(v, default, max)
  if v == nil then return default end
  local s = type(v) == "string" and v or safeToString(v)
  if s == "" then return default end
  if #s > max then s = ssub(s, 1, max) end
  return s
end

local function normalizeErrorInfo(info, cfg)
  if type(info) ~= "table" then return nil end
  local out = {
    message = truncate(describeValue(info.message, cfg.maxMessageLength), cfg.maxMessageLength),
    errorType = info.errorType and safeToString(info.errorType) or nil,
    kind = info.kind and safeToString(info.kind) or nil,
    location = info.location and truncate(safeToString(info.location), 300) or nil,
  }
  if info.traceback ~= nil then
    out.traceback = truncate(safeToString(info.traceback), cfg.maxTracebackLength)
  end
  if type(info.func) == "table" then
    local f = info.func
    out.func = {
      name = f.name and safeToString(f.name) or nil,
      namewhat = f.namewhat and safeToString(f.namewhat) or nil,
      what = f.what and safeToString(f.what) or nil,
      short_src = f.short_src and truncate(safeToString(f.short_src), 300) or nil,
      linedefined = tonumber(f.linedefined),
      currentline = tonumber(f.currentline),
    }
  end
  return out
end

function Console:_log(level, message, fields)
  local cfg = self.cfg
  if not cfg.enabled then
    self.skipped = self.skipped + 1
    return nil, "console disabled"
  end
  local lvl = normalizeLevel(level)
  if not lvl then
    self.engine:internalError("log", "invalid level " .. safeToString(level))
    return nil, "invalid level"
  end
  if LEVEL_VALUE[lvl] < LEVEL_VALUE[cfg.minLevel] then
    self.skipped = self.skipped + 1
    return nil, "below minLevel"
  end
  if type(fields) ~= "table" then fields = nil end

  local msg = type(message) == "string" and message or (message == nil and "" or describeValue(message, 500))
  msg = truncate(msg, cfg.maxMessageLength)

  local context
  local ctx = fields and fields.context
  if ctx ~= nil then
    if type(ctx) == "string" then
      context = truncate(ctx, cfg.maxContextLength)
    else
      local ok, s = pcall(serialize, ctx, cfg.maxContextLength, cfg.contextDepth)
      context = ok and s or ("<unserializable context: " .. safeToString(s) .. ">")
    end
  end

  local okT, now = pcall(self.adapters.time.now)
  if not okT or type(now) ~= "number" then now = 0 end

  local entry = {
    time = now,
    level = lvl,
    levelValue = LEVEL_VALUE[lvl],
    category = textField(fields and fields.category, cfg.defaultCategory, 64),
    source = textField(fields and fields.source, cfg.defaultSource, 64),
    message = msg,
    context = context,
    error = fields and normalizeErrorInfo(fields.error, cfg) or nil,
  }
  local added, why = self.engine:add(entry)
  if not added then return nil, why end
  return added.id
end

--- Generic log call. Never raises.
-- @param level   "DEBUG"|"INFO"|"ACTION"|"SUCCESS"|"WARNING"|"ERROR" (case-insensitive)
-- @param message any value (non-strings are described safely)
-- @param fields  optional { category=, source=, context= }
-- @return id (number) on success, or nil + reason when not recorded
function Console:log(level, message, fields)
  local ok, id, why = pcall(self._log, self, level, message, fields)
  if ok then return id, why end
  self.engine:internalError("log", id)
  return nil, "internal error"
end

for _, lv in ipairs(LEVELS) do
  Console[slower(lv)] = function(self, message, fields)
    return self:log(lv, message, fields)
  end
end
Console.warn = Console.warning

--- Bound logger that applies default fields (e.g. a fixed source/category).
function Console:logger(defaults)
  local console = self
  defaults = type(defaults) == "table" and defaults or {}
  local function merge(fields)
    local m = {}
    for k, v in pairs(defaults) do m[k] = v end
    if type(fields) == "table" then
      for k, v in pairs(fields) do m[k] = v end
    end
    return m
  end
  local lg = {}
  function lg.log(_, level, message, fields) return console:log(level, message, merge(fields)) end
  for _, lv in ipairs(LEVELS) do
    lg[slower(lv)] = function(_, message, fields) return console:log(lv, message, merge(fields)) end
  end
  lg.warn = lg.warning
  function lg.protect(_, fn, ...) return console:protectWith(merge(), fn, ...) end
  function lg.wrap(_, fn, opts) return console:wrap(fn, merge(opts)) end
  function lg.captureException(_, err, opts) return console:captureException(err, merge(opts)) end
  return lg
end

-- Error capture --------------------------------------------------------------

function Console:_makeHandler(state)
  local errAd, cfg = self.adapters.errors, self.cfg
  -- The handler runs at the point of the error. It is deliberately flat and
  -- fills `state.info` progressively so something useful survives even if an
  -- adapter misbehaves inside it.
  return function(err)
    state.raw, state.hasRaw = err, true
    local info = {
      message = truncate(describeError(err, cfg.maxMessageLength), cfg.maxMessageLength),
      errorType = type(err),
      kind = "caught",
    }
    state.info = info
    local tb = errAd.traceback(nil, 2)
    if type(tb) == "string" then info.traceback = truncate(tb, cfg.maxTracebackLength) end
    for lvl = 2, 14 do
      local fi = errAd.getinfo(lvl)
      if not fi then break end
      if fi.what ~= "C" then
        info.func = fi
        break
      end
    end
    local loc = smatch(info.message, "^([^\n]-:%d+):")
    if loc then
      info.location = loc
    elseif info.func and info.func.short_src and info.func.currentline then
      info.location = info.func.short_src .. ":" .. tostring(info.func.currentline)
    end
    return info
  end
end

function Console:_recordError(info, opts, level)
  local label = type(opts.label) == "string" and (opts.label .. ": ") or ""
  return self:log(level or "ERROR", label .. tostring(info.message), {
    category = opts.category,
    source = opts.source,
    context = opts.context,
    error = info,
  })
end

--- Run `fn(...)` under protection. Failures are recorded (message, traceback,
--- function info, source line) and are NOT swallowed silently: the caller
--- receives `false` plus the error-info table.
-- @return true, ...results   on success
-- @return false, info        on failure; info = { message, traceback, func,
--                            location, errorType, value (raw error), entryId }
function Console:protectWith(opts, fn, ...)
  opts = type(opts) == "table" and opts or {}
  if type(fn) ~= "function" then
    local info = { message = "protect: expected a function, got " .. type(fn), errorType = "usage", kind = "usage" }
    info.entryId = self:_recordError(info, opts, "ERROR")
    return false, info
  end
  local state = {}
  local args = pack_(...)
  local handler = self:_makeHandler(state)
  local res = pack_(xpcall(function() return fn(unpack_(args, 1, args.n)) end, handler))
  if res[1] then return unpack_(res, 1, res.n) end
  local info = state.info
  if type(res[2]) == "table" and res[2] == state.info then
    info = res[2]
  elseif not info then
    info = { message = describeError(res[2], self.cfg.maxMessageLength), errorType = "unknown", kind = "caught" }
  end
  info.value = state.raw
  info.entryId = self:_recordError(info, opts, "ERROR")
  return false, info
end

--- protectWith with default options: `console:protect(fn, ...)`.
function Console:protect(fn, ...)
  return self:protectWith(nil, fn, ...)
end

--- Return a function that runs `fn` under protection every time it is called.
-- opts: category, source, context, label, rethrow (re-raise the original error
-- after recording it; default false -> the wrapper returns nothing on failure).
function Console:wrap(fn, opts)
  local console = self
  opts = type(opts) == "table" and opts or {}
  return function(...)
    local res = pack_(console:protectWith(opts, fn, ...))
    if res[1] then return unpack_(res, 2, res.n) end
    if opts.rethrow then error(res[2].value, 0) end
    return nil
  end
end

--- Record an error you obtained elsewhere (e.g. from your own pcall, or from
--- an environment error event). The component cannot intercept errors raised
--- outside protect/wrap; this is how you report them.
-- opts: level (default "ERROR"), category, source, context, label,
--       traceback (string you captured), captureStack (true -> stack at capture time)
-- @return entry id or nil, reason
function Console:captureException(err, opts)
  opts = type(opts) == "table" and opts or {}
  local ok, id, why = pcall(function()
    local info = {
      message = describeError(err, self.cfg.maxMessageLength),
      errorType = type(err),
      kind = "captured",
    }
    if type(opts.traceback) == "string" then
      info.traceback = opts.traceback
    elseif opts.captureStack then
      local tb = self.adapters.errors.traceback(nil, 2)
      if type(tb) == "string" then info.traceback = "[stack at capture time, not at error origin]\n" .. tb end
    end
    local loc = smatch(info.message, "^([^\n]-:%d+):")
    if loc then info.location = loc end
    return self:_recordError(info, opts, opts.level or "ERROR")
  end)
  if ok then return id, why end
  self.engine:internalError("captureException", id)
  return nil, "internal error"
end

-- History --------------------------------------------------------------------

function Console:_getLogs(query)
  query = type(query) == "table" and query or {}
  local levelSet
  if query.levels then
    levelSet = {}
    for k, v in pairs(query.levels) do
      if type(k) == "number" then
        local n = normalizeLevel(v)
        if n then levelSet[n] = true end
      else
        local n = normalizeLevel(k)
        if n and v then levelSet[n] = true end
      end
    end
  end
  local minValue = query.minLevel and LEVEL_VALUE[normalizeLevel(query.minLevel) or ""] or nil
  local terms = parseTerms(query.search)
  local engine = self.engine
  local from, to = engine.first, engine.last
  if type(query.sinceId) == "number" then from = mmax(from, mfloor(query.sinceId) + 1) end
  if type(query.untilId) == "number" then to = mmin(to, mfloor(query.untilId)) end
  local limit = type(query.limit) == "number" and mfloor(query.limit) or nil

  local function pass(e)
    if levelSet and not levelSet[e.level] then return false end
    if minValue and e.levelValue < minValue then return false end
    if query.category and e.category ~= query.category then return false end
    if query.source and e.source ~= query.source then return false end
    return entryMatchesTerms(e, terms)
  end

  local out = {}
  if limit then
    for id = to, from, -1 do
      if #out >= limit then break end
      local e = engine.items[id]
      if e and pass(e) then out[#out + 1] = copyEntry(e) end
    end
    local rev = {}
    for i = #out, 1, -1 do rev[#rev + 1] = out[i] end
    return rev
  end
  for id = from, to do
    local e = engine.items[id]
    if e and pass(e) then out[#out + 1] = copyEntry(e) end
  end
  return out
end

--- Copies of stored entries, oldest first.
-- query: levels (array or set), minLevel, category, source, search (all terms,
--        case-insensitive), sinceId, untilId, limit (newest N)
function Console:getLogs(query)
  local ok, res = pcall(self._getLogs, self, query)
  if ok then return res end
  self.engine:internalError("getLogs", res)
  return {}
end

function Console:getEntry(id)
  local e = self.engine.items[id]
  return e and copyEntry(e) or nil
end

function Console:getStats()
  local e = self.engine
  local by = {}
  for _, l in ipairs(LEVELS) do by[l] = e.byLevel[l] end
  return {
    count = e:count(), capacity = e.capacity, dropped = e.dropped,
    totalLogged = e.totalLogged, byLevel = by,
    firstId = e.first, lastId = e.last,
    skipped = self.skipped, reentrantDropped = e.reentrantDropped,
    internalErrors = e.internalCount, enabled = self.cfg.enabled,
  }
end

--- Failures inside the console itself (bounded list, newest last).
function Console:getInternalErrors()
  local out = {}
  for i, v in ipairs(self.engine.internalErrors) do
    out[i] = { index = v.index, where = v.where, message = v.message }
  end
  return out
end

--- Delete the stored history. Returns the number of removed entries.
function Console:clear()
  local ok, n = pcall(self.engine.clear, self.engine)
  if ok then return n end
  self.engine:internalError("clear", n)
  return 0
end

--- Subscribe to history events. fn("add", entry) / fn("clear"). Returns an
--- unsubscribe function. Logging from inside fn is dropped (no recursion).
function Console:subscribe(fn)
  if type(fn) ~= "function" then return nil, "expected a function" end
  return self.engine:subscribe(fn)
end

-- Export / clipboard ---------------------------------------------------------

--- Plain-text export.
-- opts: scope ("all"|"errors"|"filtered"), includeTraceback (default true),
--       includeContext (default true), contextBefore, contextAfter
-- @return text, summary  |  nil, reason
function Console:export(opts)
  local ok, text, summary = pcall(Exporter.build, self, opts)
  if not ok then
    self.engine:internalError("export", text)
    return nil, "export failed: " .. safeToString(text)
  end
  if text then self.lastExport = text end
  return text, summary
end

--- Last text produced by export()/copy() (clipboard fallback).
function Console:getLastExport() return self.lastExport end

--- Copy an export through the clipboard adapter.
-- @return copied(boolean), text(string|nil), detail(table)
--   detail = export summary (+ detail.reason when copied == false).
--   When copying is impossible the text is still returned and shown through
--   ui:showText when the UI adapter supports it.
function Console:copy(opts)
  local text, summary = self:export(opts)
  if not text then return false, nil, { reason = summary } end
  local detail = summary
  local clip = self.adapters.clipboard
  local reason
  if not clip or type(clip.copy) ~= "function" then
    reason = "no clipboard adapter configured"
  else
    if type(clip.isAvailable) == "function" then
      local okA, avail = pcall(clip.isAvailable)
      if okA and avail == false then reason = "clipboard reports unavailable" end
    end
    if not reason then
      local okC, res, err = pcall(clip.copy, text)
      if okC and res == true then return true, text, detail end
      reason = okC and safeToString(err or "clipboard adapter returned failure") or safeToString(res)
    end
  end
  detail.reason = reason
  local ui = self.adapters.ui
  if ui and type(ui.showText) == "function" then
    local okS, errS = pcall(ui.showText, ui, "Log export (clipboard unavailable)", text)
    if not okS then self.engine:internalError("ui.showText", errS) end
  end
  return false, text, detail
end

function Console:copyAll() return self:copy({ scope = "all" }) end
function Console:copyErrors() return self:copy({ scope = "errors" }) end

--- Write an export to disk through the fs adapter (default: io.open).
-- @return true | false, reason
function Console:exportToFile(path, opts)
  if type(path) ~= "string" or path == "" then return false, "path must be a non-empty string" end
  local text, summary = self:export(opts)
  if not text then return false, summary end
  local ok, res, err = pcall(self.adapters.fs.write, path, text)
  if not ok then return false, safeToString(res) end
  if res ~= true then return false, safeToString(err or "write failed") end
  return true
end

return DebugConsole

end)()

--================================================================================
-- ROBLOX / DELTA GRAPHICAL ADAPTER (fills in ui_adapter_template.lua)
--================================================================================
local DEMO = false   -- set to false to remove the sample messages

local env = (getgenv and getgenv()) or _G
local Players = game:GetService("Players")

if env.EvianDebugger and env.EvianDebugger.destroy then pcall(function() env.EvianDebugger:destroy() end) end
if env.EvianDebuggerConn then pcall(function() env.EvianDebuggerConn:Disconnect() end) end

local UIS = game:GetService("UserInputService")

-- ===== THEME =====
local COLORS = {
  DEBUG = Color3.fromRGB(139,152,180), INFO = Color3.fromRGB(226,229,236),
  ACTION = Color3.fromRGB(104,178,255), SUCCESS = Color3.fromRGB(96,214,128),
  WARNING = Color3.fromRGB(255,196,64), ERROR = Color3.fromRGB(255,98,102),
}
local HEX = {}
for k, c in pairs(COLORS) do
  HEX[k] = string.format("#%02x%02x%02x", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local BG      = Color3.fromRGB(14,16,21)
local TITLEBG = Color3.fromRGB(10,12,16)
local SURF    = Color3.fromRGB(21,24,32)
local RAISED  = Color3.fromRGB(34,38,50)
local BORDER  = Color3.fromRGB(46,52,68)
local DIVIDER = Color3.fromRGB(29,33,43)
local ACCENT  = Color3.fromRGB(78,150,255)
local TEXT    = Color3.fromRGB(232,235,242)
local MUTED   = Color3.fromRGB(128,136,154)
local WHITE   = Color3.new(1,1,1)
local TINT = { ERROR = Color3.fromRGB(46,24,29), WARNING = Color3.fromRGB(42,37,21) }

local function mix(a, b, t) return a:Lerp(b, t) end
local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function corner(o, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 6); c.Parent = o; return c end
local function stroke(o, color, th, tr)
  local s = Instance.new("UIStroke")
  s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Color = color; s.Thickness = th or 1; s.Transparency = tr or 0
  s.Parent = o
  return s
end

local UI = {}
UI.__index = UI
function UI.new() return setmetatable({ rows = {}, chips = {}, seen = {}, conns = {} }, UI) end

-- style: "ghost" (default), "primary", "danger"
local function makeButton(parent, text, w, style)
  local b = Instance.new("TextButton")
  b.Size = UDim2.new(0, w, 1, 0); b.Font = Enum.Font.GothamMedium; b.TextSize = 12; b.Text = text
  b.AutoButtonColor = true; b.BorderSizePixel = 0
  if style == "primary" then
    b.BackgroundColor3 = ACCENT; b.TextColor3 = WHITE
  elseif style == "danger" then
    b.BackgroundColor3 = RAISED; b.TextColor3 = COLORS.ERROR; stroke(b, BORDER, 1)
  else
    b.BackgroundColor3 = RAISED; b.TextColor3 = TEXT; stroke(b, BORDER, 1)
  end
  corner(b, 8); b.Parent = parent
  return b
end

local function spacer(parent, w)
  local f = Instance.new("Frame"); f.Size = UDim2.new(0, w, 1, 0); f.BackgroundTransparency = 1; f.Parent = parent
  return f
end

-- horizontally scrolling strip: nothing ever gets cut off on a narrow phone screen
local function makeBar(parent, y, h)
  local f = Instance.new("ScrollingFrame")
  f.Position = UDim2.new(0, 10, 0, y); f.Size = UDim2.new(1, -20, 0, h); f.BackgroundTransparency = 1
  f.BorderSizePixel = 0; f.ScrollBarThickness = 0; f.ScrollingDirection = Enum.ScrollingDirection.X
  f.AutomaticCanvasSize = Enum.AutomaticSize.X; f.CanvasSize = UDim2.new(0,0,0,0)
  local l = Instance.new("UIListLayout")
  l.FillDirection = Enum.FillDirection.Horizontal; l.Padding = UDim.new(0, 6)
  l.VerticalAlignment = Enum.VerticalAlignment.Center; l.SortOrder = Enum.SortOrder.LayoutOrder; l.Parent = f
  f.Parent = parent
  return f
end

local NORMAL = { UDim2.new(0.74, 0, 0.70, 0), UDim2.new(0.01, 0, 0.15, 0) }
local LARGE  = { UDim2.new(0.98, 0, 0.84, 0), UDim2.new(0.01, 0, 0.14, 0) }

function UI:mount(controller)
  self.controller = controller
  local console = controller.console
  local gui = Instance.new("ScreenGui")
  gui.Name = "EvianDebugger"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
  gui.DisplayOrder = 999; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
  pcall(function() if env.syn and env.syn.protect_gui then env.syn.protect_gui(gui) end end)
  local parented = false
  for _, getParent in ipairs({
    function() return gethui and gethui() end,
    function() return game:GetService("CoreGui") end,
    function() return Players.LocalPlayer:WaitForChild("PlayerGui", 5) end }) do
    local ok, p = pcall(getParent)
    if ok and p then
      local ok2 = pcall(function() gui.Parent = p end)
      if ok2 and gui.Parent == p then parented = true break end
    end
  end
  if not parented then error("could not attach the console to any screen container") end
  self.gui = gui

  local main = Instance.new("Frame")
  main.Size, main.Position = NORMAL[1], NORMAL[2]
  main.BackgroundColor3 = BG; main.BackgroundTransparency = 0.03; main.BorderSizePixel = 0
  main.ClipsDescendants = true; corner(main, 14); stroke(main, BORDER, 1.5); main.Parent = gui
  self.main = main

  -- ===== title bar =====
  local title = Instance.new("Frame")
  title.Size = UDim2.new(1, 0, 0, 36); title.BackgroundColor3 = TITLEBG; title.BorderSizePixel = 0; title.Parent = main
  local tdiv = Instance.new("Frame")
  tdiv.Size = UDim2.new(1, 0, 0, 1); tdiv.Position = UDim2.new(0, 0, 1, -1); tdiv.BackgroundColor3 = BORDER
  tdiv.BorderSizePixel = 0; tdiv.Parent = title
  local dot = Instance.new("Frame")
  dot.Size = UDim2.new(0, 10, 0, 10); dot.Position = UDim2.new(0, 14, 0.5, -5); dot.BackgroundColor3 = COLORS.SUCCESS
  dot.BorderSizePixel = 0; corner(dot, 5); dot.Parent = title
  self.dot = dot
  local tl = Instance.new("TextLabel")
  tl.Size = UDim2.new(0, 120, 1, 0); tl.Position = UDim2.new(0, 32, 0, 0); tl.BackgroundTransparency = 1
  tl.Text = "Evian Debugger"; tl.TextColor3 = TEXT; tl.Font = Enum.Font.GothamBold; tl.TextSize = 14
  tl.TextXAlignment = Enum.TextXAlignment.Left; tl.Parent = title
  local summary = Instance.new("TextLabel")
  summary.Size = UDim2.new(0.5, -150, 1, 0); summary.Position = UDim2.new(0, 156, 0, 0); summary.BackgroundTransparency = 1
  summary.Text = ""; summary.TextColor3 = MUTED; summary.Font = Enum.Font.Gotham; summary.TextSize = 12
  summary.TextXAlignment = Enum.TextXAlignment.Left; summary.TextTruncate = Enum.TextTruncate.AtEnd; summary.Parent = title
  self.summary = summary
  local tb = Instance.new("Frame")
  tb.Size = UDim2.new(0.5, -10, 1, -12); tb.Position = UDim2.new(0.5, 0, 0, 6); tb.BackgroundTransparency = 1; tb.Parent = title
  local tbl = Instance.new("UIListLayout")
  tbl.FillDirection = Enum.FillDirection.Horizontal; tbl.HorizontalAlignment = Enum.HorizontalAlignment.Right
  tbl.Padding = UDim.new(0, 6); tbl.SortOrder = Enum.SortOrder.LayoutOrder; tbl.Parent = tb
  local sizeB = makeButton(tb, "Bigger", 66)
  local hideB = makeButton(tb, "Hide", 54)
  self.sizeB = sizeB

  local dragging, dragStart, startPos = false, nil, nil
  title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
      dragging, dragStart, startPos = true, input.Position, main.Position
      input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
    end
  end)
  self.conns[#self.conns + 1] = UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
      local d = input.Position - dragStart
      main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
  end)

  -- ===== toolbar =====
  local top = makeBar(main, 44, 32)
  local search = Instance.new("TextBox")
  search.Size = UDim2.new(0, 190, 1, 0); search.BackgroundColor3 = SURF; search.TextColor3 = TEXT
  search.PlaceholderText = "Search logs..."; search.PlaceholderColor3 = MUTED
  search.Text = ""; search.ClearTextOnFocus = false; search.Font = Enum.Font.Gotham; search.TextSize = 13
  search.TextXAlignment = Enum.TextXAlignment.Left; search.LayoutOrder = 1; corner(search, 16)
  local sstroke = stroke(search, BORDER, 1)
  local sp = Instance.new("UIPadding"); sp.PaddingLeft = UDim.new(0, 14); sp.PaddingRight = UDim.new(0, 10); sp.Parent = search
  search.Parent = top
  search.Focused:Connect(function() sstroke.Color = ACCENT end)
  search.FocusLost:Connect(function() sstroke.Color = BORDER end)
  self.search = search
  local order = 1
  local function add(b) order += 1; b.LayoutOrder = order; return b end
  local function gap(w) order += 1; local s = spacer(top, w); s.LayoutOrder = order end
  gap(4)
  self.pauseB = add(makeButton(top, "Pause", 74, "primary"))
  local clearB = add(makeButton(top, "Clear", 56, "danger"))
  gap(8)
  local copyB = add(makeButton(top, "Copy All", 76))
  local errB = add(makeButton(top, "Copy Errors", 98))
  gap(8)
  self.autoB = add(makeButton(top, "Auto", 78))
  local topB = add(makeButton(top, "Top", 46))
  local endB = add(makeButton(top, "End", 46))

  -- ===== level filter chips =====
  local filt = makeBar(main, 84, 26)
  for i, lv in ipairs({ "DEBUG", "INFO", "ACTION", "SUCCESS", "WARNING", "ERROR" }) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 104, 1, 0); b.Font = Enum.Font.GothamMedium; b.TextSize = 12; b.AutoButtonColor = false
    b.BorderSizePixel = 0; b.LayoutOrder = i; b.Text = lv; corner(b, 13)
    local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 18); pad.Parent = b
    local d = Instance.new("Frame")
    d.Size = UDim2.new(0, 8, 0, 8); d.Position = UDim2.new(0, -10, 0.5, -4); d.BorderSizePixel = 0
    corner(d, 4); d.Parent = b
    local st = stroke(b, BORDER, 1)
    b.Parent = filt
    b.MouseButton1Click:Connect(function() controller:toggleLevel(lv) end)
    self.chips[lv] = { btn = b, dot = d, stroke = st }
  end

  -- ===== log list =====
  local list = Instance.new("ScrollingFrame")
  list.Position = UDim2.new(0, 10, 0, 118); list.Size = UDim2.new(1, -20, 1, -150)
  list.BackgroundColor3 = SURF; list.BorderSizePixel = 0; list.ScrollBarThickness = 5
  list.ScrollBarImageColor3 = Color3.fromRGB(90,98,120)
  list.AutomaticCanvasSize = Enum.AutomaticSize.Y; list.CanvasSize = UDim2.new(0,0,0,0)
  list.ClipsDescendants = true; corner(list, 10); stroke(list, DIVIDER, 1); list.Parent = main
  local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 0)
  layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = list
  self.list = list

  local status = Instance.new("TextLabel")
  status.Position = UDim2.new(0, 14, 1, -28); status.Size = UDim2.new(1, -28, 0, 22)
  status.BackgroundTransparency = 1; status.TextColor3 = MUTED
  status.Font = Enum.Font.Gotham; status.TextSize = 11; status.TextXAlignment = Enum.TextXAlignment.Left
  status.TextTruncate = Enum.TextTruncate.AtEnd; status.Text = ""; status.Parent = main
  self.status = status

  -- ===== bubble (shown while hidden) =====
  local bubble = Instance.new("TextButton")
  bubble.Size = UDim2.new(0, 84, 0, 36); bubble.Position = UDim2.new(0, 10, 0.5, -18)
  bubble.BackgroundColor3 = TITLEBG; bubble.TextColor3 = TEXT; bubble.Font = Enum.Font.GothamBold
  bubble.TextSize = 12; bubble.Text = "Debug"; bubble.Visible = false; corner(bubble, 18); stroke(bubble, BORDER, 1.5)
  local bp = Instance.new("UIPadding"); bp.PaddingLeft = UDim.new(0, 14); bp.Parent = bubble
  local bd = Instance.new("Frame"); bd.Size = UDim2.new(0, 9, 0, 9); bd.Position = UDim2.new(0, -4, 0.5, -4)
  bd.BackgroundColor3 = COLORS.SUCCESS; bd.BorderSizePixel = 0; corner(bd, 5); bd.Parent = bubble
  bubble.Parent = gui
  self.bubble = bubble

  -- ===== text popup (manual copy fallback / export view) =====
  local pop = Instance.new("Frame")
  pop.Size = UDim2.new(0.7, 0, 0.74, 0); pop.Position = UDim2.new(0.15, 0, 0.13, 0)
  pop.BackgroundColor3 = BG; pop.Visible = false; pop.ZIndex = 10; corner(pop, 14); stroke(pop, BORDER, 1.5); pop.Parent = gui
  local popTitle = Instance.new("TextLabel")
  popTitle.Size = UDim2.new(1, -20, 0, 26); popTitle.Position = UDim2.new(0, 12, 0, 6); popTitle.BackgroundTransparency = 1
  popTitle.TextColor3 = TEXT; popTitle.Font = Enum.Font.GothamBold; popTitle.TextSize = 13
  popTitle.TextXAlignment = Enum.TextXAlignment.Left; popTitle.ZIndex = 11; popTitle.Parent = pop
  local popBox = Instance.new("TextBox")
  popBox.Size = UDim2.new(1, -20, 1, -86); popBox.Position = UDim2.new(0, 10, 0, 36); popBox.MultiLine = true
  popBox.ClearTextOnFocus = false; popBox.TextEditable = true; popBox.TextWrapped = true
  popBox.TextXAlignment = Enum.TextXAlignment.Left; popBox.TextYAlignment = Enum.TextYAlignment.Top
  popBox.BackgroundColor3 = SURF; popBox.TextColor3 = TEXT; popBox.Font = Enum.Font.RobotoMono; popBox.TextSize = 12
  popBox.ZIndex = 11; corner(popBox, 8); stroke(popBox, DIVIDER, 1); popBox.Parent = pop
  local popClose = Instance.new("TextButton")
  popClose.Size = UDim2.new(0, 120, 0, 34); popClose.Position = UDim2.new(0.5, -60, 1, -42); popClose.Text = "Close"
  popClose.BackgroundColor3 = ACCENT; popClose.TextColor3 = WHITE; popClose.Font = Enum.Font.GothamMedium; popClose.TextSize = 13
  popClose.ZIndex = 11; corner(popClose, 8); popClose.Parent = pop
  popClose.MouseButton1Click:Connect(function() pop.Visible = false end)
  self.pop, self.popTitle, self.popBox = pop, popTitle, popBox

  -- ===== wiring =====
  self.pauseB.MouseButton1Click:Connect(function() controller:togglePause() end)
  clearB.MouseButton1Click:Connect(function() controller:clearHistory() end)
  copyB.MouseButton1Click:Connect(function() controller:copyAll() end)
  errB.MouseButton1Click:Connect(function() controller:copyErrors() end)
  self.autoB.MouseButton1Click:Connect(function()
    local f = self.frame
    if f and f.autoScroll then controller:setAutoScroll(false) else controller:scrollToBottom() end
  end)
  topB.MouseButton1Click:Connect(function() self.jumpTop = true; controller:scrollToTop() end)
  endB.MouseButton1Click:Connect(function() controller:scrollToBottom() end)
  hideB.MouseButton1Click:Connect(function() console:close() end)
  bubble.MouseButton1Click:Connect(function() console:open() end)
  sizeB.MouseButton1Click:Connect(function()
    self.big = not self.big
    local t = self.big and LARGE or NORMAL
    main.Size, main.Position = t[1], t[2]
    sizeB.Text = self.big and "Smaller" or "Bigger"
    task.defer(function() controller:refresh() end)
  end)
  search:GetPropertyChangedSignal("Text"):Connect(function() controller:setSearch(search.Text) end)

  -- user scrolling up turns auto-scroll off; scrolling to the bottom turns it on
  list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
    if self.programmatic or not self.frame then return end
    local maxY = list.AbsoluteCanvasSize.Y - list.AbsoluteWindowSize.Y
    local atBottom = list.CanvasPosition.Y >= maxY - 24
    if self.frame.autoScroll and not atBottom then controller:setAutoScroll(false)
    elseif (not self.frame.autoScroll) and atBottom then controller:scrollToBottom() end
  end)
end

function UI:show() if self.main then self.main.Visible = true; self.bubble.Visible = false end end
function UI:hide() if self.main then self.main.Visible = false; self.bubble.Visible = true end end
function UI:defer(fn, delay) task.delay(delay or 0, fn) end
function UI:getViewport()
  if self.main then local s = self.main.AbsoluteSize; return s.X, s.Y end
  return nil
end
function UI:showText(title, text)
  if not self.pop then return end
  self.popTitle.Text = title or "Text"; self.popBox.Text = text or ""; self.pop.Visible = true
end
function UI:destroy()
  for _, c in ipairs(self.conns) do pcall(function() c:Disconnect() end) end
  if self.gui then self.gui:Destroy() end
end

-- copy one error plus the entries around it
function UI:copyErrorWithContext(id)
  local console = self.controller.console
  local logs = console:getLogs({ sinceId = id - 11, untilId = id + 5 })
  local out = { "=== Error #" .. id .. " with surrounding history ===" }
  for _, e in ipairs(logs) do
    local ts = console.adapters.time.format(e.time, true)
    out[#out+1] = string.format("%s[%s] [%s] #%d [%s] (%s) %s", e.id == id and ">>> " or "    ", ts, e.level, e.id, e.category, e.source, e.message)
    if e.context then out[#out+1] = "      context: " .. e.context end
    if e.error then
      if e.error.location then out[#out+1] = "      location: " .. e.error.location end
      if e.error.traceback then out[#out+1] = "      traceback:\n" .. e.error.traceback end
    end
  end
  local text = table.concat(out, "\n")
  local clip = console.adapters.clipboard
  local copied = false
  if clip then
    local okc, r = pcall(clip.copy, text)
    copied = okc and r == true
  end
  if copied then self.status.Text = "Copied error #" .. id .. " + surrounding history"
  else self:showText("Error + history (select all and copy)", text) end
end

function UI:getRow(i)
  local r = self.rows[i]
  if r then return r end
  local w = Instance.new("Frame")
  w.AutomaticSize = Enum.AutomaticSize.Y; w.Size = UDim2.new(1, 0, 0, 28)
  w.BorderSizePixel = 0; w.BackgroundTransparency = 1; w.LayoutOrder = i
  local stripe = Instance.new("Frame")
  stripe.Size = UDim2.new(0, 3, 1, -8); stripe.Position = UDim2.new(0, 5, 0, 4); stripe.BorderSizePixel = 0
  corner(stripe, 2); stripe.Parent = w
  local t = Instance.new("TextButton")
  t.AutomaticSize = Enum.AutomaticSize.Y; t.Size = UDim2.new(1, 0, 0, 28); t.BackgroundTransparency = 1
  t.RichText = true; t.Font = Enum.Font.RobotoMono; t.TextSize = 13; t.TextWrapped = true; t.Text = ""
  t.TextXAlignment = Enum.TextXAlignment.Left; t.TextYAlignment = Enum.TextYAlignment.Top
  t.AutoButtonColor = false; t.TextColor3 = TEXT
  local pad = Instance.new("UIPadding")
  pad.PaddingLeft = UDim.new(0, 16); pad.PaddingRight = UDim.new(0, 8); pad.PaddingTop = UDim.new(0, 6); pad.PaddingBottom = UDim.new(0, 6)
  pad.Parent = t
  t.Parent = w
  local div = Instance.new("Frame")
  div.Size = UDim2.new(1, -16, 0, 1); div.Position = UDim2.new(0, 8, 1, -1); div.BackgroundColor3 = DIVIDER
  div.BorderSizePixel = 0; div.Parent = w
  local cb = Instance.new("TextButton")
  cb.Size = UDim2.new(0, 56, 0, 24); cb.Position = UDim2.new(1, -64, 0, 5); cb.Text = "Copy"
  cb.BackgroundColor3 = RAISED; cb.TextColor3 = COLORS.ERROR; cb.Font = Enum.Font.GothamMedium; cb.TextSize = 11
  cb.ZIndex = 3; cb.Visible = false; corner(cb, 6); stroke(cb, Color3.fromRGB(120,52,58), 1); cb.Parent = w
  r = { wrap = w, stripe = stripe, text = t, pad = pad, copy = cb, id = nil, hasDetails = false }
  t.MouseButton1Click:Connect(function() if r.id and r.hasDetails then self.controller:toggleExpanded(r.id) end end)
  cb.MouseButton1Click:Connect(function() if r.id then self:copyErrorWithContext(r.id) end end)
  w.Parent = self.list
  self.rows[i] = r
  return r
end

function UI:render(frame)
  self.frame = frame
  -- buttons
  local paused = frame.paused
  self.pauseB.Text = paused and ("Resume" .. (frame.pending > 0 and (" +" .. frame.pending) or "")) or "Pause"
  self.pauseB.BackgroundColor3 = paused and COLORS.WARNING or ACCENT
  self.pauseB.TextColor3 = paused and Color3.fromRGB(30,24,6) or WHITE
  self.pauseB.Size = UDim2.new(0, paused and 104 or 74, 1, 0)
  self.autoB.Text = frame.autoScroll and "Auto: ON" or "Auto: OFF"
  self.autoB.BackgroundColor3 = frame.autoScroll and mix(COLORS.SUCCESS, BG, 0.72) or RAISED
  self.autoB.TextColor3 = frame.autoScroll and COLORS.SUCCESS or MUTED
  self.dot.BackgroundColor3 = paused and COLORS.WARNING or COLORS.SUCCESS
  -- chips
  for _, lv in ipairs(frame.levelOrder) do
    local c = self.chips[lv]
    if c then
      local on = frame.levels[lv]
      c.btn.Text = lv .. "  " .. tostring(frame.levelCounts[lv] or 0)
      c.btn.BackgroundColor3 = on and mix(COLORS[lv], BG, 0.84) or SURF
      c.btn.TextColor3 = on and TEXT or Color3.fromRGB(95,102,120)
      c.dot.BackgroundColor3 = on and COLORS[lv] or Color3.fromRGB(70,76,92)
      c.stroke.Color = on and mix(COLORS[lv], BG, 0.45) or BORDER
    end
  end
  self.summary.Text = string.format("%d logs   |   %d errors   |   %d warnings", frame.history,
    frame.levelCounts.ERROR or 0, frame.levelCounts.WARNING or 0)

  -- rows
  local n, toExpand = #frame.rows, nil
  for i = 1, n do
    local row, data = self:getRow(i), frame.rows[i]
    row.id, row.hasDetails = data.id, data.hasDetails
    local lvl = string.format("%-7s", data.level)
    local s = string.format('<font color="#6f778a">%s</font>  <b><font color="%s">%s</font></b>',
      esc(data.timeText), HEX[data.level] or "#ffffff", lvl)
    if frame.layout.showCategory then s = s .. ' <font color="#7f9bd0">' .. esc(data.category) .. '</font> ' end
    local arrow = data.hasDetails and (data.expanded and "v " or "> ") or ""
    s = s .. " " .. arrow .. esc(data.summary)
    if data.expanded and data.details then
      s = s .. '\n<font color="#a3abbd">' .. esc(data.details) .. "</font>"
    end
    row.text.Text = s
    row.text.TextColor3 = data.isError and Color3.fromRGB(255,190,190) or TEXT
    row.pad.PaddingRight = UDim.new(0, data.isError and 76 or 8)
    row.stripe.BackgroundColor3 = COLORS[data.level] or WHITE
    local tint = TINT[data.level]
    row.wrap.BackgroundColor3 = tint or BG
    row.wrap.BackgroundTransparency = tint and 0 or 1
    row.copy.Visible = data.isError
    row.wrap.Visible = true
    -- errors open by themselves the first time they appear
    if data.isError and data.hasDetails and not self.seen[data.id] then
      self.seen[data.id] = true
      if not data.expanded then toExpand = toExpand or {}; toExpand[#toExpand + 1] = data.id end
    end
  end
  for i = n + 1, #self.rows do self.rows[i].wrap.Visible = false end

  local st = frame.status
  if not st then
    st = string.format("Showing %d of %d matching   |   history %d / %d%s   |   tap a row marked > to expand it", n, frame.matching,
      frame.history, frame.capacity, frame.dropped > 0 and ("   |   " .. frame.dropped .. " old dropped") or "")
  end
  self.status.Text = st

  self.programmatic = true
  task.defer(function()
    if self.list and self.list.Parent then
      if self.jumpTop then self.list.CanvasPosition = Vector2.new(0, 0); self.jumpTop = false
      elseif frame.autoScroll then self.list.CanvasPosition = Vector2.new(0, 1e7) end
    end
    task.wait(0.15)
    self.programmatic = false
  end)
  if toExpand then
    for _, id in ipairs(toExpand) do self.controller:setExpanded(id, true) end
  end
end

--================================================================================
-- ROBLOX ADAPTERS + CREATE THE CONSOLE
--================================================================================
local function clipFn()
  return env.setclipboard or env.toclipboard or (env.Clipboard and env.Clipboard.set)
    or (type(setclipboard) == "function" and setclipboard) or nil
end

local adapters = {
  ui = UI.new(),
  clipboard = {
    copy = function(text)
      local f = clipFn()
      if not f then return false, "this executor has no clipboard function" end
      local ok, err = pcall(f, text)
      if ok then return true end
      return false, tostring(err)
    end,
    isAvailable = function() return clipFn() ~= nil end,
  },
  time = {
    now = function()
      local ok, ms = pcall(function() return DateTime.now().UnixTimestampMillis end)
      if ok and type(ms) == "number" then return ms / 1000 end
      return os.time()
    end,
  },
  errors = {
    traceback = function(msg, level)
      local ok, tb = pcall(debug.traceback, msg or "", (level or 1) + 1)
      if ok and type(tb) == "string" then
        if msg == nil then tb = tb:gsub("^\n", "") end
        return tb
      end
      return nil
    end,
    getinfo = function(level)
      local ok, src, line, name = pcall(debug.info, (level or 1) + 1, "sln")
      if ok and src then
        return { name = (name ~= "" and name) or nil, what = "Lua", short_src = src, currentline = line }
      end
      return nil
    end,
  },
}

local console = DebugConsole.new({ maxEntries = 2000, adapters = adapters })
env.EvianDebugger = console

-- automatically record errors the game itself raises (if the executor allows it)
pcall(function()
  env.EvianDebuggerConn = game:GetService("ScriptContext").Error:Connect(function(msg, trace, scr)
    console:captureException(msg, { traceback = trace, category = "script error",
      source = scr and scr:GetFullName() or "unknown" })
  end)
end)

local opened, why = console:open()
if not opened then warn("[EvianDebugger] could not open the console: " .. tostring(why)) end
console:info("Debugger ready. Clipboard " .. (adapters.clipboard.isAvailable() and "available" or "NOT available (use the pop-up box)"),
  { category = "debugger", source = "EvianDebugger" })

if DEMO then
  task.spawn(function()
    console:action("AutoFarm started", { category = "AutoFarm" })
    task.wait(0.4)
    console:warning("Target slow to load", { category = "Teleport", context = { waited = 2.1 } })
    console:protect(function() local x = nil; return x.field end)
    console:success("AutoFarm finished", { category = "AutoFarm" })
  end)
end

return console
