--[[
 examples/example_app.lua - a tiny "host application" connecting to the console.

 The host needs only:
   1. require the component,
   2. create an instance (optionally passing adapters),
   3. call the logging / protect functions where it wants them.
 The component knows nothing about this file.

 Run from the project root:   lua examples/example_app.lua
]]

local root = (arg and arg[0] or ""):match("^(.*)[/\\]examples[/\\][^/\\]*$") or "."
package.path = root .. "/?.lua;" .. package.path

local DebugConsole = require("DebugConsole")
local TerminalUi = require("adapters.terminal_ui")

-- (1) Adapter layer: this is the only part you write per environment.
local ui = TerminalUi.new({ width = 100 })
local clipboard = DebugConsole.adapters.memoryClipboard() -- stand-in clipboard

-- (2) Create the console.
local console = DebugConsole.new({
  maxEntries = 500,
  adapters = { ui = ui, clipboard = clipboard },
})

-- Scoped loggers carry a fixed source/category so call sites stay short.
local log = console:logger({ source = "orders", category = "checkout" })

-- (3) Use it from application code.
local function chargeCard(amount)
  if amount > 100 then
    error("card declined for amount " .. amount)
  end
  return "receipt-" .. amount
end

console:open()

log:info("checkout started", { context = { cart = { "book", "pen" } } })
log:action("user pressed Pay")

local ok, receipt = console:protect(chargeCard, 40)
if ok then log:success("charged: " .. receipt) end

local ok2, info = log:protect(chargeCard, 500)  -- failure is recorded with stack trace
if not ok2 then
  log:warning("payment failed, showing message to user", { context = { reason = info.message } })
end

console:pump()                           -- no scheduler in plain Lua: flush pending UI updates
ui:handleCommand("only ERROR,WARNING")   -- what a UI "filter" button would do
ui:handleCommand("expand " .. info.entryId)

print("\n--- plain-text export of errors (what 'Copy errors' puts on the clipboard) ---")
console:copyErrors()
print(clipboard.get())
