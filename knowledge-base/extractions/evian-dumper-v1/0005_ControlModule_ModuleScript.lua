-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.ControlModule
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = {}
v_u_1.__index = v_u_1
local v_u_2 = game:GetService("Players")
local v_u_3 = game:GetService("RunService")
local v_u_4 = game:GetService("UserInputService")
local v_u_5 = game:GetService("Workspace")
local v_u_6 = UserSettings():GetService("UserGameSettings")
local v_u_7 = require(script:WaitForChild("Keyboard"))
local v_u_8 = require(script:WaitForChild("Gamepad"))
local v_u_9 = require(script:WaitForChild("DynamicThumbstick"))
local v10, v11 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserMakeThumbstickDynamic")
end)
local v_u_12 = v10 and v11 and v_u_9 and v_u_9 or require(script:WaitForChild("TouchThumbstick"))
local v_u_13 = require(script:WaitForChild("ClickToMoveController"))
local v_u_14 = require(script:WaitForChild("TouchJump"))
local v_u_15 = require(script:WaitForChild("VehicleController"))
local v_u_16 = Enum.ContextActionPriority.Default.Value
local v_u_17 = {
	[Enum.TouchMovementMode.DPad] = v_u_9,
	[Enum.DevTouchMovementMode.DPad] = v_u_9,
	[Enum.TouchMovementMode.Thumbpad] = v_u_9,
	[Enum.DevTouchMovementMode.Thumbpad] = v_u_9,
	[Enum.TouchMovementMode.Thumbstick] = v_u_12,
	[Enum.DevTouchMovementMode.Thumbstick] = v_u_12,
	[Enum.TouchMovementMode.DynamicThumbstick] = v_u_9,
	[Enum.DevTouchMovementMode.DynamicThumbstick] = v_u_9,
	[Enum.TouchMovementMode.ClickToMove] = v_u_13,
	[Enum.DevTouchMovementMode.ClickToMove] = v_u_13,
	[Enum.TouchMovementMode.Default] = v_u_9,
	[Enum.ComputerMovementMode.Default] = v_u_7,
	[Enum.ComputerMovementMode.KeyboardMouse] = v_u_7,
	[Enum.DevComputerMovementMode.KeyboardMouse] = v_u_7,
	[Enum.DevComputerMovementMode.Scriptable] = nil,
	[Enum.ComputerMovementMode.ClickToMove] = v_u_13,
	[Enum.DevComputerMovementMode.ClickToMove] = v_u_13
}
local v_u_18 = {
	[Enum.UserInputType.Keyboard] = v_u_7,
	[Enum.UserInputType.MouseButton1] = v_u_7,
	[Enum.UserInputType.MouseButton2] = v_u_7,
	[Enum.UserInputType.MouseButton3] = v_u_7,
	[Enum.UserInputType.MouseWheel] = v_u_7,
	[Enum.UserInputType.MouseMovement] = v_u_7,
	[Enum.UserInputType.Gamepad1] = v_u_8,
	[Enum.UserInputType.Gamepad2] = v_u_8,
	[Enum.UserInputType.Gamepad3] = v_u_8,
	[Enum.UserInputType.Gamepad4] = v_u_8
}
local v_u_19 = nil
function v_u_1.new() -- name: new
	-- upvalues: (copy) v_u_1, (copy) v_u_2, (copy) v_u_15, (copy) v_u_16, (copy) v_u_3, (copy) v_u_4, (copy) v_u_6
	local v20 = v_u_1
	local v_u_21 = setmetatable({}, v20)
	v_u_21.controllers = {}
	v_u_21.activeControlModule = nil
	v_u_21.activeController = nil
	v_u_21.touchJumpController = nil
	v_u_21.moveFunction = v_u_2.LocalPlayer.Move
	v_u_21.humanoid = nil
	v_u_21.lastInputType = Enum.UserInputType.None
	v_u_21.humanoidSeatedConn = nil
	v_u_21.vehicleController = nil
	v_u_21.touchControlFrame = nil
	v_u_21.vehicleController = v_u_15.new(v_u_16)
	v_u_2.LocalPlayer.CharacterAdded:Connect(function(p22)
		-- upvalues: (copy) v_u_21
		v_u_21:OnCharacterAdded(p22)
	end)
	v_u_2.LocalPlayer.CharacterRemoving:Connect(function(p23)
		-- upvalues: (copy) v_u_21
		v_u_21:OnCharacterRemoving(p23)
	end)
	if v_u_2.LocalPlayer.Character then
		v_u_21:OnCharacterAdded(v_u_2.LocalPlayer.Character)
	end
	v_u_3:BindToRenderStep("ControlScriptRenderstep", Enum.RenderPriority.Input.Value, function(p24)
		-- upvalues: (copy) v_u_21
		v_u_21:OnRenderStepped(p24)
	end)
	v_u_4.LastInputTypeChanged:Connect(function(p25)
		-- upvalues: (copy) v_u_21
		v_u_21:OnLastInputTypeChanged(p25)
	end)
	v_u_6:GetPropertyChangedSignal("TouchMovementMode"):Connect(function()
		-- upvalues: (copy) v_u_21
		v_u_21:OnTouchMovementModeChange()
	end)
	v_u_2.LocalPlayer:GetPropertyChangedSignal("DevTouchMovementMode"):Connect(function()
		-- upvalues: (copy) v_u_21
		v_u_21:OnTouchMovementModeChange()
	end)
	v_u_6:GetPropertyChangedSignal("ComputerMovementMode"):Connect(function()
		-- upvalues: (copy) v_u_21
		v_u_21:OnComputerMovementModeChange()
	end)
	v_u_2.LocalPlayer:GetPropertyChangedSignal("DevComputerMovementMode"):Connect(function()
		-- upvalues: (copy) v_u_21
		v_u_21:OnComputerMovementModeChange()
	end)
	v_u_21.playerGui = nil
	v_u_21.touchGui = nil
	v_u_21.playerGuiAddedConn = nil
	if not v_u_4.TouchEnabled then
		v_u_21:OnLastInputTypeChanged(v_u_4:GetLastInputType())
		return v_u_21
	end
	v_u_21.playerGui = v_u_2.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not v_u_21.playerGui then
		v_u_21.playerGuiAddedConn = v_u_2.LocalPlayer.ChildAdded:Connect(function(p26)
			-- upvalues: (copy) v_u_21, (ref) v_u_4
			if p26:IsA("PlayerGui") then
				v_u_21.playerGui = p26
				v_u_21:CreateTouchGuiContainer()
				v_u_21.playerGuiAddedConn:Disconnect()
				v_u_21.playerGuiAddedConn = nil
				v_u_21:OnLastInputTypeChanged(v_u_4:GetLastInputType())
			end
		end)
		return v_u_21
	end
	v_u_21:CreateTouchGuiContainer()
	v_u_21:OnLastInputTypeChanged(v_u_4:GetLastInputType())
	return v_u_21
end
function v_u_1.GetMoveVector(p27) -- name: GetMoveVector
	return not p27.activeController and Vector3.new(0, 0, 0) or p27.activeController:GetMoveVector()
end
function v_u_1.GetActiveController(p28) -- name: GetActiveController
	return p28.activeController
end
function v_u_1.EnableActiveControlModule(p29) -- name: EnableActiveControlModule
	-- upvalues: (copy) v_u_13, (copy) v_u_2
	if p29.activeControlModule == v_u_13 then
		p29.activeController:Enable(true, v_u_2.LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.UserChoice, p29.touchJumpController)
		return
	elseif p29.touchControlFrame then
		p29.activeController:Enable(true, p29.touchControlFrame)
	else
		p29.activeController:Enable(true)
	end
end
function v_u_1.Enable(p30, p31) -- name: Enable
	if p30.activeController then
		if p31 == nil and true or p31 then
			p30:EnableActiveControlModule()
		else
			p30:Disable()
		end
	else
		return
	end
end
function v_u_1.Disable(p32) -- name: Disable
	-- upvalues: (copy) v_u_2
	if p32.activeController then
		p32.activeController:Enable(false)
		if p32.moveFunction then
			p32.moveFunction(v_u_2.LocalPlayer, Vector3.new(0, 0, 0), true)
		end
	end
end
function v_u_1.SelectComputerMovementModule(_) -- name: SelectComputerMovementModule
	-- upvalues: (copy) v_u_4, (copy) v_u_2, (copy) v_u_18, (ref) v_u_19, (copy) v_u_6, (copy) v_u_7, (copy) v_u_13, (copy) v_u_17
	if v_u_4.KeyboardEnabled or v_u_4.GamepadEnabled then
		local v33 = v_u_2.LocalPlayer.DevComputerMovementMode
		local v34
		if v33 == Enum.DevComputerMovementMode.UserChoice then
			v34 = v_u_18[v_u_19]
			if v_u_6.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove and v34 == v_u_7 then
				v34 = v_u_13
			end
		else
			v34 = v_u_17[v33]
			if not v34 and v33 ~= Enum.DevComputerMovementMode.Scriptable then
				warn("No character control module is associated with DevComputerMovementMode ", v33)
			end
		end
		if v34 then
			return v34, true
		elseif v33 == Enum.DevComputerMovementMode.Scriptable then
			return nil, true
		else
			return nil, false
		end
	else
		return nil, false
	end
end
function v_u_1.SelectTouchModule(_) -- name: SelectTouchModule
	-- upvalues: (copy) v_u_4, (copy) v_u_2, (copy) v_u_17, (copy) v_u_6
	if not v_u_4.TouchEnabled then
		return nil, false
	end
	local v35 = v_u_2.LocalPlayer.DevTouchMovementMode
	local v36
	if v35 == Enum.DevTouchMovementMode.UserChoice then
		v36 = v_u_17[v_u_6.TouchMovementMode]
	else
		if v35 == Enum.DevTouchMovementMode.Scriptable then
			return nil, true
		end
		v36 = v_u_17[v35]
	end
	return v36, true
end
local function v_u_49(p37, p38) -- name: calculateRawMoveVector
	-- upvalues: (copy) v_u_5
	local v39 = v_u_5.CurrentCamera
	if not v39 then
		return p38
	end
	if p37:GetState() == Enum.HumanoidStateType.Swimming then
		return v39.CFrame:VectorToWorldSpace(p38)
	end
	local _, _, _, v44, v41, v42, _, _, v43, _, _, v44 = v39.CFrame:GetComponents()
	if v43 >= 1 or v43 <= -1 then
		v42 = -v41 * math.sign(v43)
	end
	local v45 = v44 * v44 + v42 * v42
	local v46 = math.sqrt(v45)
	local v47 = (v44 * p38.x + v42 * p38.z) / v46
	local v48 = (v44 * p38.z - v42 * p38.x) / v46
	return Vector3.new(v47, 0, v48)
end
function v_u_1.OnRenderStepped(p50, p51) -- name: OnRenderStepped
	-- upvalues: (copy) v_u_8, (copy) v_u_49, (copy) v_u_2
	if p50.activeController and (p50.activeController.enabled and p50.humanoid) then
		p50.activeController:OnRenderStepped(p51)
		local v52 = p50.activeController:GetMoveVector()
		local v53 = p50.activeController:IsMoveVectorCameraRelative()
		local v54 = p50:GetClickToMoveController()
		if p50.activeController ~= v54 then
			if v52.magnitude > 0 then
				v54:CleanupPath()
			else
				v54:OnRenderStepped(p51)
				v52 = v54:GetMoveVector()
				v53 = v54:IsMoveVectorCameraRelative()
			end
		end
		if p50.vehicleController then
			local v55
			v52, v55 = p50.vehicleController:Update(v52, v53, p50.activeControlModule == v_u_8)
		end
		if v53 then
			v52 = v_u_49(p50.humanoid, v52)
		end
		p50.moveFunction(v_u_2.LocalPlayer, v52, false)
		local v56 = p50.humanoid
		local v57 = not p50.activeController:GetIsJumping() and p50.touchJumpController
		if v57 then
			v57 = p50.touchJumpController:GetIsJumping()
		end
		v56.Jump = v57
	end
end
function v_u_1.OnHumanoidSeated(p58, p59, p60) -- name: OnHumanoidSeated
	-- upvalues: (copy) v_u_16
	if p59 then
		if p60 and p60:IsA("VehicleSeat") then
			if not p58.vehicleController then
				p58.vehicleController = p58.vehicleController.new(v_u_16)
			end
			p58.vehicleController:Enable(true, p60)
			return
		end
	elseif p58.vehicleController then
		p58.vehicleController:Enable(false, p60)
	end
end
function v_u_1.OnCharacterAdded(p_u_61, p62) -- name: OnCharacterAdded
	p_u_61.humanoid = p62:FindFirstChildOfClass("Humanoid")
	while not p_u_61.humanoid do
		p62.ChildAdded:wait()
		p_u_61.humanoid = p62:FindFirstChildOfClass("Humanoid")
	end
	if p_u_61.touchGui then
		p_u_61.touchGui.Enabled = true
	end
	if p_u_61.humanoidSeatedConn then
		p_u_61.humanoidSeatedConn:Disconnect()
		p_u_61.humanoidSeatedConn = nil
	end
	p_u_61.humanoidSeatedConn = p_u_61.humanoid.Seated:Connect(function(p63, p64)
		-- upvalues: (copy) p_u_61
		p_u_61:OnHumanoidSeated(p63, p64)
	end)
end
function v_u_1.OnCharacterRemoving(p65, _) -- name: OnCharacterRemoving
	p65.humanoid = nil
	if p65.touchGui then
		p65.touchGui.Enabled = false
	end
end
function v_u_1.SwitchToController(p66, p67) -- name: SwitchToController
	-- upvalues: (copy) v_u_16, (copy) v_u_13, (copy) v_u_12, (copy) v_u_9, (copy) v_u_14
	if p67 then
		if not p66.controllers[p67] then
			p66.controllers[p67] = p67.new(v_u_16)
		end
		if p66.activeController ~= p66.controllers[p67] then
			if p66.activeController then
				p66.activeController:Enable(false)
			end
			p66.activeController = p66.controllers[p67]
			p66.activeControlModule = p67
			if p66.touchControlFrame and (p66.activeControlModule == v_u_13 or (p66.activeControlModule == v_u_12 or p66.activeControlModule == v_u_9)) then
				if not p66.controllers[v_u_14] then
					p66.controllers[v_u_14] = v_u_14.new()
				end
				p66.touchJumpController = p66.controllers[v_u_14]
				p66.touchJumpController:Enable(true, p66.touchControlFrame)
			elseif p66.touchJumpController then
				p66.touchJumpController:Enable(false)
			end
			p66:EnableActiveControlModule()
		end
	else
		if p66.activeController then
			p66.activeController:Enable(false)
		end
		p66.activeController = nil
		p66.activeControlModule = nil
	end
end
function v_u_1.OnLastInputTypeChanged(p68, p69) -- name: OnLastInputTypeChanged
	-- upvalues: (ref) v_u_19, (copy) v_u_18
	if v_u_19 == p69 then
		warn("LastInputType Change listener called with current type.")
	end
	v_u_19 = p69
	if v_u_19 == Enum.UserInputType.Touch then
		local v70, v71 = p68:SelectTouchModule()
		if v71 then
			while not p68.touchControlFrame do
				task.wait()
			end
			p68:SwitchToController(v70)
			return
		end
	else
		local v72 = v_u_18[v_u_19] ~= nil and p68:SelectComputerMovementModule()
		if v72 then
			p68:SwitchToController(v72)
		end
	end
end
function v_u_1.OnComputerMovementModeChange(p73) -- name: OnComputerMovementModeChange
	local v74, v75 = p73:SelectComputerMovementModule()
	if v75 then
		p73:SwitchToController(v74)
	end
end
function v_u_1.OnTouchMovementModeChange(p76) -- name: OnTouchMovementModeChange
	local v77, v78 = p76:SelectTouchModule()
	if v78 then
		while not p76.touchControlFrame do
			task.wait()
		end
		p76:SwitchToController(v77)
	end
end
function v_u_1.CreateTouchGuiContainer(p79) -- name: CreateTouchGuiContainer
	if p79.touchGui then
		p79.touchGui:Destroy()
	end
	p79.touchGui = Instance.new("ScreenGui")
	p79.touchGui.Name = "TouchGui"
	p79.touchGui.ResetOnSpawn = false
	p79.touchGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	p79.touchGui.Enabled = p79.humanoid ~= nil
	p79.touchControlFrame = Instance.new("Frame")
	p79.touchControlFrame.Name = "TouchControlFrame"
	p79.touchControlFrame.Size = UDim2.new(1, 0, 1, 0)
	p79.touchControlFrame.BackgroundTransparency = 1
	p79.touchControlFrame.Parent = p79.touchGui
	p79.touchGui.Parent = p79.playerGui
end
function v_u_1.GetClickToMoveController(p80) -- name: GetClickToMoveController
	-- upvalues: (copy) v_u_13, (copy) v_u_16
	if not p80.controllers[v_u_13] then
		p80.controllers[v_u_13] = v_u_13.new(v_u_16)
	end
	return p80.controllers[v_u_13]
end
return v_u_1.new()