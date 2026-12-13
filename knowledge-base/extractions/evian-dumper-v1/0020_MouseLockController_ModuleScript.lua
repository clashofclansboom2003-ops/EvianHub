-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.CameraModule.MouseLockController
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = Enum.ContextActionPriority.Default.Value
local v_u_2 = game:GetService("Players")
local v_u_3 = game:GetService("ContextActionService")
local v_u_4 = UserSettings().GameSettings
local v_u_5 = v_u_2.LocalPlayer:GetMouse()
local v_u_6 = {}
v_u_6.__index = v_u_6
function v_u_6.new() -- name: new
	-- upvalues: (copy) v_u_6, (copy) v_u_4, (copy) v_u_2
	local v7 = v_u_6
	local v_u_8 = setmetatable({}, v7)
	v_u_8.isMouseLocked = false
	v_u_8.savedMouseCursor = nil
	v_u_8.boundKeys = { Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift }
	v_u_8.mouseLockToggledEvent = Instance.new("BindableEvent")
	local v9 = script:FindFirstChild("BoundKeys")
	if not (v9 and v9:IsA("StringValue")) then
		if v9 then
			v9:Destroy()
		end
		v9 = Instance.new("StringValue")
		v9.Name = "BoundKeys"
		v9.Value = "LeftShift,RightShift"
		v9.Parent = script
	end
	if v9 then
		v9.Changed:Connect(function(p10)
			-- upvalues: (copy) v_u_8
			v_u_8:OnBoundKeysObjectChanged(p10)
		end)
		v_u_8:OnBoundKeysObjectChanged(v9.Value)
	end
	v_u_4.Changed:Connect(function(p11)
		-- upvalues: (copy) v_u_8
		if p11 == "ControlMode" or p11 == "ComputerMovementMode" then
			v_u_8:UpdateMouseLockAvailability()
		end
	end)
	v_u_2.LocalPlayer:GetPropertyChangedSignal("DevEnableMouseLock"):Connect(function()
		-- upvalues: (copy) v_u_8
		v_u_8:UpdateMouseLockAvailability()
	end)
	v_u_2.LocalPlayer:GetPropertyChangedSignal("DevComputerMovementMode"):Connect(function()
		-- upvalues: (copy) v_u_8
		v_u_8:UpdateMouseLockAvailability()
	end)
	v_u_8:UpdateMouseLockAvailability()
	return v_u_8
end
function v_u_6.GetIsMouseLocked(p12) -- name: GetIsMouseLocked
	return p12.isMouseLocked
end
function v_u_6.GetBindableToggleEvent(p13) -- name: GetBindableToggleEvent
	return p13.mouseLockToggledEvent.Event
end
function v_u_6.GetMouseLockOffset(_) -- name: GetMouseLockOffset
	local v14 = script:FindFirstChild("CameraOffset")
	if v14 and v14:IsA("Vector3Value") then
		return v14.Value
	end
	if v14 then
		v14:Destroy()
	end
	local v15 = Instance.new("Vector3Value")
	v15.Name = "CameraOffset"
	v15.Value = Vector3.new(1.75, 0, 0)
	v15.Parent = script
	return not (v15 and v15.Value) and Vector3.new(1.75, 0, 0) or v15.Value
end
function v_u_6.UpdateMouseLockAvailability(p16) -- name: UpdateMouseLockAvailability
	-- upvalues: (copy) v_u_2, (copy) v_u_4
	local v17 = v_u_2.LocalPlayer.DevEnableMouseLock
	local v18 = v_u_2.LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.Scriptable
	local v19 = v17 and (v_u_4.ControlMode == Enum.ControlMode.MouseLockSwitch and v_u_4.ComputerMovementMode ~= Enum.ComputerMovementMode.ClickToMove)
	if v19 then
		v19 = not v18
	end
	if v19 ~= p16.enabled then
		p16:EnableMouseLock(v19)
	end
end
function v_u_6.OnBoundKeysObjectChanged(p20, p21) -- name: OnBoundKeysObjectChanged
	p20.boundKeys = {}
	for v22 in string.gmatch(p21, "[^%s,]+") do
		for _, v23 in pairs(Enum.KeyCode:GetEnumItems()) do
			if v22 ~= v23.Name then
				continue
			end
			p20.boundKeys[#p20.boundKeys + 1] = v23
		end
	end
	p20:UnbindContextActions()
	p20:BindContextActions()
end
function v_u_6.OnMouseLockToggled(p24) -- name: OnMouseLockToggled
	-- upvalues: (copy) v_u_5
	p24.isMouseLocked = not p24.isMouseLocked
	if p24.isMouseLocked then
		local v25 = script:FindFirstChild("CursorImage")
		if v25 and (v25:IsA("StringValue") and v25.Value) then
			p24.savedMouseCursor = v_u_5.Icon
			v_u_5.Icon = v25.Value
		else
			if v25 then
				v25:Destroy()
			end
			local v26 = Instance.new("StringValue")
			v26.Name = "CursorImage"
			v26.Value = "rbxasset://textures/MouseLockedCursor.png"
			v26.Parent = script
			p24.savedMouseCursor = v_u_5.Icon
			v_u_5.Icon = "rbxasset://textures/MouseLockedCursor.png"
		end
	elseif p24.savedMouseCursor then
		v_u_5.Icon = p24.savedMouseCursor
		p24.savedMouseCursor = nil
	end
	p24.mouseLockToggledEvent:Fire()
end
function v_u_6.DoMouseLockSwitch(p27, _, p28, _) -- name: DoMouseLockSwitch
	if p28 ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	p27:OnMouseLockToggled()
	return Enum.ContextActionResult.Sink
end
function v_u_6.BindContextActions(p_u_29) -- name: BindContextActions
	-- upvalues: (copy) v_u_3, (copy) v_u_1
	local v30 = v_u_3
	local v31 = v_u_1
	local v32 = p_u_29.boundKeys
	v30:BindActionAtPriority("MouseLockSwitchAction", function(p33, p34, p35)
		-- upvalues: (copy) p_u_29
		return p_u_29:DoMouseLockSwitch(p33, p34, p35)
	end, false, v31, unpack(v32))
end
function v_u_6.UnbindContextActions(_) -- name: UnbindContextActions
	-- upvalues: (copy) v_u_3
	v_u_3:UnbindAction("MouseLockSwitchAction")
end
function v_u_6.IsMouseLocked(p36) -- name: IsMouseLocked
	local v37 = p36.enabled
	if v37 then
		v37 = p36.isMouseLocked
	end
	return v37
end
function v_u_6.EnableMouseLock(p38, p39) -- name: EnableMouseLock
	-- upvalues: (copy) v_u_5
	if p39 ~= p38.enabled then
		p38.enabled = p39
		if p38.enabled then
			p38:BindContextActions()
			return
		end
		if v_u_5.Icon ~= "" then
			v_u_5.Icon = ""
		end
		p38:UnbindContextActions()
		if p38.isMouseLocked then
			p38.mouseLockToggledEvent:Fire()
		end
		p38.isMouseLocked = false
	end
end
return v_u_6