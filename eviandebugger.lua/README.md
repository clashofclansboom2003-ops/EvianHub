# Lua Live Debugging Console

A standalone, reusable debugging console for Lua. One file (`DebugConsole.lua`), no dependencies, no globals, no background loops, and no knowledge of any host application.

- **Logging engine**: six severities, bounded history, safe eviction, subscribers.
- **Error capture**: protected execution with message, stack trace, function info, source line.
- **Live console behaviour**: filters, search, pause/resume, autoscroll, clear, expandable details, windowed + throttled rendering, compact (mobile) layout hints.
- **Export**: plain text with timestamps, severity, stack traces and a summary; clipboard behind an adapter with a guaranteed fallback.
- **Adapters** for everything environment-specific: UI, clipboard, time, error reporting, file writing.

> **Read this first: what is and isn't included**
> Standard Lua has no GUI. The console's *behaviour* is complete and tested, and the rendering is delegated to a **UI adapter**. This package ships a terminal reference adapter (works, tested) and a documented template for a widget adapter (`adapters/ui_adapter_template.lua`). **No widget adapter for a specific GUI toolkit is included**, because that requires knowing your environment's real widget API, which this component does not guess. See [Writing a UI adapter](#writing-a-ui-adapter).

---

## 1. Files

```
DebugConsole.lua                 the component (the only file you must ship)
adapters/terminal_ui.lua         reference UI adapter, plain Lua (tested)
adapters/ui_adapter_template.lua skeleton + full contract for a real GUI adapter
examples/example_app.lua         small host app connecting to the console
tests/test_suite.lua             51 automated tests
tests/demo.lua                   visible walkthrough of every feature
```

The component does not require the other files. They are optional.

## 2. Environment requirements

Everything below is optional. The component degrades instead of failing.

| Need | Used for | Without it |
|---|---|---|
| `os.time`, `os.date`, `os.clock` | timestamps, formatting, refresh throttle | timestamps are `0` / raw numbers. Provide a `time` adapter |
| `debug.traceback`, `debug.getinfo` | stack traces, function info | errors are still recorded with message only. Provide an `errors` adapter |
| `io.open` | `exportToFile` | returns `false, reason`. Provide an `fs` adapter |
| a clipboard function | `copy*` | text is returned and shown via `ui:showText`. Provide a `clipboard` adapter |
| a UI toolkit | the visible console | pure logger, `open()` returns `false, "no UI adapter configured"` |

Language features used: Lua 5.1 syntax and standard library only. Runs on 5.1, 5.3, 5.4 and LuaJIT (tested, see [Testing](#8-testing)).

## 3. Quick start (integration in a few calls)

```lua
local DebugConsole = require("DebugConsole")

-- 1. Create (adapters are optional; this is the only environment-specific code)
local console = DebugConsole.new({
  maxEntries = 2000,
  adapters = {
    ui        = myUiAdapter,                                    -- optional
    clipboard = DebugConsole.adapters.clipboardFromFunction(    -- optional
                  function(text) hostSetClipboard(text) end),
  },
})

-- 2. Log
console:info("started", { category = "boot", source = "main" })
console:warning("slow response", { context = { ms = 1200 } })

-- 3. Capture failures (never swallowed: logged AND returned to you)
local ok, result = console:protect(function() return riskyThing() end)
if not ok then print(result.message, result.location) end

-- 4. Show it
console:open()
```

Scoped loggers keep call sites short:

```lua
local log = console:logger({ source = "inventory", category = "sync" })
log:info("sync begin")
log:protect(syncFunction, arg1, arg2)
local safeHandler = log:wrap(onClick, { label = "onClick" })
```

### What the component does *not* do

- It **cannot** intercept errors thrown outside `protect` / `wrap` / `protectWith`. Lua offers no portable way to do that.
  If your environment exposes an error event or if you run your own `pcall`, forward the error with `captureException`.
- Errors inside coroutines are not seen by `protect`. Report them yourself:
  `console:captureException(err, { traceback = debug.traceback(co) })`.
- In Lua 5.1 and plain LuaJIT, a function run through `protect` cannot yield (language limit of `xpcall`).

## 4. API reference

All functions are methods: call with `:` on the console. **No public function raises** for bad input or internal failures; they return `nil`/`false` plus a reason. Internal failures go to a separate bounded list ([`getInternalErrors`](#reliability)), never into the log history.

### Module

| Name | Description |
|---|---|
| `DebugConsole.new(config)` → `console, problems` | `config`: table or `nil` (see [Configuration](#configuration)). `problems`: list of strings for rejected settings (empty when all valid) |
| `DebugConsole.VERSION` | string |
| `DebugConsole.LEVELS` | `{"DEBUG","INFO","ACTION","SUCCESS","WARNING","ERROR"}` (low → high severity) |
| `DebugConsole.LEVEL_VALUE` | `{DEBUG=10, INFO=20, ACTION=30, SUCCESS=40, WARNING=50, ERROR=60}` |
| `DebugConsole.adapters.memoryClipboard()` | clipboard adapter that stores text; `.get()` returns it |
| `DebugConsole.adapters.clipboardFromFunction(fn)` | wraps `fn(text)` as a clipboard adapter. Not throwing = success |

### Initialise and configure

| Function | Parameters | Returns |
|---|---|---|
| `configure(settings)` | table of settings to change | `true`, or `false, problems` (valid keys in the same call are still applied; lowering `maxEntries` trims immediately) |
| `getConfig()` | none | copy of the current settings |
| `setAdapter(kind, adapter)` | `kind`: `"ui"`, `"clipboard"`, `"time"`, `"errors"`, `"fs"`; `adapter`: table or `nil` (clipboard/ui only) | `true`, or `false, reason`. Replacing `ui` hides and destroys the old one |
| `destroy()` | none | `true`. Closes UI, stops recording; later log calls return `nil, "console disabled"` |

### Open and close

| Function | Returns |
|---|---|
| `open()` | `true`, or `false, reason` (no adapter, adapter missing `mount`/`render`, adapter error) |
| `close()` | `true` |
| `toggle()` | result of `open()` / `close()` |
| `isOpen()` | boolean |
| `pump()` | `true` if a pending refresh was rendered. Call from a periodic callback you already own when the UI adapter has no `defer` |
| `getController()` | the UI controller (what `ui:mount` receives) |

### Write logs

| Function | Parameters | Returns |
|---|---|---|
| `log(level, message, fields)` | `level`: name (any case) or number; `message`: any value (non-strings are described safely, long text is truncated); `fields`: optional `{category=, source=, context=}` | entry `id`, or `nil, reason` (`"invalid level"`, `"below minLevel"`, `"console disabled"`, `"re-entrant log call dropped"`, `"internal error"`) |
| `info` / `debug` / `action` / `success` / `warning` (alias `warn`) / `error` `(message, fields)` | as above | as above |
| `logger(defaults)` | `defaults`: `{source=, category=, context=}` merged into every call | table with the same methods **using `:`** (`log, info, debug, action, success, warning, error, protect, wrap, captureException`) |

`context` can be any value (string kept as-is, other values serialised with depth/size limits and cycle detection; functions and userdata are shown as type/address).

### Capture errors

| Function | Parameters | Returns |
|---|---|---|
| `protect(fn, ...)` | function and its arguments | `true, ...results`, or `false, info` |
| `protectWith(opts, fn, ...)` | `opts`: `{category, source, context, label}` | same as `protect` |
| `wrap(fn, opts)` | `opts`: as above plus `rethrow` (boolean) | a function. On success it returns `fn`'s results. On failure it records the error and returns nothing, or re-raises the original error value when `rethrow = true` |
| `captureException(err, opts)` | `err`: any error value you obtained elsewhere. `opts`: `level` (default `"ERROR"`), `category`, `source`, `context`, `label`, `traceback` (string you captured), `captureStack` (`true` = record the stack at capture time, clearly labelled) | entry `id`, or `nil, reason` |

The failure `info` table: `message`, `errorType` (Lua type of the raised value), `traceback`, `func` (`name`, `namewhat`, `what`, `short_src`, `linedefined`, `currentline`), `location` (`file:line`), `value` (the raw error value), `entryId`.

Notes: tracebacks include the console's own `xpcall` frame near the bottom. Fields the environment cannot provide (for example without `debug`) are simply absent.

### Read history

| Function | Parameters | Returns |
|---|---|---|
| `getLogs(query)` | `query` (all optional): `levels` (array or set), `minLevel`, `category`, `source`, `search` (all whitespace-separated terms must match, case-insensitive), `sinceId`, `untilId`, `limit` (newest N) | array of entry **copies**, oldest first |
| `getEntry(id)` | number | entry copy or `nil` |
| `getStats()` | none | `count, capacity, dropped, totalLogged, byLevel, firstId, lastId, skipped, reentrantDropped, internalErrors, enabled` |
| `getInternalErrors()` | none | up to the last 20 internal failures `{index, where, message}` |
| `clear()` | none | number of removed entries (ids keep increasing) |
| `subscribe(fn)` | `fn("add", entry)` / `fn("clear")` | unsubscribe function. Logging from inside `fn` is dropped (no recursion) |

Entry fields: `id, time, level, levelValue, category, source, message, context (string|nil), error (nil or {message, errorType, kind, location, traceback, func})`.

### Export and clipboard

| Function | Parameters | Returns |
|---|---|---|
| `export(opts)` | `scope`: `"all"` (default), `"errors"` (every ERROR plus surrounding entries), `"filtered"` (the live view's level filters and search). `includeTraceback`, `includeContext` (default `true`). For `"errors"`: `contextBefore`, `contextAfter` (defaults from config) | `text, summary` or `nil, reason` |
| `copy(opts)` | same as `export` | `copied, text, detail`. `detail` = export summary, plus `detail.reason` when `copied` is `false`. The text is always returned. When copying fails it is also shown with `ui:showText` if available |
| `copyAll()` / `copyErrors()` | none | as `copy` |
| `getLastExport()` | none | last text produced by `export`/`copy` |
| `exportToFile(path, opts)` | path string, `opts` as `export` | `true`, or `false, reason` |

Export layout: a summary header (generated time, scope, entries exported / in history / capacity, total logged and evicted, time range, per-level counts, number of stack traces), then one block per entry:

```
[2026-12-13 14:24:14] [ERROR  ] #4 [checkout] (orders) examples/example_app.lua:35: card declined
    location: examples/example_app.lua:35
    function: <anonymous> (Lua) examples/example_app.lua:35, defined at line 33
    traceback:
      stack traceback:
      ...
```

`export` output is capped by `maxExportChars` (newest entries kept, the header says how many were omitted).

### Configuration

| Key | Default | Meaning |
|---|---|---|
| `maxEntries` | 2000 | history capacity (1 to 1,000,000). Oldest entries are evicted first |
| `minLevel` | `"DEBUG"` | entries below this are not recorded |
| `enabled` | `true` | `false` makes all log calls no-ops |
| `defaultCategory` / `defaultSource` | `"general"` / `"default"` | used when a call gives none |
| `maxMessageLength` / `maxContextLength` / `maxTracebackLength` | 4000 / 2000 / 6000 | per-entry truncation (bounds memory) |
| `contextDepth` | 4 | nesting depth when serialising context tables |
| `maxExportChars` | 500000 | export size cap |
| `exportContextBefore` / `exportContextAfter` | 3 / 3 | surrounding entries for the `"errors"` scope |
| `maxVisibleRows` | 150 | rows in one rendered frame (5 to 1000) |
| `flushInterval` | 0.1 | minimum seconds between UI refreshes |
| `compactBelowWidth` | 640 | viewport width below which `layout.compact` is `true` |
| `startOpen` | `false` | open the UI at construction |

## 5. Adapters

Pass any subset in `config.adapters`. Missing functions fall back to the defaults. `time`, `errors`, `fs` and `clipboard` are tables of **plain functions** (no `self`). `ui` is an object called with `:`.

| Adapter | Functions | Default |
|---|---|---|
| `time` | `now() → seconds` (may be fractional), `clock() → seconds` (throttling only), `format(ts, full) → string` | `os.time`, `os.clock`, `os.date` |
| `errors` | `traceback(msg, level) → string\|nil`, `getinfo(level) → {name,namewhat,what,short_src,linedefined,currentline}\|nil`. Level 1 = the function that calls the adapter | `debug.traceback`, `debug.getinfo` |
| `fs` | `write(path, text) → true \| false, reason` | `io.open` |
| `clipboard` | `copy(text) → true \| false, reason`, optional `isAvailable() → boolean` | none (fallback path) |
| `ui` | see below | none |

The default `now` has 1-second resolution (standard Lua). If your environment has a fractional wall clock, supply it as `time.now` and timestamps gain milliseconds automatically.

### Writing a UI adapter

`adapters/ui_adapter_template.lua` documents the complete contract in detail. In short:

- Required: `ui:mount(controller)`, `ui:render(frame)`.
- Optional: `show`, `hide`, `showText(title, text)`, `getViewport() → width, height`, `defer(fn, delay)`, `destroy`.
- `render` receives a plain table: at most `maxVisibleRows` row tables plus counters, filter state, `paused`/`pending`, `autoScroll`, `status` and a `layout` hint (`compact`, `showCategory`, `showSource`, `touchTarget`).
- Your widgets call controller actions: `togglePause`, `setSearch`, `toggleLevel`, `setLevels`, `clearView` (hide rows, keep history), `clearHistory`, `toggleExpanded(id)`, `scrollBy(n)`, `scrollToBottom`, `copyAll`, `copyErrors`, `copyView`, `showExport`, `setWindowSize`.
- Controller actions never raise. All adapter calls made by the console are protected.

Pause freezes the *display* only: entries keep being recorded, and `frame.pending` says how many are waiting.

## 6. Reliability

- Every public function is protected; failures inside the console are counted and stored in a separate bounded list (`getInternalErrors`), never logged back into the history, so there is no recursive error logging.
- A log call made while another log call is being processed (from a subscriber or UI callback) is dropped and counted in `getStats().reentrantDropped`.
- A subscriber that fails 20 times in a row is disabled. A failing `render` never affects logging.
- Memory is bounded by `maxEntries` × the per-entry truncation limits. Evicted entries are released.
- No timers or loops are created. With a `ui:defer`, refreshes are coalesced to one scheduled call. Without it, refreshes are throttled by `flushInterval` and `pump()` flushes the tail.
- A closed console does no rendering work.

## 7. Integration checklist

1. Copy `DebugConsole.lua` into your project and `require` it (or `dofile`/load it with whatever your environment uses; it returns one table).
2. Decide your adapters: time and error adapters usually need nothing; add `clipboard` and `ui` for your environment.
3. Create **one** console and share it (pass it around or keep it in your own module). Use `console:logger{source=...}` per module.
4. Wrap risky entry points with `console:wrap(fn, opts)` or `console:protect`.
5. If your environment has its own error event, forward it with `captureException`.
6. If your UI adapter has no `defer`, call `console:pump()` from a periodic callback you already have.

## 8. Testing

```
lua tests/test_suite.lua    # 51 tests, exit code 1 on failure
lua tests/demo.lua          # visible walkthrough (add --color for ANSI colour)
lua examples/example_app.lua
```

Verified by actually running them: Lua 5.1, 5.3, 5.4 and LuaJIT 2.1, 51/51 passing on each, including a 200,000-call burst (bounded history, bounded memory, ~200 UI refreshes), controlled errors with stack-trace and line-number checks, filtering, search, pause, scroll, clear, capacity, export, clipboard success/failure/absence, and file export through real `io.open`.

**Not verified** (no such environment was available): Lua 5.2, any real GUI toolkit or widget adapter, a real operating-system clipboard, touch input, other sandboxed Lua runtimes. The mobile-friendly behaviour is delivered as layout hints plus touch-target sizes in the frame, and was exercised only through fake and terminal adapters.
