--[[
	EVIAN HUB  -  Luau client UI and movement controls     Created by Mystic
	-----------------------------------------------------------------------
	Walk speed, jump power, flight and infinite jump are connected. Other feature controls remain UI-only.

	CONNECTING FUNCTIONALITY LATER
		local Evian = getgenv().EvianHub          -- or: local Evian = loadstring(src)()
		Evian:On("player_walkspeed", function(value) end)   -- slider  -> number
		Evian:On("player_infinite_jump", function(on) end)  -- toggle  -> boolean
		Evian:On("wood_get_tree", function() end)           -- button  -> (no args)
		Evian:On("wood_tree_type", function(name) end)      -- dropdown-> string
		Evian:On("building_file_name", function(text, enter) end)
		Evian:OnAny(function(id, ...) end)                  -- every control event
		Evian:SetControl("player_infinite_jump", true)      -- drive the GUI from code
		Evian:Notify("ok", "Saved")  Evian:SetBuildProgress(142, 220, "Placing...")
		Evian:PrintControlMap()                             -- id | type | page | hook

	SECTIONS
		1 Services/Config   2 Theme engine   3 Hub core (registry/callbacks)
		4 Primitives        5 Components     6 Overlays (toast/dialog/popup/panel)
		7 Shell (window/header/nav)          8 Pages (9 categories)
		9 Centres (panels)  10 Floating controls   11 GUI-local behaviour
]]

---------------------------------------------------------------------
-- 1. SERVICES / CONFIG
---------------------------------------------------------------------
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local LocalPlayer = Players.LocalPlayer

local function getGuiParent()
	local ok, result = pcall(function() return gethui() end)
	if ok and result then return result end
	ok, result = pcall(function() return game:GetService("CoreGui") end)
	if ok and result then return result end
	return LocalPlayer:WaitForChild("PlayerGui")
end
-- Dispose the previous controller before replacing its GUI on a re-run.
pcall(function()
	local previous = getgenv().EvianHub
	if previous and previous.Destroy then previous:Destroy() end
end)
local guiParent = getGuiParent()
for _, name in ipairs({ "EvianHub", "EvianHubFloat", "EvianHubSelectionNotify" }) do
	local old = guiParent:FindFirstChild(name)
	if old then old:Destroy() end
end

local REF_W, REF_H = 840, 518
local Layout = { headerH = 44, navY = 48, navH = 34, contentX = 12, contentY = 92, contentW = 816, contentH = 414, gap = 12 }

local PAGE_NAMES = { "Home", "Player", "Visuals", "Wood", "Building", "Vehicles", "Automation", "Utilities", "Settings" }
-- Central icon table (semantic names). The icons are drawn from Roblox GUI shapes, not font symbols.
local Icons = {
	Home = "home", Player = "player", Visuals = "eye", Wood = "tree", Building = "building", Vehicles = "car", Automation = "bolt", Utilities = "tools", Settings = "settings",
	logo = "logo", search = "search", activity = "activity", menu = "menu", minimise = "minimise", close = "close", chevron = "chevron", down = "down", star = "star", starOff = "starOff",
	play = "play", dot = "dot", plane = "plane", check = "check", warn = "warn", info = "info", add = "add", walk = "walk", up = "up", flip = "flip", cart = "cart",
	save = "save", eye = "eye", tools = "tools", hourglass = "hourglass", target = "target", reset = "reset", terminal = "terminal", shield = "shield",
}

---------------------------------------------------------------------
-- 2. THEME ENGINE
---------------------------------------------------------------------
local function themeFrom(base, over)
	local t = {}
	for k, v in pairs(base) do t[k] = v end
	for k, v in pairs(over) do t[k] = v end
	return t
end
local titanium = {
	bg = "#111214", panel = "#1C1E21", inset = "#16181B", raised = "#2A2D32", border = "#2D3036",
	primary = "#B6BDC8", accent = "#E5E9EF", text = "#FFFFFF", sub = "#8D94A0", dim = "#5C626C", switchOff = "#3A3E45",
	ok = "#34D399", okBg = "#10291F", warn = "#F5B83D", warnBg = "#2E2410", danger = "#B91C1C", dangerBg = "#3F0A0A", dangerText = "#FCA5A5",
	note = "Default preset",
}
local Themes = {
	["Titanium Silver"] = titanium,
	["Obsidian Slate"] = themeFrom(titanium, { bg = "#0D1013", panel = "#161B20", inset = "#12161A", raised = "#222A32", border = "#28313A", primary = "#8EA2B8", accent = "#C9D6E6", sub = "#7F8D9C", note = "Low-glare dark" }),
	["High Contrast"] = themeFrom(titanium, { bg = "#000000", panel = "#0A0A0A", inset = "#000000", raised = "#1E1E1E", border = "#8A8A8A", primary = "#FFFFFF", accent = "#FFFFFF", sub = "#D2D2D2", dim = "#A0A0A0", switchOff = "#555555", note = "Accessibility" }),
}
local THEME_ORDER = { "Titanium Silver", "Obsidian Slate", "High Contrast" }
local ACCENTS = { Color3.fromHex("#B6BDC8"), Color3.fromHex("#8FB8E8"), Color3.fromHex("#7DD3B0"), Color3.fromHex("#E9C46A"), Color3.fromHex("#E39A9A"), Color3.fromHex("#B69CE8") }

local Theme = { current = "Titanium Silver", accent = nil, bindings = {}, refreshers = {} }

-- Resources created while a floating panel is being built belong to that panel.
-- They are released when the panel closes to prevent repeated-open leaks.
local activePanelOwner, activePanelListenerScope

local function col(key)
	local t = Themes[Theme.current]
	if Theme.accent and (key == "primary" or key == "accent") then
		if key == "primary" then return Theme.accent end
		return Theme.accent:Lerp(Color3.new(1, 1, 1), 0.55)
	end
	return Color3.fromHex(t[key])
end
local function bindTheme(inst, prop, key)
	table.insert(Theme.bindings, { inst, prop, key, activePanelOwner })
	inst[prop] = col(key)
end
local function onTheme(fn)
	table.insert(Theme.refreshers, { fn = fn, owner = activePanelOwner })
	fn()
end
local function applyTheme(name, accent)
	if name then Theme.current = name end
	if accent ~= nil then Theme.accent = accent or nil end
	local alive = {}
	for _, b in ipairs(Theme.bindings) do
		if b[1].Parent ~= nil then
			pcall(function() b[1][b[2]] = col(b[3]) end)
			table.insert(alive, b)
		end
	end
	Theme.bindings = alive
	local liveRefreshers = {}
	for _, entry in ipairs(Theme.refreshers) do
		if not entry.owner or entry.owner.Parent ~= nil then
			pcall(entry.fn)
			table.insert(liveRefreshers, entry)
		end
	end
	Theme.refreshers = liveRefreshers
end

---------------------------------------------------------------------
-- 3. HUB CORE (registry, callbacks, shared state)
---------------------------------------------------------------------
local Hub = {
	Version = "2.4.0", Creator = "Mystic",
	Controls = {}, Order = {}, Listeners = {}, AnyListeners = {}, State = {},
	Activity = {}, Positions = {}, Scroll = {}, Expanded = {}, Filters = {}, Layout = { status = true, shortcuts = true, updates = true },
	Favourites = { "wood_auto_sawmill", "vehicles_flip_car", "building_save_base" },
	Profiles = { "Fast Grind", "Default", "Building" }, ActiveProfile = "Fast Grind",
	FeatureStatus = { { "Wood & Milling", "ok" }, { "Base Builder", "ok" }, { "Vehicles", "ok" }, { "Player", "ok" }, { "Visuals", "ok" }, { "Automation", "ok" } },
	Settings = {
		animations = true, animSpeed = 1, uiScale = 0.75, compact = false, dragThreshold = 8, tapCooldown = 0.15,
		accidentalTap = true, doubleTapGuard = true, confirmImportant = true, snap = true, lockWindow = false,
		dragWindow = true, blockMultiTouch = true, showHubFloat = true, showFlyFloat = true,
	},
	CurrentPage = nil, WindowVisible = true, lastMove = 0, z = 100,
}

function Hub:On(id, fn)
	self.Listeners[id] = self.Listeners[id] or {}
	table.insert(self.Listeners[id], fn)
	local function disconnect()
		for i, f in ipairs(self.Listeners[id]) do
			if f == fn then table.remove(self.Listeners[id], i) break end
		end
	end
	if activePanelListenerScope then
		table.insert(activePanelListenerScope, disconnect)
	end
	return disconnect
end
function Hub:OnAny(fn) table.insert(self.AnyListeners, fn) end
function Hub:Emit(id, ...)
	local n = 0
	for _, fn in ipairs(self.Listeners[id] or {}) do
		n = n + 1
		local ok, err = pcall(fn, ...)
		if not ok then warn("[EvianHub] callback error (" .. id .. "): " .. tostring(err)) end
	end
	for _, fn in ipairs(self.AnyListeners) do pcall(fn, id, ...) end
	return n
end
function Hub:Log(text, kind)
	table.insert(self.Activity, 1, { time = os.date("%H:%M"), text = text, kind = kind or "ok" })
	while #self.Activity > 60 do table.remove(self.Activity) end
	if self.refreshActivity then self.refreshActivity() end
end
function Hub:SetControl(id, value)
	local c = self.Controls[id]
	if c and c.set then c.set(value, false) end
end
function Hub:GetControl(id) return self.State[id] end
function Hub:PrintControlMap()
	print("id | type | page | hook")
	for _, id in ipairs(self.Order) do
		local c = self.Controls[id]
		print(id .. " | " .. c.type .. " | " .. c.category .. " | " .. c.hook)
	end
end

local currentCategory, currentSub, inPanel = "Global", nil, false
local function register(def)
	assert(def.id and def.type, "control needs id and type")
	local existing = Hub.Controls[def.id]
	if existing and not inPanel then error("[EvianHub] duplicate control id: " .. def.id) end
	def.category = def.category or (inPanel and "Panels" or currentCategory)
	def.sub = currentSub
	def.hidden = inPanel
	def.hook = "Hub:On('" .. def.id .. "', fn)"
	Hub.Controls[def.id] = def
	if not existing then table.insert(Hub.Order, def.id) end
	return def
end

---------------------------------------------------------------------
-- 4. PRIMITIVES
---------------------------------------------------------------------
local F = { reg = Enum.Font.Gotham, med = Enum.Font.GothamMedium, bold = Enum.Font.GothamBold, mono = Enum.Font.Code }
local O, N, V2 = UDim2.fromOffset, UDim2.new, Vector2.new

local function make(class, props)
	props = props or {}
	local inst = Instance.new(class)
	local isText = (class == "TextLabel" or class == "TextButton" or class == "TextBox")
	if class == "Frame" or class == "ScrollingFrame" or class == "TextButton" or class == "TextBox" then inst.BorderSizePixel = 0 end
	if isText then
		inst.Font = F.med
		inst.TextSize = 13
		inst.TextXAlignment = Enum.TextXAlignment.Left
		if not props.TextColor3 then bindTheme(inst, "TextColor3", "text") end
		if class == "TextButton" then inst.AutoButtonColor = false inst.Text = "" inst.TextXAlignment = Enum.TextXAlignment.Center end
		if class == "TextLabel" then inst.BackgroundTransparency = 1 end
	end
	if class == "ScrollingFrame" then inst.ScrollBarThickness = 0 inst.BackgroundTransparency = 1 end
	for k, v in pairs(props) do
		if k ~= "Parent" then
			if k == "TextSize" and isText and type(v) == "number" then inst.TextSize = v + 1
			elseif type(v) == "string" and v:sub(1, 1) == "@" and k:find("Color") then bindTheme(inst, k, v:sub(2)) else inst[k] = v end
		end
	end
	if props.Parent then inst.Parent = props.Parent end
	return inst
end
local function corner(p, r) return make("UICorner", { CornerRadius = UDim.new(0, r or 8), Parent = p }) end
local function stroke(p, key, th, tr)
	return make("UIStroke", { Color = "@" .. (key or "border"), Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p })
end
local function pad(p, l, t, r, b)
	return make("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t or l), PaddingRight = UDim.new(0, r or l), PaddingBottom = UDim.new(0, b or t or l), Parent = p })
end
local function vlist(p, gap, ha)
	return make("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap or 8), HorizontalAlignment = ha or Enum.HorizontalAlignment.Left, Parent = p })
end
local function hlist(p, gap, ha, va)
	return make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap or 8), HorizontalAlignment = ha or Enum.HorizontalAlignment.Left, VerticalAlignment = va or Enum.VerticalAlignment.Center, Parent = p })
end
local function lbl(parent, text, pos, size, extra)
	local props = { Text = text, Position = pos, Size = size, Parent = parent }
	for k, v in pairs(extra or {}) do props[k] = v end
	return make("TextLabel", props)
end
local function clearChildren(f)
	for _, ch in ipairs(f:GetChildren()) do
		if not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") then ch:Destroy() end
	end
end
local function tween(inst, props, dur)
	if not Hub.Settings.animations then
		for k, v in pairs(props) do
			if k == "TextSize" and type(v) == "number"
				and (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then
				inst.TextSize = v + 1
			else
				inst[k] = v
			end
		end
		return
	end
	local t = TweenService:Create(inst, TweenInfo.new((dur or 0.15) / Hub.Settings.animSpeed, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end

-- Draw icons from Roblox GUI shapes rather than special text symbols.
-- This avoids missing-font squares on iOS and other Roblox clients.
local function setDrawIconColor(icon, color)
	if not icon then return end
	for _, child in ipairs(icon:GetDescendants()) do
		if child:IsA("Frame") and child.BackgroundTransparency < 1 then child.BackgroundColor3 = color
		elseif child:IsA("UIStroke") then child.Color = color end
	end
end

local function drawIcon(parent, kind, colorKey, size, position)
	size = size or 16
	local holder = make("Frame", { Name = "DrawnIcon_" .. tostring(kind), Size = O(size, size),
		Position = position or UDim2.new(), BackgroundTransparency = 1, BorderSizePixel = 0,
		Active = false, Selectable = false, ZIndex = (parent:IsA("GuiObject") and parent.ZIndex or 1) + 1, Parent = parent })
	local scale, z = size / 16, holder.ZIndex
	local function px(v) return math.max(1, math.floor(v * scale + 0.5)) end
	local function line(x, y, w, h, rotation)
		return make("Frame", { Position = O(px(x), px(y)), Size = O(px(w), px(h)), BackgroundColor3 = "@" .. (colorKey or "text"),
			BorderSizePixel = 0, Rotation = rotation or 0, Active = false, Selectable = false, ZIndex = z, Parent = holder })
	end
	local function ring(x, y, w, h, radius)
		local f = make("Frame", { Position = O(px(x), px(y)), Size = O(px(w), px(h)), BackgroundTransparency = 1,
			BorderSizePixel = 0, Active = false, Selectable = false, ZIndex = z, Parent = holder })
		corner(f, px(radius or 5)); local st = stroke(f, colorKey or "text"); st.Thickness = math.max(1, scale * 1.35)
		return f
	end
	local function dot(x, y, w, h)
		local f = make("Frame", { Position = O(px(x), px(y)), Size = O(px(w), px(h)), BackgroundColor3 = "@" .. (colorKey or "text"),
			BorderSizePixel = 0, Active = false, Selectable = false, ZIndex = z, Parent = holder })
		corner(f, math.max(1, px(math.min(w, h) / 2))); return f
	end
	if kind == "home" then
		line(1,6,9,1.7,-38); line(7,1,9,1.7,38); line(3,7,1.8,8); line(12,7,1.8,8); line(3,13,11,1.8)
	elseif kind == "player" or kind == "profile" then
		ring(5,1,6,6,4); ring(2,9,12,7,6)
	elseif kind == "eye" then
		ring(1,3,14,10,7); dot(6,6,4,4)
	elseif kind == "tree" then
		line(7,9,2,6); line(3,7,10,1.8); line(4,4,8,1.8); line(6,1,4,1.8)
	elseif kind == "building" then
		ring(2,1,12,14,1); line(7,2,1.5,12); line(3,6,10,1.5); line(3,10,10,1.5)
	elseif kind == "car" or kind == "cart" then
		line(2,8,12,2); line(4,5,8,2); dot(3,11,3,3); dot(10,11,3,3)
	elseif kind == "bolt" then
		line(8,1,2,6); line(5,6,8,2,-35); line(6,8,2,7)
	elseif kind == "tools" or kind == "cut" then
		line(3,2,2,12,-42); line(11,2,2,12,42); dot(1,1,4,4); dot(11,1,4,4)
	elseif kind == "settings" then
		ring(3,3,10,10,6); dot(6,6,4,4); line(7,0,2,3); line(7,13,2,3); line(0,7,3,2); line(13,7,3,2)
	elseif kind == "logo" then
		line(7,0,2,2,45); line(7,0,2,2,-45); line(2,7,2,2,-45); line(2,7,2,2,45)
		line(7,14,2,2,45); line(7,14,2,2,-45); line(12,7,2,2,-45); line(12,7,2,2,45)
	elseif kind == "search" then
		ring(1,1,10,10,6); line(10,10,6,2,45)
	elseif kind == "activity" then
		line(2,8,2,6); line(6,4,2,10); line(10,1,2,13); line(14,6,1.5,8)
	elseif kind == "menu" then
		line(2,3,12,1.8); line(2,7,12,1.8); line(2,11,12,1.8)
	elseif kind == "minimise" then line(2,7,12,2)
	elseif kind == "close" then line(3,7,10,1.8,45); line(3,7,10,1.8,-45)
	elseif kind == "chevron" or kind == "down" then
		local rot = kind == "down" and 90 or 0; line(4,3,8,1.8,45+rot); line(4,11,8,1.8,-45+rot)
	elseif kind == "star" or kind == "starOff" then
		line(7,1,2,14); line(1,7,14,2); line(3,3,10,2,45); line(3,11,10,2,-45)
	elseif kind == "play" then
		line(4,2,2,12); line(5,2,9,2,32); line(5,12,9,2,-32)
	elseif kind == "dot" then dot(5,5,6,6)
	elseif kind == "plane" then line(1,7,14,2,-20); line(7,4,2,8); line(1,7,6,2,35)
	elseif kind == "check" then line(2,8,6,2,45); line(6,9,9,2,-45)
	elseif kind == "warn" then
		line(7,1,2,14); line(2,12,12,2); line(2,12,7,2,55); line(8,12,7,2,-55); dot(7,5,2,4)
	elseif kind == "info" then ring(1,1,14,14,8); dot(7,4,2,2); line(7,7,2,5)
	elseif kind == "add" then line(7,2,2,12); line(2,7,12,2)
	elseif kind == "walk" then ring(2,2,5,7,3); ring(9,8,5,7,3)
	elseif kind == "up" then line(7,2,2,12); line(2,6,7,2,-45); line(7,6,7,2,45)
	elseif kind == "flip" or kind == "reset" then ring(2,2,12,12,7); line(9,1,5,2); line(12,1,2,5,45)
	elseif kind == "save" then ring(2,1,12,14,1); line(4,2,8,2); ring(5,9,6,5,1)
	elseif kind == "hourglass" then line(3,1,10,1.8); line(3,13,10,1.8); line(4,2,8,1.8,45); line(4,12,8,1.8,-45)
	elseif kind == "target" then ring(1,1,14,14,8); ring(4,4,8,8,5); dot(7,7,2,2)
	elseif kind == "terminal" then line(2,3,6,2,35); line(2,9,6,2,-35); line(9,12,5,1.8)
	elseif kind == "shield" then line(2,3,12,2); line(2,3,2,8,-12); line(12,3,2,8,12); line(3,10,7,2,45); line(8,10,7,2,-45)
	elseif kind == "dismember" then line(2,13,12,2,-45)
	elseif kind == "bridge" then line(1,4,14,1.8); line(3,4,1.5,8); line(12,4,1.5,8); line(5,12,6,1.8)
	elseif kind == "customize" then ring(1,1,6,6,1); ring(9,1,6,6,1); ring(1,9,6,6,1); ring(9,9,6,6,1)
	elseif kind == "chat" then ring(1,2,14,10,3); line(4,11,2,3,-35)
	elseif kind == "download" then line(7,1,2,8); line(3,7,6,2,45); line(7,7,6,2,-45); line(2,13,12,2)
	elseif kind == "edit" then line(3,10,10,3,-45); line(2,13,4,2)
	elseif kind == "help" then ring(1,1,14,14,8); line(6,4,5,2,-30); dot(7,10,2,2)
	elseif kind == "phone" then ring(4,1,8,14,2); line(7,12,2,1)
	else dot(6,6,4,4) end
	return holder
end


-- Single drag controller: one active pointer at a time (gesture-conflict prevention)
local Drag = {}
function Drag.canStart()
	if Drag.input and os.clock() - (Drag.t or 0) > 10 then Drag.input = nil end
	return not (Drag.input and Hub.Settings.blockMultiTouch)
end
function Drag.start(input, onMove, onEnd)
	Drag.input, Drag.onMove, Drag.onEnd, Drag.t = input, onMove, onEnd, os.clock()
end
local dragInputChangedConnection = UserInputService.InputChanged:Connect(function(input)
	local d = Drag.input
	if d and (input == d or (d.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
		Hub.lastMove = os.clock()
		Drag.onMove(input.Position)
	end
end)
local dragInputEndedConnection = UserInputService.InputEnded:Connect(function(input)
	local d = Drag.input
	if d and (input == d or (input.UserInputType == Enum.UserInputType.MouseButton1 and d.UserInputType == Enum.UserInputType.MouseButton1)) then
		local e = Drag.onEnd
		Drag.input = nil
		if e then e() end
	end
end)

-- Draggable handle with tap/drag discrimination
local function makeDraggable(handle, target, opts)
	handle.Active = true
	handle.InputBegan:Connect(function(input)
		if not isPress(input) or not Drag.canStart() then return end
		local startPos, base, moved = input.Position, target.Position, false
		local locked = opts.locked and opts.locked()
		Drag.start(input, function(pos)
			if locked then return end
			local dx, dy = pos.X - startPos.X, pos.Y - startPos.Y
			if not moved and math.sqrt(dx * dx + dy * dy) < Hub.Settings.dragThreshold then return end
			moved = true
			local s = opts.scale and opts.scale() or 1
			local nx, ny = base.X.Offset + dx / s, base.Y.Offset + dy / s
			if opts.clamp then nx, ny = opts.clamp(nx, ny) end
			target.Position = O(nx, ny)
		end, function()
			if moved then
				if opts.onEnd then opts.onEnd() end
			elseif opts.onTap then
				opts.onTap()
			end
		end)
	end)
end

local function tapAllowed(key)
	local now = os.clock()
	if Hub.Settings.accidentalTap and now - Hub.lastMove < 0.12 then return false end
	if Hub.Settings.doubleTapGuard then
		Hub.lastTap = Hub.lastTap or {}
		local last = Hub.lastTap[key]
		if last and now - last < Hub.Settings.tapCooldown then return false end
		Hub.lastTap[key] = now
	end
	return true
end

---------------------------------------------------------------------
-- 7a. ROOT GUI + LAYERS (needed early by overlays)
---------------------------------------------------------------------
local screenGui = make("ScreenGui", { Name = "EvianHub", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999, Parent = guiParent })
local selectionScreenGui = make("ScreenGui", { Name = "EvianHubSelectionNotify", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000, Parent = guiParent })
screenGui.Destroying:Connect(function()
	if dragInputChangedConnection then dragInputChangedConnection:Disconnect(); dragInputChangedConnection = nil end
	if dragInputEndedConnection then dragInputEndedConnection:Disconnect(); dragInputEndedConnection = nil end
	Drag.input, Drag.onMove, Drag.onEnd, Drag.t = nil, nil, nil, nil
end)
local windowFrame = make("Frame", { Name = "Window", Size = O(REF_W, REF_H), AnchorPoint = V2(0.5, 0.5), Position = O(400, 300), BackgroundColor3 = "@bg", ClipsDescendants = true, Parent = screenGui })
corner(windowFrame, 10)
stroke(windowFrame, "border")
local uiScale = make("UIScale", { Parent = windowFrame })
local function layer(name, z)
	return make("Frame", { Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = z, Parent = windowFrame })
end
local shell = layer("Shell", 1)
local panelLayer = layer("PanelLayer", 10)
local popupLayer = layer("PopupLayer", 20)
local dialogLayer = layer("DialogLayer", 30)
local toastLayer = layer("ToastLayer", 40)

local Pages = {}
local navigate, setCompact, setWindowVisible, applyScale, centerWindow, resetPositions -- forward declarations

---------------------------------------------------------------------
-- 6. OVERLAYS: toast / dialog / popup / panel
---------------------------------------------------------------------
local toastHost = make("Frame", { AnchorPoint = V2(1, 0), Position = N(1, -14, 0, 65), Size = O(310, 10), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = toastLayer })
make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Top, HorizontalAlignment = Enum.HorizontalAlignment.Right, Parent = toastHost })

-- Selection confirmations stay visible outside the menu, beneath the Roblox cash display.
local selectionToastHost = make("Frame", { AnchorPoint = V2(1, 0), Position = N(1, -14, 0, 42), Size = O(340, 10), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = selectionScreenGui })
local activeSelectionCard

local function clearSelectionNotice()
    if activeSelectionCard then activeSelectionCard:Destroy(); activeSelectionCard = nil end
end

local function selectionToast(kind, text, actions, options)
    options = options or {}
    clearSelectionNotice()
    local style = { ok = { "okBg", "ok", Icons.check }, info = { "raised", "text", Icons.info }, warn = { "warnBg", "warn", Icons.warn } }
    local st = style[kind] or style.info
    local cardHeight = options.height or (actions and 132 or 54)
    local card = make("Frame", { Size = O(340, cardHeight), BackgroundColor3 = "@" .. st[1], Parent = selectionToastHost })
    activeSelectionCard = card
    corner(card, 10)
    stroke(card, st[2], 1, 0.35)
    local labelHeight = options.persistent and (cardHeight - 22) or (actions and 78 or 36)
    drawIcon(card, st[3], st[2], 16, O(14, options.persistent and 10 or 19))
    lbl(card, tostring(text), O(38, options.persistent and 34 or 9), N(1, -52, 0, labelHeight), {
        TextColor3 = "@" .. st[2], TextSize = 13, TextWrapped = true,
        TextYAlignment = options.persistent and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.None,
    })
    if options.persistent then
        local close = make("TextButton", {
            Text = "", Position = N(1, -32, 0, 7), Size = O(24, 24),
            BackgroundColor3 = "@raised", TextColor3 = "@text", Parent = card,
        })
        corner(close, 6)
        drawIcon(close, "close", "text", 12, N(0.5, -6, 0.5, -6))
        close.Activated:Connect(function()
            if activeSelectionCard == card then clearSelectionNotice() end
        end)
    end
    if not actions then
        -- Every notice without action buttons disappears automatically,
        -- including the expanded final-result cards.
        local duration = tonumber(options.duration) or 4
        task.delay(math.max(0, duration), function()
            if activeSelectionCard == card and card.Parent then
                clearSelectionNotice()
            end
        end)
    end
    if actions then
        local row = make("Frame", { Position = O(12, 91), Size = N(1, -24, 0, 30), BackgroundTransparency = 1, Parent = card })
        hlist(row, 8, Enum.HorizontalAlignment.Right)
        for _, action in ipairs(actions) do
            local button = make("TextButton", {
                Text = action.label, Size = O(action.width or 112, 30),
                BackgroundColor3 = action.primary and "@accent" or "@raised",
                TextColor3 = action.primary and "@bg" or "@text",
                Font = F.bold, TextSize = 12, Parent = row,
            })
            corner(button, 7)
            if not action.primary then stroke(button, "border") end
            button.Activated:Connect(function()
                if activeSelectionCard == card then clearSelectionNotice() end
                if action.callback then action.callback() end
            end)
        end
    end
end

local toastSequence = 0

local function toast(kind, text)
	local style = {
		ok = { "okBg", "ok", "check" },
		info = { "raised", "text", "info" },
		error = { "dangerBg", "dangerText", "warn" },
		warn = { "warnBg", "warn", "warn" },
	}
	local s = style[kind] or style.info
	local kids = {}
	for _, ch in ipairs(toastHost:GetChildren()) do
		if ch:IsA("Frame") then table.insert(kids, ch) end
	end
	table.sort(kids, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
	if #kids >= 3 then kids[1]:Destroy() end
	toastSequence += 1

	local f = make("Frame", {
		LayoutOrder = toastSequence,
		Size = O(310, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = "@" .. s[1],
		Parent = toastHost,
	})
	corner(f, 8)
	stroke(f, s[2], 1, 0.5)
	pad(f, 12, 12, 12, 10)

	local accentBar = make("Frame", {
		Size = N(0, 3, 1, 0),
		Position = O(0, 0),
		BackgroundColor3 = "@" .. s[2],
		Parent = f,
	})
	corner(accentBar, 2)

	local header = make("Frame", {
		Size = N(1, -30, 0, 20),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = O(18, 10),
		BackgroundTransparency = 1,
		Parent = f,
	})
	drawIcon(header, s[3], s[2], 16, O(0, 0))
	local titleText = kind == "ok" and "Success" or kind == "error" and "Error" or kind == "warn" and "Warning" or "Info"
	lbl(header, titleText, O(24, 0), N(1, -24, 1, 0), {
		TextColor3 = "@" .. s[2],
		TextSize = 13,
		Font = F.bold,
		AutomaticSize = Enum.AutomaticSize.Y,
	})

	local messageLabel = lbl(f, tostring(text), O(18, 36), N(1, -30, 0, 0), {
		TextColor3 = "@sub",
		TextSize = 12,
		TextWrapped = true,
		AutomaticSize = Enum.AutomaticSize.Y,
		TextYAlignment = Enum.TextYAlignment.Top,
	})

	local progressTrack = make("Frame", {
		AnchorPoint = V2(0, 1),
		Position = N(0, 0, 1, 0),
		Size = N(1, 0, 0, 3),
		BackgroundColor3 = "@" .. s[2],
		BackgroundTransparency = 0.75,
		Parent = f,
	})
	local progressFill = make("Frame", {
		Size = N(1, 0, 1, 0),
		BackgroundColor3 = "@" .. s[2],
		Parent = progressTrack,
	})

	-- Entrance animation
	local fadeTargets = {}
	local function prepareFade(object, property)
		local target = object[property]
		if target < 1 then
			object[property] = 1
			table.insert(fadeTargets, { object = object, property = property, target = target })
		end
	end
	prepareFade(f, "BackgroundTransparency")
	for _, descendant in ipairs(f:GetDescendants()) do
		if descendant:IsA("Frame") then
			prepareFade(descendant, "BackgroundTransparency")
		elseif descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("TextBox") then
			prepareFade(descendant, "TextTransparency")
		elseif descendant:IsA("UIStroke") then
			prepareFade(descendant, "Transparency")
		end
	end
	local fadeInInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for _, item in ipairs(fadeTargets) do
		TweenService:Create(item.object, fadeInInfo, { [item.property] = item.target }):Play()
	end

	-- Progress bar: shrink from 100% to 0% over 4 seconds
	local progressTweenInfo = TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
	local progressTween = TweenService:Create(progressFill, progressTweenInfo, {
		Size = N(0, 0, 1, 0),
	})
	progressTween:Play()

	-- Exit animation after 4 seconds
	task.delay(4, function()
		if not f.Parent then return end
		local fadeOutInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local remaining = #fadeTargets
		if remaining == 0 then
			f:Destroy()
			return
		end
		local completed = 0
		for _, item in ipairs(fadeTargets) do
			local animation = TweenService:Create(item.object, fadeOutInfo, { [item.property] = 1 })
			animation.Completed:Connect(function()
				completed += 1
				if completed >= remaining and f.Parent then
					f:Destroy()
				end
			end)
			animation:Play()
		end
	end)
end

function Hub:Notify(kind, text) toast(kind, text) end

local function closeDialog() clearChildren(dialogLayer) end
local function showDialog(o)
	closeDialog()
	local openedAt = os.clock()
	local dim = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Parent = dialogLayer })
	local box = make("Frame", { AnchorPoint = V2(0.5, 0.5), Position = N(0.5, 0, 0.5, 0), Size = O(360, 10), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = "@panel", Parent = dim })
	corner(box, 10) stroke(box, "border") pad(box, 16) vlist(box, 10)
	if o.danger then drawIcon(box, "warn", "warn", 16, O(0, 2)) end
	lbl(box, o.title, o.danger and O(24, 0) or UDim2.new(), N(1, o.danger and -24 or 0, 0, 20), { Font = F.bold, TextSize = 14, TextColor3 = o.danger and "@warn" or "@text" })
	lbl(box, o.body, UDim2.new(), N(1, 0, 0, 0), { TextColor3 = "@sub", TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y, TextSize = 12 })
	local row = make("Frame", { Size = N(1, 0, 0, 36), BackgroundTransparency = 1, Parent = box })
	hlist(row, 8, Enum.HorizontalAlignment.Right)
	local cancel = make("TextButton", { Text = "Cancel", Size = O(90, 34), BackgroundColor3 = "@raised", Font = F.bold, Parent = row })
	corner(cancel, 7) stroke(cancel, "border")
	local ok = make("TextButton", { Text = o.confirmLabel or "Confirm", Size = O(110, 34), BackgroundColor3 = o.danger and "@danger" or "@accent", Font = F.bold, TextColor3 = (not o.danger) and "@bg" or nil, Parent = row })
	corner(ok, 7)
	cancel.Activated:Connect(function()
		closeDialog()
		if o.onCancel then o.onCancel() end
	end)
	ok.Activated:Connect(function()
		if os.clock() - openedAt < 0.35 then return end -- accidental double-tap guard
		closeDialog()
		if o.onConfirm then o.onConfirm() end
	end)
end

local function closePopup() clearChildren(popupLayer) end
local function openPopup(anchor, items, current, onPick, opts)
	closePopup()
	opts = opts or {}
	local catcher = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = popupLayer })
	catcher.Activated:Connect(closePopup)
	local s = uiScale.Scale
	local ap = (anchor.AbsolutePosition - windowFrame.AbsolutePosition) / s
	local asz = anchor.AbsoluteSize / s
	local itemH = 34
	local searchable = opts.searchable == true
	local searchInput = opts.searchInput
	local searchH = searchable and not searchInput and 36 or 0
	local maxH = 176
	local h = math.min(#items * itemH + 8 + searchH, maxH)
	local w = opts.width or asz.X
	local x = opts.alignRight and (ap.X + asz.X - w) or ap.X
	x = math.clamp(x, 4, REF_W - w - 4)
	local y = ap.Y + asz.Y + 4
	if y + h > REF_H - 4 then y = ap.Y - h - 4 end
	local list = make("ScrollingFrame", { Position = O(x, y + searchH), Size = O(w, h - searchH), BackgroundTransparency = 0, BackgroundColor3 = "@raised", ScrollBarThickness = 2, CanvasSize = O(0, 0), Parent = popupLayer })
	corner(list, 8) stroke(list, "border") pad(list, 4) vlist(list, 0)
	local searchBox = searchInput
	if searchable and not searchBox then
		searchBox = make("TextBox", { Position = O(x, y), Size = O(w, 32), BackgroundColor3 = "@raised", Font = F.med, TextSize = 12, TextColor3 = col("text"), PlaceholderColor3 = col("sub"), PlaceholderText = "Search tree types...", Text = "", ClearTextOnFocus = false, Parent = popupLayer })
		corner(searchBox, 7) stroke(searchBox, "border") pad(searchBox, 10, 0, 10, 0)
	end
	local function renderRows(query)
		clearChildren(list)
		local filtered = {}
		query = string.lower(query or "")
		for _, item in ipairs(items) do
			if query == "" or string.find(string.lower(item.label), query, 1, true) then table.insert(filtered, item) end
		end
		if #filtered == 0 then
			lbl(list, "No matching trees", O(8, 0), N(1, -16, 0, 34), { TextColor3 = "@sub", TextSize = 12 })
		else
			for _, item in ipairs(filtered) do
				local sel = item.label == current
				local unavailable = item.unobtainable == true
				local b = make("TextButton", { Size = N(1, 0, 0, itemH), BackgroundColor3 = "@panel", BackgroundTransparency = sel and 0 or 1, Text = "", AutoButtonColor = not unavailable, Active = not unavailable, Parent = list })
				corner(b, 6)
				local x0 = 10
				if item.color then
					local swatch = make("Frame", { Position = O(10, 10), Size = O(14, 14), BackgroundColor3 = item.color, Parent = b })
					corner(swatch, 3)
					x0 = 32
				end
				local rowText = unavailable and (item.label .. " (Unobtainable)") or item.label
				lbl(b, rowText, O(x0, 0), N(1, -x0 - 26, 1, 0), { Font = sel and F.bold or F.med, TextSize = 12, TextColor3 = unavailable and "@sub" or "@text" })
				if sel then drawIcon(b, "check", "accent", 14, N(1, -22, 0.5, -7)) end
				if not unavailable then b.Activated:Connect(function() closePopup() onPick(item) end) end
			end
		end
		list.CanvasSize = O(0, #filtered * itemH + 8)
	end
	renderRows(searchBox and searchBox.Text or "")
	if searchBox then searchBox:GetPropertyChangedSignal("Text"):Connect(function() renderRows(searchBox.Text) end) end
end
local panels = {}
local function openPanel(key, title, w, h, build)
	if panels[key] and panels[key].Parent then
		Hub.z = Hub.z + 1
		panels[key].ZIndex = Hub.z
		return panels[key]
	end
	Hub.z = Hub.z + 1
	local p = make("Frame", { Active = true, AnchorPoint = V2(0.5, 0.5), Position = O(REF_W / 2, REF_H / 2), Size = O(w, h), BackgroundColor3 = "@panel", ZIndex = Hub.z, Parent = panelLayer })
	corner(p, 10) stroke(p, "primary", 1, 0.55)
	panels[key] = p
	local bar = make("Frame", { Size = N(1, 0, 0, 40), BackgroundTransparency = 1, Parent = p })
	lbl(bar, title, O(16, 0), N(1, -60, 1, 0), { Font = F.bold, TextSize = 13 })
	local x = make("TextButton", { Text = "", AnchorPoint = V2(1, 0.5), Position = N(1, -8, 0.5, 0), Size = O(30, 28), BackgroundColor3 = "@raised", Parent = bar })
	corner(x, 6)
	drawIcon(x, "close", "text", 13, N(0.5, -6.5, 0.5, -6.5))
	x.Activated:Connect(function() panels[key] = nil p:Destroy() end)
	make("Frame", { Position = O(0, 40), Size = N(1, 0, 0, 1), BackgroundColor3 = "@border", Parent = p })
	makeDraggable(bar, p, {
		clamp = function(nx, ny) return math.clamp(nx, w / 2, REF_W - w / 2), math.clamp(ny, h / 2, REF_H - h / 2) end,
		onEnd = function() end,
	})
	bar.InputBegan:Connect(function(i) if isPress(i) then Hub.z = Hub.z + 1 p.ZIndex = Hub.z end end)
	local body = make("ScrollingFrame", { Position = O(0, 41), Size = N(1, 0, 1, -41), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, Parent = p })
	pad(body, 14) vlist(body, 10)
	inPanel = true
	local previousPanelOwner, previousPanelScope = activePanelOwner, activePanelListenerScope
	local panelListeners = {}
	activePanelOwner, activePanelListenerScope = p, panelListeners
	local ok, err = pcall(build, body, p)
	activePanelOwner, activePanelListenerScope = previousPanelOwner, previousPanelScope
	inPanel = false
	p.Destroying:Connect(function()
		for _, disconnect in ipairs(panelListeners) do pcall(disconnect) end
		table.clear(panelListeners)

		local liveBindings = {}
		for _, binding in ipairs(Theme.bindings) do
			if binding[4] ~= p then table.insert(liveBindings, binding) end
		end
		Theme.bindings = liveBindings

		local liveRefreshers = {}
		for _, entry in ipairs(Theme.refreshers) do
			if entry.owner ~= p then table.insert(liveRefreshers, entry) end
		end
		Theme.refreshers = liveRefreshers
	end)
	if not ok then warn("[EvianHub] panel build error: " .. tostring(err)) end
	return p
end

---------------------------------------------------------------------
-- 5. COMPONENTS
---------------------------------------------------------------------
local function card(parent, pos, size, title, tag, tagKind)
	local f = make("Frame", { Position = pos, Size = size, BackgroundColor3 = "@panel", Parent = parent })
	corner(f, 10) stroke(f, "border")
	if title then lbl(f, title, O(14, 12), N(0.65, 0, 0, 18), { Font = F.bold, TextSize = 13 }) end
	if tag then
		local ok, warnK = tagKind == "ok", tagKind == "warn"
		local t = lbl(f, tag, N(1, -14, 0, 12), O(0, 20), { AnchorPoint = V2(1, 0), AutomaticSize = Enum.AutomaticSize.X, Font = F.mono, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center,
			TextColor3 = ok and "@ok" or (warnK and "@warn" or "@sub") })
		if ok then t.BackgroundTransparency = 0 t.BackgroundColor3 = col("okBg") bindTheme(t, "BackgroundColor3", "okBg") corner(t, 4) pad(t, 6, 0) end
	end
	local body = make("Frame", { Position = O(14, 40), Size = N(1, -28, 1, -52), BackgroundTransparency = 1, Parent = f })
	return f, body
end
local function stackCard(parent, title, tag, tagKind)
	local f = make("Frame", { Size = N(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = "@panel", Parent = parent })
	corner(f, 10) stroke(f, "border") pad(f, 14, 12, 14, 14) vlist(f, 8)
	if title then
		local head = make("Frame", { Size = N(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = -1, Parent = f })
		lbl(head, title, UDim2.new(), N(0.7, 0, 1, 0), { Font = F.bold, TextSize = 13 })
		if tag then lbl(head, tag, N(1, 0, 0, 0), N(0.3, 0, 1, 0), { AnchorPoint = V2(1, 0), Font = F.mono, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = tagKind == "warn" and "@warn" or (tagKind == "ok" and "@ok" or "@sub") }) end
	end
	return f
end

local styles = {
	secondary = { bg = "raised", fg = "text", stroke = true }, primary = { bg = "accent", fg = "bg" },
	danger = { bg = "danger", fg = "text" }, ghost = { bg = "inset", fg = "text", stroke = true },
}
local function addButton(parent, spec)
	local c = register({ id = spec.id, type = "button", label = spec.label })
	local st = styles[spec.style or "secondary"]
	local hasIcon = spec.icon ~= nil
	local btn = make("TextButton", {
		Text = hasIcon and "" or spec.label, TextXAlignment = Enum.TextXAlignment.Center,
		Font = F.bold, TextSize = spec.textSize or 12,
		Position = spec.pos or UDim2.new(), Size = spec.size or N(1, 0, 0, 40), BackgroundColor3 = "@" .. st.bg, TextColor3 = "@" .. st.fg, Parent = parent,
	})
	if hasIcon then
		drawIcon(btn, spec.icon, st.fg, 16, N(0, 10, 0.5, -8))
		lbl(btn, spec.label, O(34, 0), N(1, -42, 1, 0), { Font = F.bold, TextSize = spec.textSize or 12, TextColor3 = "@" .. st.fg, TextXAlignment = Enum.TextXAlignment.Left })
	end
	corner(btn, 8)
	if st.stroke then stroke(btn, "border") end
	c.frame = btn
	btn.InputBegan:Connect(function(i) if isPress(i) then tween(btn, { BackgroundColor3 = col(st.bg):Lerp(Color3.new(0, 0, 0), 0.22) }, 0.06) end end)
	btn.InputEnded:Connect(function(i) if isPress(i) then tween(btn, { BackgroundColor3 = col(st.bg) }, 0.12) end end)
	local function go()
		local n = Hub:Emit(spec.id)
		Hub:Log(spec.label, spec.style == "danger" and "warn" or "ok")
		if n == 0 then toast("info", spec.label .. " · no callback connected") end
	end
	c.invoke = function()
		if spec.confirm and Hub.Settings.confirmImportant then
			showDialog({ title = spec.confirm.title, body = spec.confirm.body, confirmLabel = spec.confirm.label, danger = spec.style == "danger" or spec.confirm.danger, onConfirm = go })
		else
			go()
		end
	end
	btn.Activated:Connect(function() if tapAllowed(spec.id) then c.invoke() end end)
	return btn
end

local function makeSwitch(parent, pos)
	local track = make("Frame", { AnchorPoint = V2(1, 0.5), Position = pos, Size = O(42, 24), BackgroundColor3 = col("switchOff"), Parent = parent })
	corner(track, 12)
	local knob = make("Frame", { AnchorPoint = V2(0, 0.5), Position = N(0, 3, 0.5, 0), Size = O(18, 18), BackgroundColor3 = col("primary"), Parent = track })
	corner(knob, 9)
	local sw = { on = false }
	function sw.paint(animate)
		local t = animate and tween or function(i, p) for k, v in pairs(p) do i[k] = v end end
		t(track, { BackgroundColor3 = sw.on and col("accent") or col("switchOff") }, 0.14)
		t(knob, { Position = sw.on and N(1, -21, 0.5, 0) or N(0, 3, 0.5, 0), BackgroundColor3 = sw.on and col("bg") or col("primary") }, 0.14)
	end
	onTheme(function() sw.paint(false) end)
	return sw
end

local function addToggle(parent, spec)
	local c = register({ id = spec.id, type = "toggle", label = spec.label })
	local card_ = spec.variant == "card"
	local h = card_ and 96 or (spec.desc and 52 or 40)
	local row = make("Frame", { Position = spec.pos or UDim2.new(), Size = spec.size or N(1, 0, 0, h), BackgroundColor3 = "@inset", Parent = parent })
	corner(row, 8) stroke(row, "border")
	c.frame = row
	if card_ then
		local labelX = spec.icon and 38 or 14
		if spec.icon then drawIcon(row, spec.icon, "text", 16, O(14, 17)) end
		lbl(row, spec.label, O(labelX, 14), N(1, -labelX - 66, 0, 22), { Font = F.bold, TextSize = 13 })
		lbl(row, spec.desc or "", O(14, 44), N(1, -28, 0, 44), { TextColor3 = "@sub", TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	elseif spec.desc then
		lbl(row, spec.label, O(14, 8), N(1, -80, 0, 18), { Font = F.bold, TextSize = 12 })
		lbl(row, spec.desc, O(14, 27), N(1, -80, 0, 16), { TextColor3 = "@sub", TextSize = 11 })
	else
		lbl(row, spec.label, O(14, 0), N(1, -80, 1, 0), { TextSize = 12 })
	end
	local sw = makeSwitch(row, card_ and N(1, -14, 0, 26) or N(1, -14, 0.5, 0))
	local function set(on, silent)
		sw.on = on and true or false
		Hub.State[spec.id] = sw.on
		sw.paint(not silent)
		if not silent then
			Hub:Emit(spec.id, sw.on)
			Hub:Log(spec.label .. (sw.on and " enabled" or " disabled"), "ok")
			if Hub.refreshHome then Hub.refreshHome() end
		end
	end
	c.set = set
	set(spec.default, true)
	local hit = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5, Parent = row })
	hit.Activated:Connect(function() if tapAllowed(spec.id) then set(not sw.on, false) end end)
	return row
end

local function addToggleButton(parent, spec) -- toggle drawn as a button (1x1 cutter, lower bridge)
	local c = register({ id = spec.id, type = "toggle", label = spec.label })
	local on = false
	local hasIcon = spec.icon ~= nil
	local btn = make("TextButton", { Text = hasIcon and "" or spec.label, TextXAlignment = Enum.TextXAlignment.Center,
		Font = F.bold, Position = spec.pos or UDim2.new(), Size = spec.size or N(1, 0, 0, 40), BackgroundColor3 = col("raised"), Parent = parent })
	corner(btn, 8)
	local st = stroke(btn, "border")
	local icon = hasIcon and drawIcon(btn, spec.icon, "text", 16, N(0, 10, 0.5, -8)) or nil
	local textLabel = hasIcon and lbl(btn, spec.label, O(34, 0), N(1, -42, 1, 0), { Font = F.bold, TextSize = 12, TextColor3 = "@text", TextXAlignment = Enum.TextXAlignment.Left }) or nil
	c.frame = btn
	local function paint()
		tween(btn, { BackgroundColor3 = on and col("accent") or col("raised") }, 0.12)
		btn.TextColor3 = on and col("bg") or col("text")
		if textLabel then textLabel.TextColor3 = on and col("bg") or col("text") end
		if icon then setDrawIconColor(icon, on and col("bg") or col("text")) end
		st.Color = on and col("accent") or col("border")
	end
	onTheme(paint)
	c.set = function(v, silent)
		on = v and true or false
		Hub.State[spec.id] = on
		paint()
		if not silent then
			Hub:Emit(spec.id, on)
			Hub:Log(spec.label .. (on and " enabled" or " disabled"), "ok")
			if Hub.refreshHome then Hub.refreshHome() end
		end
	end
	c.set(false, true)
	btn.Activated:Connect(function() if tapAllowed(spec.id) then c.set(not on, false) end end)
	return btn
end

local function lockScrolls(from, locked)
	local p = from.Parent
	while p do
		if p:IsA("ScrollingFrame") then p.ScrollingEnabled = not locked end
		p = p.Parent
	end
end

local function addSlider(parent, spec)
	local c = register({ id = spec.id, type = "slider", label = spec.label })
	local compact, dec, min, max = spec.compact, spec.decimals or 0, spec.min, spec.max
	local value = spec.default
	local row = make("Frame", { Position = spec.pos or UDim2.new(), Size = spec.size or N(1, 0, 0, compact and 46 or 66), BackgroundColor3 = "@inset", BackgroundTransparency = compact and 1 or 0, Parent = parent })
	if not compact then corner(row, 8) stroke(row, "border") end
	c.frame = row
	local ix = compact and 0 or 14
	local labelX = ix + (spec.icon and 22 or 0)
	if spec.icon then drawIcon(row, spec.icon, compact and "sub" or "text", 14, O(ix, compact and 4 or 13)) end
	lbl(row, spec.label, O(labelX, compact and 0 or 10), N(0.55, spec.icon and -22 or 0, 0, 22), { Font = compact and F.med or F.bold, TextSize = compact and 12 or 13, TextColor3 = compact and "@sub" or nil })
	local by = compact and -1 or 8
	if spec.unit then lbl(row, spec.unit, N(1, -ix, 0, by), O(34, 24), { AnchorPoint = V2(1, 0), TextColor3 = "@sub", TextXAlignment = Enum.TextXAlignment.Right, TextSize = 11 }) end
	local box = make("TextBox", { AnchorPoint = V2(1, 0), Position = N(1, -(ix + (spec.unit and 38 or 0)), 0, by), Size = O(compact and 40 or 60, 24), BackgroundColor3 = "@raised", Font = F.mono, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, ClearTextOnFocus = false, Text = "", Parent = row })
	corner(box, 5) stroke(box, "border")
	local hit = make("Frame", { Active = true, BackgroundTransparency = 1, Position = compact and O(0, 26) or O(52, 38), Size = compact and N(1, 0, 0, 18) or N(1, -104, 0, 22), Parent = row })
	local track = make("Frame", { Position = O(0, (compact and 18 or 22) / 2 - 2), Size = N(1, 0, 0, 4), BackgroundColor3 = "@raised", Parent = hit })
	corner(track, 2)
	local fill = make("Frame", { Size = N(0, 0, 1, 0), BackgroundColor3 = "@primary", Parent = track })
	corner(fill, 2)
	local knob = make("Frame", { AnchorPoint = V2(0.5, 0.5), Size = O(16, 16), Position = N(0, 0, 0.5, 0), BackgroundColor3 = "@accent", Parent = track })
	corner(knob, 8)
	if not compact then
		lbl(row, tostring(min), O(ix, 40), O(36, 18), { Font = F.mono, TextSize = 11, TextColor3 = "@sub" })
		lbl(row, tostring(max), N(1, -ix, 0, 40), O(36, 18), { AnchorPoint = V2(1, 0), Font = F.mono, TextSize = 11, TextColor3 = "@sub", TextXAlignment = Enum.TextXAlignment.Right })
	end
	local function fmt(v) return dec > 0 and string.format("%." .. dec .. "f", v) or tostring(math.floor(v + 0.5)) end
	local function set(v, silent)
		v = math.clamp(tonumber(v) or min, min, max)
		local m = 10 ^ dec
		value = math.floor(v * m + 0.5) / m
		local f = (value - min) / (max - min)
		fill.Size = N(f, 0, 1, 0)
		knob.Position = N(f, 0, 0.5, 0)
		box.Text = fmt(value)
		Hub.State[spec.id] = value
		if not silent then Hub:Emit(spec.id, value) end
	end
	c.set = set
	set(value, true)
	box.FocusLost:Connect(function()
		if tonumber(box.Text) then set(tonumber(box.Text)) Hub:Log(spec.label .. " set to " .. box.Text) else box.Text = fmt(value) end
	end)
	hit.InputBegan:Connect(function(input)
		if not isPress(input) or not Drag.canStart() then return end
		local function fromX(x) set(min + (max - min) * math.clamp((x - hit.AbsolutePosition.X) / hit.AbsoluteSize.X, 0, 1)) end
		fromX(input.Position.X)
		lockScrolls(row, true)
		Drag.start(input, function(pos) fromX(pos.X) end, function()
			lockScrolls(row, false)
			Hub:Log(spec.label .. " set to " .. fmt(value))
		end)
	end)
	return row
end

local function addSegmented(parent, spec)
	local c = register({ id = spec.id, type = "segmented", label = spec.label or spec.id })
	local holder = make("Frame", { Position = spec.pos or UDim2.new(), Size = spec.size or N(1, 0, 0, 38), BackgroundColor3 = "@bg", Parent = parent })
	corner(holder, 8) stroke(holder, "border") pad(holder, 3) hlist(holder, 4)
	c.frame = holder
	local buttons, current, n = {}, spec.default or spec.options[1], #spec.options
	local function paint()
		for opt, b in pairs(buttons) do
			local sel = opt == current
			b.BackgroundTransparency = sel and 0 or 1
			b.BackgroundColor3 = col("raised")
			b.TextColor3 = sel and col("text") or col("sub")
			b.Font = sel and F.bold or F.med
		end
	end
	local function set(opt, silent)
		current = opt
		Hub.State[spec.id] = opt
		paint()
		if not silent then Hub:Emit(spec.id, opt) Hub:Log((spec.label or spec.id) .. ": " .. opt) end
	end
	for _, opt in ipairs(spec.options) do
		local b = make("TextButton", { Text = opt, Size = N(1 / n, -(4 * (n - 1)) / n, 1, 0), BackgroundColor3 = "@raised", Parent = holder })
		corner(b, 6)
		buttons[opt] = b
		b.Activated:Connect(function() if tapAllowed(spec.id) then set(opt) end end)
	end
	c.set = set
	onTheme(paint)
	set(current, true)
	return holder
end

local function addGroupSegmented(parent, spec) -- titled inset group wrapping a segmented control
	local g = make("Frame", { Size = N(1, 0, 0, 82), BackgroundColor3 = "@inset", Parent = parent })
	corner(g, 8) stroke(g, "border")
	lbl(g, spec.label, O(12, 8), N(1, -24, 0, 20), { Font = F.bold, TextColor3 = spec.plain and "@text" or "@text" })
	spec.pos, spec.size = O(10, 34), N(1, -20, 0, 38)
	addSegmented(g, spec)
	return g
end

local function addDropdown(parent, spec)
	local c = register({ id = spec.id, type = "dropdown", label = spec.label })
	local items = {}
	for _, it in ipairs(spec.items) do table.insert(items, type(it) == "table" and it or { label = it }) end
	local inlineSearch = spec.inlineSearch == true
	local btn = make(inlineSearch and "Frame" or "TextButton", { Position = spec.pos or UDim2.new(), Size = spec.size or N(1, 0, 0, 38), BackgroundColor3 = "@inset", Parent = parent })
	corner(btn, 8) stroke(btn, "border")
	c.frame = btn
	local sw = make("Frame", { Position = O(12, 12), Size = O(14, 14), Visible = false, BackgroundColor3 = Color3.new(1, 1, 1), Parent = btn })
	corner(sw, 3)
	local current
	local searching = false
	local text
	if inlineSearch then
		text = make("TextBox", { Position = O(14, 0), Size = N(1, -48, 1, 0), BackgroundTransparency = 1, Font = F.med, TextSize = 12, TextColor3 = col("text"), PlaceholderColor3 = col("sub"), PlaceholderText = "Search tree types...", Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn })
	else
		text = lbl(btn, "", O(14, 0), N(1, -44, 1, 0), { Font = F.med, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd })
	end
	local function set(label, silent)
		current = label
		Hub.State[spec.id] = label
		text.Text = label
		searching = false
		local colr
		for _, it in ipairs(items) do if it.label == label then colr = it.color end end
		sw.Visible = colr ~= nil
		if colr then
			sw.BackgroundColor3 = colr
			text.Position = O(36, 0)
			text.Size = N(1, -68, 1, 0)
		else
			text.Position = O(14, 0)
			text.Size = N(1, -44, 1, 0)
		end
		if not silent then Hub:Emit(spec.id, label) Hub:Log(spec.label .. ": " .. label) end
	end
	c.set = set
	set(spec.default or items[1].label, true)
	if inlineSearch then
		local function chooseItem(it)
			if not it or it.unobtainable then return end
			closePopup()
			set(it.label)
		end
		local function findSearchMatch(query)
			query = string.lower((query or ""):match("^%s*(.-)%s*$"))
			if query == "" then return nil, 0 end
			local exact, first, count
			count = 0
			for _, it in ipairs(items) do
				if not it.unobtainable then
					local name = string.lower(it.label)
					if name == query then return it, 1 end
					if string.sub(name, 1, #query) == query then
						first = first or it
						count += 1
					end
				end
			end
			if count == 1 then return first, 1 end
			return nil, count
		end
		local arrow = make("TextButton", { Position = N(1, -36, 0, 0), Size = O(36, 38), BackgroundTransparency = 1, Text = "", Parent = btn })
		drawIcon(arrow, "down", "sub", 12, N(0.5, -6, 0.5, -6))
		arrow.Activated:Connect(function()
			if not tapAllowed(spec.id) then return end
			searching = false
			text.Text = current
			openPopup(btn, items, current, function(it) chooseItem(it) end, { searchable = false })
		end)
		text.Focused:Connect(function()
			searching = true
			text.Text = current
			text.CursorPosition = #text.Text + 1
			text.SelectionStart = 1
			openPopup(btn, items, current, function(it) chooseItem(it) end, { searchable = true, searchInput = text })
		end)
		text.FocusLost:Connect(function(enterPressed)
			if enterPressed and searching then
				local match, matchCount = findSearchMatch(text.Text)
				if match then
					chooseItem(match)
					searching = false
				elseif matchCount > 1 then
					toast("info", "Type a more specific tree name.")
				end
			end
			-- Do not clear the query on ordinary focus loss: tapping a result
			-- also removes TextBox focus, and clearing here would rebuild the
			-- list before the tapped result's Activated event can select it.
		end)
	else
		drawIcon(btn, "down", "sub", 12, N(1, -22, 0.5, -6))
		btn.Activated:Connect(function()
			if tapAllowed(spec.id) then openPopup(btn, items, current, function(it) set(it.label) end, { searchable = spec.searchable == true }) end
		end)
	end
	return btn
end

local function addInput(parent, spec)
	local c = register({ id = spec.id, type = "input", label = spec.label })
	local box = make("TextBox", { Position = spec.pos or UDim2.new(), Size = spec.size or N(1, 0, 0, 38), BackgroundColor3 = "@inset", Font = F.mono, TextSize = 12, ClearTextOnFocus = false, Text = spec.default or "", PlaceholderText = spec.placeholder or "", PlaceholderColor3 = "@dim", Parent = parent })
	corner(box, 8) pad(box, 12, 0, 12, 0)
	local st = stroke(box, "border")
	c.frame = box
	box.Focused:Connect(function() st.Color = col("primary") end)
	box.FocusLost:Connect(function(enter)
		st.Color = col("border")
		Hub.State[spec.id] = box.Text
		Hub:Emit(spec.id, box.Text, enter)
		if enter then Hub:Log(spec.label .. " updated") end
	end)
	c.set = function(v, silent) box.Text = tostring(v) Hub.State[spec.id] = box.Text if not silent then Hub:Emit(spec.id, box.Text, false) end end
	Hub.State[spec.id] = box.Text
	return box
end

local function addProgress(parent, pos, size, value)
	local bar = make("Frame", { Position = pos, Size = size, BackgroundColor3 = "@raised", Parent = parent })
	corner(bar, 4)
	local fill = make("Frame", { Size = N(value, 0, 1, 0), BackgroundColor3 = "@accent", Parent = bar })
	corner(fill, 4)
	return { set = function(v) tween(fill, { Size = N(math.clamp(v, 0, 1), 0, 1, 0) }, 0.2) end }
end

local function addExpandable(parent, id, title, bodyText)
	local c = register({ id = id, type = "expandable", label = title })
	local box = make("Frame", { Size = N(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = "@inset", Parent = parent })
	corner(box, 8) stroke(box, "border") vlist(box, 0)
	local head = make("TextButton", { Size = N(1, 0, 0, 40), BackgroundTransparency = 1, Parent = box })
	lbl(head, title, O(14, 0), N(1, -50, 1, 0), { Font = F.bold })
	local arrow = drawIcon(head, "chevron", "sub", 14, N(1, -26, 0.5, -7))
	local body = lbl(box, bodyText, UDim2.new(), N(1, 0, 0, 0), { TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y, TextColor3 = "@sub", TextYAlignment = Enum.TextYAlignment.Top, Visible = false })
	pad(body, 14, 0, 14, 12)
	local function set(open)
		Hub.Expanded[id] = open
		Hub.State[id] = open
		body.Visible = open
		arrow.Rotation = open and 90 or 0
	end
	c.set = function(v) set(v) end
	set(Hub.Expanded[id] or false)
	head.Activated:Connect(function() if tapAllowed(id) then set(not body.Visible) Hub:Emit(id, body.Visible) end end)
	return box
end

local function addListRow(parent, id, title, sub, right, onTap) -- registered tappable row
	local c = register({ id = id, type = "button", label = title })
	local b = make("TextButton", { Size = N(1, 0, 0, 48), BackgroundColor3 = "@inset", Parent = parent })
	corner(b, 8) stroke(b, "border")
	c.frame = b
	lbl(b, title, O(14, 6), N(1, -80, 0, 18), { Font = F.bold })
	lbl(b, sub or "", O(14, 25), N(1, -80, 0, 16), { TextColor3 = "@sub", TextSize = 11 })
	if right then
		if right == Icons.chevron then drawIcon(b, "chevron", "sub", 12, N(1, -22, 0.5, -6))
		else lbl(b, right, N(1, -14, 0, 0), N(0, 60, 1, 0), { AnchorPoint = V2(1, 0), TextColor3 = "@sub", TextXAlignment = Enum.TextXAlignment.Right, Font = F.bold, TextSize = 12 }) end
	end
	c.invoke = function()
		Hub:Emit(id)
		if onTap then onTap() end
	end
	b.Activated:Connect(function() if tapAllowed(id) then c.invoke() end end)
	return b
end

local function infoRow(parent, left, right, key)
	local r = make("Frame", { Size = N(1, 0, 0, 34), BackgroundColor3 = "@inset", Parent = parent })
	corner(r, 8) stroke(r, "border")
	lbl(r, left, O(14, 0), N(0.6, 0, 1, 0), { TextColor3 = "@sub" })
	lbl(r, right, N(1, -14, 0, 0), N(0.4, 0, 1, 0), { AnchorPoint = V2(1, 0), Font = F.mono, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = "@" .. (key or "text") })
	return r
end

---------------------------------------------------------------------
-- 7b. SHELL: header, navigation, content host
---------------------------------------------------------------------
local header = make("Frame", { Size = N(1, 0, 0, Layout.headerH), BackgroundTransparency = 1, Parent = shell })
local logoBox = make("Frame", { Position = O(12, 6), Size = O(32, 32), BackgroundColor3 = "@raised", Parent = header })
corner(logoBox, 8) stroke(logoBox, "border")
drawIcon(logoBox, "logo", "accent", 18, N(0.5, -9, 0.5, -9))
lbl(header, "Evian Hub", O(52, 0), O(70, 44), { Font = F.bold, TextSize = 12 })
lbl(header, "v" .. Hub.Version, O(116, 0), O(50, 44), { Font = F.mono, TextSize = 11, TextColor3 = "@sub" })
local headerDivider = make("Frame", { Position = O(166, 14), Size = O(1, 16), BackgroundColor3 = "@border", Parent = header })
local creatorLabel = lbl(header, "Created by " .. Hub.Creator, O(178, 0), O(160, 44), { TextColor3 = "@sub" })

local headerRight = make("Frame", { AnchorPoint = V2(1, 0), Position = N(1, -12, 0, 6), Size = O(0, 32), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = header })
hlist(headerRight, 8, Enum.HorizontalAlignment.Right)
local statusPill = make("Frame", { Size = O(118, 32), BackgroundColor3 = "@inset", Parent = headerRight })
corner(statusPill, 8) stroke(statusPill, "border")
local statusDot = drawIcon(statusPill, "dot", "ok", 7, O(13, 12))
local statusDotColour = "ok"
onTheme(function() setDrawIconColor(statusDot, col(statusDotColour)) end)
local statusText = lbl(statusPill, "Delta · 38ms", O(26, 0), N(1, -30, 1, 0), { Font = F.mono, TextSize = 12 })
function Hub:SetStatus(env, ping, ok)
	statusText.Text = env .. (ping and (" · " .. ping .. "ms") or "")
	statusDotColour = ok == false and "danger" or "ok"
	setDrawIconColor(statusDot, col(statusDotColour))
end
local function headerButton(iconKind, name, onTap)
	local b = make("TextButton", { Name = name, Text = "", Size = O(32, 32), BackgroundColor3 = "@inset", Parent = headerRight })
	corner(b, 8) stroke(b, "border")
	drawIcon(b, iconKind, "sub", 16, N(0.5, -8, 0.5, -8))
	b.Activated:Connect(function() if tapAllowed("hdr_" .. name) then onTap(b) end end)
	return b
end

local navScroll = make("ScrollingFrame", { Position = O(Layout.contentX, Layout.navY), Size = O(Layout.contentW, Layout.navH), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, Parent = shell })
hlist(navScroll, 4, Enum.HorizontalAlignment.Left)
make("Frame", { Position = O(0, 86), Size = N(1, 0, 0, 1), BackgroundColor3 = "@border", Parent = shell })
local content = make("Frame", { Position = O(Layout.contentX, Layout.contentY), Size = O(Layout.contentW, Layout.contentH), BackgroundTransparency = 1, ClipsDescendants = true, Parent = shell })

local tabs = {}
local function paintTabs()
	for name, t in pairs(tabs) do
		local active = name == Hub.CurrentPage
		t.btn.BackgroundTransparency = active and 0 or 1
		t.btn.BackgroundColor3 = col("raised")
		t.label.TextColor3 = active and col("text") or col("sub")
		t.label.Font = active and F.bold or F.med
		t.stroke.Transparency = active and 0 or 1
		t.stroke.Color = col("border")
		setDrawIconColor(t.icon, active and col("text") or col("sub"))
	end
end
for _, name in ipairs(PAGE_NAMES) do
	local textWidth = math.ceil(TextService:GetTextSize(name, 14, F.bold, Vector2.new(300, 32)).X)
	local b = make("TextButton", { Name = "Tab_" .. name, Text = "", TextXAlignment = Enum.TextXAlignment.Center, Size = O(46 + textWidth, 32), BackgroundColor3 = "@raised", Parent = navScroll })
	corner(b, 7)
	local st = stroke(b, "border")
	local ic = drawIcon(b, Icons[name], "sub", 15, O(10, 9))
	local tabLabel = lbl(b, name, O(34, 0), O(textWidth + 2, 32), { Font = F.med, TextSize = 13, TextColor3 = "@sub", TextXAlignment = Enum.TextXAlignment.Left })
	tabs[name] = { btn = b, stroke = st, icon = ic, label = tabLabel, fullWidth = 46 + textWidth }
	b.Activated:Connect(function() if tapAllowed("nav_" .. name) then navigate(name) end end)
end
onTheme(paintTabs)

function setCompact(on)
	Hub.Settings.compact = on
	for name, t in pairs(tabs) do
		t.label.Visible = not on
		t.btn.Size = O(on and 34 or t.fullWidth, 32)
		t.icon.Position = on and N(0.5, -7.5, 0.5, -7.5) or O(10, 9)
	end
	creatorLabel.Visible = not on
	headerDivider.Visible = not on
	statusText.Visible = not on
	statusPill.Size = on and O(34, 32) or O(118, 32)
	for _, name in ipairs(PAGE_NAMES) do
		local t = tabs[name]
		t.btn.Size = O(on and 34 or t.fullWidth, 32)
	end
end

local function newPage(name)
	local s = make("ScrollingFrame", { Name = "Page_" .. name, Size = UDim2.fromScale(1, 1), CanvasSize = name == "Utilities" and UDim2.new() or O(0, Layout.contentH), AutomaticCanvasSize = name == "Utilities" and Enum.AutomaticSize.Y or Enum.AutomaticSize.None, ScrollBarThickness = 2, Visible = false, Parent = content })
	s.Changed:Connect(function(p) if p == "CanvasPosition" then Hub.lastMove = os.clock() end end)
	Pages[name] = { scroll = s }
	currentCategory, currentSub = name, nil
	return s
end

function navigate(name)
	if Hub.CurrentPage == name or not Pages[name] then return end
	local old = Pages[Hub.CurrentPage]
	if old then
		Hub.Scroll[Hub.CurrentPage] = old.scroll.CanvasPosition.Y
		old.scroll.Visible = false
	end
	local pg = Pages[name].scroll
	pg.Visible = true
	pg.CanvasPosition = V2(0, Hub.Scroll[name] or 0)
	pg.Position = O(0, 8)
	tween(pg, { Position = O(0, 0) }, 0.18)
	Hub.CurrentPage = name
	paintTabs()
	Hub:Emit("navigation_changed", name)
end

---------------------------------------------------------------------
-- 8. PAGES
---------------------------------------------------------------------
local homeRefs = {}

local function buildPlayer()
	local pg = newPage("Player")
	local _, lb = card(pg, O(0, 0), O(471, 414), "Movement & Locomotion", "DIRECT ENTRY ENABLED")
	vlist(lb, 10)
	addSlider(lb, { id = "player_walkspeed", label = "Walkspeed", icon = Icons.walk, min = 16, max = 250, default = 16, unit = "st/s" })
	addSlider(lb, { id = "player_fly_speed", label = "Fly speed", icon = Icons.plane, min = 10, max = 300, default = 85, unit = "st/s" })
	addSlider(lb, { id = "player_jump_height", label = "Jump power", icon = Icons.up, min = 50, max = 250, default = 50, unit = "jp" })
	local _, rb = card(pg, O(483, 0), O(333, 200), "Character & Physics")
	vlist(rb, 8)
	addToggle(rb, { id = "player_infinite_jump", label = "Infinite jump", default = false })
	addToggle(rb, { id = "player_disable_sits", label = "Disable sits", default = false })
	addToggle(rb, { id = "player_hard_dragger", label = "Hard Dragger", desc = "High-torque log & plank grip", default = false })
	local _, bb = card(pg, O(483, 212), O(333, 202), "BTools", "Client Tools")
	lbl(bb, "Adds local Delete and Undo tools to your hotbar. Deleted parts can be restored with Undo.", O(0, 10), N(1, 0, 0, 40), { TextColor3 = "@sub", TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	addButton(bb, { id = "player_btools", label = "Give BTools", icon = Icons.tools, style = "primary", pos = N(0, 0, 1, -42), size = N(1, 0, 0, 42) })
end

local function buildVisuals()
	local pg = newPage("Visuals")
	local _, lb = card(pg, O(0, 0), O(402, 414), "Lighting & Atmosphere", "RENDERING")
	vlist(lb, 8)
	addGroupSegmented(lb, { id = "visuals_day_night", label = "Always day / night", options = { "Default", "Always day", "Always night" }, default = "Always day" })
	addToggle(lb, { id = "visuals_remove_fog", label = "Remove fog", desc = "Clears atmospheric haze across all biomes", default = false })
	addToggle(lb, { id = "visuals_shadows", label = "Shadows", desc = "Toggle global terrain and tree shadows", default = false })
	local _, rb = card(pg, O(414, 0), O(402, 414), "World & Terrain Visibility", "ENVIRONMENT")
	vlist(rb, 8)
	addToggle(rb, { id = "visuals_bridge_visibility", label = "Bridge visibility", desc = "Show or hide drawbridge structure", default = false })
	addToggle(rb, { id = "visuals_remove_boulders", label = "Remove boulders", desc = "Clears volcano and safari rock obstacles", default = false })
	addGroupSegmented(rb, { id = "visuals_water_mode", label = "Walk / remove water", options = { "Normal", "Walk water", "Remove" }, default = "Normal" })
	addToggle(rb, { id = "visuals_long_wire", label = "Long wire", default = false })
end
local function buildWood()
	local pg = newPage("Wood")
	local _, ta = card(pg, O(0, 0), O(332, 202), "Tree Acquisition", "PRIMARY")
	lbl(ta, "Tree type", O(0, 0), N(1, 0, 0, 16), { Font = F.bold, TextSize = 11 })
	addDropdown(ta, { id = "wood_tree_type", label = "Tree type", pos = O(0, 20), size = N(1, 0, 0, 38), default = "Phantom", inlineSearch = true,
		items = { "Oak", "Birch", "Cherry", "Elm", "Walnut", "Koa", "Fir", "Pine", "Palm", "Volcano", "Snowglow", "Gold", "Zombie", "Cavecrawler", "Frost", "Phantom", "Blue Spruce", "Spooky", "Sinister", { label = "Pink", unobtainable = true } } })
	addSlider(ta, { id = "wood_amount", label = "Amount", compact = true, min = 1, max = 100, default = 1, pos = O(0, 66), size = N(1, 0, 0, 46) })
	addButton(ta, { id = "wood_get_tree", label = "Get tree", icon = Icons.Wood, style = "primary", pos = N(0, 0, 1, -42), size = N(1, 0, 0, 42) })
	local _, wl = card(pg, O(0, 214), O(332, 200), "World & LoneCave")
	lbl(wl, "Bridge and camera shortcuts for the LoneCave area.", O(0, 4), N(1, 0, 0, 30), { TextColor3 = "@sub", TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	addToggleButton(wl, { id = "wood_lower_bridge", label = "Lower bridge", icon = "bridge", pos = N(0, 0, 1, -38), size = N(0.5, -4, 0, 38) })
	addButton(wl, { id = "wood_view_lonecave", label = "View LoneCave", icon = Icons.eye, pos = N(0.5, 4, 1, -38), size = N(0.5, -4, 0, 38) })
	local _, mc = card(pg, O(344, 0), O(472, 202), "Milling & Cutting Controls", "TOOLS")
	local hw = N(0.5, -4, 0, 40)
	addToggle(mc, { id = "wood_auto_sawmill", label = "Auto sawmill", default = false, pos = O(0, 0), size = hw })
	addToggle(mc, { id = "wood_click_sell", label = "Click sell", default = false, pos = N(0.5, 4, 0, 0), size = hw })
	addToggle(mc, { id = "wood_plank_lasso", label = "Plank lasso", default = false, pos = O(0, 48), size = hw })
	addToggleButton(mc, { id = "wood_cutter_1x1", label = "1x1 cutter", icon = "cut", pos = N(0.5, 4, 0, 48), size = hw })
	addButton(mc, { id = "wood_dismember_tree", label = "Dismember tree", icon = "dismember", pos = O(0, 96), size = hw })
	addButton(mc, { id = "wood_mill_nearby_logs", label = "Mill nearby logs", icon = "settings", pos = N(0.5, 4, 0, 96), size = hw })
	local _, bulk = card(pg, O(344, 214), O(472, 200), "Bulk Log & Plank Actions", "HIGH IMPACT", "warn")
	lbl(bulk, "These actions affect every log or plank on your plot. Risky actions ask for confirmation.", O(0, 4), N(1, 0, 0, 34), { TextColor3 = "@sub", TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	local tw = N(1 / 2, -6, 0, 40)
	addButton(bulk, { id = "wood_sell_selected_planks", label = "Sell selected planks", pos = N(0, 0, 1, -40), size = tw, textSize = 11 })
	addButton(bulk, { id = "wood_sell_all_logs", label = "Sell all logs", style = "danger", pos = N(1 / 2, 3, 1, -40), size = tw,
		confirm = { title = "Confirm Sell All Logs?", body = "This will immediately transport and sell every unmilled log on your plot. This action cannot be undone.", label = "Sell all logs" } })
end

local buildProgress
local function buildBuilding()
	local pg = newPage("Building")
	local _, setup = card(pg, O(0, 0), O(401, 414), "Plot & Blueprint Setup", "TARGETS")
	lbl(setup, "Choose whose plot and wood to use, then name the blueprint file.", O(0, 0), N(1, 0, 0, 30), { TextColor3 = "@sub", TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	lbl(setup, "Property owner", O(0, 40), N(1, 0, 0, 16), { Font = F.bold, TextSize = 11 })
	addDropdown(setup, { id = "building_property_owner", label = "Property owner", pos = O(0, 58), size = N(1, 0, 0, 38), items = { "Mystic_Dev (Local Plot)", "Player_One (Plot 2)", "Player_Two (Plot 3)" } })
	lbl(setup, "Wood owner", O(0, 106), N(1, 0, 0, 16), { Font = F.bold, TextSize = 11 })
	addDropdown(setup, { id = "building_wood_owner", label = "Wood owner", pos = O(0, 124), size = N(1, 0, 0, 38), items = { "Mystic_Dev (My Planks)", "Player_One (Planks)", "Player_Two (Planks)" } })
	lbl(setup, "File name", O(0, 172), N(1, 0, 0, 16), { Font = F.bold, TextSize = 11 })
	addInput(setup, { id = "building_file_name", label = "File name", pos = O(0, 190), size = N(1, 0, 0, 38), default = "Titanium_Sawmill_v2", placeholder = "Blueprint name" })
	make("Frame", { Position = N(0, 0, 1, -34), Size = N(1, 0, 0, 1), BackgroundColor3 = "@border", Parent = setup })
	drawIcon(setup, "info", "sub", 13, N(0, 0, 1, -23))
	lbl(setup, "Files are stored in your Delta workspace folder.", N(0, 20, 1, -28), N(1, -20, 0, 22), { TextColor3 = "@sub", TextSize = 11 })
	local _, ops = card(pg, O(413, 0), O(403, 140), "Base Operations", "REQUIRES CONFIRMATION", "warn")
	addButton(ops, { id = "building_save_base", label = "Save base", icon = Icons.save, pos = O(0, 0), size = N(0.5, -4, 0, 38) })
	addButton(ops, { id = "building_load_preview", label = "Load preview", icon = Icons.eye, pos = N(0.5, 4, 0, 0), size = N(0.5, -4, 0, 38) })
	addButton(ops, { id = "building_build_base", label = "Build base", icon = Icons.tools, style = "primary", pos = O(0, 46), size = N(1, 0, 0, 40),
		confirm = { title = "Build base?", body = "This starts placing the selected blueprint on your plot. You can abort while it runs.", label = "Build base", danger = false } })
	local _, prog = card(pg, O(413, 152), O(403, 262), nil)
	drawIcon(prog, "hourglass", "text", 14, O(14, 14))
	lbl(prog, "Build Progress", O(34, 12), N(0.6, -20, 0, 18), { Font = F.bold, TextSize = 13 })
	local pct = lbl(prog, "", N(1, -14, 0, 12), O(140, 18), { AnchorPoint = V2(1, 0), Font = F.mono, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = "@sub" })
	local bar = addProgress(prog, O(0, 90), N(1, 0, 0, 8), 0.64)
	local status = lbl(prog, "", N(0, 0, 1, -32), N(1, -90, 0, 18), { TextColor3 = "@sub", TextSize = 11 })
	addButton(prog, { id = "building_abort", label = "Abort", style = "danger", pos = N(1, -66, 1, -34), size = O(66, 34), textSize = 11,
		confirm = { title = "Abort build?", body = "Placement stops immediately. Parts already placed remain on your plot.", label = "Abort build" } })
	function buildProgress(done, total, text)
		pct.Text = math.floor(done / total * 100) .. "% · " .. done .. "/" .. total
		bar.set(done / total)
		status.Text = text or ""
	end
	buildProgress(142, 220, "Placing blueprints: Conveyor_Ramp_04")
end
function Hub:SetBuildProgress(done, total, text) if buildProgress then buildProgress(done, total, text) end end

local function buildVehicles()
	local pg = newPage("Vehicles")
	local _, dh = card(pg, O(0, 0), O(471, 414), "Driving & Handling", "UTILITY TRUCK", "ok")
	addSlider(dh, { id = "vehicles_speed", label = "Vehicle speed", min = 20, max = 300, default = 120, unit = "spd", pos = O(0, 0), size = N(1, 0, 0, 70) })
	local flip = make("Frame", { Position = N(0, 0, 1, -64), Size = N(1, 0, 0, 64), BackgroundColor3 = "@inset", Parent = dh })
	corner(flip, 8) stroke(flip, "border")
	lbl(flip, "Flip car", O(14, 10), N(1, -130, 0, 18), { Font = F.bold, TextSize = 13 })
	lbl(flip, "Uprights overturned truck or trailer immediately", O(14, 32), N(1, -130, 0, 18), { TextColor3 = "@sub", TextSize = 11 })
	addButton(flip, { id = "vehicles_flip_car", label = "Flip car", icon = Icons.flip, pos = N(1, -112, 0.5, -20), size = O(100, 40) })
	local _, sp = card(pg, O(483, 0), O(333, 414), "Vehicle Spawner", "SPAWN")
	lbl(sp, "Colour", O(0, 0), N(1, 0, 0, 16), { Font = F.bold, TextSize = 11 })
	addDropdown(sp, { id = "vehicles_colour", label = "Colour", pos = O(0, 20), size = N(1, 0, 0, 38), default = "Titanium Silver", items = {
		{ label = "Titanium Silver", color = Color3.fromHex("#B6BDC8") }, { label = "Obsidian", color = Color3.fromHex("#1A1C1F") }, { label = "Crimson", color = Color3.fromHex("#B91C1C") },
		{ label = "Cobalt", color = Color3.fromHex("#2F5FB3") }, { label = "Forest", color = Color3.fromHex("#2E7D4F") }, { label = "Amber", color = Color3.fromHex("#E0A526") } } })
	addButton(sp, { id = "vehicles_start_spawn", label = "Start spawn", icon = Icons.cart, style = "primary", pos = N(0, 0, 1, -42), size = N(1, 0, 0, 42) })
end

local function buildAutomation()
	local pg = newPage("Automation")
	local head = card(pg, O(0, 0), O(816, 62), "Automation Control Centre", "2 MODULES", "ok")
	lbl(head, "Session persistence and startup execution controls for Delta.", O(14, 32), N(1, -28, 0, 18), { TextColor3 = "@sub" })
	addToggle(pg, { id = "automation_auto_rejoin", label = "Auto rejoin", icon = "reset", variant = "card", default = true, desc = "Automatically reconnects to the current Lumber Tycoon 2 server if disconnected or kicked.", pos = O(0, 74), size = O(402, 96) })
	addToggle(pg, { id = "automation_auto_execute", label = "Auto execute", icon = Icons.terminal, variant = "card", default = false, desc = "Queues Evian Hub to launch automatically upon teleport or server rejoin in Delta.", pos = O(414, 74), size = O(402, 96) })
	local slot = make("Frame", { Position = O(0, 182), Size = O(816, 232), BackgroundTransparency = 1, Parent = pg })	corner(slot, 10) stroke(slot, "border", 1, 0.3)
	drawIcon(slot, "add", "sub", 14, N(0, 14, 0.5, -7))
	lbl(slot, "Modular slot reserved for upcoming automation routines.", O(36, 0), N(1, -48, 1, 0), { TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = "@sub" })
end


-- Embedded Developer Console component (standalone test harness intentionally excluded).
local DeveloperConsole = {}
do
	local TextService = game:GetService("TextService")
	DeveloperConsole.__index = DeveloperConsole
	
	-- ───────────────────────── Theme ─────────────────────────
	local rgb = Color3.fromRGB
	local C = {
		card = rgb(20, 21, 25), log = rgb(13, 14, 17), field = rgb(24, 25, 30),
		btn = rgb(30, 32, 38), stroke = rgb(44, 46, 54), divider = rgb(36, 38, 44),
		text = rgb(236, 238, 242), muted = rgb(150, 155, 166), dim = rgb(92, 97, 108),
		status = rgb(110, 160, 170), rowError = rgb(44, 17, 20), details = rgb(17, 18, 21),
		amber = rgb(255, 165, 0), red = rgb(236, 64, 64), green = rgb(64, 218, 124),
	}
	
	local LEVELS = {
		INFO    = { bg = rgb(20, 48, 80),  fg = rgb(86, 176, 255) },
		SUCCESS = { bg = rgb(14, 56, 34),  fg = rgb(64, 218, 124) },
		WARNING = { bg = rgb(72, 50, 10),  fg = rgb(246, 176, 36) },
		ERROR   = { bg = rgb(236, 64, 64), fg = rgb(255, 255, 255) },
		DEBUG   = { bg = rgb(48, 32, 84),  fg = rgb(176, 138, 255) },
	}
	local FILTERS = { "ALL", "INFO", "SUCCESS", "WARNING", "ERROR", "DEBUG" }
	
	-- Semantic icon identifiers; visible icons are drawn from Roblox GUI shapes.
	DeveloperConsole.Icons = {
		terminal = "terminal", pause = "pause", play = "play", down = "down", copy = "copy",
		trash = "trash", close = "close", search = "search", expand = "expand", collapse = "collapse", info = "info",
	}
	
	local CHIP = {
		off     = { bg = rgb(24, 25, 30), fg = rgb(150, 155, 166), stroke = rgb(44, 46, 54) },
		total   = { bg = rgb(26, 28, 33), fg = rgb(240, 242, 246), stroke = rgb(60, 63, 72) },
		errors  = { bg = rgb(48, 18, 22), fg = rgb(255, 100, 100), stroke = rgb(130, 40, 48) },
		warnings= { bg = rgb(50, 36, 10), fg = rgb(250, 180, 50),  stroke = rgb(140, 100, 20) },
		success = { bg = rgb(12, 44, 26), fg = rgb(70, 225, 130),  stroke = rgb(30, 110, 60) },
	}
	
	local BTN = {
		neutral  = { bg = C.btn,           fg = C.text,         stroke = C.stroke },
		disabled = { bg = rgb(22, 23, 27), fg = C.dim,          stroke = rgb(36, 38, 44) },
		amber    = { bg = C.amber,         fg = rgb(28, 18, 0), stroke = C.amber },
		danger   = { bg = C.red,           fg = rgb(255, 255, 255), stroke = C.red },
		active   = { bg = rgb(52, 56, 66), fg = C.text,         stroke = rgb(74, 78, 90) },
		inactive = { bg = C.btn,           fg = C.muted,        stroke = C.stroke },
	}
	
	-- ───────────────────────── Helpers ─────────────────────────
	local function new(class, props, kids)
		local inst = Instance.new(class)
		local parent = props.Parent
		props.Parent = nil
		for k, v in pairs(props) do inst[k] = v end
		for _, k in ipairs(kids or {}) do k.Parent = inst end	inst.Parent = parent
		return inst
	end
	
	local function round(parent, r) return new("UICorner", { CornerRadius = UDim.new(0, r), Parent = parent }) end
	local function stroke(parent, color) return new("UIStroke", { Color = color or C.stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent }) end
	local function pad(parent, l, t, r, b)
		-- Reuse an existing UIPadding instead of stacking multiple padding objects.
		-- Stacked padding was pushing button text into the icon area on some layouts.
		local existing = parent:FindFirstChildOfClass("UIPadding")
		if existing then
			existing.PaddingLeft = UDim.new(0, l)
			existing.PaddingTop = UDim.new(0, t)
			existing.PaddingRight = UDim.new(0, r)
			existing.PaddingBottom = UDim.new(0, b)
			return existing
		end
		return new("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b), Parent = parent })
	end
	local function list(parent, dir, gap, hAlign, vAlign)
		return new("UIListLayout", {
			FillDirection = dir or Enum.FillDirection.Vertical, Padding = UDim.new(0, gap or 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Left,
			VerticalAlignment = vAlign or Enum.VerticalAlignment.Top, Parent = parent,
		})
	end
	local function label(props)
		local p = { BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text,
			TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, Text = "" }
		for k, v in pairs(props) do if k == "TextSize" and type(v) == "number" then p[k] = v + 1 else p[k] = v end end
		return new("TextLabel", p)
	end
	
	local function styleButton(btn, name)
		local s = BTN[name]
		btn.BackgroundColor3, btn.TextColor3 = s.bg, s.fg
		btn:FindFirstChildOfClass("UIStroke").Color = s.stroke
		local actionText = btn:FindFirstChild("ActionText")
		if actionText then actionText.TextColor3 = s.fg end
	end
	
	local function button(parent, text, size)
		local b = new("TextButton", {
			Parent = parent, AutoButtonColor = false, Text = text, RichText = true, Font = Enum.Font.GothamMedium,
			TextSize = 12, BackgroundColor3 = C.btn, BorderSizePixel = 0,
			Size = size or UDim2.new(0, 0, 0, 26), AutomaticSize = size and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
		})
		round(b, 6); stroke(b); if not size then pad(b, 10, 0, 10, 0) end
		return b
	end
	
	
	-- Draw icons with Roblox GUI shapes: no text glyphs, external images, or asset IDs.
	local function makeIcon(parent, kind, color, size, x)
		size, color = size or 14, color or C.muted
		local holder = new("Frame", { Name = "DrawnIcon", Parent = parent, BackgroundTransparency = 1,
			BorderSizePixel = 0, Size = UDim2.new(0, size, 0, size),
			Position = UDim2.new(0, x or 0, 0.5, -size / 2), Active = false, Selectable = false,
			ZIndex = (parent:IsA("GuiObject") and parent.ZIndex or 1) + 1 })
		local z, scale = holder.ZIndex, size / 16
		local function p(v) return math.max(1, math.floor(v * scale + 0.5)) end
		local function L(px, py, w, h, rotation)
			return new("Frame", { Parent = holder, Position = UDim2.new(0, p(px), 0, p(py)),
				Size = UDim2.new(0, p(w), 0, p(h)), BackgroundColor3 = color, BorderSizePixel = 0,
				Rotation = rotation or 0, Active = false, Selectable = false, ZIndex = z })
		end
		local function O(px, py, w, h, radius)
			local f = new("Frame", { Parent = holder, Position = UDim2.new(0, p(px), 0, p(py)),
				Size = UDim2.new(0, p(w), 0, p(h)), BackgroundTransparency = 1, BorderSizePixel = 0,
				Active = false, Selectable = false, ZIndex = z })
			round(f, p(radius or 2)); local st = stroke(f, color); st.Thickness = 1.4
			return f
		end
		if kind == "terminal" then
			L(2,4,7,1.7,38); L(2,10,7,1.7,-38); L(9,13,5,1.7,0)
		elseif kind == "search" then
			O(1,1,10,10,6); L(10,10,6,1.8,45)
		elseif kind == "close" then
			L(3,7,11,1.8,45); L(3,7,11,1.8,-45)
		elseif kind == "pause" then
			L(4,3,3,10,0); L(10,3,3,10,0)
		elseif kind == "play" then
			L(5,3,2,10,0); L(6,3,8,2,32); L(6,11,8,2,-32)
		elseif kind == "down" then
			L(7,2,2,8,0); L(3,8,7,2,45); L(7,8,7,2,-45)
		elseif kind == "expand" or kind == "collapse" then
			local r = kind == "expand" and 45 or -45
			L(2,6,8,2,r); L(7,6,8,2,-r)
		elseif kind == "copy" then
			O(2,1,9,11,2); O(5,4,9,11,2)
		elseif kind == "trash" then
			O(4,5,9,10,2); L(2,3,13,1.8,0); L(6,1,5,1.8,0)
			L(7,7,1.3,6,0); L(10,7,1.3,6,0)
		elseif kind == "info" then
			O(1,1,14,14,8); L(7,6,2,5,0); L(7,3,2,1.8,0)
		end
		return holder
	end
	
	local function setIconColor(icon, color)
		if not icon then return end
		for _, child in ipairs(icon:GetDescendants()) do
			if child:IsA("Frame") and child.BackgroundTransparency < 1 then
				child.BackgroundColor3 = color
			elseif child:IsA("UIStroke") then
				child.Color = color
			end
		end
	end
	
	local function stamp()
		local now = DateTime.now()
		local ms = now.UnixTimestampMillis % 1000
		local t = string.format("%s.%03d", now:FormatLocalTime("HH:mm:ss", "en-us"), ms)
		return t, now:FormatLocalTime("YYYY-MM-DD", "en-us") .. " " .. t
	end
	
	local function equalize(a, b)
		local ca = new("UISizeConstraint", { Parent = a })
		local cb = new("UISizeConstraint", { Parent = b })
		local function sync()
			local m = math.max(a.AbsoluteSize.Y, b.AbsoluteSize.Y)
			if ca.MinSize.Y ~= m then ca.MinSize = Vector2.new(0, m) end
			if cb.MinSize.Y ~= m then cb.MinSize = Vector2.new(0, m) end
		end
		a:GetPropertyChangedSignal("AbsoluteSize"):Connect(sync)
		b:GetPropertyChangedSignal("AbsoluteSize"):Connect(sync)
	end
	
	local function entryText(e, withDetails)
		local s = string.format("[%s] [%s] [%s] %s", e.time, e.level, e.source, e.message)
		if withDetails then
			local d = e.details
			if d.technical then s ..= "\n  Technical: " .. d.technical end
			if d.stack and #d.stack > 0 then s ..= "\n  Stack:\n    " .. table.concat(d.stack, "\n    ") end
		end
		return s
	end
	
	-- ───────────────────────── Constructor ─────────────────────────
	function DeveloperConsole.new(parent, options)
		options = options or {}
		local self = setmetatable({}, DeveloperConsole)
		self.entries, self.queue, self.expanded, self.conns = {}, {}, {}, {}
		self.filter, self.search = "ALL", ""
		self.paused, self.confirming = false, false
		self.autoScroll = options.AutoScroll ~= false
		self.maxEntries = options.MaxEntries or 300
		self.newestFirst = options.NewestFirst == true
		self.onCopy = options.OnCopy
		self.nextId = 1
		self:_build(parent, options)
		if options.SampleData ~= false then self:LoadSampleData() end
		self:_refresh()
		return self
	end
	
	-- ───────────────────────── Build static UI ─────────────────────────
	function DeveloperConsole:_build(parent, o)
		local root = new("Frame", {
			Name = "DeveloperConsole", Parent = parent, BackgroundColor3 = C.card, BorderSizePixel = 0,
			Size = o.Size or UDim2.new(1, 0, 0, 330), Position = o.Position or UDim2.new(0, 0, 0, 0),
			LayoutOrder = o.LayoutOrder or 0, ClipsDescendants = true,
		})
		round(root, 10); stroke(root, rgb(40, 42, 50))
		self.Root = root
	
		-- Header (left)
		local left = new("Frame", { Parent = root, BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 12),
			Size = UDim2.new(0, 0, 0, 26), AutomaticSize = Enum.AutomaticSize.X })
		list(left, Enum.FillDirection.Horizontal, 8, nil, Enum.VerticalAlignment.Center)
		local icon = new("Frame", { Parent = left, BackgroundColor3 = C.btn, Size = UDim2.new(0, 26, 0, 26), LayoutOrder = 1 })
		round(icon, 6); stroke(icon)
		makeIcon(icon, "terminal", C.muted, 15, 5)
		label({ Parent = left, LayoutOrder = 2, Text = "Developer Console", Font = Enum.Font.GothamBold, TextSize = 14,
			Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X })
		local badge = new("Frame", { Parent = left, LayoutOrder = 3, Size = UDim2.new(0, 0, 0, 18),
			AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = rgb(14, 50, 30) })
		round(badge, 4)	self.badge = badge
		self.badgeStroke = stroke(badge, rgb(24, 90, 50))
		self.badgeDot = new("Frame", { Parent = badge, Size = UDim2.new(0, 5, 0, 5), Position = UDim2.new(0, 7, 0.5, -2),
			BackgroundColor3 = C.green }); round(self.badgeDot, 3)
		self.badgePauseIcon = makeIcon(badge, "pause", C.amber, 11, 6)
		self.badgePauseIcon.Visible = false
		self.badgeText = label({ Parent = badge, Font = Enum.Font.GothamBold, TextSize = 10, Text = "LIVE",
			TextColor3 = C.green, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X })
		self.badgePad = pad(self.badgeText, 16, 0, 8, 0)
	
		-- Stat chips (right)
		local chips = new("Frame", { Parent = root, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 13),
			Size = UDim2.new(0, 0, 0, 24), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1 })
		list(chips, Enum.FillDirection.Horizontal, 6)
		self.chips = {}
		for i, name in ipairs({ "Total", "Errors", "Warnings", "Success" }) do
			local ch = label({ Parent = chips, LayoutOrder = i, RichText = true, Font = Enum.Font.RobotoMono, TextSize = 11,
				BackgroundTransparency = 0, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
				TextXAlignment = Enum.TextXAlignment.Center })
			round(ch, 5); pad(ch, 9, 0, 9, 0); stroke(ch)
			self.chips[name] = ch
		end
	
		-- Filter buttons
		local filters = new("Frame", { Parent = root, Position = UDim2.new(0, 12, 0, 46), Size = UDim2.new(0, 0, 0, 26),
			AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1 })
		list(filters, Enum.FillDirection.Horizontal, 6)
		self.filterBtns = {}
		for i, name in ipairs(FILTERS) do
			local b = button(filters, name); b.LayoutOrder = i; b.Font = Enum.Font.GothamMedium; b.TextSize = 12
			b.RichText = false
			self.filterBtns[name] = b
			b.Activated:Connect(function() self:SetFilter(name) end)
		end
	
		-- Search
		local sbox = new("Frame", { Parent = root, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 45),
			Size = UDim2.new(0.32, 0, 0, 28), BackgroundColor3 = C.field })
		round(sbox, 6); stroke(sbox)
		new("UISizeConstraint", { Parent = sbox, MinSize = Vector2.new(150, 28), MaxSize = Vector2.new(260, 28) })
		local tb = new("TextBox", { Parent = sbox, BackgroundTransparency = 1, Position = UDim2.new(0, 28, 0, 0),
			Size = UDim2.new(1, -52, 1, 0), Text = "", PlaceholderText = "Search logs, features, errors…",
			PlaceholderColor3 = C.muted, TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd })
		local sclear = new("TextButton", { Parent = sbox, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.new(0, 20, 0, 20), Text = "", TextColor3 = C.muted,
			Font = Enum.Font.GothamMedium, TextSize = 11, Visible = false })
		self.searchBox, self.searchClear = tb, sclear
		tb:GetPropertyChangedSignal("Text"):Connect(function()
			self.search = tb.Text; sclear.Visible = tb.Text ~= ""; self:_refresh(false)
		end)
		sclear.Activated:Connect(function() tb.Text = "" end)
	
		-- Divider
		new("Frame", { Parent = root, Position = UDim2.new(0, 0, 0, 82), Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = C.divider, BorderSizePixel = 0 })
	
		-- Status + action buttons
		self.statusLabel = label({ Parent = root, Position = UDim2.new(0, 12, 0, 87), Size = UDim2.new(0.42, 0, 0, 26),
			Font = Enum.Font.RobotoMono, TextSize = 11, TextColor3 = C.status, TextTruncate = Enum.TextTruncate.AtEnd })
		local actions = new("Frame", { Parent = root, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 87),
			Size = UDim2.new(0, 0, 0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1 })
		list(actions, Enum.FillDirection.Horizontal, 8)
		-- Fixed-size buttons use separate labels; UIPadding does not offset button text reliably.
		self.pauseBtn = button(actions, "", UDim2.new(0, 72, 0, 26)); self.pauseBtn.LayoutOrder = 1
		self.pauseBtn.Text = ""
		self.pauseText = label({ Parent = self.pauseBtn, Name = "ActionText", Position = UDim2.new(0, 27, 0, 0),
			Size = UDim2.new(1, -32, 1, 0), Text = "Pause", Font = Enum.Font.GothamMedium, TextSize = 11 })
		self.pauseIcon = makeIcon(self.pauseBtn, "pause", C.text, 13, 8)
		self.resumeIcon = makeIcon(self.pauseBtn, "play", rgb(28, 18, 0), 13, 8); self.resumeIcon.Visible = false
	
		self.autoBtn = button(actions, "", UDim2.new(0, 108, 0, 26)); self.autoBtn.LayoutOrder = 2
		self.autoBtn.Text = ""
		self.autoIcon = makeIcon(self.autoBtn, "down", C.muted, 13, 25)
		self.autoText = label({ Parent = self.autoBtn, Name = "ActionText", Position = UDim2.new(0, 44, 0, 0),
			Size = UDim2.new(1, -48, 1, 0), Text = "Auto-scroll", Font = Enum.Font.GothamMedium, TextSize = 11 })
	
		local dot = new("Frame", { Parent = self.autoBtn, Size = UDim2.new(0, 6, 0, 6),
			Position = UDim2.new(0, 8, 0.5, -3), BackgroundColor3 = C.green }); round(dot, 3)
		self.autoDot = dot
	
		self.copyBtn = button(actions, "", UDim2.new(0, 88, 0, 26)); self.copyBtn.LayoutOrder = 3
		self.copyBtn.Text = ""
		self.copyText = label({ Parent = self.copyBtn, Name = "ActionText", Position = UDim2.new(0, 27, 0, 0),
			Size = UDim2.new(1, -32, 1, 0), Text = "Copy Logs", Font = Enum.Font.GothamMedium, TextSize = 11 })
		self.copyIcon = makeIcon(self.copyBtn, "copy", C.text, 13, 8)
	
		self.clearBtn = button(actions, "", UDim2.new(0, 66, 0, 26)); self.clearBtn.LayoutOrder = 4
		self.clearBtn.Text = ""
		self.clearText = label({ Parent = self.clearBtn, Name = "ActionText", Position = UDim2.new(0, 27, 0, 0),
			Size = UDim2.new(1, -31, 1, 0), Text = "Clear", Font = Enum.Font.GothamMedium, TextSize = 11 })
		self.clearIcon = makeIcon(self.clearBtn, "trash", C.red, 13, 8)
	
		self.pauseBtn.Activated:Connect(function() if self.paused then self:Resume() else self:Pause() end end)
		self.autoBtn.Activated:Connect(function() self:SetAutoScroll(not self.autoScroll) end)
		self.copyBtn.Activated:Connect(function() self:_copyVisible() end)
		self.clearBtn.Activated:Connect(function() if #self.entries > 0 then self:RequestClear() end end)
	
		-- Log area
		local area = new("Frame", { Parent = root, Position = UDim2.new(0, 12, 0, 124), Size = UDim2.new(1, -24, 1, -136),
			BackgroundColor3 = C.log, ClipsDescendants = true })
		round(area, 8); stroke(area, rgb(38, 40, 46))
		self.area = area
	
		-- Paused banner
		local banner = new("Frame", { Parent = area, Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = rgb(44, 32, 10),
			BorderSizePixel = 0, Visible = false })
		new("Frame", { Parent = banner, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = rgb(90, 66, 20), BorderSizePixel = 0 })
		self.bannerText = label({ Parent = banner, Position = UDim2.new(0, 30, 0, 0), Size = UDim2.new(1, -170, 1, 0),
			TextColor3 = rgb(236, 200, 120), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd })
		local rs = button(banner, "Resume Stream", UDim2.new(0, 116, 0, 26))
		rs.AnchorPoint = Vector2.new(1, 0.5); rs.Position = UDim2.new(1, -8, 0.5, 0); rs.Font = Enum.Font.GothamBold
		styleButton(rs, "amber")
		rs.Activated:Connect(function() self:Resume() end)
		self.banner = banner
	
		-- Scroll list
		self.scroll = new("ScrollingFrame", { Parent = area, BackgroundTransparency = 1, BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, 0, 1, 0), CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4, ScrollBarImageColor3 = rgb(70, 74, 84),
			ScrollingDirection = Enum.ScrollingDirection.Y })
		list(self.scroll, Enum.FillDirection.Vertical, 0)
	
		-- Empty state
		local empty = new("Frame", { Parent = area, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(1, -20, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
		list(empty, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Center)	local eicon = new("Frame", { Parent = empty, Size = UDim2.new(0, 36, 0, 36), BackgroundColor3 = C.btn, LayoutOrder = 1 })
		round(eicon, 18); stroke(eicon)
		self.emptyTitle = label({ Parent = empty, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 20), Font = Enum.Font.GothamBold,
			TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center })
		self.emptyDesc = label({ Parent = empty, LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			TextSize = 12, TextColor3 = C.muted, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center })
		self.empty = empty
	
		-- Clear confirmation overlay
		local ov = new("TextButton", { Parent = area, Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = rgb(8, 8, 10),
			BackgroundTransparency = 0.12, AutoButtonColor = false, Text = "", Visible = false, BorderSizePixel = 0 })
		local modal = new("Frame", { Parent = ov, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(1, -40, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = rgb(24, 25, 30) })
		round(modal, 10); stroke(modal, rgb(58, 60, 70)); pad(modal, 12, 12, 12, 10)
		new("UISizeConstraint", { Parent = modal, MaxSize = Vector2.new(366, 9999) })
		list(modal, Enum.FillDirection.Vertical, 10)
		local top = new("Frame", { Parent = modal, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1 })
		local mi = new("Frame", { Parent = top, Size = UDim2.new(0, 32, 0, 32), BackgroundColor3 = rgb(48, 18, 22) })
		round(mi, 7); stroke(mi, rgb(110, 36, 44))
		local mt = new("Frame", { Parent = top, Position = UDim2.new(0, 42, 0, 0), Size = UDim2.new(1, -42, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
		list(mt, Enum.FillDirection.Vertical, 3)
		label({ Parent = mt, LayoutOrder = 1, Text = "Clear console history?", Font = Enum.Font.GothamBold, TextSize = 14,
			Size = UDim2.new(1, 0, 0, 18) })
		self.confirmDesc = label({ Parent = mt, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			TextSize = 12, TextColor3 = C.muted, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
		new("Frame", { Parent = modal, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.divider, BorderSizePixel = 0 })
		local brow = new("Frame", { Parent = modal, LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 })
		list(brow, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
		local cancel = button(brow, "Cancel"); cancel.LayoutOrder = 1; cancel.Size = UDim2.new(0, 62, 0, 30)
		cancel.AutomaticSize = Enum.AutomaticSize.None
		local confirm = button(brow, "Clear All Logs"); confirm.LayoutOrder = 2; confirm.Size = UDim2.new(0, 124, 0, 30)
		confirm.AutomaticSize = Enum.AutomaticSize.None; confirm.Font = Enum.Font.GothamBold
		confirm.TextXAlignment = Enum.TextXAlignment.Left; pad(confirm, 29, 0, 7, 0)
		styleButton(confirm, "danger")
		cancel.Activated:Connect(function() self:_setConfirming(false) end)
		confirm.Activated:Connect(function() self:Clear() end)
		self.overlay = ov
	end
	
	-- ───────────────────────── Data / state ─────────────────────────
	function DeveloperConsole:_push(entry)
		table.insert(self.entries, entry)
		while #self.entries > self.maxEntries do
			local old = table.remove(self.entries, 1)
			self.expanded[old.id] = nil
		end
	end
	
	function DeveloperConsole:AddLog(level, source, message, details)
		level = string.upper(tostring(level or "INFO"))
		if not LEVELS[level] then level = "INFO" end
		details = details or {}
		local t, full = stamp()
		local entry = {
			id = self.nextId, level = level, source = tostring(source or "Script"), message = tostring(message or ""),
			time = details.time or t, fullTime = details.timestamp or full, details = details,
		}
		self.nextId += 1
		if self.paused then table.insert(self.queue, entry) else self:_push(entry) end
		self:_schedule()
		return entry
	end
	
	function DeveloperConsole:Info(source, msg, d) return self:AddLog("INFO", source, msg, d) end
	function DeveloperConsole:Success(source, msg, d) return self:AddLog("SUCCESS", source, msg, d) end
	function DeveloperConsole:Warn(source, msg, d) return self:AddLog("WARNING", source, msg, d) end
	function DeveloperConsole:Error(source, msg, d) return self:AddLog("ERROR", source, msg, d) end
	function DeveloperConsole:Debug(source, msg, d) return self:AddLog("DEBUG", source, msg, d) end
	
	function DeveloperConsole:Connect(signal)
		local c = signal:Connect(function(...) self:AddLog(...) end)
		table.insert(self.conns, c)
		return c
	end
	
	function DeveloperConsole:Pause() self.paused = true; self:_refresh(true) end
	function DeveloperConsole:Resume()
		self.paused = false
		for _, e in ipairs(self.queue) do self:_push(e) end
		table.clear(self.queue)
		self:_refresh(false)
	end
	function DeveloperConsole:SetAutoScroll(v) self.autoScroll = v and true or false; self:_refresh(false) end
	function DeveloperConsole:SetFilter(name) self.filter = name; self:_refresh(false) end
	function DeveloperConsole:SetSearch(text) self.searchBox.Text = text or "" end
	function DeveloperConsole:GetEntries() return self.entries end
	function DeveloperConsole:RequestClear() self:_setConfirming(true) end
	function DeveloperConsole:_setConfirming(v) self.confirming = v; self:_refresh(true) end
	function DeveloperConsole:Clear()
		table.clear(self.entries); table.clear(self.queue); table.clear(self.expanded)
		self.confirming = false
		self:_refresh(false)
	end
	
	function DeveloperConsole:_visible()
		local out, q = {}, string.lower(self.search)
		for _, e in ipairs(self.entries) do
			if self.filter == "ALL" or e.level == self.filter then
				local ok = true
				if q ~= "" then
					local h = string.lower(table.concat({ e.time, e.level, e.source, e.message, e.details.feature or "", e.details.category or "" }, " "))
					ok = string.find(h, q, 1, true) ~= nil
				end
				if ok then table.insert(out, e) end
			end	end
		return out
	end
	
	function DeveloperConsole:GetText()
		local lines = {}
		for _, e in ipairs(self:_visible()) do table.insert(lines, entryText(e, true)) end
		return table.concat(lines, "\n")
	end
	
	function DeveloperConsole:_flash(text, color)
		self._flashData = { text = text, color = color }
		local token = {}
		self._flashToken = token
		self:_updateStatus()
		task.delay(2.2, function()
			if self._flashToken == token and not self._destroyed then
				self._flashData = nil; self:_updateStatus()
			end
		end)
	end
	
	function DeveloperConsole:_copyText(text, what)
		if self.onCopy then
			self.onCopy(text)
		else
			local env = (typeof(getgenv) == "function" and getgenv()) or _G
			local fn = env.setclipboard or env.toclipboard
			if typeof(fn) == "function" then
				pcall(fn, text)
			else
				self:_flash("Clipboard unavailable here", C.amber); return
			end
		end
		self:_flash("Copied " .. what .. " to clipboard", C.green)
	end
	
	function DeveloperConsole:_copyVisible()
		local vis = self:_visible()
		if #vis == 0 then return end
		self:_copyText(self:GetText(), #vis == 1 and "1 entry" or (#vis .. " entries"))
	end
	
	-- ───────────────────────── Refresh ─────────────────────────
	function DeveloperConsole:_schedule()
		if self._pending then return end
		self._pending = true
		task.defer(function()
			self._pending = false
			if not self._destroyed then self:_refresh(false) end
		end)
	end
	
	function DeveloperConsole:_updateStatus()
		local s = self.statusLabel
		if self._flashData then
			s.Text, s.TextColor3 = self._flashData.text, self._flashData.color
		elseif self.paused then
			s.Text, s.TextColor3 = string.format("Stream paused · %d incoming messages queued", #self.queue), rgb(240, 200, 80)
		elseif #self.entries == 0 then
			s.Text, s.TextColor3 = "Showing 0 of 0 entries · Waiting for events", C.status
		else
			s.Text = string.format("Showing %d of %d entries · Filter: %s", #self:_visible(), #self.entries, self.filter)
			s.TextColor3 = C.status
		end
	end
	
	local function setChip(chip, name, n, kind)
		local p = n > 0 and CHIP[kind] or CHIP.off
		chip.Text = string.format("%s <b>%d</b>", name, n)
		chip.BackgroundColor3, chip.TextColor3 = p.bg, p.fg
		chip:FindFirstChildOfClass("UIStroke").Color = p.stroke
	end
	
	function DeveloperConsole:_refresh(keepScroll)
		if self._destroyed then return end
		local counts = { ERROR = 0, WARNING = 0, SUCCESS = 0 }
		for _, e in ipairs(self.entries) do if counts[e.level] then counts[e.level] += 1 end end
		setChip(self.chips.Total, "Total", #self.entries, "total")
		setChip(self.chips.Errors, "Errors", counts.ERROR, "errors")
		setChip(self.chips.Warnings, "Warnings", counts.WARNING, "warnings")
		setChip(self.chips.Success, "Success", counts.SUCCESS, "success")
	
		-- Live / paused badge
		if self.paused then
			self.badge.BackgroundColor3 = rgb(60, 42, 8); self.badgeStroke.Color = rgb(120, 86, 16)
			self.badgeText.TextColor3 = C.amber; self.badgeText.Text = "PAUSED"
			self.badgeDot.Visible = false; self.badgePauseIcon.Visible = true
			self.badgePad.PaddingLeft = UDim.new(0, 20)
		else
			self.badge.BackgroundColor3 = rgb(14, 50, 30); self.badgeStroke.Color = rgb(24, 90, 50)
			self.badgeText.TextColor3 = C.green; self.badgeText.Text = "LIVE"
			self.badgeDot.Visible = true; self.badgePauseIcon.Visible = false
			self.badgePad.PaddingLeft = UDim.new(0, 16)
		end
	
		for name, b in pairs(self.filterBtns) do styleButton(b, name == self.filter and "active" or "inactive") end
	
		local vis = self:_visible()
		self:_updateStatus()
	
		-- Action buttons
		if self.paused then
			self.pauseText.Text = "Resume"; styleButton(self.pauseBtn, "amber"); self.pauseText.Font = Enum.Font.GothamBold
			self.pauseIcon.Visible = false; self.resumeIcon.Visible = true
		else
			self.pauseText.Text = "Pause"; styleButton(self.pauseBtn, "neutral"); self.pauseText.Font = Enum.Font.GothamMedium
			self.pauseIcon.Visible = true; self.resumeIcon.Visible = false
		end
		self.autoText.Text = "Auto-scroll"
		styleButton(self.autoBtn, self.paused and "disabled" or "neutral")
		setIconColor(self.autoIcon, self.paused and C.dim or C.muted)
		self.autoDot.Visible = self.autoScroll and not self.paused
		self.copyText.Text = "Copy Logs"
		styleButton(self.copyBtn, #vis > 0 and "neutral" or "disabled")
		setIconColor(self.copyIcon, #vis > 0 and C.text or C.dim)	if self.confirming then
			self.clearText.Text = "Clear"; styleButton(self.clearBtn, "danger")
			setIconColor(self.clearIcon, rgb(255, 255, 255))
		elseif #self.entries > 0 then
			self.clearText.Text = "Clear"; styleButton(self.clearBtn, "neutral")
			setIconColor(self.clearIcon, rgb(239, 80, 80))
		else
			self.clearText.Text = "Clear"; styleButton(self.clearBtn, "disabled")
			setIconColor(self.clearIcon, C.dim)
		end
	
		-- Banner / layout
		self.banner.Visible = self.paused
		self.bannerText.Text = string.format("Console output is paused. %d new messages are buffered and will appear when resumed.", #self.queue)
		local off = self.paused and 38 or 0
		self.scroll.Position, self.scroll.Size = UDim2.new(0, 0, 0, off), UDim2.new(1, 0, 1, -off)
	
		-- Empty state
		self.empty.Visible = #vis == 0
		if #self.entries == 0 then
			self.emptyTitle.Text = "No console messages yet"
			self.emptyDesc.Text = "Script events, warnings, and errors from Evian Hub will appear here\nautomatically as features run."
		else
			self.emptyTitle.Text = "No matching entries"
			self.emptyDesc.Text = "Try a different filter or search term."
		end
	
		-- Confirm dialog
		self.overlay.Visible = self.confirming
		self.confirmDesc.Text = string.format(
			"This removes all %d recorded log entries, including %d errors and %d warnings. This action cannot be undone.",
			#self.entries, counts.ERROR, counts.WARNING)
	
		-- Rows
		local savedPos = self.scroll.CanvasPosition
		for _, c in ipairs(self.scroll:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		local n = #vis
		for i = 1, n do
			self:_makeRow(self.newestFirst and vis[n - i + 1] or vis[i], i)
		end
		if keepScroll then
			task.defer(function() if not self._destroyed then self.scroll.CanvasPosition = savedPos end end)
		elseif self.autoScroll and not self.paused then
			task.defer(function()
				if not self._destroyed then
					self.scroll.CanvasPosition = Vector2.new(0, self.newestFirst and 0 or 1e6)
				end
			end)
		end
	end
	
	-- ───────────────────────── Rows ─────────────────────────
	local function infoCard(parent, order, title, value, mono)
		local f = new("Frame", { Parent = parent, LayoutOrder = order, Size = UDim2.new(1 / 3, -6, 1, 0), BackgroundColor3 = C.field })
		round(f, 6); stroke(f)
		label({ Parent = f, Position = UDim2.new(0, 10, 0, 6), Size = UDim2.new(1, -20, 0, 14), Text = title, TextSize = 11, TextColor3 = C.muted })
		label({ Parent = f, Position = UDim2.new(0, 10, 0, 24), Size = UDim2.new(1, -20, 0, 16), Text = value,
			Font = mono and Enum.Font.RobotoMono or Enum.Font.GothamMedium, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd })
		return f
	end
	
	local function textCard(parent, order, widthScale, title, rightText, body)
		local f = new("Frame", { Parent = parent, LayoutOrder = order, Size = UDim2.new(widthScale, -4, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.field })
		round(f, 6); stroke(f); pad(f, 10, 8, 10, 10); list(f, Enum.FillDirection.Vertical, 6)
		local h = new("Frame", { Parent = f, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1 })
		label({ Parent = h, Size = UDim2.new(1, 0, 1, 0), Text = title, TextSize = 11, TextColor3 = C.muted, Font = Enum.Font.GothamMedium })
		if rightText then
			label({ Parent = h, Size = UDim2.new(1, 0, 1, 0), Text = rightText, TextSize = 11, TextColor3 = C.muted,
				TextXAlignment = Enum.TextXAlignment.Right })
		end
		label({ Parent = f, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = body,
			Font = Enum.Font.RobotoMono, TextSize = 11, TextColor3 = rgb(210, 213, 220), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
		return f
	end
	
	function DeveloperConsole:_makeDetails(entry, parentRow)
		local d = entry.details
		local isErr = entry.level == "ERROR"
		local box = new("Frame", { Parent = parentRow, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.details, BorderSizePixel = 0 })
		pad(box, 10, 8, 10, 10); list(box, Enum.FillDirection.Vertical, 8)
	
		local top = new("Frame", { Parent = box, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1 })
		label({ Parent = top, Size = UDim2.new(0.6, 0, 1, 0), Text = isErr and "FULL ERROR MESSAGE" or "FULL MESSAGE",
			Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.muted })
		local col = button(top, "", UDim2.new(0, 88, 1, 0))
		col.AnchorPoint = Vector2.new(1, 0); col.Position = UDim2.new(1, 0, 0, 0)
		local collapseText = label({ Name = "ActionText", Parent = col, Position = UDim2.new(0, 27, 0, 0),
			Size = UDim2.new(1, -31, 1, 0), Text = "^  Collapse", Font = Enum.Font.GothamMedium,
			TextSize = 12, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center, ZIndex = col.ZIndex + 1 })
		col.Activated:Connect(function() self.expanded[entry.id] = nil; self:_refresh(true) end)
	
		label({ Parent = box, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			Text = d.fullMessage or entry.message, TextSize = 13, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	
		local info = new("Frame", { Parent = box, LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1 })
		list(info, Enum.FillDirection.Horizontal, 8)
		infoCard(info, 1, "Timestamp", entry.fullTime, true)
		infoCard(info, 2, isErr and "Feature Responsible" or "Feature", d.feature or entry.source, false)
		infoCard(info, 3, isErr and "Error Category" or "Category", d.category or entry.source, false)
	
		local hasTech = d.technical ~= nil
		local hasStack = d.stack ~= nil and #d.stack > 0
		if isErr or hasTech or hasStack then
			local row = new("Frame", { Parent = box, LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
			list(row, Enum.FillDirection.Horizontal, 8)
			local stackText = hasStack and table.concat(d.stack, "\n") or "No stack trace available"
			local count = hasStack and (#d.stack .. (#d.stack == 1 and " frame" or " frames")) or nil
			local a = textCard(row, 1, 0.5, "Technical Details", nil, d.technical or "No technical details provided")
			local b = textCard(row, 2, 0.5, "Stack Trace", count, stackText)
			equalize(a, b)
		end
	end
	function DeveloperConsole:_makeRow(entry, order)
		local lv = LEVELS[entry.level]
		local isErr = entry.level == "ERROR"
		local expanded = self.expanded[entry.id]
	
		local row = new("Frame", { Name = "Entry", Parent = self.scroll, LayoutOrder = order, Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.rowError, BackgroundTransparency = isErr and 0 or 1,
			BorderSizePixel = 0 })
		list(row, Enum.FillDirection.Vertical, 0)
	
		local head = new("Frame", { Parent = row, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1 })
		label({ Parent = head, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(0, 84, 1, 0), Text = entry.time,
			Font = Enum.Font.RobotoMono, TextSize = 11, TextColor3 = rgb(176, 181, 192) })
	
		local badge = new("Frame", { Parent = head, Position = UDim2.new(0, 98, 0.5, -10), Size = UDim2.new(0, 64, 0, 20), BackgroundColor3 = lv.bg })
		round(badge, 4)
		label({ Parent = badge, Size = UDim2.new(1, 0, 1, 0), Text = entry.level, Font = Enum.Font.GothamBold, TextSize = 10,
			TextColor3 = lv.fg, TextXAlignment = Enum.TextXAlignment.Center })
	
		local tagW = TextService:GetTextSize(entry.source, 11, Enum.Font.GothamMedium, Vector2.new(400, 20)).X + 16
		local tag = new("Frame", { Parent = head, Position = UDim2.new(0, 168, 0.5, -10), Size = UDim2.new(0, tagW, 0, 20), BackgroundColor3 = rgb(40, 43, 50) })
		round(tag, 4)
		label({ Parent = tag, Size = UDim2.new(1, 0, 1, 0), Text = entry.source, Font = Enum.Font.GothamMedium, TextSize = 11,
			TextColor3 = rgb(180, 185, 196), TextXAlignment = Enum.TextXAlignment.Center })
	
		local msgX = 168 + tagW + 10
		local reserve = 46 + (isErr and 98 or 0)
		local isDebug = entry.level == "DEBUG"
		label({ Parent = head, Position = UDim2.new(0, msgX, 0, 0), Size = UDim2.new(1, -(msgX + reserve), 1, 0), Text = entry.message,
			Font = isDebug and Enum.Font.RobotoMono or Enum.Font.Gotham, TextSize = isDebug and 11 or 13,
			TextColor3 = isErr and rgb(255, 120, 120) or (isDebug and rgb(190, 195, 205) or C.text),
			TextTruncate = Enum.TextTruncate.AtEnd })
	
		local chev = new("TextButton", { Parent = head, AutoButtonColor = false, Position = UDim2.new(1, -36, 0.5, -13),
			Size = UDim2.new(0, 26, 0, 26), BackgroundColor3 = expanded and rgb(44, 47, 56) or C.btn, BorderSizePixel = 0,
			Text = expanded and "^" or "v", TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 14 })
		round(chev, 6); stroke(chev)
		chev.Activated:Connect(function()
			self.expanded[entry.id] = (not expanded) or nil
			self:_refresh(true)
		end)
	
		if isErr then
			local cp = button(head, "", UDim2.new(0, 90, 0, 26))
			cp.Position = UDim2.new(1, -36 - 8 - 90, 0.5, -13)
			local copyErrorText = label({ Name = "ActionText", Parent = cp, Position = UDim2.new(0, 27, 0, 0),
				Size = UDim2.new(1, -30, 1, 0), Text = "Copy Error", Font = Enum.Font.GothamMedium,
				TextSize = 11, TextColor3 = rgb(255, 255, 255), TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center, ZIndex = cp.ZIndex + 1 })
			cp.BackgroundColor3 = expanded and C.red or rgb(52, 28, 32)
			cp.TextColor3 = rgb(255, 255, 255)
			cp:FindFirstChildOfClass("UIStroke").Color = expanded and C.red or rgb(86, 42, 48)
			cp.Activated:Connect(function() self:_copyText(entryText(entry, true), "error") end)
		end
	
		if expanded then self:_makeDetails(entry, row) end
	
		new("Frame", { Parent = row, LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.divider, BorderSizePixel = 0 })
	end
	
	-- ───────────────────────── Sample data ─────────────────────────
	function DeveloperConsole:LoadSampleData()
		local function add(level, time, source, msg, d)
			d = d or {}; d.time = time
			self:AddLog(level, source, msg, d)
		end
		add("ERROR", "14:29:41.004", "Wood", "Tree teleport aborted: character HumanoidRootPart not found", {
			timestamp = "2026-12-13 14:29:41.004", feature = "Tree teleport", category = "Wood · Teleport",
			fullMessage = "Tree teleport aborted: character HumanoidRootPart not found while resolving the destination CFrame.",
			technical = "Attempt to index nil with 'CFrame'. Character was respawning when Teleport() was called.",
			stack = { "Wood.lua:217 in 'TeleportToTree'", "Wood.lua:140 in 'Step'", "[DeltaExecutor]: in anonymous callback" },
		})
		add("ERROR", "14:32:05.118", "Automation", "Auto sawmill: Failed to invoke RemoteEvent 'SawmillCut' (nil target instance)", {
			timestamp = "2026-12-13 14:32:05.118", feature = "Auto sawmill", category = "Automation · RemoteEvent",
			fullMessage = "Auto sawmill failed to invoke RemoteEvent 'SawmillCut': target SawmillModel instance was streamed out or destroyed before FireServer() completed.",
			technical = "Attempt to index nil with 'FireServer'. Expected Instance<RemoteEvent> at workspace.PlayerModels.SawmillModel.SawmillCut.",
			stack = { "Automation.lua:142 in 'CutSelectedLog'", "Automation.lua:89 in 'Step'", "[DeltaExecutor]: in anonymous callback" },
		})
		add("WARNING", "14:32:06.402", "Wood", "Plank lasso distance exceeded 42 studs; clamping to safe reach")
		add("SUCCESS", "14:32:07.084", "Building", "Save base snapshot written to profile 'Fast Grind' (148 parts)")
		add("INFO", "14:32:07.910", "Vehicles", "Flip car upright routine bound to vehicle seat 'UtilityTrailer_02'")
		add("DEBUG", "14:32:08.412", "DeltaCore", "Heartbeat ping=38ms · frameTime=16.4ms · mem=142.8MB")
	end
	
	function DeveloperConsole:Destroy()
		self._destroyed = true
		for _, c in ipairs(self.conns) do c:Disconnect() end
		if self.Root then self.Root:Destroy() end
	end
	
	
end

local function buildUtilities()
	local pg = newPage("Utilities")

	-- Compact console at the top of Utilities; the original controls remain below it.
	local console = DeveloperConsole.new(pg, {
		Size = N(1, 0, 0, 260),
		Position = O(0, 0),
		LayoutOrder = 0,
		SampleData = false,
		AutoScroll = true,
		MaxEntries = 300,
		NewestFirst = true,
	})
	Hub.DeveloperConsole = console

	-- Forward existing Evian Hub activity into the console without replacing activity history.
	local originalHubLog = Hub.Log
	Hub.Log = function(self, text, kind)
		originalHubLog(self, text, kind)
		if console and not console._destroyed then
			local level = kind == "warn" and "WARNING" or (kind == "error" and "ERROR" or "SUCCESS")
			console:AddLog(level, "Evian Hub", tostring(text))
		end
	end

	-- Capture runtime messages that identify Evian Hub, avoiding unrelated game log noise.
	local logService = game:GetService("LogService")
	local logConnection = logService.MessageOut:Connect(function(message, messageType)
		if not console or console._destroyed then return end
		local relevant = string.find(message, "[EvianHub]", 1, true) or string.find(message, "Evian Hub", 1, true)
		if messageType == Enum.MessageType.MessageError then
			console:Error("Runtime", message, { fullMessage = message, category = "Runtime" })
		elseif relevant and messageType == Enum.MessageType.MessageWarning then
			console:Warn("Runtime", message, { category = "Runtime" })
		elseif relevant then
			console:Info("Runtime", message)
		end
	end)
	table.insert(console.conns, logConnection)
	screenGui.Destroying:Connect(function()
		if console and not console._destroyed then console:Destroy() end
	end)

	-- Keep all existing Utilities options in their original order; only shift them down.
	local contentY = 272
	local _, nav = card(pg, O(0, contentY), O(401, 414), "Interface & Navigation Tools")
	vlist(nav, 8)
	addListRow(nav, "utilities_open_command_palette", "Command palette", "Quickly run any feature or recent action", Icons.chevron, function() Hub.openPalette() end)
	addListRow(nav, "utilities_open_favourites", "Favourites & feature groups", "Pin frequently used controls to Home", Icons.chevron, function() Hub.openFavourites() end)
	addListRow(nav, "utilities_open_activity", "Activity history", "Searchable log of actions & statuses", Icons.chevron, function() Hub.openActivity() end)
	local slot = make("Frame", { Size = N(1, 0, 0, 80), BackgroundTransparency = 1, Parent = nav })
	corner(slot, 8) stroke(slot, "border", 1, 0.35)
	drawIcon(slot, "add", "sub", 13, N(0, 24, 0.5, -6))
	lbl(slot, "Room reserved for future utilities", O(44, 0), N(1, -54, 1, 0), { TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = "@sub", TextSize = 11 })

	local _, win = card(pg, O(413, contentY), O(403, 106), "Window & Floating Controls")
	addButton(win, { id = "utilities_center_window", label = "Center window", icon = Icons.target, pos = O(0, 0), size = N(0.5, -4, 0, 40) })
	addButton(win, { id = "utilities_reset_positions", label = "Reset positions", icon = Icons.reset, pos = N(0.5, 4, 0, 0), size = N(0.5, -4, 0, 40) })
	local _, sys = card(pg, O(413, contentY + 118), O(403, 296), "System Centres")
	local centres = {
		{ "utilities_open_feature_status", "Feature status", Icons.shield, "openFeatureStatus" }, { "utilities_open_config_manager", "Config manager", Icons.save, "openConfig" },
		{ "utilities_open_help_centre", "Help centre", "help", "openHelp" }, { "utilities_open_update_centre", "Update centre", "download", "openUpdates" },
		{ "utilities_open_feedback_centre", "Feedback centre", "edit", "openFeedback" }, { "utilities_open_diagnostics_centre", "Diagnostics centre", "settings", "openDiagnostics" },
		{ "utilities_open_privacy_centre", "Privacy centre", "shield", "openPrivacy" }, { "utilities_open_about", "Developer / About", Icons.info, "openAbout" },
	}
	for i, ce in ipairs(centres) do
		local col_, row_ = (i - 1) % 2, math.floor((i - 1) / 2)
		addButton(sys, { id = ce[1], label = ce[2], icon = ce[3], pos = N(col_ * 0.5, col_ == 1 and 4 or 0, 0, row_ * 52), size = N(0.5, -4, 0, 42), textSize = 11 })
		Hub:On(ce[1], function() Hub[ce[4]]() end)
	end
	Hub:On("utilities_center_window", function() centerWindow() toast("info", "Window centred") end)
	Hub:On("utilities_reset_positions", function() resetPositions() toast("ok", "Window and floating controls reset") end)
end

-- Settings ---------------------------------------------------------
local settingsSubs = {
	{ "Themes & Accent", "eye" }, { "Scaling & Compact", "customize" }, { "Controls & Gestures", "target" }, { "Animation & Audio", "activity" },
	{ "Accessibility & Perf", "shield" }, { "Profiles & Backups", "save" }, { "Privacy & Diagnostics", "shield" }, { "Help & About", "help" },
}
local function buildChoiceCards(parent, id, options, default)
	local c = register({ id = id, type = "choice", label = id })
	local row = make("Frame", { Size = N(1, 0, 0, 58), BackgroundTransparency = 1, Parent = parent })
	local btns, current = {}, default
	local function paint()
		for name, b in pairs(btns) do
			local sel = name == current
			b.frame.BackgroundColor3 = col("inset")
			b.stroke.Color = sel and col("accent") or col("border")
			b.stroke.Thickness = sel and 2 or 1
			b.dot.BackgroundColor3 = sel and col("accent") or col("switchOff")
		end
	end
	local function set(name, silent)
		current = name
		Hub.State[id] = name
		paint()
		if not silent then Hub:Emit(id, name) Hub:Log("Theme: " .. name) end
	end
	for i, o in ipairs(options) do
		local f = make("TextButton", { Position = N((i - 1) / #options, (i - 1) * 2, 0, 0), Size = N(1 / #options, -4, 1, 0), BackgroundColor3 = "@inset", Parent = row })
		corner(f, 8)
		local st = stroke(f, "border")
		lbl(f, o[1], O(10, 8), N(1, -30, 0, 18), { Font = F.bold, TextSize = 11 })
		lbl(f, o[2], O(10, 30), N(1, -12, 0, 16), { TextColor3 = "@sub", TextSize = 10 })
		local dot = make("Frame", { Position = N(1, -22, 0, 10), Size = O(12, 12), BackgroundColor3 = col("switchOff"), Parent = f })
		corner(dot, 6)
		btns[o[1]] = { frame = f, stroke = st, dot = dot }
		f.Activated:Connect(function() if tapAllowed(id) then set(o[1]) end end)
	end
	c.set = set
	onTheme(paint)
	set(default, true)
end

local function buildSettings()
	local pg = newPage("Settings")
	local nav = make("Frame", { Size = O(262, 414), BackgroundTransparency = 1, Parent = pg })
	vlist(nav, 6)
	local subs, subBtns, activeSub = {}, {}, nil
	local function showSub(name)
		activeSub = name
		for n, s in pairs(subs) do s.Visible = n == name end
		for n, entry in pairs(subBtns) do
			local a = n == name
			entry.button.BackgroundTransparency = a and 0 or 1
			entry.button.BackgroundColor3 = col("raised")
			entry.label.TextColor3 = a and col("text") or col("sub")
		end
	end
	Hub.settingsShow = function(n) showSub(n) end
	for _, s in ipairs(settingsSubs) do
		local b = make("TextButton", { Text = "", Size = N(1, 0, 0, 40), BackgroundColor3 = "@raised", Parent = nav })
		corner(b, 8)
		drawIcon(b, s[2], "sub", 15, O(12, 12))
		local nameLabel = lbl(b, s[1], O(36, 0), N(1, -44, 1, 0), { Font = F.bold, TextColor3 = "@sub" })
		subBtns[s[1]] = { button = b, label = nameLabel }
		local f = make("ScrollingFrame", { Position = O(274, 0), Size = O(542, 414), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, Visible = false, Parent = pg })
		vlist(f, 12) pad(f, 0, 0, 4, 12)
		subs[s[1]] = f
		b.Activated:Connect(function() if tapAllowed("sub_" .. s[1]) then showSub(s[1]) end end)
	end
	onTheme(function() if activeSub then showSub(activeSub) end end)

	-- Themes
	currentSub = "Themes & Accent"
	local t = stackCard(subs[currentSub], "Theme Presets & Custom Accent", "LIVE PREVIEW")
	local opts = {}
	for _, n in ipairs(THEME_ORDER) do table.insert(opts, { n, Themes[n].note }) end
	buildChoiceCards(t, "settings_theme_preset", opts, "Titanium Silver")
	lbl(t, "Custom accent", UDim2.new(), N(1, 0, 0, 16), { Font = F.bold, TextSize = 11 })
	local sw = make("Frame", { Size = N(1, 0, 0, 34), BackgroundTransparency = 1, Parent = t })
	hlist(sw, 10)
	local accentC = register({ id = "settings_accent_colour", type = "swatches", label = "Accent colour" })
	for i, cc in ipairs(ACCENTS) do
		local b = make("TextButton", { Size = O(32, 32), BackgroundColor3 = cc, Parent = sw })
		corner(b, 16) stroke(b, "border")
		b.Activated:Connect(function() if tapAllowed("accent") then Hub.State.settings_accent_colour = i Hub:Emit("settings_accent_colour", cc) Hub:Log("Accent colour changed") end end)
	end
	accentC.set = function(i) Hub.State.settings_accent_colour = i Hub:Emit("settings_accent_colour", ACCENTS[i]) end
	local prev = make("Frame", { Size = N(1, 0, 0, 50), BackgroundColor3 = "@bg", Parent = t })
	corner(prev, 8) stroke(prev, "border")
	lbl(prev, "Preview", O(12, 0), O(60, 50), { TextColor3 = "@sub", TextSize = 11 })
	local pb = make("Frame", { Position = O(78, 11), Size = O(90, 28), BackgroundColor3 = "@accent", Parent = prev })
	corner(pb, 6)
	lbl(pb, "Button", UDim2.new(), UDim2.fromScale(1, 1), { TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = "@bg", Font = F.bold })
	local pt = make("Frame", { Position = O(184, 14), Size = O(42, 22), BackgroundColor3 = "@accent", Parent = prev })
	corner(pt, 11)
	local pk = make("Frame", { Position = O(22, 2), Size = O(18, 18), BackgroundColor3 = "@bg", Parent = pt })
	corner(pk, 9)
	local ptr = make("Frame", { Position = O(242, 22), Size = O(120, 6), BackgroundColor3 = "@raised", Parent = prev })
	corner(ptr, 3)
	local pf = make("Frame", { Size = N(0.6, 0, 1, 0), BackgroundColor3 = "@primary", Parent = ptr })
	corner(pf, 3)
	local ie = make("Frame", { Size = N(1, 0, 0, 38), BackgroundTransparency = 1, Parent = t })
	hlist(ie, 8, Enum.HorizontalAlignment.Right)
	lbl(ie, "Import / export theme JSON", UDim2.new(), O(250, 38), { TextColor3 = "@sub", Size = N(1, -190, 1, 0) })
	addButton(ie, { id = "settings_theme_import", label = "Import", size = O(80, 34) })
	addButton(ie, { id = "settings_theme_export", label = "Export", size = O(80, 34) })

	-- Scaling
	currentSub = "Scaling & Compact"
	local sc = stackCard(subs[currentSub], "Display & Scaling")
	addSlider(sc, { id = "settings_ui_scale", label = "UI scale", min = 50, max = 130, default = 75, unit = "%" })
	addToggle(sc, { id = "settings_compact_mode", label = "Compact mode (icons only)", desc = "Icon navigation and reduced header", default = false })
	local pos = stackCard(subs[currentSub], "Interface Positioning")
	addToggle(pos, { id = "settings_snap_edges", label = "Screen-edge snapping", default = true })
	addToggle(pos, { id = "settings_lock_window", label = "Lock window position", default = false })
	local pr = make("Frame", { Size = N(1, 0, 0, 40), BackgroundTransparency = 1, Parent = pos })
	addButton(pr, { id = "settings_center_window", label = "Center window", pos = O(0, 0), size = N(0.5, -4, 1, 0) })
	addButton(pr, { id = "settings_reset_positions", label = "Reset positions", pos = N(0.5, 4, 0, 0), size = N(0.5, -4, 1, 0) })

	-- Controls & Gestures
	currentSub = "Controls & Gestures"
	local tp = stackCard(subs[currentSub], "Touch Protection")
	addSlider(tp, { id = "settings_touch_sensitivity", label = "Drag threshold", min = 2, max = 24, default = 8, unit = "px" })
	addSlider(tp, { id = "settings_tap_cooldown", label = "Double-tap cooldown", min = 50, max = 600, default = 150, unit = "ms" })
	addToggle(tp, { id = "settings_accidental_tap", label = "Accidental-tap protection", desc = "Ignore taps right after scrolling or dragging", default = true })
	addToggle(tp, { id = "settings_double_tap_guard", label = "Double-tap protection", default = true })
	addToggle(tp, { id = "settings_confirm_important", label = "Confirm important actions", default = true })
	local gs = stackCard(subs[currentSub], "Gestures")
	addToggle(gs, { id = "settings_gesture_drag_window", label = "Drag header to move window", default = true })
	addToggle(gs, { id = "settings_gesture_block_multitouch", label = "Block multi-touch conflicts", default = true })
	local fc = stackCard(subs[currentSub], "Floating Controls")
	addToggle(fc, { id = "settings_show_hub_float", label = "Show EVIAN HUB control", default = true })
	addToggle(fc, { id = "settings_show_fly_float", label = "Show FLY control", default = true })
	addButton(fc, { id = "settings_reset_floats", label = "Reset floating positions", size = N(1, 0, 0, 38) })

	-- Animation & Audio
	currentSub = "Animation & Audio"
	local an = stackCard(subs[currentSub], "Animation")
	addToggle(an, { id = "settings_animations", label = "Interface animations", default = true })
	addGroupSegmented(an, { id = "settings_anim_speed", label = "Animation speed", options = { "Slow", "Normal", "Fast" }, default = "Normal" })
	local au = stackCard(subs[currentSub], "Sound")
	addToggle(au, { id = "settings_sounds", label = "Interface sounds", default = true })
	addSlider(au, { id = "settings_volume", label = "Volume", min = 0, max = 100, default = 70, unit = "%" })

	-- Accessibility & Performance
	currentSub = "Accessibility & Perf"
	local ac = stackCard(subs[currentSub], "Accessibility Presets")
	addGroupSegmented(ac, { id = "settings_a11y_preset", label = "Preset", options = { "Default", "High contrast", "Large", "Calm" }, default = "Default" })
	local pf2 = stackCard(subs[currentSub], "Performance")
	addGroupSegmented(pf2, { id = "settings_perf_mode", label = "Interface quality", options = { "Balanced", "Performance", "Quality" }, default = "Balanced" })
	addToggle(pf2, { id = "settings_reduce_effects", label = "Reduce effects", desc = "Disables transitions", default = false })

	-- Profiles & Backups
	currentSub = "Profiles & Backups"
	local pro = stackCard(subs[currentSub], "Configuration Profiles", "Active: Fast Grind")
	local profOpts = {}
	for _, p in ipairs(Hub.Profiles) do table.insert(profOpts, { p, p == "Fast Grind" and "Active" or "Saved" }) end
	buildChoiceCards(pro, "settings_profile_select", profOpts, "Fast Grind")
	addInput(pro, { id = "settings_profile_name", label = "Profile name", placeholder = "New profile name" })
	local pbr = make("Frame", { Size = N(1, 0, 0, 38), BackgroundTransparency = 1, Parent = pro })
	addButton(pbr, { id = "settings_profile_save", label = "Save profile", pos = O(0, 0), size = N(0.5, -4, 1, 0) })
	addButton(pbr, { id = "settings_profile_load", label = "Load profile", pos = N(0.5, 4, 0, 0), size = N(0.5, -4, 1, 0) })
	local bk = stackCard(subs[currentSub], "Manual Backups & Transfer", "Manual backup only")
	local b1 = make("Frame", { Size = N(1, 0, 0, 38), BackgroundTransparency = 1, Parent = bk })
	addButton(b1, { id = "settings_backup_now", label = "Manual backup", pos = O(0, 0), size = N(0.5, -4, 1, 0) })
	addButton(b1, { id = "settings_backup_restore", label = "Restore", pos = N(0.5, 4, 0, 0), size = N(0.5, -4, 1, 0),
		confirm = { title = "Restore backup?", body = "Current interface settings will be replaced by the last backup.", label = "Restore", danger = true } })
	local b2 = make("Frame", { Size = N(1, 0, 0, 38), BackgroundTransparency = 1, Parent = bk })
	addButton(b2, { id = "settings_config_import", label = "Import config", pos = O(0, 0), size = N(0.5, -4, 1, 0) })
	addButton(b2, { id = "settings_config_export", label = "Export config", pos = N(0.5, 4, 0, 0), size = N(0.5, -4, 1, 0) })

	-- Privacy & Diagnostics
	currentSub = "Privacy & Diagnostics"
	local pv = stackCard(subs[currentSub], "Privacy")
	addToggle(pv, { id = "settings_hide_username", label = "Hide username in interface", default = false })
	addToggle(pv, { id = "settings_hide_activity", label = "Hide activity history", default = false })
	addToggle(pv, { id = "settings_clear_on_close", label = "Clear activity on close", default = false })
	local dg = stackCard(subs[currentSub], "Diagnostics")
	infoRow(dg, "Interface scale", "100%")
	infoRow(dg, "Hub version", "v" .. Hub.Version)
	local dgr = make("Frame", { Size = N(1, 0, 0, 38), BackgroundTransparency = 1, Parent = dg })
	addButton(dgr, { id = "settings_run_diagnostics", label = "Run diagnostics", pos = O(0, 0), size = N(0.5, -4, 1, 0) })
	addButton(dgr, { id = "settings_open_privacy_centre", label = "Privacy centre", pos = N(0.5, 4, 0, 0), size = N(0.5, -4, 1, 0) })

	-- Help & About
	currentSub = "Help & About"
	local hp = stackCard(subs[currentSub], "Help")
	addExpandable(hp, "settings_help_getting_started", "Getting started", "Use the top navigation to switch pages. Tap a control to change it; sliders can also be typed into.")
	addExpandable(hp, "settings_help_touch", "Touch controls", "Drag the header to move the window. Accidental-tap protection ignores taps right after scrolling.")
	addExpandable(hp, "settings_help_floating", "Floating controls", "EVIAN HUB restores the window. FLY is a separate toggle. Both can be dragged and snap to screen edges.")
	local ab = stackCard(subs[currentSub], "About")
	infoRow(ab, "Evian Hub", "v" .. Hub.Version)
	infoRow(ab, "Created by", Hub.Creator)
	local abr = make("Frame", { Size = N(1, 0, 0, 38), BackgroundTransparency = 1, Parent = ab })
	addButton(abr, { id = "settings_open_help_centre", label = "Help centre", pos = O(0, 0), size = N(0.5, -4, 1, 0) })
	addButton(abr, { id = "settings_open_about", label = "Developer / About", pos = N(0.5, 4, 0, 0), size = N(0.5, -4, 1, 0) })
	currentSub = nil
	showSub("Themes & Accent")
end

local function buildHome()
	local pg = newPage("Home")
	local head, _ = card(pg, O(0, 0), O(816, 66))
	local ttl = make("Frame", { Position = O(14, 12), Size = O(0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = head })
	hlist(ttl, 10)
	lbl(ttl, "Welcome back to Evian Hub", UDim2.new(), O(0, 22), { Font = F.bold, TextSize = 14, AutomaticSize = Enum.AutomaticSize.X })
	local rdy = lbl(ttl, "LT2 READY", UDim2.new(), O(0, 20), { Font = F.mono, TextSize = 11, TextColor3 = "@ok", AutomaticSize = Enum.AutomaticSize.X, TextXAlignment = Enum.TextXAlignment.Center })
	rdy.BackgroundTransparency = 0
	bindTheme(rdy, "BackgroundColor3", "okBg")
	corner(rdy, 4) pad(rdy, 6, 0)
	lbl(head, "Lumber Tycoon 2 · Titanium Silver · Default Dashboard Layout", O(14, 38), N(1, -200, 0, 18), { TextColor3 = "@sub" })
	addButton(head, { id = "home_customize_layout", label = "Customize layout", icon = "customize", pos = N(1, -176, 0, 14), size = O(162, 38) })
	Hub:On("home_customize_layout", function() Hub.openCustomize() end)

	local statusRow = make("Frame", { Position = O(0, 78), Size = O(816, 66), BackgroundTransparency = 1, Parent = pg })
	homeRefs.status = statusRow
	local function statusCard(i, title, big, small, glyph)
		local w = 196
		local f = make("Frame", { Position = O((i - 1) * (w + 10.67), 0), Size = O(w, 66), BackgroundColor3 = "@panel", Parent = statusRow })
		corner(f, 10) stroke(f, "border")
		lbl(f, title, O(12, 8), N(1, -40, 0, 14), { Font = F.med, TextSize = 10, TextColor3 = "@sub" })
		drawIcon(f, glyph, "sub", 14, N(1, -26, 0, 7))
		local b = lbl(f, big, O(12, 24), N(1, -20, 0, 18), { Font = F.bold, TextSize = 13 })
		local s = lbl(f, small, O(12, 44), N(1, -20, 0, 16), { Font = F.mono, TextSize = 10, TextColor3 = "@sub", TextTruncate = Enum.TextTruncate.AtEnd })
		return b, s
	end
	statusCard(1, "ENVIRONMENT", "Delta iOS", "iPhone SE · 60 FPS", "phone")
	homeRefs.featBig, homeRefs.featSmall = statusCard(2, "ACTIVE FEATURES", "0 Enabled", "", "activity")
	homeRefs.profBig, homeRefs.profSmall = statusCard(3, "ACTIVE PROFILE", Hub.ActiveProfile, "Saved 12m ago", "profile")
	statusCard(4, "HUB VERSION", "v" .. Hub.Version .. " Stable", "Created by " .. Hub.Creator, "check")

	local qa, qb = card(pg, O(0, 156), O(478, 258), "Quick-Access Shortcuts")
	homeRefs.shortcuts, homeRefs.qaTag = qb, nil
	local ru = card(pg, O(490, 156), O(326, 258), "Recent Updates", "v" .. Hub.Version)
	homeRefs.cards = { shortcuts = qa, updates = ru }
	lbl(ru, "•  Improved Plank lasso precision on iOS touchscreens.", O(14, 44), N(1, -28, 0, 34), { TextColor3 = "@sub", TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	lbl(ru, "•  Added screen-edge snapping for floating FLY control.", O(14, 88), N(1, -28, 0, 34), { TextColor3 = "@sub", TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	make("Frame", { Position = N(0, 14, 1, -64), Size = N(1, -28, 0, 1), BackgroundColor3 = "@border", Parent = ru })
	lbl(ru, "Discord Community", N(0, 14, 1, -54), O(150, 18), { Font = F.bold })
	lbl(ru, "Support & changelogs", N(0, 14, 1, -35), O(150, 16), { TextColor3 = "@sub", TextSize = 11 })
	addButton(ru, { id = "home_join_discord", label = "Join Discord", icon = "chat", style = "primary", pos = N(1, -158, 1, -54), size = O(144, 38) })

	function Hub.rebuildShortcuts()
		local qbf = homeRefs.shortcuts
		clearChildren(qbf)
		for i, id in ipairs(Hub.Favourites) do
			local c = Hub.Controls[id]
			if c and i <= 4 then
				local col_, row_ = (i - 1) % 2, math.floor((i - 1) / 2)
				local on = Hub.State[id] == true
				local t = make("TextButton", { Position = N(col_ * 0.5, col_ == 1 and 6 or 0, 0, row_ * 106), Size = N(0.5, -6, 0, 98), BackgroundColor3 = "@inset", Parent = qbf })
				corner(t, 8) stroke(t, "border")
				lbl(t, c.label, O(14, 28), N(1, -40, 0, 18), { Font = F.bold, TextSize = 12 })
				lbl(t, c.category .. " · " .. (c.type == "button" and "Action" or (on and "Active" or "Off")), O(14, 48), N(1, -40, 0, 16), { TextColor3 = "@sub", TextSize = 11 })
				local ind = c.type == "button" and "play" or (c.type == "toggle" and "dot" or "chevron")
				local indColor = (c.type == "toggle" and on) and "ok" or "dim"
				drawIcon(t, ind, indColor, 13, N(1, -24, 0.5, -6.5))
				t.Activated:Connect(function()
					if not tapAllowed("short_" .. id) then return end
					if c.invoke then c.invoke() elseif c.set and c.type == "toggle" then c.set(not Hub.State[id], false) else navigate(c.category) end
				end)
			end
		end
	end
	function Hub.refreshHome()
		local names, n = {}, 0
		for _, id in ipairs(Hub.Order) do
			local c = Hub.Controls[id]
			if c.type == "toggle" and Hub.State[id] == true and c.category ~= "Settings" and c.category ~= "Panels" then
				n = n + 1
				if #names < 4 then table.insert(names, c.label) end
			end
		end
		homeRefs.featBig.Text = n .. " Enabled"
		homeRefs.featSmall.Text = table.concat(names, ", ")
		homeRefs.profBig.Text = Hub.ActiveProfile
		Hub.rebuildShortcuts()
	end
end

---------------------------------------------------------------------
-- 9. CENTRES (floating panels)
---------------------------------------------------------------------
local function panelSearch(body, id, placeholder)
	local box = addInput(body, { id = id, label = placeholder, placeholder = placeholder, default = Hub.Filters[id] or "" })
	return box
end

function Hub.openPalette()
	openPanel("palette", "Global Search & Command Palette", 600, 380, function(body)
		local box = panelSearch(body, "palette_search", "Search features, pages and actions")
		local count = lbl(body, "", UDim2.new(), N(1, 0, 0, 14), { Font = F.mono, TextSize = 11, TextColor3 = "@sub", TextXAlignment = Enum.TextXAlignment.Right })
		local results = make("Frame", { Size = N(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = body })
		vlist(results, 6)
		local function refresh()
			Hub.Filters.palette_search = box.Text
			clearChildren(results)
			local q, n = box.Text:lower(), 0
			for _, id in ipairs(Hub.Order) do
				local c = Hub.Controls[id]
				if not c.hidden and n < 40 and (q == "" or (c.label .. " " .. c.category .. " " .. id):lower():find(q, 1, true)) then
					n = n + 1
					local act = c.type == "button" and "Run" or (c.category == "Floating" and "Toggle" or "Jump to")
					local r = make("TextButton", { Size = N(1, 0, 0, 46), BackgroundColor3 = "@inset", Parent = results })
					corner(r, 8) stroke(r, "border")
					lbl(r, c.label, O(12, 5), N(1, -90, 0, 18), { Font = F.bold })
					lbl(r, c.category .. " · " .. c.type, O(12, 24), N(1, -90, 0, 16), { TextColor3 = "@sub", TextSize = 11 })
					lbl(r, act, N(1, -12, 0, 0), O(70, 46), { AnchorPoint = V2(1, 0), TextXAlignment = Enum.TextXAlignment.Right, Font = F.bold, TextColor3 = "@sub" })
					r.Activated:Connect(function()
						if not tapAllowed("pal_" .. id) then return end
						if panels.palette then panels.palette:Destroy() panels.palette = nil end
						if c.type == "button" then c.invoke()
						elseif c.category == "Floating" then c.set(not Hub.State[id], false)
						else
							navigate(c.category)
							if c.sub and Hub.settingsShow then Hub.settingsShow(c.sub) end
							toast("info", "Jumped to " .. c.label)
						end
					end)
				end
			end
			count.Text = n .. " results"
		end
		box:GetPropertyChangedSignal("Text"):Connect(refresh)
		refresh()
	end)
end

function Hub.openFavourites()
	openPanel("favourites", "Favourites & Feature Groups", 520, 380, function(body)
		lbl(body, "Pin up to 4 controls to the Home shortcuts.", UDim2.new(), N(1, 0, 0, 16), { TextColor3 = "@sub" })
		for _, id in ipairs(Hub.Order) do
			local c = Hub.Controls[id]
			if not c.hidden and c.category ~= "Settings" and c.category ~= "Utilities" and c.type ~= "slider" and c.type ~= "dropdown" and c.type ~= "input" and c.type ~= "segmented" then
				local pinned = table.find(Hub.Favourites, id) ~= nil
				local r = make("TextButton", { Size = N(1, 0, 0, 40), BackgroundColor3 = "@inset", Parent = body })
				corner(r, 8) stroke(r, "border")
				lbl(r, c.label, O(12, 0), N(1, -120, 1, 0), { Font = F.bold })
				lbl(r, c.category, N(1, -50, 0, 0), O(80, 40), { AnchorPoint = V2(1, 0), TextColor3 = "@sub", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right })
				local star = drawIcon(r, pinned and "star" or "starOff", pinned and "warn" or "dim", 15, N(1, -30, 0.5, -7.5))
				r.Activated:Connect(function()
					if not tapAllowed("fav_" .. id) then return end
					local idx = table.find(Hub.Favourites, id)
					if idx then table.remove(Hub.Favourites, idx)
					elseif #Hub.Favourites >= 4 then toast("warn", "Maximum of 4 pinned shortcuts") return
					else table.insert(Hub.Favourites, id) end
					local now = table.find(Hub.Favourites, id) ~= nil
					star:Destroy()
					star = drawIcon(r, now and "star" or "starOff", now and "warn" or "dim", 15, N(1, -30, 0.5, -7.5))
					Hub:Emit("favourites_changed", Hub.Favourites)
					Hub.rebuildShortcuts()
				end)
			end
		end
	end)
end

function Hub.openActivity()
	openPanel("activity", "Activity History", 520, 380, function(body)
		local box = panelSearch(body, "activity_search", "Search activity")
		local clear = addButton(body, { id = "activity_clear_log", label = "Clear log", size = N(1, 0, 0, 34), style = "ghost" })
		local list = make("Frame", { Size = N(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = body })
		vlist(list, 6)
		local function refresh()
			Hub.Filters.activity_search = box.Text
			clearChildren(list)
			local q, n = box.Text:lower(), 0
			for _, e in ipairs(Hub.Activity) do
				if q == "" or e.text:lower():find(q, 1, true) then
					n = n + 1
					local r = make("Frame", { Size = N(1, 0, 0, 34), BackgroundColor3 = "@inset", Parent = list })
					corner(r, 8) stroke(r, "border")
					drawIcon(r, "dot", e.kind == "warn" and "warn" or "ok", 7, O(13, 13))
					lbl(r, e.text, O(28, 0), N(1, -90, 1, 0), { TextTruncate = Enum.TextTruncate.AtEnd })
					lbl(r, e.time, N(1, -12, 0, 0), O(50, 34), { AnchorPoint = V2(1, 0), Font = F.mono, TextColor3 = "@sub", TextXAlignment = Enum.TextXAlignment.Right })
				end
			end
			if n == 0 then lbl(list, "No activity yet.", UDim2.new(), N(1, 0, 0, 30), { TextColor3 = "@sub", TextXAlignment = Enum.TextXAlignment.Center }) end
		end
		Hub:On("activity_clear_log", function() Hub.Activity = {} refresh() end)
		Hub.refreshActivity = function() if panels.activity and panels.activity.Parent then refresh() end end
		box:GetPropertyChangedSignal("Text"):Connect(refresh)
		refresh()
		return clear
	end)
end

function Hub.openFeatureStatus()
	openPanel("feature_status", "Feature Status Centre", 440, 320, function(body)
		local allOk = true
		for _, f in ipairs(Hub.FeatureStatus) do if f[2] ~= "ok" then allOk = false end end
		lbl(body, allOk and "ALL OPERATIONAL" or "ATTENTION NEEDED", UDim2.new(), N(1, 0, 0, 18), { Font = F.mono, TextColor3 = allOk and "@ok" or "@warn" })
		for _, f in ipairs(Hub.FeatureStatus) do
			local r = infoRow(body, f[1], f[2] == "ok" and "Operational" or (f[2] == "warn" and "Degraded" or "Offline"), f[2] == "ok" and "ok" or "warn")
			r.Size = N(1, 0, 0, 38)
		end
	end)
end

function Hub.openConfig()
	openPanel("config", "Configuration Manager", 460, 360, function(body)
		lbl(body, "Active profile: " .. Hub.ActiveProfile, UDim2.new(), N(1, 0, 0, 16), { TextColor3 = "@sub" })
		for _, p in ipairs(Hub.Profiles) do
			addListRow(body, "config_select_" .. p:lower():gsub("%s+", "_"), p, p == Hub.ActiveProfile and "Active profile" or "Saved profile", Icons.chevron, function()
				Hub.ActiveProfile = p
				if Hub.refreshHome then Hub.refreshHome() end
				toast("ok", "Profile selected: " .. p)
			end)
		end
		addButton(body, { id = "config_new_profile", label = "New profile", icon = Icons.add, style = "ghost", size = N(1, 0, 0, 38) })
		Hub:On("config_new_profile", function() toast("info", "Name a profile under Settings / Profiles & Backups") end)
	end)
end

function Hub.openHelp()
	openPanel("help", "Help Centre", 460, 340, function(body)
		addExpandable(body, "help_q_navigate", "How do I move around?", "Use the top navigation bar. In compact mode it shows icons only.")
		addExpandable(body, "help_q_floating", "What are the floating controls?", "EVIAN HUB opens or minimises this window. FLY toggles flight; move with your normal controls and aim the camera to climb or descend.")
		addExpandable(body, "help_q_confirm", "Why do some buttons ask to confirm?", "High-impact actions use confirmation dialogs. You can turn this off under Controls & Gestures.")
	end)
end

function Hub.openUpdates()
	openPanel("updates", "Update Centre", 440, 320, function(body)
		infoRow(body, "Installed version", "v" .. Hub.Version)
		infoRow(body, "Channel", "Stable")
		lbl(body, "•  Improved Plank lasso precision on iOS touchscreens.\n•  Added screen-edge snapping for floating FLY control.", UDim2.new(), N(1, 0, 0, 44), { TextColor3 = "@sub", TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
		local state = lbl(body, "", UDim2.new(), N(1, 0, 0, 16), { TextColor3 = "@sub", Font = F.mono, TextSize = 11 })
		addButton(body, { id = "updates_check", label = "Check for updates", style = "primary", size = N(1, 0, 0, 38) })
		Hub:On("updates_check", function()
			state.Text = "Checking …"
			task.delay(1.2, function() if state.Parent then state.Text = "You are on the latest version." end end)
		end)
	end)
end

function Hub.openFeedback()
	openPanel("feedback", "Feedback Centre", 440, 340, function(body)
		addSegmented(body, { id = "feedback_type", label = "Type", options = { "Idea", "Bug", "Praise" }, default = "Idea" })
		local box = addInput(body, { id = "feedback_message", label = "Message", placeholder = "Tell us what you think", size = N(1, 0, 0, 90) })
		box.MultiLine = true box.TextYAlignment = Enum.TextYAlignment.Top box.TextWrapped = true
		addButton(body, { id = "feedback_send", label = "Send feedback", style = "primary", size = N(1, 0, 0, 38) })
		Hub:On("feedback_send", function() toast("ok", "Feedback queued (no connection in GUI build)") end)
	end)
end

function Hub.openDiagnostics()
	openPanel("diagnostics", "Diagnostics Centre", 440, 340, function(body)
		infoRow(body, "Interface scale", string.format("%.2fx", uiScale.Scale))
		infoRow(body, "Compact mode", Hub.Settings.compact and "On" or "Off")
		infoRow(body, "Registered controls", tostring(#Hub.Order))
		infoRow(body, "Theme", Theme.current)
		addButton(body, { id = "diagnostics_export", label = "Export diagnostics", style = "primary", size = N(1, 0, 0, 38) })
		Hub:On("diagnostics_export", function() toast("ok", "Diagnostics export requested") end)
	end)
end

function Hub.openPrivacy()
	openPanel("privacy", "Privacy Centre", 440, 300, function(body)
		lbl(body, "Evian Hub keeps interface preferences in memory for this session only.", UDim2.new(), N(1, 0, 0, 34), { TextColor3 = "@sub", TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
		addToggle(body, { id = "privacy_hide_username", label = "Hide username", default = false })
		addToggle(body, { id = "privacy_hide_activity", label = "Hide activity history", default = false })
	end)
end

function Hub.openAbout()
	openPanel("about", "Developer / About", 440, 280, function(body)
		infoRow(body, "Application", "Evian Hub")
		infoRow(body, "Created by", Hub.Creator)
		infoRow(body, "Version", "v" .. Hub.Version)
		infoRow(body, "Design", "Titanium Silver")
	end)
end

function Hub.openCustomize()
	openPanel("customize", "Customize Home Layout", 440, 280, function(body)
		lbl(body, "Show or hide dashboard sections.", UDim2.new(), N(1, 0, 0, 16), { TextColor3 = "@sub" })
		addToggle(body, { id = "home_layout_status", label = "Status cards", default = Hub.Layout.status })
		addToggle(body, { id = "home_layout_shortcuts", label = "Quick-access shortcuts", default = Hub.Layout.shortcuts })
		addToggle(body, { id = "home_layout_updates", label = "Recent updates", default = Hub.Layout.updates })
	end)
end

---------------------------------------------------------------------
-- 10. FLOATING CONTROLS
---------------------------------------------------------------------
local floatGui = make("ScreenGui", { Name = "EvianHubFloat", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000, Parent = guiParent })
local floats = {}
local function screenSize() return floatGui.AbsoluteSize end

local function makeFloat(key, w, h, defaultFn, onTap)
	local f = make("Frame", { Name = "Float_" .. key, Size = O(w, h), BackgroundColor3 = "@panel", Parent = floatGui })
	corner(f, h / 2)
	local st = stroke(f, "primary", 1, 0.2)
	local fl = { frame = f, stroke = st, w = w, h = h, default = defaultFn }
	floats[key] = fl
	local function clamp(x, y)
		local s = screenSize()
		return math.clamp(x, 0, math.max(0, s.X - w)), math.clamp(y, 0, math.max(0, s.Y - h))
	end
	fl.clamp = clamp
	function fl.place(x, y)
		x, y = clamp(x, y)
		f.Position = O(x, y)
		Hub.Positions[key] = { x, y }
	end
	function fl.snapAndAvoid()
		local s = screenSize()
		local x, y = f.Position.X.Offset, f.Position.Y.Offset
		if Hub.Settings.snap then x = (x + w / 2 < s.X / 2) and 8 or (s.X - w - 8) end
		x, y = clamp(x, y)
		for k, other in pairs(floats) do -- collision avoidance between floating controls
			if k ~= key and other.frame.Visible and math.abs(other.frame.Position.X.Offset - x) < w and math.abs(other.frame.Position.Y.Offset - y) < h then
				local _, ny = clamp(x, other.frame.Position.Y.Offset + h + 8)
				y = ny
			end
		end
		tween(f, { Position = O(x, y) }, 0.18)
		Hub.Positions[key] = { x, y }
	end
	makeDraggable(f, f, { clamp = clamp, onTap = onTap, onEnd = function() fl.snapAndAvoid() end })
	f.InputBegan:Connect(function(i) if isPress(i) then tween(f, { Size = O(w * 0.95, h * 0.95) }, 0.06) end end)
	f.InputEnded:Connect(function(i) if isPress(i) then tween(f, { Size = O(w, h) }, 0.1) end end)
	return fl
end

local function buildFloats()
	local hubF = makeFloat("hub", 99, 29, function() return 10, 70 end, function()
		if tapAllowed("float_hub") then setWindowVisible(not Hub.WindowVisible) end
	end)
	drawIcon(hubF.frame, "logo", "accent", 13, O(10, 8))
	lbl(hubF.frame, "EVIAN HUB", O(28, 0), N(1, -34, 1, 0), { Font = F.bold, TextSize = 11, TextColor3 = "@accent" })
	local flyToggle
	local flyF = makeFloat("fly", 78, 29, function() return 10, 109 end, function() if flyToggle then flyToggle() end end)
	local flyLabel = lbl(flyF.frame, "FLY", O(29, 0), N(1, -48, 1, 0), { Font = F.bold, TextSize = 11 })
	local flyIcon = drawIcon(flyF.frame, "plane", "text", 13, O(10, 8))
	local flyDot = drawIcon(flyF.frame, "dot", "dim", 6, N(1, -17, 0.5, -3))
	local c = register({ id = "floating_fly", type = "toggle", label = "FLY", category = "Floating" })
	local on = false
	local function paint()
		flyLabel.Text = on and "FLY ON" or "FLY"
		flyF.frame.BackgroundColor3 = on and col("accent") or col("panel")
		flyLabel.TextColor3 = on and col("bg") or col("text")
		setDrawIconColor(flyIcon, on and col("bg") or col("text"))
		setDrawIconColor(flyDot, on and col("ok") or col("dim"))
		flyF.stroke.Color = on and col("accent") or col("primary")
	end
	onTheme(paint)
	c.set = function(v, silent)
		on = v and true or false
		Hub.State.floating_fly = on
		paint()
		if not silent then
			Hub:Emit("floating_fly", on)
			Hub:Log("FLY " .. (on and "enabled" or "disabled"))
			if Hub.refreshHome then Hub.refreshHome() end
		end
	end
	flyToggle = function() if tapAllowed("float_fly") then c.set(not on, false) end end
	c.set(false, true)
end

function Hub.setFloatVisible(key, v)
	if floats[key] then floats[key].frame.Visible = v end
end

---------------------------------------------------------------------
-- 7c. WINDOW BEHAVIOUR (scale, position, minimise, header buttons)
---------------------------------------------------------------------
function applyScale()
	local vp = screenGui.AbsoluteSize
	local fit = math.min(vp.X * 0.98 / REF_W, vp.Y * 0.97 / REF_H)
	uiScale.Scale = math.clamp(fit * Hub.Settings.uiScale, 0.35, 2)
	Hub.baseScale = uiScale.Scale
end
local function clampWindow(cx, cy)
	local vp, s = screenGui.AbsoluteSize, uiScale.Scale
	local hw, hh = REF_W * s / 2, REF_H * s / 2
	return math.clamp(cx, math.min(hw, vp.X / 2), math.max(vp.X - hw, vp.X / 2)), math.clamp(cy, math.min(hh, vp.Y / 2), math.max(vp.Y - hh, vp.Y / 2))
end
function centerWindow()
	local vp = screenGui.AbsoluteSize
	windowFrame.Position = O(vp.X / 2, vp.Y / 2)
	Hub.Positions.window = nil
end
function resetPositions()
	centerWindow()
	for key, fl in pairs(floats) do
		local x, y = fl.default()
		fl.place(x, y)
		fl.frame.Position = O(x, y)
	end
end
function setWindowVisible(v)
	Hub.WindowVisible = v
	if v then
		windowFrame.Visible = true
		if Hub.Settings.animations then
			uiScale.Scale = Hub.baseScale * 0.92
			tween(uiScale, { Scale = Hub.baseScale }, 0.15)
		end
	else
		windowFrame.Visible = false
	end
	Hub:Emit("window_visibility", v)
end

makeDraggable(header, windowFrame, {
	scale = function() return uiScale.Scale end,
	locked = function() return Hub.Settings.lockWindow or not Hub.Settings.dragWindow end,
	clamp = clampWindow,
	onEnd = function()
		local x, y = windowFrame.Position.X.Offset, windowFrame.Position.Y.Offset
		if Hub.Settings.snap then
			local vp, s = screenGui.AbsoluteSize, uiScale.Scale
			local hw, hh = REF_W * s / 2, REF_H * s / 2
			if math.abs(x - hw) < 14 then x = hw elseif math.abs(x + hw - vp.X) < 14 then x = vp.X - hw end
			if math.abs(y - hh) < 14 then y = hh elseif math.abs(y + hh - vp.Y) < 14 then y = vp.Y - hh end
		end
		x, y = clampWindow(x, y)
		tween(windowFrame, { Position = O(x, y) }, 0.15)
		Hub.Positions.window = { x, y }
	end,
})

headerButton(Icons.search, "search", function() Hub.openPalette() end)
local actBtn = headerButton(Icons.activity, "activity", function() Hub.openActivity() end)
headerButton(Icons.menu, "menu", function(b)
	local items = { { label = "Command palette" }, { label = Hub.Settings.compact and "Compact mode: On" or "Compact mode: Off" }, { label = "Center window" }, { label = "Reset positions" }, { label = "About" } }
	openPopup(b, items, nil, function(it)
		if it.label == "Command palette" then Hub.openPalette()
		elseif it.label:find("Compact") then Hub.Controls.settings_compact_mode.set(not Hub.Settings.compact, false)
		elseif it.label == "Center window" then centerWindow()
		elseif it.label == "Reset positions" then resetPositions()
		else Hub.openAbout() end
	end, { width = 170, alignRight = true })
end)
headerButton(Icons.minimise, "minimise", function() setWindowVisible(false) end)
headerButton(Icons.close, "close", function()
	showDialog({ title = "Close Evian Hub?", body = "The interface and both floating controls will be removed until you run the script again.", confirmLabel = "Close", danger = true,
		onConfirm = function()
			Hub:Emit("window_closed")
			screenGui:Destroy()
			floatGui:Destroy()
			selectionScreenGui:Destroy()
		end })
end)
actBtn.Size = O(32, 32)

---------------------------------------------------------------------
-- BUILD
---------------------------------------------------------------------
buildPlayer() buildVisuals() buildWood() buildBuilding() buildVehicles() buildAutomation() buildUtilities() buildSettings()
buildHome()
buildFloats()
currentCategory = "Global"

---------------------------------------------------------------------
-- PLAYER MOVEMENT
---------------------------------------------------------------------
-- Kept in this file so the hub can still be run as one client script.
local function startMovement(hub, player, runService)
	local character, humanoid, root, original
	local characterConnections, connections = {}, {}
	local velocity, gyro, flightConnection, flightOriginal
	local walkspeedConnection
	local sitBinding
	local controls, destroyed = nil, false

	local function disconnectAll(list)
		for _, connection in ipairs(list) do connection:Disconnect() end
		table.clear(list)
	end

	-- BTools: local-only Delete and Undo tools adapted to the new hub.
	local btoolHistory = {}
	local btoolDelete, btoolUndo
	local btoolInputConn, btoolTouchConn, btoolBackpackConn, btoolCharacterConn
	local btoolQuickBar, btoolHolderConn
	local selectedDeleteConn, selectedUndoConn
	local selectedDeleteTool, selectedUndoTool
	local btoolsEnabled = false
	local BTOOL_HISTORY_LIMIT = 50

	local function btoolMessage(message, kind)
		toast(kind or "info", "BTools · " .. message)
	end

	local function restoreBtoolEntry(entry)
		local parent = entry and entry.parent
		if not parent then return false end
		local ok, stillExists = pcall(function() return parent:IsDescendantOf(game) end)
		if not ok or not stillExists then return false end
		local restored = pcall(function() entry.object.Parent = parent end)
		return restored and entry.object.Parent == parent
	end

	local function undoBtoolDelete()
		if #btoolHistory == 0 then btoolMessage("Nothing to undo", "warn"); return end
		local index = #btoolHistory
		if restoreBtoolEntry(btoolHistory[index]) then
			table.remove(btoolHistory, index)
			btoolMessage("Last deletion restored", "ok")
		else
			btoolMessage("Couldn't restore the most recent part", "error")
		end
	end

	local function deleteBtoolTarget(position, isViewportPosition)
		local camera = workspace.CurrentCamera
		local currentCharacter = player.Character
		if not camera or not currentCharacter then return end
		local ray = isViewportPosition and camera:ViewportPointToRay(position.X, position.Y)
			or camera:ScreenPointToRay(position.X, position.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {currentCharacter}
		params.IgnoreWater = true
		local result = workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
		local target = result and result.Instance
		if not target or target == workspace.Terrain or not target:IsA("BasePart") then return end
		local parent = target.Parent
		if not parent then return end
		local ok = pcall(function() target.Parent = nil end)
		if ok and target.Parent == nil then
			table.insert(btoolHistory, {object = target, parent = parent})
			if #btoolHistory > BTOOL_HISTORY_LIMIT then table.remove(btoolHistory, 1) end
		else
			btoolMessage("Couldn't delete that part locally", "error")
		end
	end

	local function useBtool(position, isViewportPosition)
		if not btoolsEnabled or not player.Character then return end
		if btoolDelete and btoolDelete.Parent == player.Character then
			deleteBtoolTarget(position, isViewportPosition)
		elseif btoolUndo and btoolUndo.Parent == player.Character then
			undoBtoolDelete()
		end
	end

	local function disconnectBtoolSelection()
		if selectedDeleteConn then selectedDeleteConn:Disconnect(); selectedDeleteConn = nil end
		if selectedUndoConn then selectedUndoConn:Disconnect(); selectedUndoConn = nil end
		selectedDeleteTool, selectedUndoTool = nil, nil
	end

	local function paintBtoolQuickBar()
		if not btoolQuickBar then return end
		local currentCharacter = player.Character
		local deleteSelected = currentCharacter and selectedDeleteTool and selectedDeleteTool.Parent == currentCharacter
		local undoSelected = currentCharacter and selectedUndoTool and selectedUndoTool.Parent == currentCharacter
		local deleteButton = btoolQuickBar:FindFirstChild("DeleteQuickSelect")
		local undoButton = btoolQuickBar:FindFirstChild("UndoQuickSelect")
		if deleteButton then
			deleteButton.BackgroundColor3 = deleteSelected and col("primary") or col("raised")
			deleteButton.TextColor3 = deleteSelected and col("bg") or col("text")
		end
		if undoButton then
			undoButton.BackgroundColor3 = undoSelected and col("primary") or col("raised")
			undoButton.TextColor3 = undoSelected and col("bg") or col("text")
		end
	end

	local function selectBtool(tool)
		if not btoolsEnabled then return end
		local currentCharacter = player.Character
		local currentHumanoid = currentCharacter and currentCharacter:FindFirstChildOfClass("Humanoid")
		local backpack = player:FindFirstChildOfClass("Backpack")
		if not currentHumanoid or not backpack or not tool
			or (tool.Parent ~= backpack and tool.Parent ~= currentCharacter) then
			btoolMessage("Tools are not ready yet", "warn")
			return
		end
		local ok = pcall(function()
			if tool.Parent == currentCharacter then currentHumanoid:UnequipTools()
			else currentHumanoid:EquipTool(tool) end
		end)
		if not ok then btoolMessage("Couldn't select that tool", "error") end
		paintBtoolQuickBar()
	end

	local function bindBtoolQuickBar(deleteTool, undoTool)
		if not btoolQuickBar then return end
		if selectedDeleteTool == deleteTool and selectedUndoTool == undoTool then paintBtoolQuickBar(); return end
		disconnectBtoolSelection()
		selectedDeleteTool, selectedUndoTool = deleteTool, undoTool
		if deleteTool then selectedDeleteConn = deleteTool:GetPropertyChangedSignal("Parent"):Connect(paintBtoolQuickBar) end
		if undoTool then selectedUndoConn = undoTool:GetPropertyChangedSignal("Parent"):Connect(paintBtoolQuickBar) end
		paintBtoolQuickBar()
	end

	local function setBtoolQuickBarEnabled(enabled)
		if not enabled then
			disconnectBtoolSelection()
			if btoolHolderConn then btoolHolderConn:Disconnect(); btoolHolderConn = nil end
			if btoolQuickBar then btoolQuickBar:Destroy(); btoolQuickBar = nil end
			return
		end
		if btoolQuickBar then return end
		btoolQuickBar = make("Frame", {
			Name = "BToolsQuickBar", AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -76), Size = O(154, 38),
			BackgroundTransparency = 1, ZIndex = 60,
			Visible = not windowFrame.Visible, Parent = screenGui,
		})
		local function makeBtoolButton(name, x)
			local button = make("TextButton", {
				Name = name .. "QuickSelect", Position = O(x, 0), Size = O(74, 36),
				BackgroundColor3 = "@raised", TextColor3 = "@text", Text = name,
				TextSize = 12, ZIndex = 61, Parent = btoolQuickBar,
			})
			corner(button, 8)
			stroke(button, "border", 1, 0.3)
			return button
		end
		local deleteButton, undoButton = makeBtoolButton("Delete", 0), makeBtoolButton("Undo", 80)
		deleteButton.Activated:Connect(function() selectBtool(selectedDeleteTool) end)
		undoButton.Activated:Connect(function() selectBtool(selectedUndoTool) end)
		btoolHolderConn = windowFrame:GetPropertyChangedSignal("Visible"):Connect(function()
			if btoolQuickBar then btoolQuickBar.Visible = not windowFrame.Visible end
		end)
		paintBtoolQuickBar()
	end

	local function destroyBtoolTools()
		if btoolDelete then btoolDelete:Destroy(); btoolDelete = nil end
		if btoolUndo then btoolUndo:Destroy(); btoolUndo = nil end
	end

	local function refreshBtools()
		if not btoolsEnabled then return end
		local backpack = player:FindFirstChildOfClass("Backpack")
		if not backpack then return end
		local currentCharacter = player.Character
		local function ensureTool(current, name, tip)
			if current and (current.Parent == backpack or (currentCharacter and current.Parent == currentCharacter)) then return current end
			if current then current:Destroy() end
			local tool = Instance.new("Tool")
			tool.Name, tool.ToolTip = name, tip
			tool.RequiresHandle, tool.CanBeDropped = false, false
			tool.Parent = backpack
			return tool
		end
		btoolDelete = ensureTool(btoolDelete, "Delete", "Tap a part to delete it locally")
		btoolUndo = ensureTool(btoolUndo, "Undo", "Tap to restore the most recent deletion")
		bindBtoolQuickBar(btoolDelete, btoolUndo)
	end

	local function setBtoolsEnabled(enabled)
		btoolsEnabled = enabled == true
		if not btoolsEnabled then
			setBtoolQuickBarEnabled(false)
			if btoolInputConn then btoolInputConn:Disconnect(); btoolInputConn = nil end
			if btoolTouchConn then btoolTouchConn:Disconnect(); btoolTouchConn = nil end
			if btoolBackpackConn then btoolBackpackConn:Disconnect(); btoolBackpackConn = nil end
			if btoolCharacterConn then btoolCharacterConn:Disconnect(); btoolCharacterConn = nil end
			destroyBtoolTools()
			local currentCharacter = player.Character
			local currentHumanoid = currentCharacter and currentCharacter:FindFirstChildOfClass("Humanoid")
			if currentHumanoid then pcall(function() currentHumanoid:UnequipTools() end) end
			return
		end
		if not btoolInputConn then
			btoolInputConn = UserInputService.InputBegan:Connect(function(input, processed)
				if not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then useBtool(input.Position, false) end
			end)
			btoolTouchConn = UserInputService.TouchTapInWorld:Connect(function(position, processedByUI)
				if not processedByUI then useBtool(position, true) end
			end)
			btoolBackpackConn = player.ChildAdded:Connect(function(child)
				if child:IsA("Backpack") then task.defer(refreshBtools) end
			end)
			btoolCharacterConn = player.CharacterAdded:Connect(function() task.defer(refreshBtools) end)
		end
		setBtoolQuickBarEnabled(true)
		refreshBtools()
		btoolMessage("Delete and Undo tools added to your hotbar", "ok")
	end

	local function cleanupBtools()
		setBtoolsEnabled(false)
		for index = #btoolHistory, 1, -1 do
			if restoreBtoolEntry(btoolHistory[index]) then table.remove(btoolHistory, index) end
		end
		if #btoolHistory > 0 then warn("BTools: some locally deleted parts could not be restored because their original parent is unavailable") end
	end

	-- Hard Dragger: strengthen LT2's existing grab controller without taking
	-- over selection, release, or network ownership from the game.
	local HardDragger = (function()
		local active
		local positionLimits = {MaxForce = Vector3.new(1000000, 1000000, 1000000), P = 120000, D = 1000}
		local gyroLimits = {MaxTorque = Vector3.new(200, 200, 200), P = 1200, D = 140}

		local function boosted(current, minimum)
			if typeof(minimum) == "Vector3" then
				return Vector3.new(math.max(current.X, minimum.X), math.max(current.Y, minimum.Y), math.max(current.Z, minimum.Z))
			end
			return math.max(current, minimum)
		end

		local function restoreMotor(binding, motor)
			local record = binding.motors[motor]
			if not record then return end
			binding.motors[motor] = nil
			for _, connection in ipairs(record.connections) do connection:Disconnect() end
			for property, field in pairs(record.fields) do
				pcall(function()
					-- Only restore values still owned by this feature.
					if motor.Parent and motor[property] == field.applied then
						motor[property] = field.original
					end
				end)
			end
		end

		local function bindMotor(binding, motor, limits)
			if active ~= binding or binding.motors[motor] then return end
			local record = {fields = {}, connections = {}}
			binding.motors[motor] = record
			for property, minimum in pairs(limits) do
				local key = property
				local field = {original = motor[key], minimum = minimum}
				record.fields[key] = field
				local function apply()
					if active ~= binding or binding.motors[motor] ~= record or not motor.Parent then return end
					local current = motor[key]
					if field.applied ~= nil and current == field.applied then return end
					field.original = current
					local desired = boosted(current, field.minimum)
					field.applied = desired
					if current ~= desired then motor[key] = desired end
				end
				table.insert(record.connections, motor:GetPropertyChangedSignal(key):Connect(apply))
				apply()
			end
		end

		local function releaseDragger(binding, dragger)
			local record = binding.draggers[dragger]
			if not record then return end
			binding.draggers[dragger] = nil
			record.added:Disconnect()
			record.removed:Disconnect()
			for motor in pairs(record.motors) do restoreMotor(binding, motor) end
		end

		local function bindDragger(binding, dragger)
			if active ~= binding or dragger.Name ~= "Dragger" or binding.draggers[dragger] then return end
			local record = {motors = {}}
			binding.draggers[dragger] = record
			local function inspect(child)
				if active ~= binding or binding.draggers[dragger] ~= record then return end
				local limits
				if child.Name == "BodyPosition" and child:IsA("BodyPosition") then
					limits = positionLimits
				elseif child.Name == "BodyGyro" and child:IsA("BodyGyro") then
					limits = gyroLimits
				end
				if limits then
					record.motors[child] = true
					bindMotor(binding, child, limits)
				end
			end
			record.added = dragger.ChildAdded:Connect(inspect)
			record.removed = dragger.ChildRemoved:Connect(function(child)
				if record.motors[child] then
					record.motors[child] = nil
					restoreMotor(binding, child)
				end
			end)
			for _, child in ipairs(dragger:GetChildren()) do inspect(child) end
		end

		local function disable()
			local binding = active
			active = nil
			if not binding then return end
			binding.added:Disconnect()
			binding.removed:Disconnect()
			for dragger in pairs(binding.draggers) do releaseDragger(binding, dragger) end
		end

		local function setEnabled(enabled)
			if not enabled then disable(); return end
			if active then return end
			local binding = {draggers = {}, motors = {}}
			active = binding
			binding.added = workspace.ChildAdded:Connect(function(child) bindDragger(binding, child) end)
			binding.removed = workspace.ChildRemoved:Connect(function(child) releaseDragger(binding, child) end)
			for _, child in ipairs(workspace:GetChildren()) do bindDragger(binding, child) end
		end

		return {setEnabled = setEnabled, cleanup = disable}
	end)()

	-- Disable Sits: prevent touch-triggered seating without destroying SeatWelds.
	-- CanTouch is changed locally on Seat/VehicleSeat parts and restored exactly
	-- when the feature is disabled or the script is cleaned up.

	local function unbindDisableSits()
		local binding = sitBinding
		if not binding then return end
		sitBinding = nil
		for _, connection in ipairs(binding.connections) do
			connection:Disconnect()
		end
		table.clear(binding.connections)

		for seat, originalCanTouch in pairs(binding.originalCanTouch) do
			if seat and seat.Parent then
				pcall(function()
					seat.CanTouch = originalCanTouch
				end)
			end
		end
		table.clear(binding.originalCanTouch)

		-- VehicleSeat fallback only. Restore each vehicle seat's original
		-- Disabled value when Disable Sits is turned off or cleaned up.
		for seat, originalDisabled in pairs(binding.originalVehicleDisabled) do
			if seat and seat.Parent then
				pcall(function()
					seat.Disabled = originalDisabled
				end)
			end
		end
		table.clear(binding.originalVehicleDisabled)
	end

	local function bindDisableSits()
		unbindDisableSits()
		if destroyed or not hub.State.player_disable_sits then return end

		local binding = {
			connections = {},
			originalCanTouch = {},
			originalVehicleDisabled = {},
		}
		sitBinding = binding

		local function disableSeatTouch(instance)
			if sitBinding ~= binding or not hub.State.player_disable_sits then return end
			if not instance:IsA("Seat") and not instance:IsA("VehicleSeat") then return end
			if binding.originalCanTouch[instance] ~= nil then return end

			local ok, originalCanTouch = pcall(function()
					return instance.CanTouch
				end)
			if not ok then return end

			binding.originalCanTouch[instance] = originalCanTouch
			if originalCanTouch then
				pcall(function()
					instance.CanTouch = false
				end)
			end
		end

		-- VehicleSeat-only fallback. Keep the normal Seat/CanTouch handling
		-- above unchanged; use Disabled only for vehicle seats.
		local function disableVehicleSeat(instance)
			if sitBinding ~= binding or not hub.State.player_disable_sits then return end
			if not instance:IsA("VehicleSeat") then return end
			if binding.originalVehicleDisabled[instance] ~= nil then return end

			local ok, originalDisabled = pcall(function()
				return instance.Disabled
			end)
			if not ok then return end
			binding.originalVehicleDisabled[instance] = originalDisabled

			local function applyWhenEmpty()
				if sitBinding ~= binding or not hub.State.player_disable_sits then return end
				if not instance.Parent then return end
				local occupantOk, occupant = pcall(function()
					return instance.Occupant
				end)
				if occupantOk and occupant == nil then
					pcall(function()
						instance.Disabled = true
					end)
				end
			end

			-- Avoid changing Disabled while occupied; Roblox can leave seating
			-- state inconsistent if this property changes during occupancy.
			applyWhenEmpty()
			table.insert(binding.connections,
				instance:GetPropertyChangedSignal("Occupant"):Connect(applyWhenEmpty))
		end

		-- Existing seats and seats created while the toggle is enabled.
		for _, instance in ipairs(workspace:GetDescendants()) do
			disableSeatTouch(instance)
			disableVehicleSeat(instance)
		end
		table.insert(binding.connections, workspace.DescendantAdded:Connect(function(instance)
			disableSeatTouch(instance)
			disableVehicleSeat(instance)
		end))
	end

	local function stopFlight()
		if flightConnection then flightConnection:Disconnect() flightConnection = nil end
		if velocity then velocity:Destroy() velocity = nil end
		if gyro then gyro:Destroy() gyro = nil end
		if humanoid and flightOriginal then
			humanoid.PlatformStand = flightOriginal.PlatformStand
			humanoid.AutoRotate = flightOriginal.AutoRotate
		end
		flightOriginal = nil
	end

	-- Infinite Jump: use Roblox's JumpRequest signal so keyboard and mobile
	-- jump-button input both work. The first jump remains under Roblox control.
	local JUMP_REQUEST_INTERVAL = 0.25
	local lastJumpRequestAt = -math.huge
	local lastJumpCharacter = nil

	table.insert(connections, UserInputService.JumpRequest:Connect(function()
		if destroyed or not hub.State.player_infinite_jump or hub.State.floating_fly then
			return
		end

		local jumpCharacter = player.Character
		local jumpHumanoid = jumpCharacter and jumpCharacter:FindFirstChildOfClass("Humanoid")
		local rootPart = jumpCharacter and jumpCharacter:FindFirstChild("HumanoidRootPart")
		if not jumpHumanoid or not rootPart or jumpHumanoid.Health <= 0 or jumpHumanoid.Sit
			or jumpHumanoid.PlatformStand or not jumpHumanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping) then
			return
		end

		if jumpCharacter ~= lastJumpCharacter then
			lastJumpCharacter = jumpCharacter
			lastJumpRequestAt = -math.huge
		end

		local now = os.clock()
		if now - lastJumpRequestAt < JUMP_REQUEST_INTERVAL then
			return
		end
		lastJumpRequestAt = now

		-- Do not replace the normal grounded jump; only add jumps while airborne.
		if jumpHumanoid.FloorMaterial ~= Enum.Material.Air then
			return
		end

		local jumpSpeed = jumpHumanoid.UseJumpPower and jumpHumanoid.JumpPower
			or math.sqrt(2 * math.max(0, workspace.Gravity) * math.max(0, jumpHumanoid.JumpHeight))
		if jumpSpeed <= 0 then
			return
		end

		local currentVelocity = rootPart.AssemblyLinearVelocity
		jumpHumanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		rootPart.AssemblyLinearVelocity = Vector3.new(currentVelocity.X, jumpSpeed, currentVelocity.Z)
	end))

	local function unbindWalkspeed()
		if walkspeedConnection then
			walkspeedConnection:Disconnect()
			walkspeedConnection = nil
		end
	end

	local function bindWalkspeed(targetHumanoid)
		unbindWalkspeed()
		if not targetHumanoid then return end

		local desired = hub.State.player_walkspeed
		if targetHumanoid.WalkSpeed ~= desired then
			targetHumanoid.WalkSpeed = desired
		end

		-- LT2 or another client-side script can overwrite WalkSpeed after it is set.
		-- Reapply the latest slider value, while guarding against respawns and cleanup.
		walkspeedConnection = targetHumanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
			if destroyed or humanoid ~= targetHumanoid or not targetHumanoid.Parent then return end
			if targetHumanoid.WalkSpeed == hub.State.player_walkspeed then return end
			task.defer(function()
				local latest = hub.State.player_walkspeed
				if not destroyed and humanoid == targetHumanoid and targetHumanoid.Parent == character
					and targetHumanoid.WalkSpeed ~= latest then
					targetHumanoid.WalkSpeed = latest
				end
			end)
		end)
	end

	local function restoreCharacter()
		stopFlight()
		-- Restore every seat's original CanTouch value and stop monitoring seats.
		unbindDisableSits()
		-- Disconnect enforcement before restoring the character's original values.
		unbindWalkspeed()
		if humanoid and original then
			humanoid.WalkSpeed = original.WalkSpeed
			humanoid.JumpPower = original.JumpPower
			humanoid.JumpHeight = original.JumpHeight
			humanoid.UseJumpPower = original.UseJumpPower
		end
		humanoid, root, original = nil, nil, nil
	end

	local function startFlight()
		if not hub.State.floating_fly or not humanoid or not root or flightConnection then return end
		flightOriginal = { PlatformStand = humanoid.PlatformStand, AutoRotate = humanoid.AutoRotate }
		humanoid.PlatformStand = true
		humanoid.AutoRotate = false
		velocity = Instance.new("BodyVelocity")
		velocity.Name = "EvianFlightVelocity"
		velocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
		velocity.Velocity = Vector3.zero
		velocity.Parent = root
		gyro = Instance.new("BodyGyro")
		gyro.Name = "EvianFlightGyro"
		gyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
		gyro.P = 1e4
		gyro.CFrame = root.CFrame
		gyro.Parent = root
		flightConnection = runService.RenderStepped:Connect(function()
			local camera = workspace.CurrentCamera
			if not camera then velocity.Velocity = Vector3.zero return end
			-- PlayerModule supplies the same keyboard, gamepad and touch input as walking.
			local direction
			if controls then
				direction = camera.CFrame:VectorToWorldSpace(controls:GetMoveVector())
			else
				-- Keep flight usable if the standard PlayerModule is unavailable.
				local move = humanoid.MoveDirection
				local look, right = camera.CFrame.LookVector, camera.CFrame.RightVector
				local flatLook = Vector3.new(look.X, 0, look.Z)
				local flatRight = Vector3.new(right.X, 0, right.Z)
				local forward = flatLook.Magnitude > 0 and move:Dot(flatLook.Unit) or 0
				local sideways = flatRight.Magnitude > 0 and move:Dot(flatRight.Unit) or 0
				direction = look * forward + right * sideways
			end
			velocity.Velocity = direction * hub.State.player_fly_speed
			gyro.CFrame = camera.CFrame
		end)
	end

	local function refreshCharacter()
		if not character then return end
		local nextHumanoid = character:FindFirstChildOfClass("Humanoid")
		local nextRoot = character:FindFirstChild("HumanoidRootPart")
		if nextHumanoid ~= humanoid then
			restoreCharacter()
			humanoid = nextHumanoid
			if humanoid then
				original = { WalkSpeed = humanoid.WalkSpeed, JumpPower = humanoid.JumpPower,
					JumpHeight = humanoid.JumpHeight, UseJumpPower = humanoid.UseJumpPower }
				-- Match the Walkspeed slider to the character's real starting value.
				-- This keeps execution neutral even if the game uses a non-standard base speed.
				if hub.Controls.player_walkspeed then
					hub.Controls.player_walkspeed.set(original.WalkSpeed, true)
				end
				bindWalkspeed(humanoid)
				bindDisableSits(humanoid)
				-- Do not change the game's jump mode or jump strength on execution.
				-- The jump slider only takes control after the user changes it.
			end
		end
		if nextRoot ~= root then stopFlight() root = nextRoot end
		startFlight()
	end

	local function bindCharacter(nextCharacter)
		disconnectAll(characterConnections)
		restoreCharacter()
		character = nextCharacter
		if not character then return end
		table.insert(characterConnections, character.ChildAdded:Connect(refreshCharacter))
		table.insert(characterConnections, character.ChildRemoved:Connect(function(child)
			if child == humanoid or child == root then
				-- ChildRemoved fires after the child has left the character.
				refreshCharacter()
			end
		end))
		refreshCharacter()
	end

	table.insert(connections, player.CharacterAdded:Connect(bindCharacter))
	table.insert(connections, player.CharacterRemoving:Connect(function(oldCharacter)
		if oldCharacter == character then bindCharacter(nil) end
	end))
	table.insert(connections, { Disconnect = hub:On("player_walkspeed", function(value)
		if humanoid then humanoid.WalkSpeed = value end
	end) })
	table.insert(connections, { Disconnect = hub:On("player_jump_height", function(value)
		if humanoid then
			humanoid.UseJumpPower = true
			humanoid.JumpPower = value
		end
	end) })
	table.insert(connections, { Disconnect = hub:On("player_disable_sits", function(enabled)
		if enabled then bindDisableSits() else unbindDisableSits() end
	end) })
	table.insert(connections, { Disconnect = hub:On("player_btools", function()
		setBtoolsEnabled(not btoolsEnabled)
	end) })
	table.insert(connections, { Disconnect = hub:On("player_hard_dragger", function(enabled)
		HardDragger.setEnabled(enabled)
	end) })
	table.insert(connections, { Disconnect = hub:On("floating_fly", function(on)
		if on then startFlight() else stopFlight() end
	end) })
	bindCharacter(player.Character)
	HardDragger.setEnabled(hub.State.player_hard_dragger == true)

	task.spawn(function()
		local playerScripts = player:WaitForChild("PlayerScripts", 10)
		local playerModule = playerScripts and playerScripts:WaitForChild("PlayerModule", 10)
		if playerModule then
			local ok, result = pcall(function() return require(playerModule):GetControls() end)
			if ok and not destroyed then controls = result end
		end
	end)

	return function()
		if destroyed then return end
		destroyed = true
		HardDragger.cleanup()
		cleanupBtools()
		disconnectAll(connections)
		disconnectAll(characterConnections)
		restoreCharacter()
		character = nil
	end
end

local stopMovement = startMovement(Hub, LocalPlayer, game:GetService("RunService"))
screenGui.Destroying:Connect(stopMovement)


---------------------------------------------------------------------
-- VISUALS: local-client lighting, world and wire modifications
---------------------------------------------------------------------
local function startVisuals(hub)
	local Lighting = game:GetService("Lighting")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local active = true
	local listeners = {}
	local values = {
		AlwaysDay = true, AlwaysNight = false, RemoveFog = false, Shadows = false,
		Bridge = false, RemoveBoulders = false, WalkOnWater = false, RemoveWater = false,
		LongWire = false,
	}

	local function notify(message, kind)
		if active then toast(kind or "info", "Visuals · " .. message) end
	end

	-- Save the latest value supplied by the game while enforcing our local value.
	local function overrideProperty(object, property, desired)
		local entry = {
			object = object, property = property, original = object[property],
			desired = desired, active = true, connection = nil,
		}
		entry.connection = object:GetPropertyChangedSignal(property):Connect(function()
			if not entry.active or not object.Parent and object ~= Lighting then return end
			local ok, current = pcall(function() return object[property] end)
			if not ok or current == entry.desired then return end
			entry.original = current
			pcall(function() object[property] = entry.desired end)
		end)
		if object[property] ~= desired then object[property] = desired end
		return entry
	end

	local function restoreProperty(entry)
		if not entry then return end
		entry.active = false
		if entry.connection then entry.connection:Disconnect() entry.connection = nil end
		pcall(function()
			if entry.object[entry.property] == entry.desired then
				entry.object[entry.property] = entry.original
			end
		end)
	end

	local clockOverride, shadowsOverride
	local function updateClock()
		local desired = values.AlwaysDay and 12 or (values.AlwaysNight and 0 or nil)
		if desired == nil then
			restoreProperty(clockOverride)
			clockOverride = nil
		elseif not clockOverride then
			clockOverride = overrideProperty(Lighting, "ClockTime", desired)
		else
			clockOverride.desired = desired
			if Lighting.ClockTime ~= desired then Lighting.ClockTime = desired end
		end
	end

	local fogOverrides, fogAdded, fogRemoved = {}, nil, nil
	local fogSession
	local function addFog(atmosphere)
		if not atmosphere:IsA("Atmosphere") or fogOverrides[atmosphere] then return end
		fogOverrides[atmosphere] = {
			overrideProperty(atmosphere, "Density", 0),
			overrideProperty(atmosphere, "Haze", 0),
		}
	end
	local function removeFog(atmosphere)
		local entries = fogOverrides[atmosphere]
		if not entries then return end
		fogOverrides[atmosphere] = nil
		for _, entry in ipairs(entries) do restoreProperty(entry) end
	end
	local function stopNoFog()
		fogSession = nil
		if fogAdded then fogAdded:Disconnect() fogAdded = nil end
		if fogRemoved then fogRemoved:Disconnect() fogRemoved = nil end
		for atmosphere in pairs(fogOverrides) do removeFog(atmosphere) end
		for _, entry in ipairs(fogOverrides[Lighting] or {}) do restoreProperty(entry) end
		fogOverrides[Lighting] = nil
	end
	local function startNoFog()
		if fogSession then return end
		local session = {}
		fogSession = session
		fogOverrides[Lighting] = {
			overrideProperty(Lighting, "FogStart", 100000),
			overrideProperty(Lighting, "FogEnd", 1000000),
		}
		fogAdded = Lighting.ChildAdded:Connect(function(child)
			if active and fogSession == session and child.Parent == Lighting then addFog(child) end
		end)
		fogRemoved = Lighting.ChildRemoved:Connect(function(child)
			if fogSession == session and child.Parent ~= Lighting then removeFog(child) end
		end)
		for _, child in ipairs(Lighting:GetChildren()) do addFog(child) end
	end

	local World = {
		parts = {}, connection = nil, removing = nil, session = nil,
		bridge = nil, bridgeConnection = nil, wire = {}, wireConnection = nil, wireSession = nil,
	}
	local function regionOf(object)
		local node = object
		while node and node.Parent ~= workspace do node = node.Parent end
		return node
	end
	local function descendantOfNamed(object, ancestor, name)
		local node = object
		while node and node ~= ancestor do
			if node.Name == name then return true end
			node = node.Parent
		end
		return false
	end
	local function isWater(part)
		if not part:IsA("BasePart") or part.Name ~= "Water" then return false end
		local region = regionOf(part)
		if not region then return false end
		if region.Name == "Water" and region ~= part then return true end
		return region.Name == "Bridge" and descendantOfNamed(part, region, "WaterModel")
	end
	local function isBoulder(part)
		if not part:IsA("BasePart") then return false end
		local region = regionOf(part)
		if not region then return false end
		if region.Name == "Region_Mountainside" then
			return descendantOfNamed(part, region, "BoulderRegen")
				and descendantOfNamed(part, region, "Boulder")
		end
		return (region.Name == "Region_Snow" or region.Name == "Region_Volcano")
			and descendantOfNamed(part, region, "PartSpawner")
	end
	local function releaseWorldPart(part)
		local entries = World.parts[part]
		if not entries then return end
		World.parts[part] = nil
		for _, entry in pairs(entries) do restoreProperty(entry) end
	end
	local function setWorldProperty(entries, part, property, desired)
		local entry = entries[property]
		if desired == nil then
			if entry then restoreProperty(entry) entries[property] = nil end
		elseif not entry then
			entries[property] = overrideProperty(part, property, desired)
		else
			entry.desired = desired
			if part[property] ~= desired then part[property] = desired end
		end
	end
	local function updateWorldPart(part)
		local boulder = values.RemoveBoulders and isBoulder(part)
		local water = isWater(part) and (values.RemoveWater or values.WalkOnWater)
		if not boulder and not water then releaseWorldPart(part) return end
		local entries = World.parts[part] or {}
		World.parts[part] = entries
		setWorldProperty(entries, part, "LocalTransparencyModifier",
			(boulder or (water and values.RemoveWater)) and 1 or nil)
		local collision
		if boulder then collision = false
		elseif water then collision = values.WalkOnWater end
		setWorldProperty(entries, part, "CanCollide", collision)
		local touch
		if boulder or (water and values.RemoveWater) then touch = false end
		setWorldProperty(entries, part, "CanTouch", touch)
	end

	local function findBridgeBase()
		local node = workspace
		for _, name in ipairs({"Bridge", "VerticalLiftBridge", "Lift", "Base"}) do
			node = node:FindFirstChild(name)
			if not node then return nil end
		end
		return node:IsA("BasePart") and node or nil
	end
	local function releaseBridge()
		if World.bridgeConnection then World.bridgeConnection:Disconnect() World.bridgeConnection = nil end
		local entry = World.bridge
		World.bridge = nil
		if not entry then return end
		entry.active = false
		pcall(function()
			if entry.part.CFrame == entry.target then entry.part.CFrame = entry.original end
		end)
	end
	local function updateBridge()
		if not values.Bridge then releaseBridge() return end
		local base = findBridgeBase()
		if World.bridge and World.bridge.part == base then return end
		releaseBridge()
		if not base then return end
		local root = base.AssemblyRootPart or base
		if not root.Anchored then return end
		local entry = {part = base, original = base.CFrame, active = true}
		entry.target = entry.original + Vector3.new(0, -26, 0)
		World.bridge = entry
		World.bridgeConnection = base:GetPropertyChangedSignal("CFrame"):Connect(function()
			if not entry.active then return end
			local current = base.CFrame
			if current ~= entry.target then
				entry.original = current
				base.CFrame = entry.target
			end
		end)
		base.CFrame = entry.target
	end
	local function stopWorld()
		World.session = nil
		if World.connection then World.connection:Disconnect() World.connection = nil end
		if World.removing then World.removing:Disconnect() World.removing = nil end
		releaseBridge()
		for part in pairs(World.parts) do releaseWorldPart(part) end
	end
	local function refreshWorld()
		if not (values.Bridge or values.RemoveBoulders or values.WalkOnWater or values.RemoveWater) then
			stopWorld()
			return
		end
		if not World.session then
			local session = {}
			World.session = session
			World.connection = workspace.DescendantAdded:Connect(function(object)
				if World.session ~= session then return end
				if object:IsA("BasePart") then updateWorldPart(object) end
				if values.Bridge and not World.bridge then updateBridge() end
			end)
			World.removing = workspace.DescendantRemoving:Connect(function(object)
				task.defer(function()
					if World.session ~= session or object:IsDescendantOf(workspace) then return end
					releaseWorldPart(object)
					if World.bridge and object == World.bridge.part then releaseBridge() end
				end)
			end)
		end
		updateBridge()
		for _, object in ipairs(workspace:GetDescendants()) do
			if object:IsA("BasePart") then updateWorldPart(object) end
		end
		for part in pairs(World.parts) do
			if not part:IsDescendantOf(workspace) then releaseWorldPart(part) end
		end
	end

	local function isWireLimit(valueObject)
		if valueObject.Name ~= "MaxLength"
			or not (valueObject:IsA("NumberValue") or valueObject:IsA("IntValue")) then return false end
		local info = valueObject.Parent
		local item = info and info.Parent
		if not info or info.Name ~= "OtherInfo" or not item then return false end
		local kind = item:FindFirstChild("Type")
		return string.find(string.lower(item.Name), "wire", 1, true) ~= nil
			or (kind and kind:IsA("StringValue") and kind.Value == "Wire")
	end
	local function stopLongWire()
		World.wireSession = nil
		if World.wireConnection then World.wireConnection:Disconnect() World.wireConnection = nil end
		for valueObject, entry in pairs(World.wire) do
			restoreProperty(entry)
			World.wire[valueObject] = nil
		end
	end
	local function startLongWire()
		if World.wireSession then return end
		local session = {}
		World.wireSession = session
		local purchasables = ReplicatedStorage:FindFirstChild("Purchasables")
		if not purchasables then
			notify("Purchasables data not found; Long Wire cannot be applied in this server.", "warn")
			return
		end
		local function addLimit(valueObject)
			if World.wireSession ~= session or World.wire[valueObject] or not isWireLimit(valueObject) then return end
			World.wire[valueObject] = overrideProperty(valueObject, "Value", math.max(valueObject.Value * 10, 1000))
		end
		World.wireConnection = purchasables.DescendantAdded:Connect(addLimit)
		for _, valueObject in ipairs(purchasables:GetDescendants()) do addLimit(valueObject) end
		if not next(World.wire) then
			notify("No matching wire-length setting was found; Long Wire may not work in this server.", "warn")
		end
	end

	local function apply(key, enabled)
		values[key] = enabled
		if key == "AlwaysDay" or key == "AlwaysNight" then
			updateClock()
		elseif key == "RemoveFog" then
			if enabled then startNoFog() else stopNoFog() end
		elseif key == "Shadows" then
			-- This control is a shadow-removal switch: ON removes shadows; OFF restores them.
			if enabled then
				if not shadowsOverride then
					shadowsOverride = overrideProperty(Lighting, "GlobalShadows", false)
				else
					shadowsOverride.desired = false
					if Lighting.GlobalShadows then Lighting.GlobalShadows = false end
				end
			else
				restoreProperty(shadowsOverride)
				shadowsOverride = nil
			end
		elseif key == "Bridge" or key == "RemoveBoulders" or key == "WalkOnWater" or key == "RemoveWater" then
			refreshWorld()
			if key == "Bridge" and enabled and not World.bridge then
				notify("Bridge was not found or is not anchored; it may not move in this server.", "warn")
			end
		elseif key == "LongWire" then
			if enabled then startLongWire() else stopLongWire() end
		end
	end

	local function bindToggle(id, key)
		listeners[#listeners + 1] = hub:On(id, function(enabled)
			if not active then return end
			enabled = enabled == true
			if values[key] == enabled then return end
			apply(key, enabled)
		end)
	end

	-- These are the original GUI's existing segmented controls; keep their layout and options.
	listeners[#listeners + 1] = hub:On("visuals_day_night", function(option)
		if not active then return end
		local day = option == "Always day"
		local night = option == "Always night"
		if values.AlwaysDay ~= day then apply("AlwaysDay", day) end
		if values.AlwaysNight ~= night then apply("AlwaysNight", night) end
	end)

	bindToggle("visuals_remove_fog", "RemoveFog")
	bindToggle("visuals_shadows", "Shadows")
	bindToggle("visuals_bridge_visibility", "Bridge")
	bindToggle("visuals_remove_boulders", "RemoveBoulders")
	listeners[#listeners + 1] = hub:On("visuals_water_mode", function(option)
		if not active then return end
		local walk = option == "Walk water"
		local remove = option == "Remove"
		if values.WalkOnWater ~= walk then apply("WalkOnWater", walk) end
		if values.RemoveWater ~= remove then apply("RemoveWater", remove) end
	end)
	bindToggle("visuals_long_wire", "LongWire")

	-- Apply the same defaults already displayed by the original controls.
	apply("AlwaysDay", true)
	apply("RemoveFog", false)
	apply("Shadows", false)
	apply("Bridge", false)

	return function()
		if not active then return end
		active = false
		for _, disconnect in ipairs(listeners) do pcall(disconnect) end
		table.clear(listeners)
		restoreProperty(clockOverride)
		clockOverride = nil
		restoreProperty(shadowsOverride)
		shadowsOverride = nil
		stopNoFog()
		stopWorld()
		stopLongWire()
	end
end


local stopVisuals = startVisuals(Hub)
screenGui.Destroying:Connect(stopVisuals)

---------------------------------------------------------------------
-- GET TREE: adapted to Evian Hub's current runtime and lifecycle
---------------------------------------------------------------------
local GetTree = (function()
    local classes = {
        Oak = "Generic", Birch = "Birch", Cherry = "Cherry", Elm = "Oak",
        Walnut = "Walnut", Koa = "Koa", Fir = "Fir", Pine = "Pine",
        Palm = "Palm", Volcano = "Volcano", Snowglow = "SnowGlow",
        Gold = "GoldSwampy", Zombie = "GreenSwampy", Cavecrawler = "CaveCrawler",
        Frost = "Frost", Phantom = "Phantom", ["Blue Spruce"] = "BlueSpruce",
        Spooky = "Spooky", Sinister = "SpookyNeon",
    }
    -- Approximate locations from older LT2 code, used only if no target is loaded.
    local treeAreas = {
        Pine = Vector3.new(897.5, 60, 1196.5),
        GreenSwampy = Vector3.new(-1209, 132, -801),
        GoldSwampy = Vector3.new(-1209, 132, -801),
        SnowGlow = Vector3.new(-1112, 6, -893),
    }
    local current = nil

    local destroyed = false

    local function notify(text, kind)
        pcall(function()
            toast(kind or "info", "Get Tree · " .. tostring(text))
        end)
    end

    local function stop()
        if not current or current.cancelled then return end
        current.cancelled = true
        notify("Stopping...")
    end

    local function alive(job)
        return not destroyed and not job.cancelled and Hub.State.floating_fly ~= true and LocalPlayer.Character == job.character
            and job.root.Parent == job.character and job.humanoid.Parent == job.character
            and job.humanoid.Health > 0
    end

    local function findTrunk(model)
        for _, part in ipairs(model:GetChildren()) do
            if part:IsA("BasePart") and part.Name == "WoodSection" then
                local id = part:FindFirstChild("ID")
                if id and id:IsA("ValueBase") and id.Value == 1 and part.Size.Y > 0.5 then
                    return part
                end
            end
        end
    end

    -- Sum the sizes of the trunk and branches as an estimate of wood volume.
    -- Scan only trees that are currently loaded and eligible to be cut.
    local function treeWoodVolume(model)
        local volume = 0
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") and part.Name == "WoodSection" then
                local size = part.Size
                volume += size.X * size.Y * size.Z
            end
        end
        return volume
    end

    local function findTree(class, origin, attempted)
        local chosen, trunk, largest, distance = nil, nil, -1, math.huge
        local counts = {matching = 0, owned = 0, ownerMissing = 0, noCut = 0, noTrunk = 0}
        for _, region in ipairs(workspace:GetChildren()) do
            if region.Name == "TreeRegion" then
                for _, model in ipairs(region:GetChildren()) do
                    if model:IsA("Model") and not attempted[model] then
                        local treeClass = model:FindFirstChild("TreeClass")
                        if treeClass and treeClass:IsA("StringValue") and treeClass.Value == class then
                            counts.matching += 1
                            local owner = model:FindFirstChild("Owner")
                            local cut = model:FindFirstChild("CutEvent")
                            local part = findTrunk(model)
                            if not owner or not owner:IsA("ObjectValue") then
                                counts.ownerMissing += 1
                            elseif owner.Value ~= nil then
                                counts.owned += 1
                            elseif not cut then
                                counts.noCut += 1
                            elseif not part then
                                counts.noTrunk += 1
                            else
                                local volume = treeWoodVolume(model)
                                local d = (part.Position - origin).Magnitude
                                if volume > largest or (volume == largest and d < distance) then
                                    chosen, trunk, largest, distance = model, part, volume, d
                                end
                            end
                        end
                    end
                end
            end
        end
        return chosen, trunk, counts
    end

    -- Search around the base for walkable ground, room for the character and
    -- an unobstructed path to the trunk. Terrain and replicated parts may still
    -- change after this check, so recheck before correcting the position.
    local function findApproach(job, tree, trunk)
        local base = trunk.CFrame:PointToWorldSpace(Vector3.new(0, -trunk.Size.Y / 2 + 0.3, 0))
        local groundParams = RaycastParams.new()
        groundParams.FilterType = Enum.RaycastFilterType.Exclude
        groundParams.FilterDescendantsInstances = job.snowSupport and {job.character, tree, job.snowSupport} or {job.character, tree}
        groundParams.RespectCanCollide = true
        groundParams.IgnoreWater = true
        local pathParams = RaycastParams.new()
        pathParams.FilterType = Enum.RaycastFilterType.Exclude
        pathParams.FilterDescendantsInstances = job.snowSupport and {job.character, job.snowSupport} or {job.character}
        pathParams.RespectCanCollide = true
        pathParams.IgnoreWater = true
        local overlapParams = OverlapParams.new()
        overlapParams.FilterType = Enum.RaycastFilterType.Exclude
        overlapParams.FilterDescendantsInstances = job.snowSupport and {job.character, job.snowSupport} or {job.character}
        overlapParams.RespectCanCollide = true
        local height = math.max(3, job.humanoid.HipHeight + job.root.Size.Y / 2 + 0.25)
        local radius = math.max(4, math.max(trunk.Size.X, trunk.Size.Z) / 2 + 2)
        for ring = 0, 2 do
            local r = radius + ring * 2
            if r > 16 then break end
            for step = 0, 15 do
                local angle = step * math.pi / 8
                local center = base + Vector3.new(math.cos(angle) * r, 0, math.sin(angle) * r)
                local floor = workspace:Raycast(center + Vector3.new(0, 5, 0), Vector3.new(0, -15, 0), groundParams)
                if floor and floor.Normal.Y >= 0.55 and math.abs(floor.Position.Y - base.Y) <= 5 then
                    local standing = floor.Position + Vector3.new(0, height, 0)
                    local clearance = workspace:GetPartBoundsInBox(CFrame.new(standing), Vector3.new(3, 4, 3), overlapParams)
                    if #clearance == 0 then
                        local aim = base + Vector3.new(0, 0.5, 0)
                        local obstacle = workspace:Raycast(standing, aim - standing, pathParams)
                        if not obstacle or obstacle.Instance == trunk or obstacle.Instance:IsDescendantOf(tree) then
                            return standing
                        end
                    end
                end
            end
        end
        return nil
    end

    local function axeStats(tool, class, axeClasses)
        local name = tool:FindFirstChild("ToolName")
        if not name or not name:IsA("StringValue") then return end
        local module = axeClasses:FindFirstChild("AxeClass_" .. name.Value)
        if not module or not module:IsA("ModuleScript") then return end
        local ok, stats = pcall(function()
            local definition = require(module)
            return definition.new()
        end)
        if not ok or type(stats) ~= "table" then return end
        local special = type(stats.SpecialTrees) == "table" and stats.SpecialTrees[class]
        local damage = type(special) == "table" and special.Damage or stats.Damage
        local cooldown = type(special) == "table" and special.SwingCooldown or stats.SwingCooldown
        if type(damage) ~= "number" or damage <= 0 or type(cooldown) ~= "number" or cooldown <= 0 then return end
        return {damage = damage, cooldown = math.max(cooldown, 0.1)}
    end

    local function findAxe(job, class, axeClasses)
        local bestTool, bestStats
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        for _, container in ipairs({job.character, backpack}) do
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") then
                    local stats = axeStats(item, class, axeClasses)
                    if stats and (not bestStats or stats.damage > bestStats.damage) then
                        bestTool, bestStats = item, stats
                    end
                end
            end
        end
        return bestTool, bestStats
    end

    local function snapshotLogs(logs)
        local existing = {}
        for _, model in ipairs(logs:GetChildren()) do existing[model] = true end
        return existing
    end

    local function findNewOwnedTree(logs, existing, class, cutPosition)
        for _, model in ipairs(logs:GetChildren()) do
            if model:IsA("Model") and not existing[model] then
                local treeClass = model:FindFirstChild("TreeClass")
                local owner = model:FindFirstChild("Owner")
                local section = model:FindFirstChild("WoodSection")
                if treeClass and treeClass:IsA("StringValue") and treeClass.Value == class
                    and owner and owner:IsA("ObjectValue") and owner.Value == LocalPlayer
                    and section and section:IsA("BasePart") and section.Size.Y > 0.5
                    and (section.Position - cutPosition).Magnitude <= 60 then
                    return model, section
                end
            end
        end
    end

    local function describeNewLogs(logs, existing, class)
        local total, sameClass, owned = 0, 0, 0
        for _, model in ipairs(logs:GetChildren()) do
            if model:IsA("Model") and not existing[model] then
                total += 1
                local treeClass = model:FindFirstChild("TreeClass")
                local owner = model:FindFirstChild("Owner")
                if treeClass and treeClass:IsA("StringValue") and treeClass.Value == class then
                    sameClass += 1
                    if owner and owner:IsA("ObjectValue") and owner.Value == LocalPlayer then owned += 1 end
                end
            end
        end
        return "new=" .. total .. ", matching=" .. sameClass .. ", owned=" .. owned
    end

    -- Snowglow grows in the flooded river tunnel. The temporary local support
    -- prevents a missing or streamed-out floor from letting the player fall.
    local function clearSnowGuard(job)
        if job.snowHealthConn then job.snowHealthConn:Disconnect(); job.snowHealthConn = nil end
        if job.snowSupport then job.snowSupport:Destroy(); job.snowSupport = nil end
    end

    local function positionSnowSupport(job, position)
        local height = math.max(3, job.humanoid.HipHeight + job.root.Size.Y / 2 + 0.25)
        job.snowSupport.CFrame = CFrame.new(position - Vector3.new(0, height + 0.45, 0))
    end

    local function startSnowGuard(job, position)
        clearSnowGuard(job)
        local platform = Instance.new("Part")
        platform.Name = "EvianSnowglowSupport"
        platform.Size = Vector3.new(8, 1, 8)
        platform.Anchored = true
        platform.CanCollide = true
        platform.CanTouch = false
        platform.Transparency = 1
        platform.CastShadow = false
        job.snowSupport = platform
        positionSnowSupport(job, position)
        platform.Parent = workspace
        local lastHealth = job.humanoid.Health
        job.snowHealthConn = job.humanoid.HealthChanged:Connect(function(health)
            if job.cleaned or job.cancelled then return end
            if health < lastHealth then
                job.snowHazard = true
                job.cancelled = true
                if LocalPlayer.Character == job.character and job.root.Parent == job.character then
                    pcall(function() job.root.CFrame = job.origin end)
                end
            end
            lastHealth = health
        end)
    end

    local function run(job, class, amount)
        local storage = game:GetService("ReplicatedStorage")
        local interaction, proxy, drag, requestOwner, axeClasses, logs
        -- Replication can finish after the GUI loads. Allow a short, cancellable wait.
        local deadline = os.clock() + 3
        repeat
            if not alive(job) then return "Stopped." end
            interaction = storage:FindFirstChild("Interaction")
            proxy = interaction and interaction:FindFirstChild("RemoteProxy")
            drag = interaction and interaction:FindFirstChild("ClientIsDragging")
            requestOwner = interaction and interaction:FindFirstChild("ClientRequestOwnership")
            axeClasses = storage:FindFirstChild("AxeClasses")
            logs = workspace:FindFirstChild("LogModels")
            if proxy and proxy:IsA("RemoteEvent") and drag and drag:IsA("RemoteEvent")
                and axeClasses and logs then break end
            if os.clock() >= deadline then break end
            task.wait(0.2)
        until false
        local problems = {}
        local function check(label, object, expectedClass)
            if not object then
                table.insert(problems, label .. " missing")
            elseif expectedClass and not object:IsA(expectedClass) then
                table.insert(problems, label .. " is " .. object.ClassName)
            end
        end
        if not interaction then
            check("Interaction", nil)
        else
            check("RemoteProxy", proxy, "RemoteEvent")
            check("ClientIsDragging", drag, "RemoteEvent")
        end
        check("AxeClasses", axeClasses)
        check("LogModels", logs)
        if #problems > 0 then
            local details = table.concat(problems, "; ")
            warn("Evian Get Tree controls: " .. details)
            return "Controls: " .. details
        end
        -- Some LT2 clients use ClientIsDragging without ClientRequestOwnership.
        if requestOwner and not requestOwner:IsA("RemoteEvent") then requestOwner = nil end
        local axe, stats = findAxe(job, class, axeClasses)
        if not axe then return "An axe with usable stats is needed." end
        job.previousTool = job.character:FindFirstChildOfClass("Tool")
        job.equippedTool = axe
        job.humanoid:EquipTool(axe)
        job.changedTool = true
        if axe.Parent ~= job.character then return "Could not equip the selected axe." end
        local attempted, completed, triedStreaming = {}, 0, false
        for index = 1, amount do
            if not alive(job) then return "Stopped. Requested " .. completed .. " tree(s)." end
            notify("Finding " .. job.name .. " (" .. index .. "/" .. amount .. ")...")
            local tree, trunk, counts = findTree(class, job.origin.Position, attempted)
            local area = treeAreas[class]
            if not tree and not triedStreaming and workspace.StreamingEnabled and area then
                triedStreaming = true
                notify("Loading the selected tree area...")
                -- The request may not load every part; avoid moving the character until a tree is found.
                pcall(function() LocalPlayer:RequestStreamAroundAsync(area, 5) end)
                if not alive(job) then return "Stopped. Requested " .. completed .. " tree(s)." end
                tree, trunk, counts = findTree(class, job.origin.Position, attempted)
            end
            local approach, blocked = nil, 0
            while tree and alive(job) do
                if class == "SnowGlow" and workspace.StreamingEnabled then
                    pcall(function() LocalPlayer:RequestStreamAroundAsync(trunk.Position, 5) end)
                    if not alive(job) then break end
                    if not tree.Parent or trunk.Parent ~= tree then
                        return "Snowglow unloaded before cutting; try moving closer."
                    end
                end
                approach = findApproach(job, tree, trunk)
                if approach and class == "SnowGlow" and approach.Y <= workspace.FallenPartsDestroyHeight + 10 then
                    approach = nil
                end
                if approach then break end
                attempted[tree] = true
                blocked += 1
                if blocked % 3 == 0 then task.wait() end
                if not alive(job) then break end
                tree, trunk, counts = findTree(class, job.origin.Position, attempted)
            end
            if not alive(job) then return "Stopped. Requested " .. completed .. " tree(s)." end
            if not tree then
                if blocked > 0 then
                    return "No clear spot near " .. blocked .. " " .. class .. " tree(s); stopped."
                elseif counts.matching == 0 then
                    return "Requested " .. completed .. "; no " .. class .. " trees loaded. Try closer to that area."
                end
                local details = "owned=" .. counts.owned .. ", owner missing=" .. counts.ownerMissing
                    .. ", no cut=" .. counts.noCut .. ", no trunk=" .. counts.noTrunk
                warn("Evian Get Tree " .. class .. ": " .. details)
                return "No eligible " .. class .. " trees (" .. details .. ")."
            end
            attempted[tree] = true
            local cutPosition = trunk.Position
            local existing = snapshotLogs(logs)
            if class == "SnowGlow" then startSnowGuard(job, approach) end
            job.root.CFrame = CFrame.new(approach)
            task.wait(0.3)
            if not alive(job) then return "Stopped. Requested " .. completed .. " tree(s)." end
            local deadline, nextHit = os.clock() + math.clamp(stats.cooldown * 120, 30, 120), 0
            local felled, section, hits = nil, nil, 0
            notify("Chopping " .. job.name .. " (" .. index .. "/" .. amount .. ")...")
            local cutData = {
                tool = axe, height = 0.3, sectionId = 1,
                faceVector = Vector3.new(1, 0, 0), hitPoints = stats.damage,
                cooldown = stats.cooldown, cuttingClass = "Axe",
            }
            while alive(job) and os.clock() < deadline do
                if class == "SnowGlow" and job.root.Position.Y < approach.Y - 5 then
                    job.root.CFrame = job.origin
                    return "Snowglow stopped because you started falling; returned to start."
                end
                felled, section = findNewOwnedTree(logs, existing, class, cutPosition)
                if felled then break end
                if axe.Parent ~= job.character then return "Axe was unequipped; stopped." end
                local owner = tree:FindFirstChild("Owner")
                if tree.Parent and owner and owner:IsA("ObjectValue")
                    and owner.Value ~= nil and owner.Value ~= LocalPlayer then
                    return "The tree belongs to another player; stopped."
                end
                if tree.Parent and trunk.Parent == tree and owner and owner:IsA("ObjectValue")
                    and (owner.Value == nil or owner.Value == LocalPlayer)
                    and tree:FindFirstChild("CutEvent") and os.clock() >= nextHit then
                    if (job.root.Position - approach).Magnitude > 2.5 then
                        approach = findApproach(job, tree, trunk)
                        if not approach or (class == "SnowGlow" and approach.Y <= workspace.FallenPartsDestroyHeight + 10) then
                            return "The area near the tree is blocked; stopped."
                        end
                        if job.snowSupport then positionSnowSupport(job, approach) end
                        job.root.CFrame = CFrame.new(approach)
                    end
                    proxy:FireServer(tree.CutEvent, cutData)
                    hits += 1
                    nextHit = os.clock() + stats.cooldown
                end
                task.wait(math.min(stats.cooldown, 0.2))
            end
            if not alive(job) then return "Stopped. Requested " .. completed .. " tree(s)." end
            if not felled then
                local details = describeNewLogs(logs, existing, class)
                local axeName = axe:FindFirstChild("ToolName")
                warn("Evian Get Tree " .. class .. ": hits=" .. hits .. ", axe="
                    .. tostring(axeName and axeName.Value or "unknown") .. ", damage=" .. stats.damage
                    .. ", cooldown=" .. stats.cooldown .. ", " .. details)
                return "Cut timed out (" .. hits .. " hits); check console for details."
            end
            notify("Bringing " .. job.name .. " (" .. index .. "/" .. amount .. ")...")
            local angle, radius = index * 2.4, 8 * math.sqrt(index)
            local destination = job.origin.Position + Vector3.new(math.cos(angle) * radius, 3, math.sin(angle) * radius)
            for _ = 1, 20 do
                if not alive(job) then return "Stopped. Requested " .. completed .. " tree(s)." end
                local owner = felled:FindFirstChild("Owner")
                if not felled.Parent or not section.Parent or not owner or owner.Value ~= LocalPlayer then
                    return "Lost access to the cut tree; stopped."
                end
                if requestOwner then requestOwner:FireServer(section) end
                drag:FireServer(felled)
                felled:PivotTo(felled:GetPivot() + (destination - section.Position))
                job.root.CFrame = job.origin
                if job.snowSupport then clearSnowGuard(job) end
                task.wait(0.05)
            end
            completed += 1
            if amount > 1 and completed < amount then
                notify("Requested " .. completed .. " of " .. amount .. " trees.")
            end
        end
        return "Requested " .. completed .. " tree(s). Check that they arrived."
    end

    local function cleanup(job)
        if job.cleaned then return end
        job.cleaned = true
        clearSnowGuard(job)
        if LocalPlayer.Character == job.character and job.root.Parent == job.character then
            pcall(function() job.root.CFrame = job.origin end)
            if job.changedTool and job.equippedTool.Parent == job.character
                and job.humanoid.Parent == job.character then
                pcall(function()
                    if job.previousTool and job.previousTool.Parent then
                        job.humanoid:EquipTool(job.previousTool)
                    else
                        job.humanoid:UnequipTools()
                    end
                end)
            end
        end
    end

    local function start(name, amount)
        if current then
            stop()
            return
        end
        if name == "Pink" then notify("Pink is unobtainable.", "warn"); return end
        local class = classes[name]
        if not class then notify("This tree type is not supported yet.", "warn"); return end
        if Hub.State.floating_fly == true then notify("Turn Fly off before using Get Tree.", "warn"); return end
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root or humanoid.Health <= 0 then
            notify("Your character is not ready."); return
        end
        local job = {character = character, humanoid = humanoid, root = root,
            origin = root.CFrame, cancelled = false, name = name}
        current = job
        local quantity = math.clamp(math.floor(amount), 1, 100)
        notify("Finding " .. name .. " (1/" .. quantity .. ")...")
        task.spawn(function()
            local ok, result = pcall(run, job, class, quantity)
            cleanup(job)
            if current == job then current = nil end
            if not job.destroyed then
                if not ok then
                    warn("Evian Get Tree:", result)
                    result = "Get Tree stopped. Check the console for details."
                elseif job.snowHazard then
                    result = "Snowglow stopped because your health dropped; returned to start."
                end
                notify(result, result:find("^Requested") and "ok" or "info")
            elseif not ok then
                warn("Evian Get Tree:", result)
            end
        end)
    end

    return {
        start = start,
        stop = stop,
        findApproach = findApproach,
        isActive = function() return current ~= nil end,
        cleanup = function()
            destroyed = true
            if current then
                current.cancelled = true
                current.destroyed = true
                cleanup(current)
                current = nil
            end
        end,
    }
end)()


Hub:On("wood_get_tree", function()
	GetTree.start(Hub.State.wood_tree_type or "Oak", Hub.State.wood_amount or 1)
end)
screenGui.Destroying:Connect(GetTree.cleanup)

---------------------------------------------------------------------
-- DISMEMBER TREE: original Old Evian Hub worker adapted to the current hub
---------------------------------------------------------------------
local DismemberTree = (function()
    local job, inputConn, touchConn
    local selecting = false
    local lastNotice, lastNoticeAt = nil, 0
    local button = Hub.Controls.wood_dismember_tree and Hub.Controls.wood_dismember_tree.frame
    local function paint(on)
        if button and button.Parent then button.Text = on and "Stop Dismember" or "Dismember tree" end
    end
    local Notifications = {}
    local function notify(message)
        local now = os.clock()
        if message == lastNotice and now - lastNoticeAt < 1.5 then
            return
        end
        lastNotice = message
        lastNoticeAt = now

        local lower = string.lower(message)
        local kind = "info"
        if lower:find("failed", 1, true) or lower:find("error", 1, true) or lower:find("no axe", 1, true) then
            kind = "error"
        elseif lower:find("busy", 1, true) or lower:find("cancelled", 1, true) or lower:find("stop", 1, true) then
            kind = "warn"
        elseif lower:find("done", 1, true) or lower:find("finished", 1, true) or lower:find("complete", 1, true) then
            kind = "ok"
        end

        toast(kind, message)
    end

    function Notifications.show(title, message, duration)
        notify(message)
    end

    function Notifications.update(_, message, duration)
        notify(message)
    end
    function Notifications.clear() clearSelectionNotice() end
    local function disconnectSelection()
        if inputConn then inputConn:Disconnect(); inputConn = nil end
        if touchConn then touchConn:Disconnect(); touchConn = nil end
        selecting = false
    end
    local function notice(message)
        if message == lastNotice and (os.clock() - (lastNoticeAt or 0)) < 1.5 then
            return
        end
        lastNotice = message
        lastNoticeAt = os.clock()
        local kind = "info"
        if string.find(message, "error") then kind = "error"
        elseif string.find(message, "warn") then kind = "warn"
        elseif string.find(message, "ok") then kind = "ok"
        end
        toast(kind, message)
    end
    local function finish(current, message, destroyed)
        if job ~= current then return end
        disconnectSelection()
        job = nil
        
        paint(false)
        if current.humanoid and current.character == LocalPlayer.Character
            and current.axe and current.axe.Parent == current.character then
            pcall(function()
                if current.previous and current.previous.Parent then
                    current.humanoid:EquipTool(current.previous)
                else
                    current.humanoid:UnequipTools()
                end
            end)
        end
        if current.origin and current.root and current.character == LocalPlayer.Character
            and current.humanoid and current.humanoid.Health > 0 and current.root.Parent == current.character then
            pcall(function() current.root.CFrame = current.origin end)
        end
        -- Remove the temporary support after returning the character, including
        -- on cancellation, errors, respawn and GUI destruction.
        if current.branchSupport then
            current.branchSupport:Destroy()
            current.branchSupport = nil
        end
        if not destroyed then
            Notifications.clear("DismemberTree")
            Notifications.show("Dismember Tree", message, 4, "DismemberTree")
        end
    end
    local function alive(current)
        return job == current and not current.cancelled and current.character == LocalPlayer.Character
            and current.humanoid and current.humanoid.Parent == current.character
            and current.root and current.root.Parent == current.character and current.humanoid.Health > 0
    end
    local function ownerIsLocal(tree)
        local owner = tree and tree:FindFirstChild("Owner")
        return owner and owner:IsA("ObjectValue") and owner.Value == LocalPlayer
    end
    local function selectedTree(target)
        local logs = workspace:FindFirstChild("LogModels")
        if not logs then return nil, "Felled trees are not loaded yet." end
        local model = target
        while model and model.Parent ~= logs do model = model.Parent end
        if not model or not model:IsA("Model") then
            return nil, "Tap a tree you have already cut down."
        end
        if not ownerIsLocal(model) then return nil, "Tap a felled tree that belongs to you." end
        local treeClass = model:FindFirstChild("TreeClass")
        local cut = model:FindFirstChild("CutEvent")
        if not treeClass or not treeClass:IsA("StringValue") or not cut then
            return nil, "That tree's cutting data is not loaded yet."
        end
        return model, nil, treeClass.Value
    end
    local function axeStats(tool, class, axeClasses)
        local name = tool:FindFirstChild("ToolName")
        if not name or not name:IsA("StringValue") then return end
        local module = axeClasses:FindFirstChild("AxeClass_" .. name.Value)
        if not module or not module:IsA("ModuleScript") then return end
        local ok, stats = pcall(function() return require(module).new() end)
        if not ok or type(stats) ~= "table" then return end
        local special = type(stats.SpecialTrees) == "table" and stats.SpecialTrees[class]
        local damage = type(special) == "table" and special.Damage or stats.Damage
        local cooldown = type(special) == "table" and special.SwingCooldown or stats.SwingCooldown
        if type(damage) ~= "number" or damage <= 0 or damage ~= damage or damage == math.huge
            or type(cooldown) ~= "number" or cooldown <= 0 or cooldown ~= cooldown or cooldown == math.huge then return end
        return {damage = damage, cooldown = math.max(cooldown, 0.1)}
    end
    local function findAxe(current, class, axeClasses)
        local best, bestStats
        local containers = {current.character}
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        if backpack then table.insert(containers, backpack) end
        for _, container in ipairs(containers) do
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") then
                    local stats = axeStats(item, class, axeClasses)
                    if stats and (not bestStats or stats.damage > bestStats.damage) then
                        best, bestStats = item, stats
                    end
                end
            end
        end
        return best, bestStats
    end
    -- Process leaf branches first so each detached piece contains no uncut child branches.
    local function nextBranch(tree, completed, blocked)
        local nodes, count = {}, 0
        for _, part in ipairs(tree:GetChildren()) do
            if part:IsA("BasePart") and part.Name == "WoodSection" then
                local id = part:FindFirstChild("ID")
                local parent = part:FindFirstChild("ParentID")
                if not id or not id:IsA("ValueBase") or type(id.Value) ~= "number"
                    or nodes[id.Value] or (parent and (not parent:IsA("ValueBase") or type(parent.Value) ~= "number")) then
                    return nil, "Tree branch data is incomplete; move closer and retry."
                end
                nodes[id.Value] = {part = part, parent = parent and parent.Value, children = 0}
                count += 1
            end
        end
        if count == 0 then return nil, "No wood sections are loaded for that tree." end
        local roots, branches = 0, 0
        for id, node in pairs(nodes) do
            if node.parent and nodes[node.parent] and node.parent ~= id then
                if not completed[id] then
                    branches += 1
                    if not completed[node.parent] then nodes[node.parent].children += 1 end
                end
            else
                roots += 1
            end
        end
        if roots ~= 1 then return nil, "Tree branch data is incomplete; move closer and retry." end
        if branches == 0 then return nil, nil end
        local blockedLeaf = false
        for id, node in pairs(nodes) do
            if not completed[id] and node.parent and node.parent ~= id and nodes[node.parent] and node.children == 0 then
                if not blocked[id] then
                    return {id = id, part = node.part, length = node.part.Size.Y}
                end
                blockedLeaf = true
            end
        end
        if blockedLeaf then return nil, "blocked" end
        return nil, "Could not resolve the tree's branch joints; stopped."
    end
    -- Try an end-junction cut when child sections connect at the parent's tip.
    -- A public LT2 implementation cuts at the root section's full length.
    local function junctionBranch(tree, tried, blocked)
        local parts, root, roots = {}, nil, 0
        for _, part in ipairs(tree:GetChildren()) do
            if part:IsA("BasePart") and part.Name == "WoodSection" then
                local id, parent = part:FindFirstChild("ID"), part:FindFirstChild("ParentID")
                if not id or not id:IsA("ValueBase") or type(id.Value) ~= "number"
                    or parts[id.Value] or (parent and (not parent:IsA("ValueBase") or type(parent.Value) ~= "number")) then
                    return nil
                end
                parts[id.Value] = {part = part, id = id.Value, parent = parent and parent.Value}
            end
        end
        for id, node in pairs(parts) do
            if not node.parent or not parts[node.parent] or node.parent == id then
                root, roots = node, roots + 1
            end
        end
        if roots ~= 1 or not root or tried[root.part] or blocked[root.id] or root.part.Size.Y <= 0.1 then return nil end
        local children = {}
        for _, node in pairs(parts) do
            if node.parent == root.id and node ~= root then
                local joint = node.part.CFrame:PointToWorldSpace(Vector3.new(0, -node.part.Size.Y / 2, 0))
                local relative = root.part.CFrame:PointToObjectSpace(joint)
                local height = relative.Y + root.part.Size.Y / 2
                if math.abs(height - root.part.Size.Y) > 0.35 then return nil end
                table.insert(children, node.part)
            end
        end
        if #children == 0 then return nil end
        return {id = root.id, part = root.part, length = root.part.Size.Y,
            height = root.part.Size.Y, junction = true, children = children}
    end
    -- Ground positions work for low branches. For elevated ones, check an
    -- unobstructed player-sized area and use a temporary local support.
    local function branchApproach(current, tree, branch, cutHeight)
        local targetHeight = cutHeight or math.min(0.3, branch.Size.Y / 2)
        local targetPoint = branch.CFrame:PointToWorldSpace(Vector3.new(0, -branch.Size.Y / 2 + targetHeight, 0))
        -- Reuse a nearby, clear standing position. In particular, keep any
        -- existing local support in place while using it.
        if current.humanoid.FloorMaterial ~= Enum.Material.Air
            and (current.root.Position - targetPoint).Magnitude <= 6 then
            local excluded = current.branchSupport and {current.character, current.branchSupport} or {current.character}
            local boxParams = OverlapParams.new()
            boxParams.FilterType = Enum.RaycastFilterType.Exclude
            boxParams.FilterDescendantsInstances = excluded
            boxParams.RespectCanCollide = true
            local rayParams = RaycastParams.new()
            rayParams.FilterType = Enum.RaycastFilterType.Exclude
            rayParams.FilterDescendantsInstances = excluded
            rayParams.RespectCanCollide, rayParams.IgnoreWater = true, true
            local clear = workspace:GetPartBoundsInBox(current.root.CFrame, Vector3.new(3, 4, 3), boxParams)
            local obstacle = workspace:Raycast(current.root.Position, targetPoint - current.root.Position, rayParams)
            if #clear == 0 and (not obstacle or obstacle.Instance == branch) then
                return current.root.Position, false, true
            end
        end
        if not cutHeight then
            local groundJob = {character = current.character, humanoid = current.humanoid,
                root = current.root, snowSupport = current.branchSupport}
            local ground = GetTree.findApproach(groundJob, tree, branch)
            if ground then return ground, false end
        end
        local aim = branch.CFrame:PointToWorldSpace(Vector3.new(0, -branch.Size.Y / 2 + (cutHeight or math.min(0.3, branch.Size.Y / 2)), 0))
        local excluded = current.branchSupport and {current.character, current.branchSupport} or {current.character}
        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        rayParams.FilterDescendantsInstances = excluded
        rayParams.RespectCanCollide = true
        rayParams.IgnoreWater = true
        local overlapParams = OverlapParams.new()
        overlapParams.FilterType = Enum.RaycastFilterType.Exclude
        overlapParams.FilterDescendantsInstances = excluded
        overlapParams.RespectCanCollide = true
        local height = math.max(3, current.humanoid.HipHeight + current.root.Size.Y / 2 + 0.25)
        local radius = math.max(4, math.max(branch.Size.X, branch.Size.Z) / 2 + 2)
        -- Junction cuts can be far from the section's base, so search around
        -- the actual cut point rather than the base used by Get Tree.
        if cutHeight then
            local groundParams = RaycastParams.new()
            groundParams.FilterType = Enum.RaycastFilterType.Exclude
            groundParams.FilterDescendantsInstances = current.branchSupport
                and {current.character, tree, current.branchSupport} or {current.character, tree}
            groundParams.RespectCanCollide, groundParams.IgnoreWater = true, true
            for ring = 0, 2 do
                local r = radius + ring * 2
                if r > 16 then break end
                for step = 0, 15 do
                    local angle = step * math.pi / 8
                    local center = aim + Vector3.new(math.cos(angle) * r, 0, math.sin(angle) * r)
                    local floor = workspace:Raycast(center + Vector3.new(0, 5, 0), Vector3.new(0, -15, 0), groundParams)
                    if floor and floor.Normal.Y >= 0.55 and math.abs(floor.Position.Y - aim.Y) <= 5 then
                        local standing = floor.Position + Vector3.new(0, height, 0)
                        local clearance = workspace:GetPartBoundsInBox(CFrame.new(standing), Vector3.new(3, 4, 3), overlapParams)
                        if #clearance == 0 then
                            local obstacle = workspace:Raycast(standing, aim - standing, rayParams)
                            if not obstacle or obstacle.Instance == branch then return standing, false end
                        end
                    end
                end
            end
        end
        for ring = 0, 2 do
            local r = radius + ring * 2
            if r > 16 then break end
            for step = 0, 15 do
                local angle = step * math.pi / 8
                local standing = aim + Vector3.new(math.cos(angle) * r, 0, math.sin(angle) * r)
                local supportCenter = standing - Vector3.new(0, height + 0.25, 0)
                local bodyClear = workspace:GetPartBoundsInBox(CFrame.new(standing), Vector3.new(3, 4, 3), overlapParams)
                local supportClear = workspace:GetPartBoundsInBox(CFrame.new(supportCenter), Vector3.new(4, 0.5, 4), overlapParams)
                if #bodyClear == 0 and #supportClear == 0 then
                    -- Part overlap checks do not cover terrain. Reject occupied
                    -- terrain voxels in the body and support area conservatively.
                    local terrain = workspace:FindFirstChildOfClass("Terrain")
                    local terrainClear = false
                    if terrain then
                        local ok, clear = pcall(function()
                            local lower = supportCenter - Vector3.new(2, 0.25, 2)
                            local upper = standing + Vector3.new(2, 2, 2)
                            local _, occupancy = terrain:ReadVoxels(Region3.new(lower, upper):ExpandToGrid(4), 4)
                            for _, plane in ipairs(occupancy) do
                                for _, row in ipairs(plane) do
                                    for _, filled in ipairs(row) do
                                        if filled > 0 then return false end
                                    end
                                end
                            end
                            return true
                        end)
                        terrainClear = ok and clear
                    end
                    local vertical = terrainClear and workspace:Raycast(standing - Vector3.new(0, 2, 0), Vector3.new(0, 4, 0), rayParams)
                    local obstacle = workspace:Raycast(standing, aim - standing, rayParams)
                    if terrainClear and not vertical and (not obstacle or obstacle.Instance == branch) then
                        return standing, true
                    end
                end
            end
        end
        return nil
    end
    local function moveToBranch(current, position, elevated)
        if elevated then
            local height = math.max(3, current.humanoid.HipHeight + current.root.Size.Y / 2 + 0.25)
            if not current.branchSupport then
                local support = Instance.new("Part")
                current.branchSupport = support
                support.Name = "EvianBranchSupport"
                support.Size = Vector3.new(4, 0.5, 4)
                support.Anchored = true
                support.CanCollide = true
                support.CanTouch = false
                support.Transparency = 1
                support.CastShadow = false
            end
            current.branchSupport.CFrame = CFrame.new(position - Vector3.new(0, height + 0.25, 0))
            current.branchSupport.Parent = workspace
            current.root.CFrame = CFrame.new(position)
        else
            current.root.CFrame = CFrame.new(position)
            if current.branchSupport then
                current.branchSupport:Destroy()
                current.branchSupport = nil
            end
        end
    end
    local function branchChanged(branch, tree)
        local part = branch.part
        if branch.junction then
            -- A tip cut may detach children without shortening the parent.
            for _, child in ipairs(branch.children) do
                if child.Parent ~= tree then return true end
            end
        end
        return not part:IsDescendantOf(tree) or part.Size.Y < branch.length - 0.15
    end
    -- Follow the original WoodSection instances. When Roblox groups additional
    -- sections into a model already proven to contain one of those instances,
    -- adopt those sections into the same tracked tree rather than rejecting the
    -- whole piece. Never discover pieces by proximity alone.
    local function collectPieces(logs, originals, class)
        local result, seen, anchoredModels, discovered = {}, {}, {}, {}
        for part in pairs(originals) do
            local model = part.Parent
            if not model or not model:IsA("Model") or model.Parent ~= logs then
                return nil, "An original tree section is temporarily missing or unloaded."
            end
            local kind = model:FindFirstChild("TreeClass")
            if not ownerIsLocal(model) or not kind or not kind:IsA("StringValue") or kind.Value ~= class
                or not model:FindFirstChild("CutEvent") then
                return nil, "A tracked tree piece is not ready or its ownership changed."
            end
            if not seen[model] then
                seen[model], anchoredModels[model] = true, true
                table.insert(result, model)
            end
        end
        -- A proven model may contain newly replicated WoodSections after a cut.
        -- Adopt them only from that same owner/class/CutEvent-validated model.
        for model in pairs(anchoredModels) do
            for _, section in ipairs(model:GetChildren()) do
                if section:IsA("BasePart") and section.Name == "WoodSection" and not originals[section] then
                    local id = section:FindFirstChild("ID")
                    local parent = section:FindFirstChild("ParentID")
                    if not id or not id:IsA("ValueBase") or type(id.Value) ~= "number"
                        or (parent and (not parent:IsA("ValueBase") or type(parent.Value) ~= "number")) then
                        return nil, "A newly replicated section has incomplete branch identity data."
                    end
                    table.insert(discovered, section)
                end
            end
        end
        for _, section in ipairs(discovered) do originals[section] = true end
        return result
    end
    -- Replication can briefly remove/reparent a piece between server updates.
    -- Retry safely for longer trees instead of treating one missed frame as loss.
    local function waitForPieces(logs, originals, class, timeout)
        local deadline = os.clock() + (timeout or 12)
        local lastError = "Tree pieces have not finished replicating."
        repeat
            local pieces, problem = collectPieces(logs, originals, class)
            if pieces then return pieces end
            lastError = problem or lastError
            task.wait(0.15)
        until os.clock() >= deadline
        return nil, lastError
    end
    local function run(current, tree, class)
        if (Hub.State.floating_fly == true) then return "Turn Fly off before dismembering a tree." end
        local storage = game:GetService("ReplicatedStorage")
        local interaction = storage:FindFirstChild("Interaction")
        local proxy = interaction and interaction:FindFirstChild("RemoteProxy")
        local axeClasses = storage:FindFirstChild("AxeClasses")
        if not proxy or not proxy:IsA("RemoteEvent") or not axeClasses then
            return "LT2 cutting controls are not loaded; try again."
        end
        local axe, stats = findAxe(current, class, axeClasses)
        if not axe then return "An axe with usable stats is needed." end
        current.previous = current.character:FindFirstChildOfClass("Tool")
        current.axe = axe
        current.humanoid:EquipTool(axe)
        if axe.Parent ~= current.character then return "Could not equip the selected axe." end
        local logs = workspace:FindFirstChild("LogModels")
        if not logs then return "Felled trees are not loaded yet." end
        local originals = {}
        for _, section in ipairs(tree:GetChildren()) do
            if section:IsA("BasePart") and section.Name == "WoodSection" then originals[section] = true end
        end
        if not next(originals) then return "No wood sections are loaded for that tree." end
        local completedByModel, blockedByModel, tried, count = {}, {}, {}, 0
        local nextAllowedHit = 0
        while alive(current) and count < 256 do
            local pieces, pieceError = waitForPieces(logs, originals, class, 12)
            if not pieces then return pieceError .. " Stopped after " .. count .. " cut(s)." end
            if axe.Parent ~= current.character then return "Axe was unequipped; stopped after " .. count .. " cut(s)." end
            local branch, piece, completed, blocked
            local blockedAny = false
            for _, model in ipairs(pieces) do
                local done = completedByModel[model] or {}
                local unavailable = blockedByModel[model] or {}
                completedByModel[model], blockedByModel[model] = done, unavailable
                local candidate, problem = nextBranch(model, done, unavailable)
                if problem and problem ~= "blocked" then return problem end
                if problem == "blocked" then blockedAny = true end
                if candidate then
                    piece, completed, blocked = model, done, unavailable
                    branch = junctionBranch(model, tried, unavailable) or candidate
                    break
                end
            end
            if not branch then
                if blockedAny then return "No clear spot near the remaining branches; stopped after " .. count .. "." end
                return "Finished " .. count .. " cut(s). Check the logs."
            end
            tree = piece
            if branch.length <= 0.05 then
                return "A branch is too small to cut safely; stopped after " .. count .. "."
            end
            do
                local approach, elevated, alreadyThere = branchApproach(current, tree, branch.part, branch.height)
                if not approach then
                    if branch.junction then
                        tried[branch.part] = true -- Fall back to the original leaf cuts.
                    else
                        blocked[branch.id] = true
                    end
                    continue
                end
                if not alreadyThere then
                    moveToBranch(current, approach, elevated)
                    task.wait(0.3)
                end
                if not alive(current) then break end
                notice("Cutting branch " .. (count + 1) .. "...")
                local cutData = {tool = axe, height = branch.height or math.min(0.3, branch.length / 2),
                    sectionId = branch.id, faceVector = Vector3.new(1, 0, 0),
                    hitPoints = stats.damage, cooldown = stats.cooldown, cuttingClass = "Axe"}
                local deadline = os.clock() + math.clamp(stats.cooldown * 120, 30, 120)
                local nextHit, nextHitCheck = nextAllowedHit, 0
                local hitCheckInterval = math.min(stats.cooldown, 0.2)
                local changed, sent = false, false
                while alive(current) and os.clock() < deadline do
                    if not tree.Parent or not ownerIsLocal(tree) or axe.Parent ~= current.character
                        or not tree:FindFirstChild("CutEvent") then break end
                    if branchChanged(branch, tree) then changed = sent; break end
                    -- Check completion more often while retaining the axe
                    -- attempt interval and its normal cooldown.
                    if os.clock() >= nextHitCheck then
                        if os.clock() >= nextHit then
                            proxy:FireServer(tree.CutEvent, cutData)
                            sent = true
                            nextHit = os.clock() + stats.cooldown
                            nextAllowedHit = nextHit
                        end
                        nextHitCheck = os.clock() + hitCheckInterval
                    end
                    task.wait(math.min(0.05, math.max(0, nextHitCheck - os.clock())))
                end
                if not alive(current) then break end
                if not changed and sent then changed = branchChanged(branch, tree) end
                if not changed then
                    if branch.junction and sent and tree.Parent == logs and ownerIsLocal(tree)
                        and tree:FindFirstChild("CutEvent") and axe.Parent == current.character
                        and branch.part:IsDescendantOf(tree) then
                        tried[branch.part] = true
                        notice("Junction did not split; trying individual branches...")
                        continue
                    end
                    return "A branch cut was not confirmed; stopped after " .. count .. "."
                end
                if not branch.junction then
                    -- A size change alone can precede detachment. The original
                    -- section must move away or shrink to a short cut stub.
                    local verifyUntil = os.clock() + 2
                    while alive(current) and branch.part:IsDescendantOf(tree)
                        and branch.part.Size.Y > cutData.height + 0.35 and os.clock() < verifyUntil do
                        task.wait(0.05)
                    end
                    if not alive(current) then break end
                    if branch.part:IsDescendantOf(tree) and branch.part.Size.Y > cutData.height + 0.35 then
                        return "Could not confirm branch separation; stopped after " .. count .. "."
                    end
                end
                if branch.junction then tried[branch.part] = true else completed[branch.id] = true end
                blockedByModel = {} -- A cut may open a path to another piece.
                count += 1
                -- Replication can reparent pieces after the section changes.
                -- Never infer provenance from nearby models while waiting.
                local settleAt, readyPieces, lastPieceError = os.clock() + 12, nil, nil
                while alive(current) and os.clock() < settleAt do
                    readyPieces, lastPieceError = collectPieces(logs, originals, class)
                    if readyPieces then
                        local split = true
                        if branch.junction then
                            for _, child in ipairs(branch.children) do
                                if child.Parent == tree then split = false; break end
                            end
                        end
                        if split then break end
                    end
                    task.wait(0.15)
                end
                if not alive(current) then break end
                if not readyPieces then
                    return (lastPieceError or "Could not track every tree piece safely.")
                        .. " Stopped after " .. count .. " cut(s)."
                end
            end
        end
        if current.cancelled then return "Stopped after " .. count .. " branch(es)." end
        if count >= 256 then return "Stopped at the branch limit; check the remaining tree." end
        return "Character changed; stopped after " .. count .. " branch(es)."
    end
    -- Programmatic entry point used by Auto Sawmill. It reuses the exact
    -- existing cutting routine and returns only the pieces traced from the
    -- selected tree's original WoodSection instances.
    local function prepareSelected(treeModel, onComplete)
        if job then return false, "Dismember Tree is already active." end
        local tree, problem, class = selectedTree(treeModel)
        if not tree then return false, problem end
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root or humanoid.Health <= 0 then
            return false, "Your character is not ready."
        end
        local logs = workspace:FindFirstChild("LogModels")
        if not logs then return false, "Felled trees are not loaded yet." end
        local originals = {}
        for _, section in ipairs(tree:GetChildren()) do
            if section:IsA("BasePart") and section.Name == "WoodSection" then
                originals[section] = true
            end
        end
        if not next(originals) then return false, "No wood sections are loaded for that tree." end
        local current = {character = character, humanoid = humanoid, root = root, origin = root.CFrame}
        job = current
        selecting = false
        paint(true)
        task.spawn(function()
            local result
            local originalCount = 0
            for _ in pairs(originals) do originalCount += 1 end
            if originalCount == 1 then
                result = "Already a single log; no dismembering needed."
            else
                local ok, value = pcall(run, current, tree, class)
                result = ok and value or ("Dismembering failed: " .. tostring(value))
            end
            local success = result and (result:match("^Finished %d+ cut") or result:match("^Already a single log"))
            local pieces, pieceError
            if success and alive(current) then
                pieces, pieceError = collectPieces(logs, originals, class)
                if not pieces then
                    success = false
                    result = pieceError or "Could not verify all resulting logs."
                end
            else
                success = false
            end
            local prepared = {}
            if success then
                local totalSections = 0
                for _, model in ipairs(pieces) do
                    local sectionCount = 0
                    for _, section in ipairs(model:GetChildren()) do
                        if section:IsA("BasePart") and section.Name == "WoodSection" then
                            sectionCount += 1
                        end
                    end
                    if sectionCount == 0 then
                        success = false
                        result = "A resulting log has no valid wood sections."
                        break
                    end
                    totalSections += sectionCount
                    table.insert(prepared, {model = model, sectionCount = sectionCount, class = class})
                end
                if success then
                    result = result .. " Found " .. #prepared .. " log model(s) containing " .. totalSections .. " wood section(s)."
                end
            end
            if job == current then finish(current, result or "Preparation stopped.", current.destroyed) end
            if onComplete then
                local ok, callbackError = pcall(onComplete, success, result, success and prepared or nil)
                if not ok then warn("[EvianHub] Auto Sawmill Stage 2 callback error:", callbackError) end
            end
        end)
        return true
    end
    local function selectAt(current, position, viewport)
        if job ~= current or not selecting then return end
        local camera = workspace.CurrentCamera
        if not camera or not current.character then notice("Your character or camera is not ready."); return end
        local ray = viewport and camera:ViewportPointToRay(position.X, position.Y)
            or camera:ScreenPointToRay(position.X, position.Y)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {current.character}
        params.IgnoreWater = true
        local result = workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
        local tree, problem, class = selectedTree(result and result.Instance)
        if not tree then notice(problem); return end
        if not alive(current) then finish(current, "Character changed; selection stopped."); return end
        current.origin = current.root.CFrame
        -- Keep the selection tap from reaching BTools even if its listener was
        -- connected after the selection listener during the same input event.
        disconnectSelection()
        notice("Tree selected. Preparing to cut branches...")
        task.spawn(function()
            local ok, result = pcall(run, current, tree, class)
            if not ok then
                warn("Evian Dismember Tree:", result)
                result = "Dismembering stopped; check the console for details."
            end
            finish(current, result, current.destroyed)
        end)
    end
    local function stop()
        if not job then return end
        local current = job
        current.cancelled = true
        if selecting then finish(current, "Selection cancelled.") else notice("Stopping...") end
    end
    local function start()
        if job then stop(); return end
        if GetTree.isActive() then
            Notifications.show("Dismember Tree", "Stop Get Tree before starting.", 4, "DismemberTree")
            return
        end
        if (Hub.State.floating_fly == true) then
            Notifications.show("Dismember Tree", "Turn Fly off before starting.", 4, "DismemberTree")
            return
        end
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root or humanoid.Health <= 0 then
            Notifications.show("Dismember Tree", "Your character is not ready.", 4, "DismemberTree")
            return
        end
        local current = {character = character, humanoid = humanoid, root = root}
        job = current
        selecting = true
        paint(true)
        Notifications.clear("DismemberTree")
        current.notice = Notifications.show("Dismember Tree", "Tap your felled tree to dismember it. Tap Stop in Wood to cancel.")
        inputConn = UserInputService.InputBegan:Connect(function(input, processed)
            if processed then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                selectAt(current, input.Position, false)
            elseif input.KeyCode == Enum.KeyCode.Escape then
                stop()
            end
        end)
        touchConn = UserInputService.TouchTapInWorld:Connect(function(position, processed)
            if not processed then selectAt(current, position, true) end
        end)
        -- Keep the current hub open while the operation runs.
        task.delay(60, function()
            if job == current and selecting then finish(current, "Tree selection timed out.") end
        end)
    end
    local respawnConn = LocalPlayer.CharacterAdded:Connect(function()
        if job then
            local current = job
            current.cancelled = true
            finish(current, "Character changed; dismembering stopped.")
        end
    end)
    local function cleanup()
        respawnConn:Disconnect()
        if job then
            local current = job
            current.cancelled, current.destroyed = true, true
            finish(current, "Stopped.", true)
        end
    end
    return { start = start, prepareSelected = prepareSelected, stop = stop, cleanup = cleanup, isActive = function() return job ~= nil end }
end)()

Hub:On("wood_dismember_tree", function()
    DismemberTree.start()
end)
screenGui.Destroying:Connect(DismemberTree.cleanup)


---------------------------------------------------------------------
-- AUTO SAWMILL: STAGE 1 - select and validate tree + placed sawmill
-- This stage is deliberately selection/inspection only. It does not cut,
-- drag, move, or feed any wood.
---------------------------------------------------------------------
local AutoSawmillStage2
local AutoSawmillStage1 = (function()
    local job, inputConn, touchConn
    local function notice(message, kind)
        selectionToast(kind or "info", "Auto Sawmill · " .. tostring(message))
    end
    local function disconnectSelection()
        if inputConn then inputConn:Disconnect(); inputConn = nil end
        if touchConn then touchConn:Disconnect(); touchConn = nil end
    end
    local function finish(current, message, kind, silent)
        if job ~= current then return end
        disconnectSelection()
        job = nil
        if not silent then notice(message, kind) end
    end
    local function alive(current)
        return job == current and not current.cancelled
            and current.character == LocalPlayer.Character
            and current.humanoid and current.humanoid.Parent == current.character
            and current.humanoid.Health > 0
            and current.root and current.root.Parent == current.character
    end
    local function findOwnedTree(target)
        local logs = workspace:FindFirstChild("LogModels")
        if not logs then return nil, "Felled trees are not loaded yet." end
        local model = target
        while model and model.Parent ~= logs do model = model.Parent end
        if not model or not model:IsA("Model") then
            return nil, "Tap a felled tree that you own."
        end
        local owner = model:FindFirstChild("Owner")
        if not owner or not owner:IsA("ObjectValue") or owner.Value ~= LocalPlayer then
            return nil, "That felled tree does not belong to you."
        end
        local treeClass = model:FindFirstChild("TreeClass")
        if not treeClass or not treeClass:IsA("StringValue") then
            return nil, "The selected tree data is not loaded yet."
        end
        local sections = {}
        for _, child in ipairs(model:GetChildren()) do
            if child:IsA("BasePart") and child.Name == "WoodSection" then
                table.insert(sections, child)
            end
        end
        if #sections == 0 then return nil, "No wood sections were found in that tree." end
        return {
            model = model,
            class = treeClass.Value,
            sectionCount = #sections,
            name = model.Name,
        }
    end
    local function findSawmill(target)
        local playerModels = workspace:FindFirstChild("PlayerModels")
        if not playerModels then return nil, "Placed objects are not loaded yet." end
        local ancestor = target
        while ancestor and ancestor ~= playerModels do
            if ancestor:IsA("Model") and ancestor:IsDescendantOf(playerModels) then
                local itemName = ancestor:FindFirstChild("ItemName")
                local intake = ancestor:FindFirstChild("Particles", true)
                if itemName and itemName:IsA("StringValue")
                    and itemName.Value:match("^Sawmill")
                    and intake and intake:IsA("BasePart") then
                    local owner = ancestor:FindFirstChild("Owner")
                    if owner and owner:IsA("ObjectValue") and owner.Value ~= LocalPlayer then
                        return nil, "That sawmill belongs to another player."
                    end
                    return {
                        model = ancestor,
                        itemName = itemName.Value,
                        intake = intake,
                        position = intake.Position,
                        lookVector = intake.CFrame.LookVector,
                        upVector = intake.CFrame.UpVector,
                        rightVector = intake.CFrame.RightVector,
                    }
                end
            end
            ancestor = ancestor.Parent
        end
        return nil, "Tap a placed sawmill (not a carried item)."
    end
    local function selectAt(current, position, viewport)
        if not alive(current) then
            finish(current, "Character changed; selection cancelled.", "warn")
            return
        end
        local camera = workspace.CurrentCamera
        if not camera then notice("Camera is not ready.", "warn"); return end
        local ray = viewport and camera:ViewportPointToRay(position.X, position.Y)
            or camera:ScreenPointToRay(position.X, position.Y)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {current.character}
        params.IgnoreWater = true
        local hit = workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
        if not hit then notice("Nothing was selected. Tap the highlighted object.", "warn"); return end

        if current.step == "sawmill" then
            local mill, problem = findSawmill(hit.Instance)
            if not mill then notice(problem, "warn"); return end
            current.sawmill = mill
            current.step = "tree"
            notice("Sawmill selected: " .. mill.itemName .. ". Now select a felled tree that belongs to you.")
            return
        end

        local tree, problem = findOwnedTree(hit.Instance)
        if not tree then notice(problem, "warn"); return end
        current.tree = tree
        disconnectSelection()
        local mill = current.sawmill
        local message = "Sawmill: " .. mill.itemName
            .. "\nTree: " .. tree.class .. " (" .. tree.sectionCount .. " wood section(s))"
            .. "\nIntake position: " .. tostring(mill.position)
            .. "\nIntake orientation: captured from the selected sawmill."
            .. "\n\nPress Start Stage 2 to prepare this tree. Multi-section trees will be dismembered using the existing axe routine; a single log is left intact. Logs will not be moved to or fed into the sawmill yet."
        selectionToast("info", "Selection verified.\n" .. message, {
            { label = "Cancel", width = 100, callback = function()
                if job == current then
                    finish(current, "Selection review cancelled. Nothing was moved or cut.", "warn")
                    if Hub.Controls.wood_auto_sawmill then Hub.Controls.wood_auto_sawmill.set(false, true) end
                end
            end },
            { label = "Start Stage 2", width = 126, primary = true, callback = function()
                if job ~= current then return end
                current.verified = true
                local selected = {tree = current.tree, sawmill = current.sawmill}
                finish(current, "Stage 1 complete. Starting Stage 2 tree preparation.", "ok")
                if AutoSawmillStage2 then AutoSawmillStage2.start(selected) end
            end },
        })
    end
    local function stop()
        if not job then return end
        local current = job
        current.cancelled = true
        finish(current, "Cancelled. Nothing was moved or cut.", "warn")
    end
    local function start()
        if job then stop(); return end
        if GetTree.isActive() or DismemberTree.isActive() then
            notice("Stop Get Tree or Dismember Tree before starting.", "warn")
            if Hub.Controls.wood_auto_sawmill then Hub.Controls.wood_auto_sawmill.set(false, true) end
            return
        end
        if Hub.State.floating_fly == true then
            notice("Turn Fly off before starting.", "warn")
            if Hub.Controls.wood_auto_sawmill then Hub.Controls.wood_auto_sawmill.set(false, true) end
            return
        end
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root or humanoid.Health <= 0 then
            notice("Your character is not ready.", "warn")
            if Hub.Controls.wood_auto_sawmill then Hub.Controls.wood_auto_sawmill.set(false, true) end
            return
        end
        local current = {character = character, humanoid = humanoid, root = root, step = "sawmill"}
        job = current
        notice("Click your placed sawmill.")
        inputConn = UserInputService.InputBegan:Connect(function(input, processed)
            if processed then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                selectAt(current, input.Position, false)
            elseif input.KeyCode == Enum.KeyCode.Escape then
                stop()
            end
        end)
        touchConn = UserInputService.TouchTapInWorld:Connect(function(position, processed)
            if not processed then selectAt(current, position, true) end
        end)
        task.delay(60, function()
            if job == current then
                finish(current, "Selection timed out. Toggle Auto Sawmill off and on to try again.", "warn")
                if Hub.Controls.wood_auto_sawmill then Hub.Controls.wood_auto_sawmill.set(false, true) end
            end
        end)
    end
    local respawnConn = LocalPlayer.CharacterAdded:Connect(function()
        if job then finish(job, "Character changed; selection cancelled.", "warn") end
    end)
    local function cleanup()
        respawnConn:Disconnect()
        if job then finish(job, "Stopped.", "warn", true) end
    end
    return {start = start, stop = stop, cleanup = cleanup, isActive = function() return job ~= nil end}
end)()

-- AUTO SAWMILL: STAGE 2 - prepare selected tree and verify resulting logs
AutoSawmillStage2 = (function()
    local active = false
    local preparedLogs = nil
    local lastClassification = nil

    -- Stage 3 is inspection-only. Read the live dimensions from the placed
    -- sawmill, then compare each prepared log against that mill's data limits.
    local function runStage3(selection, logs)
        lastClassification = nil
        local mill = selection and selection.sawmill
        local model = mill and mill.model
        local playerModels = workspace:FindFirstChild("PlayerModels")
        if not model or not playerModels or not model:IsDescendantOf(playerModels) then
            selectionToast("warn", "Stage 3 could not inspect the selected sawmill: it is no longer loaded.")
            return
        end
        local owner = model:FindFirstChild("Owner")
        if owner and owner:IsA("ObjectValue") and owner.Value ~= LocalPlayer then
            selectionToast("warn", "Stage 3 stopped: sawmill ownership changed.")
            return
        end

        local settings = model:FindFirstChild("Settings", true)
        local dimX = settings and settings:FindFirstChild("DimX")
        local dimY = settings and settings:FindFirstChild("DimZ")
        local xSize = dimX and tonumber(dimX.Value)
        local ySize = dimY and tonumber(dimY.Value)
        if not xSize or not ySize or xSize <= 0 or ySize <= 0 then
            selectionToast("warn", "Stage 3 cannot read the sawmill's live X/Y settings. No logs were classified.")
            return
        end

        local itemInfo = game:GetService("ReplicatedStorage"):FindFirstChild("ClientItemInfo")
        local machineInfo
        if itemInfo then
            -- The placed model stores the internal item key (e.g. "Sawmill2"),
            -- which matches the ClientItemInfo folder name, not its display label
            -- (e.g. "Fair Sawmill").
            machineInfo = itemInfo:FindFirstChild(mill.itemName)
            if not machineInfo then
                -- Fallback for game versions that store the display name instead.
                for _, entry in ipairs(itemInfo:GetChildren()) do
                    local displayName = entry:FindFirstChild("ItemName")
                    if displayName and displayName:IsA("StringValue")
                        and displayName.Value == mill.itemName then
                        machineInfo = entry
                        break
                    end
                end
            end
        end
        local otherInfo = machineInfo and machineInfo:FindFirstChild("OtherInfo")
        local maxLengthValue = otherInfo and otherInfo:FindFirstChild("MaxLogLength")
        local maxThickValue = otherInfo and otherInfo:FindFirstChild("MaxLogThick")
        local maxLength = maxLengthValue and tonumber(maxLengthValue.Value)
        local maxThickness = maxThickValue and tonumber(maxThickValue.Value)
        if not maxLength or not maxThickness or maxLength <= 0 or maxThickness <= 0 then
            selectionToast("warn", "Stage 3 cannot read this sawmill's input limits. No logs were classified.")
            return
        end

        -- LT2's minimum-plank rule is a 0.2-length plank at the live
        -- cross-section. WoodSection dimensions are measured along local Y
        -- for length; X/Z are its cross-section. Volume uses X * Y * Z.
        local minimumVolume = 0.2 * xSize * ySize
        local counts = {suitable = 0, tooLong = 0, tooThick = 0, tooSmall = 0, unknown = 0}
        local results = {}

        for _, item in ipairs(logs or {}) do
            local logModel = item and item.model
            local sections = {}
            local valid = logModel and logModel.Parent ~= nil
            if valid then
                for _, section in ipairs(logModel:GetChildren()) do
                    if section:IsA("BasePart") and section.Name == "WoodSection" then
                        table.insert(sections, section)
                    end
                end
            end

            local totalVolume, longest, thickest = 0, 0, 0
            if #sections == 0 then valid = false end
            if valid then
                for _, section in ipairs(sections) do
                    local size = section.Size
                    if size.X <= 0 or size.Y <= 0 or size.Z <= 0 then
                        valid = false
                        break
                    end
                    totalVolume += size.X * size.Y * size.Z
                    longest = math.max(longest, size.Y)
                    thickest = math.max(thickest, size.X, size.Z)
                end
            end

            local category
            if not valid then
                category = "unknown"
            elseif longest > maxLength + 0.01 then
                category = "tooLong"
            elseif thickest > maxThickness + 0.01 then
                category = "tooThick"
            elseif totalVolume + 0.0001 < minimumVolume then
                category = "tooSmall"
            else
                category = "suitable"
            end
            counts[category] += 1
            table.insert(results, {
                model = logModel,
                category = category,
                volume = totalVolume,
                length = longest,
                thickness = thickest,
            })
        end

        lastClassification = {
            sawmill = model,
            x = xSize,
            y = ySize,
            minimumVolume = minimumVolume,
            maxLength = maxLength,
            maxThickness = maxThickness,
            counts = counts,
            logs = results,
        }
        local summary = "Stage 3 inspection complete · " .. mill.itemName
            .. "\nLive plank setting: X " .. string.format("%.1f", xSize)
            .. " × Y " .. string.format("%.1f", ySize)
            .. "\nSuitable: " .. counts.suitable
            .. "   Too long: " .. counts.tooLong
            .. "\nToo thick: " .. counts.tooThick
            .. "   Too small: " .. counts.tooSmall
            .. "\nUnknown: " .. counts.unknown
            .. "\n\nInspection only. No logs were moved, cut, or fed into the sawmill."
        local kind = counts.unknown > 0 and "warn" or (counts.suitable > 0 and "ok" or "info")
        selectionToast(kind, summary, nil, {persistent = true, height = 190})
    end

    local function start(selection)
        if active then
            selectionToast("warn", "Auto Sawmill Stage 2 is already running.")
            return
        end
        if not selection or not selection.tree or not selection.tree.model
            or not selection.sawmill or not selection.sawmill.model then
            selectionToast("warn", "Stage 2 cannot start: the Stage 1 selection is incomplete.")
            return
        end
        if DismemberTree.isActive() or GetTree.isActive() then
            selectionToast("warn", "Stop Get Tree or Dismember Tree before preparing the Auto Sawmill tree.")
            return
        end
        active = true
        preparedLogs = nil
        selectionToast("info", "Stage 2 · Preparing " .. selection.tree.class .. ". Checking its wood sections...")
        local ok, problem = DismemberTree.prepareSelected(selection.tree.model, function(success, message, logs)
            active = false
            if success then
                preparedLogs = logs
                local count, sections = #logs, 0
                for _, item in ipairs(logs) do sections += item.sectionCount end
                selectionToast("ok", "Stage 2 complete. " .. count .. " log model(s), " .. sections
                    .. " wood section(s) verified. Starting Stage 3 inspection...")
                task.wait(2.5)
                runStage3(selection, preparedLogs)
            else
                selectionToast("warn", "Stage 2 stopped: " .. tostring(message or "The resulting logs could not be verified."))
            end
        end)
        if not ok then
            active = false
            selectionToast("warn", "Stage 2 could not start: " .. tostring(problem))
        end
    end
    local function stop()
        if active and DismemberTree.isActive() then
            DismemberTree.stop()
            selectionToast("warn", "Stage 2 stopping safely...")
        end
    end
    return {start = start, stop = stop, isActive = function() return active end,
        getPreparedLogs = function() return preparedLogs end}
end)()

Hub:On("wood_auto_sawmill", function(enabled)
    if enabled then
        AutoSawmillStage1.start()
    else
        AutoSawmillStage2.stop()
        AutoSawmillStage1.stop()
    end
end)
screenGui.Destroying:Connect(AutoSawmillStage1.cleanup)


---------------------------------------------------------------------
-- 11. GUI-LOCAL BEHAVIOUR (wired through the same public callback system)
---------------------------------------------------------------------
Hub:On("settings_theme_preset", function(name) applyTheme(name) end)
Hub:On("settings_accent_colour", function(c3) applyTheme(nil, c3) end)
Hub:On("settings_theme_import", function() toast("info", "Theme import is a GUI placeholder") end)
Hub:On("settings_theme_export", function() toast("info", "Theme export is a GUI placeholder") end)
Hub:On("settings_ui_scale", function(v) Hub.Settings.uiScale = v / 100 applyScale() end)
Hub:On("settings_compact_mode", function(v) setCompact(v) end)
Hub:On("settings_snap_edges", function(v) Hub.Settings.snap = v end)
Hub:On("settings_lock_window", function(v) Hub.Settings.lockWindow = v end)
Hub:On("settings_center_window", function() centerWindow() end)
Hub:On("settings_reset_positions", function() resetPositions() toast("ok", "Positions reset") end)
Hub:On("settings_touch_sensitivity", function(v) Hub.Settings.dragThreshold = v end)
Hub:On("settings_tap_cooldown", function(v) Hub.Settings.tapCooldown = v / 1000 end)
Hub:On("settings_accidental_tap", function(v) Hub.Settings.accidentalTap = v end)
Hub:On("settings_double_tap_guard", function(v) Hub.Settings.doubleTapGuard = v end)
Hub:On("settings_confirm_important", function(v) Hub.Settings.confirmImportant = v end)
Hub:On("settings_gesture_drag_window", function(v) Hub.Settings.dragWindow = v end)
Hub:On("settings_gesture_block_multitouch", function(v) Hub.Settings.blockMultiTouch = v end)
Hub:On("settings_show_hub_float", function(v) Hub.Settings.showHubFloat = v Hub.setFloatVisible("hub", v) end)
Hub:On("settings_show_fly_float", function(v) Hub.Settings.showFlyFloat = v Hub.setFloatVisible("fly", v) end)
Hub:On("settings_reset_floats", function()
	for _, fl in pairs(floats) do local x, y = fl.default() fl.place(x, y) fl.frame.Position = O(x, y) end
end)
Hub:On("settings_animations", function(v) Hub.Settings.animations = v end)
Hub:On("settings_anim_speed", function(v) Hub.Settings.animSpeed = ({ Slow = 0.6, Normal = 1, Fast = 1.6 })[v] or 1 end)
Hub:On("settings_a11y_preset", function(v)
	if v == "High contrast" then Hub.Controls.settings_theme_preset.set("High Contrast", false)
	elseif v == "Large" then Hub.Controls.settings_ui_scale.set(115, false)
	elseif v == "Calm" then Hub.Controls.settings_animations.set(false, false)
	else Hub.Controls.settings_theme_preset.set("Titanium Silver", false) Hub.Controls.settings_ui_scale.set(100, false) Hub.Controls.settings_animations.set(true, false) end
end)
Hub:On("settings_perf_mode", function(v) Hub.Controls.settings_reduce_effects.set(v == "Performance", false) end)
Hub:On("settings_reduce_effects", function(v) Hub.Settings.animations = not v end)
Hub:On("settings_profile_select", function(n) Hub.ActiveProfile = n Hub.refreshHome() end)
Hub:On("settings_backup_now", function() toast("ok", "Manual backup created (GUI placeholder)") end)
Hub:On("settings_backup_restore", function() toast("ok", "Backup restored (GUI placeholder)") end)
Hub:On("settings_profile_save", function() toast("ok", "Profile saved (GUI placeholder)") end)
Hub:On("settings_profile_load", function() toast("ok", "Profile loaded (GUI placeholder)") end)
Hub:On("settings_run_diagnostics", function() toast("info", "Running diagnostics …") task.delay(1.2, function() toast("ok", "Diagnostics complete") end) end)
Hub:On("settings_open_privacy_centre", function() Hub.openPrivacy() end)
Hub:On("settings_open_help_centre", function() Hub.openHelp() end)
Hub:On("settings_open_about", function() Hub.openAbout() end)
Hub:On("home_join_discord", function()
	local inviteUrl = "https://discord.gg/7HKdZunjSP"
	local opened, openError = false, nil

	-- Prefer the executor's native URL opener when available.
	if type(openurl) == "function" then
		opened, openError = pcall(openurl, inviteUrl)
	end

	-- Roblox browser API fallback for environments that expose it.
	if not opened then
		local ok, result = pcall(function()
			game:GetService("GuiService"):OpenBrowserWindow(inviteUrl)
		end)
		opened = ok
		if not ok then openError = result end
	end

	if opened then
		toast("ok", "Opening the Evian Hub Discord invite...")
	else
		-- Clipboard fallback keeps the invite accessible if this executor
		-- does not expose an external URL-opening function.
		local copied = false
		if type(setclipboard) == "function" then
			copied = pcall(setclipboard, inviteUrl)
		end
		if copied then
			toast("ok", "Discord invite copied!")
		else
			toast("error", "Could not open the Discord invite in this executor.")
		end
		if openError then warn("[EvianHub] Discord link open failed:", openError) end
	end
end)
Hub:On("home_layout_status", function(v) Hub.Layout.status = v homeRefs.status.Visible = v end)
Hub:On("home_layout_shortcuts", function(v) Hub.Layout.shortcuts = v homeRefs.cards.shortcuts.Visible = v end)
Hub:On("home_layout_updates", function(v) Hub.Layout.updates = v homeRefs.cards.updates.Visible = v end)

-- initial state
Hub.State.wood_lower_bridge = Hub.State.wood_lower_bridge or false
screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	applyScale()
	local x, y = clampWindow(windowFrame.Position.X.Offset, windowFrame.Position.Y.Offset)
	windowFrame.Position = O(x, y)
	for _, fl in pairs(floats) do fl.place(fl.frame.Position.X.Offset, fl.frame.Position.Y.Offset) end
end)
applyScale()
centerWindow()
for _, fl in pairs(floats) do local x, y = fl.default() fl.place(x, y) end
navigate("Home")
Hub.refreshHome()
Hub.Activity = { { time = "23:01", text = "Wood · Get tree (Phantom × 1)", kind = "ok" }, { time = "22:58", text = "Building · Save base completed", kind = "ok" } }

Hub.Gui, Hub.Window = screenGui, windowFrame
function Hub:Show() setWindowVisible(true) end
function Hub:Hide() setWindowVisible(false) end
function Hub:Destroy()
	screenGui:Destroy()
	floatGui:Destroy()
	selectionScreenGui:Destroy()
end

pcall(function() getgenv().EvianHub = Hub end)
return Hub