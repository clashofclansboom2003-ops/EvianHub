--[[
 adapters/ui_adapter_template.lua  -  SKELETON for a real graphical adapter.

 This file deliberately contains NO calls to any GUI toolkit: widget APIs
 differ between Lua environments and this component does not guess them.
 Fill in the TODO blocks with your environment's real widget calls.

 THE CONTRACT
 ------------
 Methods the console calls on your adapter (all are called inside pcall, so a
 failure is recorded as an internal error and never reaches the host app):

   adapter:mount(controller)   REQUIRED. Called once, on first open. Build the
                               widgets here and keep `controller`.
   adapter:render(frame)       REQUIRED. Draw one frame (see below). Cheap:
                               a frame never has more than `frame.windowSize`
                               rows (default 150), however large history is.
   adapter:show() / :hide()    optional. Make the window visible / invisible.
   adapter:showText(title, t)  optional. Display plain text the user can
                               select/copy manually (used as the fallback when
                               the clipboard is unavailable, and for "Export").
   adapter:getViewport()       optional. Return width, height in pixels (or any
                               consistent unit). Width below
                               config.compactBelowWidth (default 640) switches
                               `frame.layout.compact` on.
   adapter:defer(fn, delay)    optional. Run `fn` once, later, on the host's
                               own scheduler (next frame / next tick). If you
                               provide it, refreshes are coalesced for you. If
                               not, refreshes are throttled by
                               config.flushInterval and you may call
                               console:pump() from a callback you already own.
   adapter:destroy()           optional. Remove widgets.

 THE FRAME (what render() receives)
 ----------------------------------
   frame.rows[i] = { id, time, timeText, level, levelValue, category, source,
                     summary (first line, <=200 chars), message (full),
                     isError, hasDetails, expanded, details (string|nil) }
   frame.windowStart, frame.windowEnd, frame.matching   rows shown / matching
   frame.history, frame.capacity, frame.dropped, frame.totalLogged
   frame.levelCounts[level], frame.levels[level] (enabled?), frame.levelOrder
   frame.search, frame.paused, frame.pending (new while paused),
   frame.autoScroll, frame.atBottom, frame.windowSize, frame.status
   frame.layout = { compact, width, height, showCategory, showSource,
                    shortTime, touchTarget }
   -> `touchTarget` is a size hint (44 when compact) for buttons/rows so the
      console stays usable on touch screens.

 CONTROLLER ACTIONS (call these from your widgets' input events)
 ---------------------------------------------------------------
   controller:togglePause() / setPaused(bool)
   controller:setAutoScroll(bool) / scrollToBottom() / scrollToTop()
   controller:scrollBy(rows)            -- negative = toward older entries
   controller:setSearch(text)           -- text box change event
   controller:toggleLevel(name) / setLevelEnabled(name, bool)
   controller:setLevels({"ERROR","WARNING"}) / showAllLevels()
   controller:clearView()               -- hide current rows, keep history
   controller:clearHistory()            -- delete stored history
   controller:toggleExpanded(id)        -- tap on a row with hasDetails
   controller:copyAll() / copyErrors() / copyView()
   controller:showExport(scope)         -- opens adapter:showText
   controller:setWindowSize(n)          -- if your list can show fewer rows
   controller:getState()

 Rendering guidance: reuse row widgets (pool) instead of recreating them each
 frame, and if your list widget scrolls natively, scroll to the bottom when
 frame.autoScroll is true and report the user's manual scroll with
 controller:scrollBy(...) / setAutoScroll(false).
]]

local Template = {}
Template.__index = Template

function Template.new(options)
  local self = setmetatable({}, Template)
  self.options = options or {}
  self.controller = nil
  return self
end

function Template:mount(controller)
  self.controller = controller
  -- TODO: create the window and these controls with your toolkit, wiring each
  -- to a controller action:
  --   toolbar: Pause/Resume -> controller:togglePause()
  --            Clear        -> controller:clearView()
  --            Copy         -> controller:copyAll()
  --            Copy errors  -> controller:copyErrors()
  --            level chips  -> controller:toggleLevel(name)   (one per level)
  --            search box   -> controller:setSearch(text)
  --   list:    row tap      -> controller:toggleExpanded(row.id)
  --            user scroll  -> controller:scrollBy(n) / setAutoScroll(false)
  --   text view for showText (selectable text area)
end

function Template:show()
  -- TODO: make the window visible
end

function Template:hide()
  -- TODO: make the window invisible
end

function Template:getViewport()
  -- TODO: return width, height of the container
  return nil
end

function Template:defer(fn, delay)
  -- TODO (recommended): run fn once on your environment's scheduler, e.g. next
  -- frame. Must call fn exactly once. Remove this method if you have no
  -- scheduler; the console then throttles by itself.
  fn()
end

function Template:render(frame)
  -- TODO: update widgets from `frame` (see the frame description above).
end

function Template:showText(title, text)
  -- TODO: show `text` in a selectable text area titled `title`.
end

function Template:destroy()
  -- TODO: remove widgets
end

return Template
