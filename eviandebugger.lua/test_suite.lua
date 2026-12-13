--[[
 tests/test_suite.lua - automated tests, no dependencies.
 Run from the project root:   lua tests/test_suite.lua
 Exit code is non-zero if any test fails.

 What is REAL here: the logging engine, error capture (xpcall/debug), export,
 view model, throttling, the in-memory clipboard, file export via io.open, and
 the terminal reference adapter. Host-specific things (a real GUI toolkit, a
 real OS clipboard) are NOT exercised: they are replaced by fakes, and the
 summary says so.
]]

local root = (arg and arg[0] or ""):match("^(.*)[/\\]tests[/\\][^/\\]*$") or "."
package.path = root .. "/?.lua;" .. package.path

local DebugConsole = require("DebugConsole")
local TerminalUi = require("adapters.terminal_ui")

---------------------------------------------------------------- mini harness
local passed, failed, failures = 0, 0, {}
local function test(name, fn)
  local ok, err = xpcall(fn, function(e) return debug.traceback(tostring(e), 2) end)
  if ok then
    passed = passed + 1
    print("  PASS  " .. name)
  else
    failed = failed + 1
    failures[#failures + 1] = name
    print("  FAIL  " .. name .. "\n        " .. tostring(err):gsub("\n", "\n        "))
  end
end
local function eq(a, b, msg)
  if a ~= b then error((msg or "values differ") .. ": expected " .. tostring(b) .. ", got " .. tostring(a), 2) end
end
local function truthy(v, msg) if not v then error(msg or "expected truthy", 2) end end
local function contains(s, sub, msg)
  if type(s) ~= "string" or not s:find(sub, 1, true) then
    error((msg or "missing substring") .. ": '" .. sub .. "' not in:\n" .. tostring(s), 2)
  end
end

------------------------------------------------------------------ fakes
local clockT, wallT = 0, 1700000000
local function fakeTime()
  return {
    now = function() return wallT end,
    clock = function() return clockT end,
    format = function(ts, full) return (full and "T" or "t") .. string.format("%d", ts % 100000) end,
  }
end

-- Fake UI: records frames, no widgets. Optionally has defer.
local function fakeUi(opts)
  opts = opts or {}
  local ui = { frames = {}, renders = 0, texts = {}, deferred = {}, shown = false, width = opts.width }
  function ui:mount(c) self.controller = c end
  function ui:show() self.shown = true end
  function ui:hide() self.shown = false end
  function ui:render(frame)
    if opts.failRender then error("render exploded") end
    self.renders = self.renders + 1
    self.last = frame
  end
  function ui:showText(title, text) self.texts[#self.texts + 1] = { title, text } end
  function ui:getViewport() return self.width or 1000, 800 end
  if opts.defer then
    function ui:defer(fn) self.deferred[#self.deferred + 1] = fn end
  end
  return ui
end

local function newConsole(cfg, adapters)
  cfg = cfg or {}
  cfg.adapters = adapters or {}
  cfg.adapters.time = cfg.adapters.time or fakeTime()
  return DebugConsole.new(cfg)
end

------------------------------------------------------------------ tests
print("\n== Logging engine ==")

test("all six levels are recorded with timestamp, category, source, context", function()
  local c = newConsole()
  for _, lv in ipairs({ "info", "debug", "action", "success", "warning", "error" }) do
    c[lv](c, "msg " .. lv, { category = "cat", source = "src", context = { k = lv } })
  end
  local logs = c:getLogs()
  eq(#logs, 6)
  eq(logs[1].level, "INFO"); eq(logs[2].level, "DEBUG"); eq(logs[6].level, "ERROR")
  eq(logs[1].category, "cat"); eq(logs[1].source, "src"); eq(logs[1].time, 1700000000)
  contains(logs[3].context, 'k="action"')
  eq(logs[1].id, 1); eq(logs[6].id, 6)
end)

test("defaults for category/source; non-string messages are described safely", function()
  local c = newConsole({ defaultCategory = "gen", defaultSource = "s0" })
  c:info({ a = 1 })
  c:info(nil)
  c:info(12)
  local l = c:getLogs()
  eq(l[1].category, "gen"); eq(l[1].source, "s0")
  contains(l[1].message, "a=1"); eq(l[2].message, ""); eq(l[3].message, "12")
end)

test("invalid level, minLevel and disabled are reported, not thrown", function()
  local c = newConsole({ minLevel = "WARNING" })
  local id, why = c:log("nonsense", "x")
  eq(id, nil); eq(why, "invalid level")
  id, why = c:info("below")
  eq(id, nil); eq(why, "below minLevel")
  truthy(c:warning("kept"))
  c:configure({ enabled = false })
  id, why = c:error("off")
  eq(id, nil); eq(why, "console disabled")
  eq(c:getStats().count, 1)
  eq(c:getStats().skipped, 2)
end)

test("maximum capacity evicts oldest entries; ids stay monotonic", function()
  local c = newConsole({ maxEntries = 10 })
  for i = 1, 25 do c:info("m" .. i) end
  local s = c:getStats()
  eq(s.count, 10); eq(s.dropped, 15); eq(s.totalLogged, 25)
  local logs = c:getLogs()
  eq(logs[1].message, "m16"); eq(logs[10].message, "m25"); eq(logs[1].id, 16)
  eq(s.byLevel.INFO, 10, "per-level counters follow evictions")
end)

test("shrinking maxEntries at runtime trims safely; invalid values are rejected", function()
  local c = newConsole({ maxEntries = 100 })
  for i = 1, 50 do c:info("m" .. i) end
  local ok, problems = c:configure({ maxEntries = 20 })
  truthy(ok); eq(c:getStats().count, 20); eq(c:getLogs()[1].message, "m31")
  ok, problems = c:configure({ maxEntries = -5, bogus = 1 })
  eq(ok, false); eq(#problems, 2); eq(c:getConfig().maxEntries, 20)
end)

test("clear() empties history but keeps ids increasing", function()
  local c = newConsole()
  c:info("a"); c:info("b")
  eq(c:clear(), 2)
  eq(#c:getLogs(), 0)
  eq(c:info("c"), 3)
  eq(c:getStats().byLevel.INFO, 1)
end)

test("long messages / contexts / tracebacks are truncated", function()
  local c = newConsole({ maxMessageLength = 50, maxContextLength = 40 })
  c:info(string.rep("x", 500), { context = string.rep("y", 500) })
  local e = c:getLogs()[1]
  truthy(#e.message < 120); truthy(#e.context < 120)
  contains(e.message, "truncated")
end)

test("context serialisation survives cycles, functions, deep tables, bad metatables", function()
  local c = newConsole()
  local t = { name = "loop" }; t.self = t
  local deep = { { { { { { "bottom" } } } } } }
  local bad = setmetatable({}, { __tostring = function() error("no tostring") end })
  c:info("ctx", { context = t })
  c:info("ctx", { context = { f = print, d = deep } })
  c:info("ctx", { context = bad })
  local l = c:getLogs()
  contains(l[1].context, "<cycle>")
  contains(l[2].context, "function")
  truthy(l[3].context ~= nil)
  eq(#l, 3)
end)

test("getLogs queries: levels, minLevel, category, search, limit, sinceId", function()
  local c = newConsole()
  c:info("alpha one", { category = "net" })
  c:error("beta TWO", { category = "net" })
  c:warning("gamma", { category = "ui", source = "panel" })
  c:error("alpha three", { category = "ui" })
  eq(#c:getLogs({ levels = { "ERROR" } }), 2)
  eq(#c:getLogs({ levels = { ERROR = true, WARNING = true } }), 3)
  eq(#c:getLogs({ minLevel = "WARNING" }), 3)
  eq(#c:getLogs({ category = "net" }), 2)
  eq(#c:getLogs({ search = "ALPHA" }), 2)
  eq(#c:getLogs({ search = "alpha error" }), 1, "all terms must match (level name searchable)")
  eq(#c:getLogs({ source = "panel" }), 1)
  local lim = c:getLogs({ limit = 2 })
  eq(#lim, 2); eq(lim[1].message, "gamma"); eq(lim[2].message, "alpha three")
  eq(#c:getLogs({ sinceId = 2 }), 2)
  -- returned entries are copies
  local e = c:getLogs()[1]; e.message = "mutated"
  eq(c:getLogs()[1].message, "alpha one")
end)

test("multiple instances are fully isolated", function()
  local a, b = newConsole(), newConsole()
  a:info("only in a")
  eq(#a:getLogs(), 1); eq(#b:getLogs(), 0)
end)

print("\n== Error handling ==")

local function raiser() error("controlled failure") end   -- LINE_RAISER
local RAISER_LINE = debug.getinfo(1, "l").currentline - 1

test("protect returns results/arguments on success", function()
  local c = newConsole()
  local ok, a, b = c:protect(function(x, y) return x + y, "second" end, 2, 3)
  eq(ok, true); eq(a, 5); eq(b, "second")
  eq(#c:getLogs(), 0)
end)

test("protect captures message, stack trace, function info, source line", function()
  local c = newConsole()
  local ok, info = c:protect(raiser)
  eq(ok, false)
  contains(info.message, "controlled failure")
  contains(info.traceback, "stack traceback")
  contains(info.traceback, "test_suite.lua:" .. RAISER_LINE)
  eq(info.func.what, "Lua")
  eq(info.func.currentline, RAISER_LINE)
  contains(info.location, "test_suite.lua:" .. RAISER_LINE)
  eq(info.entryId, 1)
  local e = c:getLogs()[1]
  eq(e.level, "ERROR")
  contains(e.error.traceback, "stack traceback")
  eq(e.error.func.currentline, RAISER_LINE)
end)

test("runtime errors (nil index) and non-string errors are captured", function()
  local c = newConsole()
  local ok, info = c:protect(function() local t = nil; return t.field end)
  eq(ok, false); contains(info.message, "index")
  ok, info = c:protect(function() error({ code = 42 }) end)
  eq(ok, false); contains(info.message, "code=42"); eq(info.errorType, "table"); eq(info.value.code, 42)
  ok, info = c:protect(function() error() end)
  eq(ok, false); contains(info.message, "nil error value")
  ok, info = c:protect("not a function")
  eq(ok, false); contains(info.message, "expected a function")
  eq(#c:getLogs(), 4)
end)

test("protectWith records category/source/context/label", function()
  local c = newConsole()
  c:protectWith({ category = "io", source = "loader", context = { file = "a.txt" }, label = "load" }, raiser)
  local e = c:getLogs()[1]
  eq(e.category, "io"); eq(e.source, "loader")
  contains(e.message, "load: "); contains(e.context, "a.txt")
end)

test("wrap: logs, returns nothing on failure; rethrow re-raises the original", function()
  local c = newConsole()
  local w = c:wrap(function(x) if x then error("bad " .. x, 0) end return "fine" end)
  eq(w(nil), "fine")
  eq(w("input"), nil)
  eq(#c:getLogs(), 1)
  local r = c:wrap(function() error("again", 0) end, { rethrow = true })
  local ok, err = pcall(r)
  eq(ok, false); eq(err, "again")
  eq(#c:getLogs(), 2, "recorded AND re-raised (never silently swallowed)")
end)

test("captureException records externally obtained errors with supplied trace", function()
  local c = newConsole()
  local co = coroutine.create(function() error("inside coroutine") end)
  local ok, err = coroutine.resume(co)
  eq(ok, false)
  c:captureException(err, { traceback = debug.traceback(co), source = "worker", label = "coroutine" })
  local e = c:getLogs()[1]
  eq(e.source, "worker"); eq(e.error.kind, "captured")
  contains(e.error.traceback, "stack traceback"); contains(e.message, "inside coroutine")
  c:captureException("plain string error", { captureStack = true, level = "warning" })
  local w = c:getLogs()[2]
  eq(w.level, "WARNING"); contains(w.error.traceback, "stack at capture time")
end)

test("errors outside protect are NOT intercepted (and nothing is invented)", function()
  local c = newConsole()
  local ok = pcall(function() error("unprotected") end)
  eq(ok, false)
  eq(#c:getLogs(), 0)
end)

test("logger applies default source/category and delegates protect", function()
  local c = newConsole()
  local lg = c:logger({ source = "mod", category = "cat" })
  lg:info("a"); lg:warn("b", { category = "override" }); lg:protect(raiser)
  local l = c:getLogs()
  eq(l[1].source, "mod"); eq(l[2].category, "override"); eq(l[3].source, "mod"); eq(l[3].level, "ERROR")
end)

print("\n== Reliability ==")

test("logging from inside a subscriber is dropped (no recursion), and counted", function()
  local c = newConsole()
  local calls = 0
  c:subscribe(function(ev) if ev == "add" then calls = calls + 1; c:info("echo") end end)
  c:info("trigger")
  eq(#c:getLogs(), 1); eq(calls, 1); eq(c:getStats().reentrantDropped, 1)
end)

test("a throwing subscriber never breaks logging; failure kept out of history", function()
  local c = newConsole()
  c:subscribe(function() error("subscriber bug") end)
  for i = 1, 30 do truthy(c:info("m" .. i)) end
  eq(#c:getLogs(), 30)
  truthy(c:getStats().internalErrors >= 20)
  contains(c:getInternalErrors()[1].message, "subscriber bug")
  truthy(#c:getInternalErrors() <= 20, "internal error list is bounded")
end)

test("a throwing UI render never breaks logging", function()
  local ui = fakeUi({ failRender = true })
  local c = newConsole({ flushInterval = 0 }, { ui = ui })
  c:open()
  for i = 1, 10 do truthy(c:info("m" .. i)) end
  eq(#c:getLogs(), 10)
  truthy(c:getStats().internalErrors > 0)
end)

test("a UI adapter without required methods fails open() gracefully", function()
  local c = newConsole({}, { ui = {} })
  local ok, why = c:open()
  eq(ok, false); contains(why, "mount")
  eq(c:info("still logs") ~= nil, true)
  local c2 = newConsole()
  ok, why = c2:open()
  eq(ok, false); contains(why, "no UI adapter")
end)

test("a throwing time adapter does not break logging", function()
  local c = newConsole({}, { time = { now = function() error("clock broke") end } })
  truthy(c:info("x"))
  eq(c:getLogs()[1].time, 0)
end)

test("destroy() stops recording and detaches the UI", function()
  local ui = fakeUi()
  local c = newConsole({}, { ui = ui })
  c:open(); c:destroy()
  eq(ui.shown, false)
  eq(c:info("ignored"), nil)
end)

print("\n== Live view: filters, search, pause, scroll, expand ==")

test("closed console does no rendering work; open() renders current history", function()
  local ui = fakeUi()
  local c = newConsole({ flushInterval = 0 }, { ui = ui })
  for i = 1, 5 do c:info("m" .. i) end
  eq(ui.renders, 0)
  truthy(c:open())
  eq(ui.renders, 1); eq(#ui.last.rows, 5); eq(ui.shown, true)
  c:close(); eq(ui.shown, false)
end)

test("live updates reach the UI while open", function()
  local ui = fakeUi()
  local c = newConsole({ flushInterval = 0 }, { ui = ui })
  c:open()
  c:info("one"); c:error("two")
  eq(ui.last.rows[#ui.last.rows].summary, "two")
  eq(ui.last.levelCounts.ERROR, 1)
end)

test("severity filters", function()
  local ui = fakeUi()
  local c = newConsole({ flushInterval = 0 }, { ui = ui })
  c:open()
  c:info("i"); c:warning("w"); c:error("e"); c:debug("d")
  local ctl = c:getController()
  ctl:setLevels({ "ERROR", "WARNING" }); c:pump()
  eq(#ui.last.rows, 2)
  ctl:toggleLevel("ERROR"); c:pump()
  eq(#ui.last.rows, 1); eq(ui.last.rows[1].level, "WARNING")
  ctl:showAllLevels(); c:pump()
  eq(#ui.last.rows, 4)
  eq(ui.last.levels.ERROR, true)
end)

test("search is case-insensitive, multi-term, matches message/category/source/context", function()
  local ui = fakeUi()
  local c = newConsole({ flushInterval = 0 }, { ui = ui })
  c:open()
  c:info("Connection timeout", { category = "net" })
  c:info("disk full", { category = "io", context = { path = "/tmp/Data" } })
  c:info("other", { source = "Worker7" })
  local ctl = c:getController()
  ctl:setSearch("TIMEOUT"); c:pump(); eq(#ui.last.rows, 1)
  ctl:setSearch("data"); c:pump(); eq(#ui.last.rows, 1); eq(ui.last.rows[1].summary, "disk full")
  ctl:setSearch("worker7"); c:pump(); eq(#ui.last.rows, 1)
  ctl:setSearch("net timeout"); c:pump(); eq(#ui.last.rows, 1)
  ctl:setSearch("net disk"); c:pump(); eq(#ui.last.rows, 0)
  ctl:setSearch(""); c:pump(); eq(#ui.last.rows, 3)
  -- new entries are filtered incrementally
  ctl:setSearch("zzz"); c:pump()
  c:info("zzz new"); c:info("not matching"); c:pump()
  eq(#ui.last.rows, 1)
end)

test("pause freezes the display while history keeps recording; resume catches up", function()
  local ui = fakeUi()
  local c = newConsole({ flushInterval = 0 }, { ui = ui })
  c:open()
  c:info("a"); c:info("b")
  local ctl = c:getController()
  ctl:setPaused(true)
  c:info("c"); c:info("d"); c:pump()
  eq(#ui.last.rows, 2); eq(ui.last.paused, true); eq(ui.last.pending, 2)
  eq(#c:getLogs(), 4, "nothing lost while paused")
  ctl:togglePause(); c:pump()
  eq(#ui.last.rows, 4); eq(ui.last.pending, 0)
end)

test("clear display keeps history; clear history empties both", function()
  local ui = fakeUi()
  local c = newConsole({ flushInterval = 0 }, { ui = ui })
  c:open()
  c:info("a"); c:info("b")
  local ctl = c:getController()
  ctl:clearView(); c:pump()
  eq(#ui.last.rows, 0); eq(#c:getLogs(), 2)
  c:info("c"); c:pump()
  eq(#ui.last.rows, 1); eq(ui.last.rows[1].summary, "c")
  contains(c:export(), "(default) a")
  ctl:clearHistory(); c:pump()
  eq(#c:getLogs(), 0); eq(#ui.last.rows, 0)
end)

test("windowing: rows per frame are bounded; autoscroll follows the newest", function()
  local ui = fakeUi()
  local c = newConsole({ flushInterval = 0, maxVisibleRows = 20, maxEntries = 1000 }, { ui = ui })
  c:open()
  for i = 1, 500 do c:info("m" .. i) end
  eq(#ui.last.rows, 20); eq(ui.last.rows[20].summary, "m500"); eq(ui.last.autoScroll, true)
  eq(ui.last.matching, 500); eq(ui.last.windowStart, 481)
end)

test("manual scroll anchors the view; scrolling to the end re-enables autoscroll", function()
  local ui = fakeUi()
  local c = newConsole({ flushInterval = 0, maxVisibleRows = 10 }, { ui = ui })
  c:open()
  for i = 1, 100 do c:info("m" .. i) end
  local ctl = c:getController()
  ctl:scrollBy(-30); c:pump()
  eq(ui.last.autoScroll, false); eq(ui.last.rows[10].summary, "m70")
  for i = 101, 150 do c:info("m" .. i) end; c:pump()
  eq(ui.last.rows[10].summary, "m70", "view does not drift while reading history")
  ctl:scrollToTop(); c:pump()
  eq(ui.last.rows[1].summary, "m1")
  ctl:scrollToBottom(); c:pump()
  eq(ui.last.autoScroll, true); eq(ui.last.rows[10].summary, "m150")
  ctl:scrollBy(-5); ctl:scrollBy(500); c:pump()
  eq(ui.last.autoScroll, true)
end)

test("expandable error details", function()
  local ui = fakeUi()
  local c = newConsole({ flushInterval = 0 }, { ui = ui })
  c:open()
  c:info("plain")
  local _, info = c:protect(raiser)
  c:pump()
  local row = ui.last.rows[2]
  eq(row.hasDetails, true); eq(row.expanded, false); eq(row.details, nil)
  eq(ui.last.rows[1].hasDetails, false)
  c:getController():toggleExpanded(info.entryId); c:pump()
  row = ui.last.rows[2]
  eq(row.expanded, true)
  contains(row.details, "traceback:"); contains(row.details, "location:"); contains(row.details, "function:")
  c:getController():collapseAll(); c:pump()
  eq(ui.last.rows[2].expanded, false)
end)

test("mobile layout: compact below the width threshold", function()
  local ui = fakeUi({ width = 360 })
  local c = newConsole({ flushInterval = 0 }, { ui = ui })
  c:open(); c:info("x")
  eq(ui.last.layout.compact, true); eq(ui.last.layout.showCategory, false); eq(ui.last.layout.touchTarget, 44)
  ui.width = 1200; c:getController():refresh()
  eq(ui.last.layout.compact, false)
end)

test("readable timestamps via the time adapter (default formatter too)", function()
  local c = DebugConsole.new()
  c:info("x")
  local e = c:getLogs()[1]
  truthy(e.time > 1e9)
  contains(c:export(), os.date("%Y-%m-%d", e.time))
  local ui = fakeUi()
  c:setAdapter("ui", ui); c:open()
  truthy(ui.last.rows[1].timeText:match("^%d%d:%d%d:%d%d$"), "HH:MM:SS")
end)

test("view survives eviction of rows it was pointing at", function()
  local ui = fakeUi()
  local c = newConsole({ flushInterval = 0, maxEntries = 50, maxVisibleRows = 10 }, { ui = ui })
  c:open()
  for i = 1, 40 do c:info("m" .. i) end
  c:getController():scrollBy(-25)
  c:getController():toggleExpanded(1)
  for i = 41, 300 do c:info("m" .. i) end
  c:pump()
  truthy(#ui.last.rows > 0); eq(ui.last.autoScroll, false)
  eq(ui.last.history, 50)
end)

print("\n== Rendering throttle / scheduling ==")

test("with ui:defer, a burst of logs schedules exactly one refresh", function()
  local ui = fakeUi({ defer = true })
  local c = newConsole({}, { ui = ui })
  c:open()
  local base = ui.renders
  for i = 1, 1000 do c:info("m" .. i) end
  eq(#ui.deferred, 1)
  eq(ui.renders, base)
  ui.deferred[1]()
  eq(ui.renders, base + 1); eq(ui.last.matching, 1000)
  c:info("again"); eq(#ui.deferred, 2)
end)

test("without defer, refreshes are throttled by flushInterval; pump() forces the tail", function()
  local ui = fakeUi()
  local c = newConsole({ flushInterval = 0.1 }, { ui = ui })
  c:open()
  local base = ui.renders
  for i = 1, 1000 do clockT = clockT + 0.001; c:info("m" .. i) end   -- 1 s of fake time
  local renders = ui.renders - base
  truthy(renders >= 5 and renders <= 12, "expected ~10 renders for 1s at 0.1s interval, got " .. renders)
  c:pump()
  eq(ui.last.matching, 1000)
end)

print("\n== Export / clipboard ==")

test("export all: timestamps, severity, stack traces and a summary", function()
  local c = newConsole()
  c:info("hello", { category = "boot", source = "main" })
  c:protect(raiser)
  local text, s = c:export()
  contains(text, "=== DebugConsole log export ===")
  contains(text, "Entries    : 2 exported, 2 in history")
  contains(text, "[T0] [INFO   ] #1 [boot] (main) hello")
  contains(text, "[ERROR  ] #2")
  contains(text, "traceback:"); contains(text, "stack traceback")
  contains(text, "Stack traces in export: 1")
  eq(s.exported, 2); eq(s.byLevel.ERROR, 1); eq(s.withStackTrace, 1); eq(s.scope, "all")
  local noTb = c:export({ includeTraceback = false })
  eq(noTb:find("stack traceback", 1, true), nil)
end)

test("export errors scope: surrounding entries, merged ranges, gap markers", function()
  local c = newConsole({ exportContextBefore = 1, exportContextAfter = 1 })
  for i = 1, 30 do c:info("n" .. i) end
  c:error("E-A")           -- id 31
  c:info("after-A")
  for i = 1, 30 do c:info("gap" .. i) end
  c:error("E-B")
  c:error("E-C")           -- adjacent: ranges merge
  for i = 1, 5 do c:info("tail" .. i) end
  local text, s = c:export({ scope = "errors" })
  contains(text, "n30"); contains(text, "E-A"); contains(text, "after-A")
  eq(text:find("n29", 1, true), nil, "only 1 entry before")
  contains(text, "gap30"); contains(text, "E-B"); contains(text, "E-C"); contains(text, "tail1")
  eq(text:find("tail2", 1, true), nil)
  contains(text, "entries omitted")
  eq(s.byLevel.ERROR, 3)
  local t2 = c:export({ scope = "errors", contextBefore = 0, contextAfter = 0 })
  eq(select(2, t2:gsub("%[ERROR  %]", "")), 3)
  eq(t2:find("after-A", 1, true), nil)
end)

test("export filtered scope follows the live view filters", function()
  local c = newConsole()
  c:info("keep me"); c:warning("drop me")
  c:getController():setSearch("keep")
  local text = c:export({ scope = "filtered" })
  contains(text, "keep me"); eq(text:find("drop me", 1, true), nil)
  local bad, why = c:export({ scope = "weird" })
  eq(bad, nil); contains(why, "unknown export scope")
end)

test("export size cap keeps the newest entries and says so", function()
  local c = newConsole({ maxExportChars = 2000 })
  for i = 1, 200 do c:info("entry-number-" .. i .. string.rep(".", 40)) end
  local text, s = c:export()
  contains(text, "entry-number-200"); eq(text:find("entry-number-1.", 1, true), nil)
  truthy(s.omittedForSize > 0); contains(text, "NOTE:")
  truthy(#text < 3500)
end)

test("copy: success through a clipboard adapter", function()
  local clip = DebugConsole.adapters.memoryClipboard()
  local c = newConsole({}, { clipboard = clip })
  c:info("copy me"); c:error("bad")
  local ok, text, detail = c:copyAll()
  eq(ok, true); eq(clip.get(), text); contains(clip.get(), "copy me"); eq(detail.exported, 2)
  ok = c:copyErrors(); eq(ok, true); contains(clip.get(), "Scope      : errors")
end)

test("copy: no clipboard -> text returned + shown through ui:showText", function()
  local ui = fakeUi()
  local c = newConsole({}, { ui = ui })
  c:info("fallback")
  local ok, text, detail = c:copy()
  eq(ok, false); contains(text, "fallback"); contains(detail.reason, "no clipboard")
  eq(#ui.texts, 1); contains(ui.texts[1][2], "fallback")
  eq(c:getLastExport(), text)
end)

test("copy: failing, throwing and unavailable clipboards degrade the same way", function()
  local failing = { copy = function() return false, "denied by host" end }
  local throwing = { copy = function() error("boom") end }
  local unavailable = { copy = function() return true end, isAvailable = function() return false end }
  for name, clip in pairs({ failing = failing, throwing = throwing, unavailable = unavailable }) do
    local c = newConsole({}, { clipboard = clip })
    c:info("x")
    local ok, text, detail = c:copy()
    eq(ok, false, name); truthy(text and #text > 0, name); truthy(detail.reason, name)
  end
  local fromFn = DebugConsole.adapters.clipboardFromFunction(function() error("nope") end)
  local c = newConsole({}, { clipboard = fromFn })
  c:info("x")
  eq((c:copy()), false)
  local got
  c:setAdapter("clipboard", DebugConsole.adapters.clipboardFromFunction(function(t) got = t end))
  eq((c:copy()), true); contains(got, "DebugConsole log export")
end)

test("controller copy actions set a status message", function()
  local ui = fakeUi()
  local c = newConsole({ flushInterval = 0 }, { ui = ui, clipboard = DebugConsole.adapters.memoryClipboard() })
  c:open(); c:error("e")
  c:getController():copyErrors(); c:pump()
  contains(ui.last.status, "Copied")
  c:setAdapter("clipboard", nil)
  c:getController():copyAll(); c:pump()
  contains(ui.last.status, "Clipboard unavailable")
  eq(#ui.texts, 1)
end)

test("exportToFile writes a real file (io.open) and reports failures", function()
  local c = newConsole()
  c:info("to disk")
  local path = os.tmpname()
  local ok = c:exportToFile(path)
  eq(ok, true)
  local fh = io.open(path, "r"); local data = fh:read("*a"); fh:close(); os.remove(path)
  contains(data, "to disk")
  local ok2, why = c:exportToFile("/nonexistent-dir-xyz/file.txt")
  eq(ok2, false); truthy(why)
  ok2, why = c:exportToFile(nil); eq(ok2, false)
  local c2 = newConsole({}, { fs = { write = function() return false, "read-only" end } })
  ok2, why = c2:exportToFile("x"); eq(ok2, false); eq(why, "read-only")
end)

print("\n== Terminal reference adapter ==")

test("terminal adapter renders frames and executes commands end-to-end", function()
  local buf = {}
  local ui = TerminalUi.new({ out = function(s) buf[#buf + 1] = s end, width = 100 })
  local clip = DebugConsole.adapters.memoryClipboard()
  local c = newConsole({ flushInterval = 0 }, { ui = ui, clipboard = clip })
  c:open()
  c:info("hello world"); c:warning("careful"); c:protect(raiser)
  ui:handleCommand("only ERROR")
  local out = table.concat(buf)
  contains(out, "Debug Console"); contains(out, "controlled failure")
  buf = {}
  ui:handleCommand("expand 3")
  contains(table.concat(buf), "traceback:")
  buf = {}
  ui:handleCommand("search nothing-matches")
  contains(table.concat(buf), "rows 0-0 of 0")
  ui:handleCommand("all"); ui:handleCommand("search")
  ui:handleCommand("copyerrors")
  contains(clip.get(), "controlled failure")
  eq(ui:handleCommand("quit"), false)
  buf = {}
  ui:handleCommand("nonsense"); contains(table.concat(buf), "unknown command")
end)

test("terminal adapter switches to compact layout when narrow", function()
  local buf = {}
  local ui = TerminalUi.new({ out = function(s) buf[#buf + 1] = s end, width = 40 })
  local c = newConsole({ flushInterval = 0 }, { ui = ui })
  c:open(); c:info("short", { category = "CATEGORY-X" })
  local out = table.concat(buf)
  contains(out, "INF short"); eq(out:find("CATEGORY%-X"), nil)
end)

print("\n== High volume ==")

test("200,000 log calls: bounded history, bounded memory, bounded renders", function()
  local ui = fakeUi()
  local c = newConsole({ maxEntries = 1000, flushInterval = 0.1, maxVisibleRows = 100 }, { ui = ui })
  c:open()
  c:getController():setSearch("7")      -- active filter during the burst
  collectgarbage(); collectgarbage()
  local mem0 = collectgarbage("count")
  local t0 = os.clock()
  local N = 200000
  for i = 1, N do
    clockT = clockT + 0.0001            -- 20 s of fake time
    c:info("message number " .. i, { category = "stress" })
  end
  local elapsed = os.clock() - t0
  c:pump()
  collectgarbage(); collectgarbage()
  local mem1 = collectgarbage("count")
  local s = c:getStats()
  eq(s.count, 1000); eq(s.totalLogged, N); eq(s.dropped, N - 1000)
  truthy(ui.renders < 400, "renders should be throttled, got " .. ui.renders)
  truthy(#ui.last.rows <= 100)
  truthy(mem1 - mem0 < 2048, string.format("memory growth %.0f KB should stay bounded", mem1 - mem0))
  print(string.format("        (%d logs in %.2fs CPU = %.0f logs/s; %d renders; memory delta %.0f KB)",
    N, elapsed, N / math.max(elapsed, 1e-9), ui.renders, mem1 - mem0))
end)

test("export of a full history stays fast", function()
  local c = newConsole({ maxEntries = 5000 })
  for i = 1, 5000 do c:info("row " .. i) end
  local t0 = os.clock()
  local text = c:export()
  local dt = os.clock() - t0
  truthy(#text > 5000); truthy(dt < 2, "export took " .. dt)
end)

---------------------------------------------------------------- summary
print(string.format("\n%d passed, %d failed", passed, failed))
print("Not exercised here (no such environment available): a real GUI toolkit,")
print("a real OS clipboard, touch input. Those are covered only through fakes.")
if failed > 0 then
  print("FAILED: " .. table.concat(failures, "; "))
  os.exit(1)
end
os.exit(0)
