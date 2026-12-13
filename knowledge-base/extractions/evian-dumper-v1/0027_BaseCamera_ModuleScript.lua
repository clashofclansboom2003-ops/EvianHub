-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.CameraModule.BaseCamera
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = Enum.ContextActionPriority.Default.Value
local v_u_2 = Vector2.new(0.2617993877991494, 0)
local v_u_3 = Vector2.new(0.7853981633974483, 0)
local v_u_4 = Vector2.new(0, 0)
local v_u_5 = Vector2.new(0.029688050576423545, 0.010602875205865551)
local v_u_6 = Vector2.new(0.006283185307179587, 0.00471238898038469)
local v_u_7 = math.abs
local _ = math.sign
local v8, v9 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserCameraToggle")
end)
local v_u_10 = v8 and v9
local v11, v12 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserDontAdjustSensitvityForPortrait")
end)
local v_u_13 = v11 and v12
local v14, v15 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFixZoomInZoomOutDiscrepancy")
end)
local v_u_16 = v14 and v15
local v_u_17 = require(script.Parent:WaitForChild("CameraUtils"))
local v_u_18 = require(script.Parent:WaitForChild("ZoomController"))
local v_u_19 = require(script.Parent:WaitForChild("CameraToggleStateController"))
local v_u_20 = require(script.Parent:WaitForChild("CameraInput"))
local v_u_21 = require(script.Parent:WaitForChild("CameraUI"))
local v22 = game:GetService("Players")
local v_u_23 = game:GetService("UserInputService")
local v_u_24 = game:GetService("StarterGui")
local v_u_25 = game:GetService("GuiService")
local v_u_26 = game:GetService("ContextActionService")
local v_u_27 = game:GetService("VRService")
local v_u_28 = UserSettings():GetService("UserGameSettings")
local v_u_29 = v22.LocalPlayer
local v_u_30 = {}
v_u_30.__index = v_u_30
function v_u_30.new() -- name: new
	-- upvalues: (copy) v_u_30, (copy) v_u_4, (copy) v_u_29, (copy) v_u_28
	local v31 = v_u_30
	local v_u_32 = setmetatable({}, v31)
	v_u_32.FIRST_PERSON_DISTANCE_THRESHOLD = 1
	v_u_32.cameraType = nil
	v_u_32.cameraMovementMode = nil
	v_u_32.lastCameraTransform = nil
	v_u_32.rotateInput = v_u_4
	v_u_32.userPanningCamera = false
	v_u_32.lastUserPanCamera = tick()
	v_u_32.humanoidRootPart = nil
	v_u_32.humanoidCache = {}
	v_u_32.lastSubject = nil
	v_u_32.lastSubjectPosition = Vector3.new(0, 5, 0)
	local v33 = v_u_29.CameraMinZoomDistance
	local v34 = v_u_29.CameraMaxZoomDistance
	v_u_32.defaultSubjectDistance = math.clamp(12.5, v33, v34)
	local v35 = v_u_29.CameraMinZoomDistance
	local v36 = v_u_29.CameraMaxZoomDistance
	v_u_32.currentSubjectDistance = math.clamp(12.5, v35, v36)
	v_u_32.inFirstPerson = false
	v_u_32.inMouseLockedMode = false
	v_u_32.portraitMode = false
	v_u_32.isSmallTouchScreen = false
	v_u_32.resetCameraAngle = true
	v_u_32.enabled = false
	v_u_32.inputBeganConn = nil
	v_u_32.inputChangedConn = nil
	v_u_32.inputEndedConn = nil
	v_u_32.startPos = nil
	v_u_32.lastPos = nil
	v_u_32.panBeginLook = nil
	v_u_32.panEnabled = true
	v_u_32.keyPanEnabled = true
	v_u_32.distanceChangeEnabled = true
	v_u_32.PlayerGui = nil
	v_u_32.cameraChangedConn = nil
	v_u_32.viewportSizeChangedConn = nil
	v_u_32.boundContextActions = {}
	v_u_32.shouldUseVRRotation = false
	v_u_32.VRRotationIntensityAvailable = false
	v_u_32.lastVRRotationIntensityCheckTime = 0
	v_u_32.lastVRRotationTime = 0
	v_u_32.vrRotateKeyCooldown = {}
	v_u_32.cameraTranslationConstraints = Vector3.new(1, 1, 1)
	v_u_32.humanoidJumpOrigin = nil
	v_u_32.trackingHumanoid = nil
	v_u_32.cameraFrozen = false
	v_u_32.subjectStateChangedConn = nil
	v_u_32.activeGamepad = nil
	v_u_32.gamepadPanningCamera = false
	v_u_32.lastThumbstickRotate = nil
	v_u_32.numOfSeconds = 0.7
	v_u_32.currentSpeed = 0
	v_u_32.maxSpeed = 6
	v_u_32.vrMaxSpeed = 4
	v_u_32.lastThumbstickPos = Vector2.new(0, 0)
	v_u_32.ySensitivity = 0.65
	v_u_32.lastVelocity = nil
	v_u_32.gamepadConnectedConn = nil
	v_u_32.gamepadDisconnectedConn = nil
	v_u_32.currentZoomSpeed = 1
	v_u_32.L3ButtonDown = false
	v_u_32.dpadLeftDown = false
	v_u_32.dpadRightDown = false
	v_u_32.isDynamicThumbstickEnabled = false
	v_u_32.fingerTouches = {}
	v_u_32.dynamicTouchInput = nil
	v_u_32.numUnsunkTouches = 0
	v_u_32.inputStartPositions = {}
	v_u_32.inputStartTimes = {}
	v_u_32.startingDiff = nil
	v_u_32.pinchBeginZoom = nil
	v_u_32.userPanningTheCamera = false
	v_u_32.touchActivateConn = nil
	v_u_32.mouseLockOffset = Vector3.new(0, 0, 0)
	if v_u_29.Character then
		v_u_32:OnCharacterAdded(v_u_29.Character)
	end
	v_u_29.CharacterAdded:Connect(function(p37)
		-- upvalues: (copy) v_u_32
		v_u_32:OnCharacterAdded(p37)
	end)
	if v_u_32.cameraChangedConn then
		v_u_32.cameraChangedConn:Disconnect()
	end
	v_u_32.cameraChangedConn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		-- upvalues: (copy) v_u_32
		v_u_32:OnCurrentCameraChanged()
	end)
	v_u_32:OnCurrentCameraChanged()
	if v_u_32.playerCameraModeChangeConn then
		v_u_32.playerCameraModeChangeConn:Disconnect()
	end
	v_u_32.playerCameraModeChangeConn = v_u_29:GetPropertyChangedSignal("CameraMode"):Connect(function()
		-- upvalues: (copy) v_u_32
		v_u_32:OnPlayerCameraPropertyChange()
	end)
	if v_u_32.minDistanceChangeConn then
		v_u_32.minDistanceChangeConn:Disconnect()
	end
	v_u_32.minDistanceChangeConn = v_u_29:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(function()
		-- upvalues: (copy) v_u_32
		v_u_32:OnPlayerCameraPropertyChange()
	end)
	if v_u_32.maxDistanceChangeConn then
		v_u_32.maxDistanceChangeConn:Disconnect()
	end
	v_u_32.maxDistanceChangeConn = v_u_29:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(function()
		-- upvalues: (copy) v_u_32
		v_u_32:OnPlayerCameraPropertyChange()
	end)
	if v_u_32.playerDevTouchMoveModeChangeConn then
		v_u_32.playerDevTouchMoveModeChangeConn:Disconnect()
	end
	v_u_32.playerDevTouchMoveModeChangeConn = v_u_29:GetPropertyChangedSignal("DevTouchMovementMode"):Connect(function()
		-- upvalues: (copy) v_u_32
		v_u_32:OnDevTouchMovementModeChanged()
	end)
	v_u_32:OnDevTouchMovementModeChanged()
	if v_u_32.gameSettingsTouchMoveMoveChangeConn then
		v_u_32.gameSettingsTouchMoveMoveChangeConn:Disconnect()
	end
	v_u_32.gameSettingsTouchMoveMoveChangeConn = v_u_28:GetPropertyChangedSignal("TouchMovementMode"):Connect(function()
		-- upvalues: (copy) v_u_32
		v_u_32:OnGameSettingsTouchMovementModeChanged()
	end)
	v_u_32:OnGameSettingsTouchMovementModeChanged()
	v_u_28:SetCameraYInvertVisible()
	v_u_28:SetGamepadCameraSensitivityVisible()
	v_u_32.hasGameLoaded = game:IsLoaded()
	if not v_u_32.hasGameLoaded then
		v_u_32.gameLoadedConn = game.Loaded:Connect(function()
			-- upvalues: (copy) v_u_32
			v_u_32.hasGameLoaded = true
			v_u_32.gameLoadedConn:Disconnect()
			v_u_32.gameLoadedConn = nil
		end)
	end
	v_u_32:OnPlayerCameraPropertyChange()
	return v_u_32
end
function v_u_30.GetModuleName(_) -- name: GetModuleName
	return "BaseCamera"
end
function v_u_30.OnCharacterAdded(p_u_38, p39) -- name: OnCharacterAdded
	-- upvalues: (copy) v_u_23, (copy) v_u_29
	p_u_38.resetCameraAngle = p_u_38.resetCameraAngle or p_u_38:GetEnabled()
	p_u_38.humanoidRootPart = nil
	if v_u_23.TouchEnabled then
		p_u_38.PlayerGui = v_u_29:WaitForChild("PlayerGui")
		for _, v40 in ipairs(p39:GetChildren()) do
			if not v40:IsA("Tool") then
				continue
			end
			p_u_38.isAToolEquipped = true
		end
		p39.ChildAdded:Connect(function(p41)
			-- upvalues: (copy) p_u_38
			if p41:IsA("Tool") then
				p_u_38.isAToolEquipped = true
			end
		end)
		p39.ChildRemoved:Connect(function(p42)
			-- upvalues: (copy) p_u_38
			if p42:IsA("Tool") then
				p_u_38.isAToolEquipped = false
			end
		end)
	end
end
function v_u_30.GetHumanoidRootPart(p43) -- name: GetHumanoidRootPart
	-- upvalues: (copy) v_u_29
	local v44 = (not p43.humanoidRootPart and v_u_29.Character and true or false) and v_u_29.Character:FindFirstChildOfClass("Humanoid")
	if v44 then
		p43.humanoidRootPart = v44.RootPart
	end
	return p43.humanoidRootPart
end
function v_u_30.GetBodyPartToFollow(_, p45, _) -- name: GetBodyPartToFollow
	if p45:GetState() == Enum.HumanoidStateType.Dead then
		local v46 = p45.Parent
		if v46 and v46:IsA("Model") then
			return v46:FindFirstChild("Head") or p45.RootPart
		end
	end
	return p45.RootPart
end
function v_u_30.GetSubjectPosition(p47) -- name: GetSubjectPosition
	-- upvalues: (copy) v_u_27
	local v48 = p47.lastSubjectPosition
	local v49 = game.Workspace.CurrentCamera
	if v49 then
		v49 = v49.CameraSubject
	end
	if v49 then
		if v49:IsA("Humanoid") then
			local v50 = v49:GetState() == Enum.HumanoidStateType.Dead
			if v_u_27.VREnabled and (v50 and v49 == p47.lastSubject) then
				v48 = p47.lastSubjectPosition
			else
				local v51 = v49.RootPart
				if v50 and (v49.Parent and v49.Parent:IsA("Model")) then
					v51 = v49.Parent:FindFirstChild("Head") or v51
				end
				if v51 and v51:IsA("BasePart") then
					local v52
					if v49.RigType == Enum.HumanoidRigType.R15 then
						if v49.AutomaticScalingEnabled then
							v52 = Vector3.new(0, 1.5, 0)
							if v51 == v49.RootPart then
								local v53 = v49.RootPart.Size.Y / 2 - 1
								v52 = v52 + Vector3.new(0, v53, 0)
							end
						else
							v52 = Vector3.new(0, 2, 0)
						end
					else
						v52 = Vector3.new(0, 1.5, 0)
					end
					v48 = v51.CFrame.p + v51.CFrame:vectorToWorldSpace((v50 and Vector3.new(0, 0, 0) or v52) + v49.CameraOffset)
				end
			end
		elseif v49:IsA("VehicleSeat") then
			local v54 = v_u_27.VREnabled and Vector3.new(0, 4, 0) or Vector3.new(0, 5, 0)
			v48 = v49.CFrame.p + v49.CFrame:vectorToWorldSpace(v54)
		elseif v49:IsA("SkateboardPlatform") then
			v48 = v49.CFrame.p + Vector3.new(0, 5, 0)
		elseif v49:IsA("BasePart") then
			v48 = v49.CFrame.p
		elseif v49:IsA("Model") then
			if v49.PrimaryPart then
				v48 = v49:GetPrimaryPartCFrame().p
			else
				v48 = v49:GetModelCFrame().p
			end
		end
		p47.lastSubject = v49
		p47.lastSubjectPosition = v48
		return v48
	end
end
function v_u_30.UpdateDefaultSubjectDistance(p55) -- name: UpdateDefaultSubjectDistance
	-- upvalues: (copy) v_u_29
	if p55.portraitMode then
		local v56 = v_u_29.CameraMinZoomDistance
		local v57 = v_u_29.CameraMaxZoomDistance
		p55.defaultSubjectDistance = math.clamp(25, v56, v57)
	else
		local v58 = v_u_29.CameraMinZoomDistance
		local v59 = v_u_29.CameraMaxZoomDistance
		p55.defaultSubjectDistance = math.clamp(12.5, v58, v59)
	end
end
function v_u_30.OnViewportSizeChanged(p60) -- name: OnViewportSizeChanged
	-- upvalues: (copy) v_u_23
	local v61 = game.Workspace.CurrentCamera.ViewportSize
	p60.portraitMode = v61.X < v61.Y
	local v62 = v_u_23.TouchEnabled
	if v62 then
		v62 = v61.Y < 500 and true or v61.X < 700
	end
	p60.isSmallTouchScreen = v62
	p60:UpdateDefaultSubjectDistance()
end
function v_u_30.OnCurrentCameraChanged(p_u_63) -- name: OnCurrentCameraChanged
	-- upvalues: (copy) v_u_23
	if v_u_23.TouchEnabled then
		if p_u_63.viewportSizeChangedConn then
			p_u_63.viewportSizeChangedConn:Disconnect()
			p_u_63.viewportSizeChangedConn = nil
		end
		local v64 = game.Workspace.CurrentCamera
		if v64 then
			p_u_63:OnViewportSizeChanged()
			p_u_63.viewportSizeChangedConn = v64:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				-- upvalues: (copy) p_u_63
				p_u_63:OnViewportSizeChanged()
			end)
		end
	end
	if p_u_63.cameraSubjectChangedConn then
		p_u_63.cameraSubjectChangedConn:Disconnect()
		p_u_63.cameraSubjectChangedConn = nil
	end
	local v65 = game.Workspace.CurrentCamera
	if v65 then
		p_u_63.cameraSubjectChangedConn = v65:GetPropertyChangedSignal("CameraSubject"):Connect(function()
			-- upvalues: (copy) p_u_63
			p_u_63:OnNewCameraSubject()
		end)
		p_u_63:OnNewCameraSubject()
	end
end
function v_u_30.OnDynamicThumbstickEnabled(p66) -- name: OnDynamicThumbstickEnabled
	-- upvalues: (copy) v_u_23
	if v_u_23.TouchEnabled then
		p66.isDynamicThumbstickEnabled = true
	end
end
function v_u_30.OnDynamicThumbstickDisabled(p67) -- name: OnDynamicThumbstickDisabled
	p67.isDynamicThumbstickEnabled = false
end
function v_u_30.OnGameSettingsTouchMovementModeChanged(p68) -- name: OnGameSettingsTouchMovementModeChanged
	-- upvalues: (copy) v_u_29, (copy) v_u_28
	if v_u_29.DevTouchMovementMode == Enum.DevTouchMovementMode.UserChoice then
		if v_u_28.TouchMovementMode == Enum.TouchMovementMode.DynamicThumbstick or v_u_28.TouchMovementMode == Enum.TouchMovementMode.Default then
			p68:OnDynamicThumbstickEnabled()
			return
		end
		p68:OnDynamicThumbstickDisabled()
	end
end
function v_u_30.OnDevTouchMovementModeChanged(p69) -- name: OnDevTouchMovementModeChanged
	-- upvalues: (copy) v_u_29
	if v_u_29.DevTouchMovementMode.Name == "DynamicThumbstick" then
		p69:OnDynamicThumbstickEnabled()
	else
		p69:OnGameSettingsTouchMovementModeChanged()
	end
end
function v_u_30.OnPlayerCameraPropertyChange(p70) -- name: OnPlayerCameraPropertyChange
	p70:SetCameraToSubjectDistance(p70.currentSubjectDistance)
end
function v_u_30.GetCameraHeight(p71) -- name: GetCameraHeight
	-- upvalues: (copy) v_u_27
	return (not v_u_27.VREnabled or p71.inFirstPerson) and 0 or 0.25881904510252074 * p71.currentSubjectDistance
end
function v_u_30.InputTranslationToCameraAngleChange(_, p72, p73) -- name: InputTranslationToCameraAngleChange
	-- upvalues: (ref) v_u_13
	if not v_u_13 then
		local v74 = game.Workspace.CurrentCamera
		if v74 and (v74.ViewportSize.X > 0 and (v74.ViewportSize.Y > 0 and v74.ViewportSize.Y > v74.ViewportSize.X)) then
			return p72 * Vector2.new(p73.Y, p73.X)
		end
	end
	return p72 * p73
end
function v_u_30.Enable(p75, p76) -- name: Enable
	-- upvalues: (copy) v_u_29
	if p75.enabled ~= p76 then
		p75.enabled = p76
		if p75.enabled then
			p75:ConnectInputEvents()
			p75:BindContextActions()
			if v_u_29.CameraMode == Enum.CameraMode.LockFirstPerson then
				p75.currentSubjectDistance = 0.5
				if not p75.inFirstPerson then
					p75:EnterFirstPerson()
					return
				end
			end
		else
			p75:DisconnectInputEvents()
			p75:UnbindContextActions()
			p75:Cleanup()
		end
	end
end
function v_u_30.GetEnabled(p77) -- name: GetEnabled
	return p77.enabled
end
function v_u_30.OnInputBegan(p78, p79, p80) -- name: OnInputBegan
	if p79.UserInputType == Enum.UserInputType.Touch then
		p78:OnTouchBegan(p79, p80)
		return
	elseif p79.UserInputType == Enum.UserInputType.MouseButton2 then
		p78:OnMouse2Down(p79, p80)
	elseif p79.UserInputType == Enum.UserInputType.MouseButton3 then
		p78:OnMouse3Down(p79, p80)
	end
end
function v_u_30.OnInputChanged(p81, p82, p83) -- name: OnInputChanged
	if p82.UserInputType == Enum.UserInputType.Touch then
		p81:OnTouchChanged(p82, p83)
	elseif p82.UserInputType == Enum.UserInputType.MouseMovement then
		p81:OnMouseMoved(p82, p83)
	end
end
function v_u_30.OnInputEnded(p84, p85, p86) -- name: OnInputEnded
	if p85.UserInputType == Enum.UserInputType.Touch then
		p84:OnTouchEnded(p85, p86)
		return
	elseif p85.UserInputType == Enum.UserInputType.MouseButton2 then
		p84:OnMouse2Up(p85, p86)
	elseif p85.UserInputType == Enum.UserInputType.MouseButton3 then
		p84:OnMouse3Up(p85, p86)
	end
end
function v_u_30.OnPointerAction(p87, p88, p89, p90, p91) -- name: OnPointerAction
	-- upvalues: (copy) v_u_28, (copy) v_u_6, (copy) v_u_7, (ref) v_u_16
	if not p91 then
		if p89.Magnitude > 0 then
			local v92 = Vector2.new(1, v_u_28:GetCameraYInvertValue())
			local v93 = p87:InputTranslationToCameraAngleChange(20 * p89, v_u_6) * v92
			p87.rotateInput = p87.rotateInput + v93
		end
		local v94 = p87.currentSubjectDistance
		local v95 = -(p88 + p90)
		if v_u_7(v95) > 0 then
			local v96
			if p87.inFirstPerson and v95 > 0 then
				v96 = 1
			elseif v_u_16 then
				if v95 > 0 then
					v96 = v94 + v95 * (1 + v94 * 0.5)
				else
					v96 = (v94 + v95) / (1 - v95 * 0.5)
				end
			else
				v96 = v94 + v95 * (1 + v94 * 0.5)
			end
			p87:SetCameraToSubjectDistance(v96)
		end
	end
end
function v_u_30.ConnectInputEvents(p_u_97) -- name: ConnectInputEvents
	-- upvalues: (copy) v_u_23, (copy) v_u_25, (ref) v_u_10
	p_u_97.pointerActionConn = v_u_23.PointerAction:Connect(function(p98, p99, p100, p101)
		-- upvalues: (copy) p_u_97
		p_u_97:OnPointerAction(p98, p99, p100, p101)
	end)
	p_u_97.inputBeganConn = v_u_23.InputBegan:Connect(function(p102, p103)
		-- upvalues: (copy) p_u_97
		p_u_97:OnInputBegan(p102, p103)
	end)
	p_u_97.inputChangedConn = v_u_23.InputChanged:Connect(function(p104, p105)
		-- upvalues: (copy) p_u_97
		p_u_97:OnInputChanged(p104, p105)
	end)
	p_u_97.inputEndedConn = v_u_23.InputEnded:Connect(function(p106, p107)
		-- upvalues: (copy) p_u_97
		p_u_97:OnInputEnded(p106, p107)
	end)
	p_u_97.menuOpenedConn = v_u_25.MenuOpened:connect(function()
		-- upvalues: (copy) p_u_97
		p_u_97:ResetInputStates()
	end)
	p_u_97.gamepadConnectedConn = v_u_23.GamepadDisconnected:connect(function(p108)
		-- upvalues: (copy) p_u_97
		if p_u_97.activeGamepad == p108 then
			p_u_97.activeGamepad = nil
			p_u_97:AssignActivateGamepad()
		end
	end)
	p_u_97.gamepadDisconnectedConn = v_u_23.GamepadConnected:connect(function(_)
		-- upvalues: (copy) p_u_97
		if p_u_97.activeGamepad == nil then
			p_u_97:AssignActivateGamepad()
		end
	end)
	p_u_97:AssignActivateGamepad()
	if not v_u_10 then
		p_u_97:UpdateMouseBehavior()
	end
end
function v_u_30.BindContextActions(p109) -- name: BindContextActions
	p109:BindGamepadInputActions()
	p109:BindKeyboardInputActions()
end
function v_u_30.AssignActivateGamepad(p110) -- name: AssignActivateGamepad
	-- upvalues: (copy) v_u_23
	local v111 = v_u_23:GetConnectedGamepads()
	if #v111 > 0 then
		for v112 = 1, #v111 do
			if p110.activeGamepad == nil then
				p110.activeGamepad = v111[v112]
			else
				if v111[v112].Value >= p110.activeGamepad.Value then
					continue
				end
				p110.activeGamepad = v111[v112]
			end
		end
	end
	if p110.activeGamepad == nil then
		p110.activeGamepad = Enum.UserInputType.Gamepad1
	end
end
function v_u_30.DisconnectInputEvents(p113) -- name: DisconnectInputEvents
	if p113.inputBeganConn then
		p113.inputBeganConn:Disconnect()
		p113.inputBeganConn = nil
	end
	if p113.inputChangedConn then
		p113.inputChangedConn:Disconnect()
		p113.inputChangedConn = nil
	end
	if p113.inputEndedConn then
		p113.inputEndedConn:Disconnect()
		p113.inputEndedConn = nil
	end
end
function v_u_30.UnbindContextActions(p114) -- name: UnbindContextActions
	-- upvalues: (copy) v_u_26
	for v115 = 1, #p114.boundContextActions do
		v_u_26:UnbindAction(p114.boundContextActions[v115])
	end
	p114.boundContextActions = {}
end
function v_u_30.Cleanup(p116) -- name: Cleanup
	-- upvalues: (copy) v_u_23
	if p116.pointerActionConn then
		p116.pointerActionConn:Disconnect()
		p116.pointerActionConn = nil
	end
	if p116.menuOpenedConn then
		p116.menuOpenedConn:Disconnect()
		p116.menuOpenedConn = nil
	end
	if p116.mouseLockToggleConn then
		p116.mouseLockToggleConn:Disconnect()
		p116.mouseLockToggleConn = nil
	end
	if p116.gamepadConnectedConn then
		p116.gamepadConnectedConn:Disconnect()
		p116.gamepadConnectedConn = nil
	end
	if p116.gamepadDisconnectedConn then
		p116.gamepadDisconnectedConn:Disconnect()
		p116.gamepadDisconnectedConn = nil
	end
	if p116.subjectStateChangedConn then
		p116.subjectStateChangedConn:Disconnect()
		p116.subjectStateChangedConn = nil
	end
	if p116.viewportSizeChangedConn then
		p116.viewportSizeChangedConn:Disconnect()
		p116.viewportSizeChangedConn = nil
	end
	if p116.touchActivateConn then
		p116.touchActivateConn:Disconnect()
		p116.touchActivateConn = nil
	end
	p116.turningLeft = false
	p116.turningRight = false
	p116.lastCameraTransform = nil
	p116.lastSubjectCFrame = nil
	p116.userPanningTheCamera = false
	p116.rotateInput = Vector2.new()
	p116.gamepadPanningCamera = Vector2.new(0, 0)
	p116.startPos = nil
	p116.lastPos = nil
	p116.panBeginLook = nil
	p116.isRightMouseDown = false
	p116.isMiddleMouseDown = false
	p116.fingerTouches = {}
	p116.dynamicTouchInput = nil
	p116.numUnsunkTouches = 0
	p116.startingDiff = nil
	p116.pinchBeginZoom = nil
	if v_u_23.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
		v_u_23.MouseBehavior = Enum.MouseBehavior.Default
	end
end
function v_u_30.ResetInputStates(p117) -- name: ResetInputStates
	-- upvalues: (copy) v_u_23
	p117.isRightMouseDown = false
	p117.isMiddleMouseDown = false
	p117:OnMousePanButtonReleased()
	if v_u_23.TouchEnabled then
		for v118 in pairs(p117.fingerTouches) do
			p117.fingerTouches[v118] = nil
		end
		p117.dynamicTouchInput = nil
		p117.panBeginLook = nil
		p117.startPos = nil
		p117.lastPos = nil
		p117.userPanningTheCamera = false
		p117.startingDiff = nil
		p117.pinchBeginZoom = nil
		p117.numUnsunkTouches = 0
	end
end
function v_u_30.GetGamepadPan(p119, _, p120, p121) -- name: GetGamepadPan
	-- upvalues: (copy) v_u_4
	if p121.UserInputType ~= p119.activeGamepad or p121.KeyCode ~= Enum.KeyCode.Thumbstick2 then
		return Enum.ContextActionResult.Pass
	end
	if p120 ~= Enum.UserInputState.Cancel then
		if Vector2.new(p121.Position.X, -p121.Position.Y).magnitude > 0.2 then
			p119.gamepadPanningCamera = Vector2.new(p121.Position.X, -p121.Position.Y)
		else
			p119.gamepadPanningCamera = v_u_4
		end
		return Enum.ContextActionResult.Sink
	end
	p119.gamepadPanningCamera = v_u_4
end
function v_u_30.DoKeyboardPanTurn(p122, _, p123, p124) -- name: DoKeyboardPanTurn
	-- upvalues: (copy) v_u_27
	if p122.hasGameLoaded or not v_u_27.VREnabled then
		if p123 == Enum.UserInputState.Cancel then
			p122.turningLeft = false
			p122.turningRight = false
			return Enum.ContextActionResult.Sink
		else
			if p122.panBeginLook ~= nil or not p122.keyPanEnabled then
				return Enum.ContextActionResult.Pass
			end
			if p124.KeyCode == Enum.KeyCode.Left then
				p122.turningLeft = p123 == Enum.UserInputState.Begin
			elseif p124.KeyCode == Enum.KeyCode.Right then
				p122.turningRight = p123 == Enum.UserInputState.Begin
			end
			return Enum.ContextActionResult.Sink
		end
	else
		return Enum.ContextActionResult.Pass
	end
end
function v_u_30.DoPanRotateCamera(p125, p126) -- name: DoPanRotateCamera
	-- upvalues: (copy) v_u_17
	local v127 = v_u_17.RotateVectorByAngleAndRound(p125:GetCameraLookVector() * Vector3.new(1, 0, 1), p126, 0.7853981633974483)
	if v127 ~= 0 then
		p125.rotateInput = p125.rotateInput + Vector2.new(v127, 0)
		p125.lastUserPanCamera = tick()
		p125.lastCameraTransform = nil
	end
end
function v_u_30.DoGamepadZoom(p128, _, p129, p130) -- name: DoGamepadZoom
	if p130.UserInputType ~= p128.activeGamepad then
		return Enum.ContextActionResult.Pass
	end
	if p130.KeyCode == Enum.KeyCode.ButtonR3 then
		if p129 == Enum.UserInputState.Begin and p128.distanceChangeEnabled then
			local v131 = p128:GetCameraToSubjectDistance()
			if v131 > 15 then
				p128:SetCameraToSubjectDistance(10)
			elseif v131 > 5 then
				p128:SetCameraToSubjectDistance(0)
			else
				p128:SetCameraToSubjectDistance(20)
			end
		end
	elseif p130.KeyCode == Enum.KeyCode.DPadLeft then
		p128.dpadLeftDown = p129 == Enum.UserInputState.Begin
	elseif p130.KeyCode == Enum.KeyCode.DPadRight then
		p128.dpadRightDown = p129 == Enum.UserInputState.Begin
	end
	if p128.dpadLeftDown then
		p128.currentZoomSpeed = 1.04
	elseif p128.dpadRightDown then
		p128.currentZoomSpeed = 0.96
	else
		p128.currentZoomSpeed = 1
	end
	return Enum.ContextActionResult.Sink
end
function v_u_30.DoKeyboardZoom(p132, _, p133, p134) -- name: DoKeyboardZoom
	-- upvalues: (copy) v_u_27, (copy) v_u_29
	if not p132.hasGameLoaded and v_u_27.VREnabled then
		return Enum.ContextActionResult.Pass
	end
	if p133 ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	if not p132.distanceChangeEnabled or v_u_29.CameraMode == Enum.CameraMode.LockFirstPerson then
		return Enum.ContextActionResult.Pass
	end
	if p134.KeyCode == Enum.KeyCode.I then
		p132:SetCameraToSubjectDistance(p132.currentSubjectDistance - 5)
	elseif p134.KeyCode == Enum.KeyCode.O then
		p132:SetCameraToSubjectDistance(p132.currentSubjectDistance + 5)
	end
	return Enum.ContextActionResult.Sink
end
function v_u_30.BindAction(p135, p136, p137, p138, ...) -- name: BindAction
	-- upvalues: (copy) v_u_26, (copy) v_u_1
	local v139 = p135.boundContextActions
	table.insert(v139, p136)
	v_u_26:BindActionAtPriority(p136, p137, p138, v_u_1, ...)
end
function v_u_30.BindGamepadInputActions(p_u_140) -- name: BindGamepadInputActions
	p_u_140:BindAction("BaseCameraGamepadPan", function(p141, p142, p143)
		-- upvalues: (copy) p_u_140
		return p_u_140:GetGamepadPan(p141, p142, p143)
	end, false, Enum.KeyCode.Thumbstick2)
	p_u_140:BindAction("BaseCameraGamepadZoom", function(p144, p145, p146)
		-- upvalues: (copy) p_u_140
		return p_u_140:DoGamepadZoom(p144, p145, p146)
	end, false, Enum.KeyCode.DPadLeft, Enum.KeyCode.DPadRight, Enum.KeyCode.ButtonR3)
end
function v_u_30.BindKeyboardInputActions(p_u_147) -- name: BindKeyboardInputActions
	p_u_147:BindAction("BaseCameraKeyboardPanArrowKeys", function(p148, p149, p150)
		-- upvalues: (copy) p_u_147
		return p_u_147:DoKeyboardPanTurn(p148, p149, p150)
	end, false, Enum.KeyCode.Left, Enum.KeyCode.Right)
	p_u_147:BindAction("BaseCameraKeyboardZoom", function(p151, p152, p153)
		-- upvalues: (copy) p_u_147
		return p_u_147:DoKeyboardZoom(p151, p152, p153)
	end, false, Enum.KeyCode.I, Enum.KeyCode.O)
end
local function v_u_158(p154) -- name: isInDynamicThumbstickArea
	-- upvalues: (copy) v_u_29
	local v155 = v_u_29:FindFirstChildOfClass("PlayerGui")
	if v155 then
		v155 = v155:FindFirstChild("TouchGui")
	end
	if v155 then
		v155 = v155:FindFirstChild("TouchControlFrame")
	end
	if v155 then
		v155 = v155:FindFirstChild("DynamicThumbstickFrame")
	end
	if not v155 then
		return false
	end
	local v156 = v155.AbsolutePosition
	local v157 = v156 + v155.AbsoluteSize
	return p154.Position.X >= v156.X and (p154.Position.Y >= v156.Y and (p154.Position.X <= v157.X and p154.Position.Y <= v157.Y))
end
function v_u_30.AdjustTouchSensitivity(_, p159, p160) -- name: AdjustTouchSensitivity
	local v161 = game.Workspace.CurrentCamera
	if v161 then
		v161 = game.Workspace.CurrentCamera.CFrame
	end
	if not v161 then
		return p160
	end
	local v162 = v161:ToEulerAnglesYXZ()
	local v163 = 2.1
	if v162 > 0.5235987755982988 and p159.Y < 0 then
		v163 = 2.1 - (1 - (1 - (v162 - 0.5235987755982988) / 0.8726646259971648) ^ 3) * 1.6
	elseif v162 < -0.2617993877991494 and p159.Y > 0 then
		v163 = 2.1 - (1 - (1 - (v162 - -0.2617993877991494) / -1.1344640137963142) ^ 3) * 1.6
	end
	return Vector2.new(p160.X, p160.Y * v163)
end
function v_u_30.OnTouchBegan(p164, p165, p166) -- name: OnTouchBegan
	-- upvalues: (copy) v_u_158
	local v167 = p164.isDynamicThumbstickEnabled
	if v167 then
		v167 = not p166
	end
	if v167 then
		if p164.dynamicTouchInput == nil and v_u_158(p165) then
			p164.dynamicTouchInput = p165
			return
		end
		p164.fingerTouches[p165] = p166
		p164.inputStartPositions[p165] = p165.Position
		p164.inputStartTimes[p165] = tick()
		p164.numUnsunkTouches = p164.numUnsunkTouches + 1
	end
end
function v_u_30.OnTouchChanged(p168, p169, p170) -- name: OnTouchChanged
	-- upvalues: (copy) v_u_28, (copy) v_u_5
	if p168.fingerTouches[p169] == nil then
		if p168.isDynamicThumbstickEnabled then
			return
		end
		p168.fingerTouches[p169] = p170
		if not p170 then
			p168.numUnsunkTouches = p168.numUnsunkTouches + 1
		end
	end
	if p168.numUnsunkTouches == 1 then
		if p168.fingerTouches[p169] == false then
			p168.panBeginLook = p168.panBeginLook or p168:GetCameraLookVector()
			p168.startPos = p168.startPos or p169.Position
			p168.lastPos = p168.lastPos or p168.startPos
			p168.userPanningTheCamera = true
			local v171 = p169.Position - p168.lastPos
			local v172 = Vector2.new(v171.X, v171.Y * v_u_28:GetCameraYInvertValue())
			if p168.panEnabled then
				local v173 = v_u_5
				p168:AdjustTouchSensitivity(v172, v_u_5)
				local v174 = p168:InputTranslationToCameraAngleChange(v172, v173)
				p168.rotateInput = p168.rotateInput + v174
			end
			p168.lastPos = p169.Position
		end
	else
		p168.panBeginLook = nil
		p168.startPos = nil
		p168.lastPos = nil
		p168.userPanningTheCamera = false
	end
	if p168.numUnsunkTouches == 2 then
		local v175 = {}
		for v176, v177 in pairs(p168.fingerTouches) do
			if v177 then
				continue
			end
			table.insert(v175, v176)
		end
		if #v175 == 2 then
			local v178 = (v175[1].Position - v175[2].Position).magnitude
			if not (p168.startingDiff and p168.pinchBeginZoom) then
				p168.startingDiff = v178
				p168.pinchBeginZoom = p168:GetCameraToSubjectDistance()
				return
			end
			local v179 = p168.startingDiff
			local v180 = v178 / math.max(0.01, v179)
			local v181 = math.clamp(v180, 0.1, 10)
			if p168.distanceChangeEnabled then
				p168:SetCameraToSubjectDistance(p168.pinchBeginZoom / v181)
				return
			end
		end
	else
		p168.startingDiff = nil
		p168.pinchBeginZoom = nil
	end
end
function v_u_30.OnTouchEnded(p182, p183, _) -- name: OnTouchEnded
	if p183 == p182.dynamicTouchInput then
		p182.dynamicTouchInput = nil
	else
		if p182.fingerTouches[p183] == false then
			if p182.numUnsunkTouches == 1 then
				p182.panBeginLook = nil
				p182.startPos = nil
				p182.lastPos = nil
				p182.userPanningTheCamera = false
			elseif p182.numUnsunkTouches == 2 then
				p182.startingDiff = nil
				p182.pinchBeginZoom = nil
			end
		end
		if p182.fingerTouches[p183] ~= nil and p182.fingerTouches[p183] == false then
			p182.numUnsunkTouches = p182.numUnsunkTouches - 1
		end
		p182.fingerTouches[p183] = nil
		p182.inputStartPositions[p183] = nil
		p182.inputStartTimes[p183] = nil
	end
end
function v_u_30.OnMouse2Down(p184, p185, p186) -- name: OnMouse2Down
	if not p186 then
		p184.isRightMouseDown = true
		p184:OnMousePanButtonPressed(p185, p186)
	end
end
function v_u_30.OnMouse2Up(p187, p188, p189) -- name: OnMouse2Up
	p187.isRightMouseDown = false
	p187:OnMousePanButtonReleased(p188, p189)
end
function v_u_30.OnMouse3Down(p190, p191, p192) -- name: OnMouse3Down
	if not p192 then
		p190.isMiddleMouseDown = true
		p190:OnMousePanButtonPressed(p191, p192)
	end
end
function v_u_30.OnMouse3Up(p193, p194, p195) -- name: OnMouse3Up
	p193.isMiddleMouseDown = false
	p193:OnMousePanButtonReleased(p194, p195)
end
function v_u_30.OnMouseMoved(p196, p197, _) -- name: OnMouseMoved
	-- upvalues: (copy) v_u_27, (copy) v_u_28, (ref) v_u_10, (copy) v_u_20, (copy) v_u_6
	if p196.hasGameLoaded or not v_u_27.VREnabled then
		local v198 = p197.Delta
		local v199 = Vector2.new(v198.X, v198.Y * v_u_28:GetCameraYInvertValue())
		local v200 = v_u_10
		if v200 then
			v200 = v_u_20.getPanning()
		end
		local v201 = p196.startPos and p196.lastPos
		if v201 then
			v201 = p196.panBeginLook
		end
		local v202 = v201 or p196.inFirstPerson or (p196.inMouseLockedMode or v200)
		if p196.panEnabled and v202 then
			local v203 = p196:InputTranslationToCameraAngleChange(v199, v_u_6)
			p196.rotateInput = p196.rotateInput + v203
		end
		if p196.startPos and (p196.lastPos and p196.panBeginLook) then
			p196.lastPos = p196.lastPos + p197.Delta
		end
	end
end
function v_u_30.OnMousePanButtonPressed(p204, p205, p206) -- name: OnMousePanButtonPressed
	-- upvalues: (ref) v_u_10
	if not p206 then
		if not v_u_10 then
			p204:UpdateMouseBehavior()
		end
		p204.panBeginLook = p204.panBeginLook or p204:GetCameraLookVector()
		p204.startPos = p204.startPos or p205.Position
		p204.lastPos = p204.lastPos or p204.startPos
		p204.userPanningTheCamera = true
	end
end
function v_u_30.OnMousePanButtonReleased(p207, _, _) -- name: OnMousePanButtonReleased
	-- upvalues: (ref) v_u_10
	if not v_u_10 then
		p207:UpdateMouseBehavior()
	end
	if not (p207.isRightMouseDown or p207.isMiddleMouseDown) then
		p207.panBeginLook = nil
		p207.startPos = nil
		p207.lastPos = nil
		p207.userPanningTheCamera = false
	end
end
function v_u_30.UpdateMouseBehavior(p208) -- name: UpdateMouseBehavior
	-- upvalues: (ref) v_u_10, (copy) v_u_21, (copy) v_u_20, (copy) v_u_19, (copy) v_u_28, (copy) v_u_23
	if v_u_10 and p208.isCameraToggle then
		v_u_21.setCameraModeToastEnabled(true)
		v_u_20.enableCameraToggleInput()
		v_u_19(p208.inFirstPerson)
		return
	else
		if v_u_10 then
			v_u_21.setCameraModeToastEnabled(false)
			v_u_20.disableCameraToggleInput()
		end
		if p208.inFirstPerson or p208.inMouseLockedMode then
			v_u_28.RotationType = Enum.RotationType.CameraRelative
			v_u_23.MouseBehavior = Enum.MouseBehavior.LockCenter
			return
		else
			v_u_28.RotationType = Enum.RotationType.MovementRelative
			if p208.isRightMouseDown or p208.isMiddleMouseDown then
				v_u_23.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
			else
				v_u_23.MouseBehavior = Enum.MouseBehavior.Default
			end
		end
	end
end
function v_u_30.UpdateForDistancePropertyChange(p209) -- name: UpdateForDistancePropertyChange
	p209:SetCameraToSubjectDistance(p209.currentSubjectDistance)
end
function v_u_30.SetCameraToSubjectDistance(p210, p211) -- name: SetCameraToSubjectDistance
	-- upvalues: (copy) v_u_29, (copy) v_u_18
	local v212 = p210.currentSubjectDistance
	if v_u_29.CameraMode == Enum.CameraMode.LockFirstPerson then
		p210.currentSubjectDistance = 0.5
		if not p210.inFirstPerson then
			p210:EnterFirstPerson()
		end
	else
		local v213 = v_u_29.CameraMinZoomDistance
		local v214 = v_u_29.CameraMaxZoomDistance
		local v215 = math.clamp(p211, v213, v214)
		if v215 < 1 then
			p210.currentSubjectDistance = 0.5
			if not p210.inFirstPerson then
				p210:EnterFirstPerson()
			end
		else
			p210.currentSubjectDistance = v215
			if p210.inFirstPerson then
				p210:LeaveFirstPerson()
			end
		end
	end
	local v216 = v_u_18.SetZoomParameters
	local v217 = p210.currentSubjectDistance
	local v218 = p211 - v212
	v216(v217, (math.sign(v218)))
	return p210.currentSubjectDistance
end
function v_u_30.SetCameraType(p219, p220) -- name: SetCameraType
	p219.cameraType = p220
end
function v_u_30.GetCameraType(p221) -- name: GetCameraType
	return p221.cameraType
end
function v_u_30.SetCameraMovementMode(p222, p223) -- name: SetCameraMovementMode
	p222.cameraMovementMode = p223
end
function v_u_30.GetCameraMovementMode(p224) -- name: GetCameraMovementMode
	return p224.cameraMovementMode
end
function v_u_30.SetIsMouseLocked(p225, p226) -- name: SetIsMouseLocked
	-- upvalues: (ref) v_u_10
	p225.inMouseLockedMode = p226
	if not v_u_10 then
		p225:UpdateMouseBehavior()
	end
end
function v_u_30.GetIsMouseLocked(p227) -- name: GetIsMouseLocked
	return p227.inMouseLockedMode
end
function v_u_30.SetMouseLockOffset(p228, p229) -- name: SetMouseLockOffset
	p228.mouseLockOffset = p229
end
function v_u_30.GetMouseLockOffset(p230) -- name: GetMouseLockOffset
	return p230.mouseLockOffset
end
function v_u_30.InFirstPerson(p231) -- name: InFirstPerson
	return p231.inFirstPerson
end
function v_u_30.EnterFirstPerson(_) -- name: EnterFirstPerson end
function v_u_30.LeaveFirstPerson(_) -- name: LeaveFirstPerson end
function v_u_30.GetCameraToSubjectDistance(p232) -- name: GetCameraToSubjectDistance
	return p232.currentSubjectDistance
end
function v_u_30.GetMeasuredDistanceToFocus(_) -- name: GetMeasuredDistanceToFocus
	local v233 = game.Workspace.CurrentCamera
	if v233 then
		return (v233.CoordinateFrame.p - v233.Focus.p).magnitude
	else
		return nil
	end
end
function v_u_30.GetCameraLookVector(_) -- name: GetCameraLookVector
	return game.Workspace.CurrentCamera and game.Workspace.CurrentCamera.CFrame.lookVector or Vector3.new(0, 0, 1)
end
function v_u_30.CalculateNewLookCFrame(p234, p235) -- name: CalculateNewLookCFrame
	local v236 = p235 or p234:GetCameraLookVector()
	local v237 = v236.y
	local v238 = math.asin(v237)
	local v239 = p234.rotateInput.y
	local v240 = v238 + -1.3962634015954636
	local v241 = v238 + 1.3962634015954636
	local v242 = math.clamp(v239, v240, v241)
	local v243 = Vector2.new(p234.rotateInput.x, v242)
	local v244 = CFrame.new(Vector3.new(0, 0, 0), v236)
	return CFrame.Angles(0, -v243.x, 0) * v244 * CFrame.Angles(-v243.y, 0, 0)
end
function v_u_30.CalculateNewLookVector(p245, p246) -- name: CalculateNewLookVector
	return p245:CalculateNewLookCFrame(p246).lookVector
end
function v_u_30.CalculateNewLookVectorVR(p247) -- name: CalculateNewLookVectorVR
	local v248 = ((p247:GetSubjectPosition() - game.Workspace.CurrentCamera.CFrame.p) * Vector3.new(1, 0, 1)).unit
	local v249 = Vector2.new(p247.rotateInput.x, 0)
	local v250 = CFrame.new(Vector3.new(0, 0, 0), v248)
	return ((CFrame.Angles(0, -v249.x, 0) * v250 * CFrame.Angles(-v249.y, 0, 0)).lookVector * Vector3.new(1, 0, 1)).unit
end
function v_u_30.GetHumanoid(p251) -- name: GetHumanoid
	-- upvalues: (copy) v_u_29
	local v252 = v_u_29
	if v252 then
		v252 = v_u_29.Character
	end
	if not v252 then
		return nil
	end
	local v253 = p251.humanoidCache[v_u_29]
	if v253 and v253.Parent == v252 then
		return v253
	end
	p251.humanoidCache[v_u_29] = nil
	local v254 = v252:FindFirstChildOfClass("Humanoid")
	if v254 then
		p251.humanoidCache[v_u_29] = v254
	end
	return v254
end
function v_u_30.GetHumanoidPartToFollow(_, p255, p256) -- name: GetHumanoidPartToFollow
	if p256 == Enum.HumanoidStateType.Dead then
		local v257 = p255.Parent
		if v257 then
			return v257:FindFirstChild("Head") or p255.Torso
		else
			return p255.Torso
		end
	else
		return p255.Torso
	end
end
function v_u_30.UpdateGamepad(p258) -- name: UpdateGamepad
	-- upvalues: (copy) v_u_27, (copy) v_u_17, (copy) v_u_4, (copy) v_u_28
	local v259 = p258.gamepadPanningCamera
	if not v259 or not p258.hasGameLoaded and v_u_27.VREnabled then
		return v_u_4
	end
	local v260 = v_u_17.GamepadLinearToCurve(v259)
	local v261 = tick()
	if v260.X == 0 and v260.Y == 0 then
		if v260 == v_u_4 then
			p258.lastThumbstickRotate = nil
			if p258.lastThumbstickPos == v_u_4 then
				p258.currentSpeed = 0
			end
		end
	else
		p258.userPanningTheCamera = true
	end
	local v262
	if p258.lastThumbstickRotate then
		if v_u_27.VREnabled then
			p258.currentSpeed = p258.vrMaxSpeed
		else
			local v263 = (v261 - p258.lastThumbstickRotate) * 10
			p258.currentSpeed = p258.currentSpeed + p258.maxSpeed * (v263 * v263 / p258.numOfSeconds)
			if p258.currentSpeed > p258.maxSpeed then
				p258.currentSpeed = p258.maxSpeed
			end
			if p258.lastVelocity then
				local v264 = ((v260 - p258.lastThumbstickPos) / (v261 - p258.lastThumbstickRotate) - p258.lastVelocity).magnitude
				if v264 > 12 then
					p258.currentSpeed = p258.currentSpeed * (20 / v264)
					if p258.currentSpeed > p258.maxSpeed then
						p258.currentSpeed = p258.maxSpeed
					end
				end
			end
		end
		v262 = v_u_28.GamepadCameraSensitivity * p258.currentSpeed
		p258.lastVelocity = (v260 - p258.lastThumbstickPos) / (v261 - p258.lastThumbstickRotate)
	else
		v262 = 0
	end
	p258.lastThumbstickPos = v260
	p258.lastThumbstickRotate = v261
	return Vector2.new(v260.X * v262, v260.Y * v262 * p258.ySensitivity * v_u_28:GetCameraYInvertValue())
end
function v_u_30.ApplyVRTransform(p265) -- name: ApplyVRTransform
	-- upvalues: (copy) v_u_27
	if v_u_27.VREnabled then
		local v266 = p265.humanoidRootPart
		if v266 then
			v266 = p265.humanoidRootPart:FindFirstChild("RootJoint")
		end
		if v266 then
			local v267 = game.Workspace.CurrentCamera.CameraSubject
			if v267 then
				v267 = v267:IsA("VehicleSeat")
			end
			if p265.inFirstPerson and not v267 then
				local v268 = v_u_27:GetUserCFrame(Enum.UserCFrame.Head)
				local v269 = v268 - v268.p
				v266.C0 = CFrame.new(v269:vectorToObjectSpace(v268.p)) * CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0)
			else
				v266.C0 = CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0)
			end
		else
			return
		end
	else
		return
	end
end
function v_u_30.IsInFirstPerson(p270) -- name: IsInFirstPerson
	return p270.inFirstPerson
end
function v_u_30.ShouldUseVRRotation(p271) -- name: ShouldUseVRRotation
	-- upvalues: (copy) v_u_27, (copy) v_u_24
	if not v_u_27.VREnabled then
		return false
	end
	if not p271.VRRotationIntensityAvailable and tick() - p271.lastVRRotationIntensityCheckTime < 1 then
		return false
	end
	local function v272()
		-- upvalues: (ref) v_u_24
		return v_u_24:GetCore("VRRotationIntensity")
	end
	local v273, v274 = pcall(v272)
	local v275
	if v273 then
		v275 = v274 ~= nil
	else
		v275 = v273
	end
	p271.VRRotationIntensityAvailable = v275
	p271.lastVRRotationIntensityCheckTime = tick()
	if v273 then
		if v274 == nil then
			v273 = false
		else
			v273 = v274 ~= "Smooth"
		end
	end
	p271.shouldUseVRRotation = v273
	return p271.shouldUseVRRotation
end
function v_u_30.GetVRRotationInput(p276) -- name: GetVRRotationInput
	-- upvalues: (copy) v_u_4, (copy) v_u_24
	local v277 = v_u_4
	local function v278()
		-- upvalues: (ref) v_u_24
		return v_u_24:GetCore("VRRotationIntensity")
	end
	local v279, v280 = pcall(v278)
	if v279 then
		local v281 = p276.GamepadPanningCamera or v_u_4
		local v282 = tick() - p276.lastVRRotationTime >= p276:GetRepeatDelayValue(v280)
		local v283 = v281.x
		if math.abs(v283) >= p276:GetActivateValue() then
			if v282 or not p276.vrRotateKeyCooldown[Enum.KeyCode.Thumbstick2] then
				local v284 = v281.x < 0 and -1 or 1
				v277 = v277 + p276:GetRotateAmountValue(v280) * v284
				p276.vrRotateKeyCooldown[Enum.KeyCode.Thumbstick2] = true
			end
		else
			local v285 = v281.x
			if math.abs(v285) < p276:GetActivateValue() - 0.1 then
				p276.vrRotateKeyCooldown[Enum.KeyCode.Thumbstick2] = nil
			end
		end
		if p276.turningLeft then
			if v282 or not p276.vrRotateKeyCooldown[Enum.KeyCode.Left] then
				v277 = v277 - p276:GetRotateAmountValue(v280)
				p276.vrRotateKeyCooldown[Enum.KeyCode.Left] = true
			end
		else
			p276.vrRotateKeyCooldown[Enum.KeyCode.Left] = nil
		end
		if p276.turningRight then
			if v282 or not p276.vrRotateKeyCooldown[Enum.KeyCode.Right] then
				v277 = v277 + p276:GetRotateAmountValue(v280)
				p276.vrRotateKeyCooldown[Enum.KeyCode.Right] = true
			end
		else
			p276.vrRotateKeyCooldown[Enum.KeyCode.Right] = nil
		end
		if v277 ~= v_u_4 then
			p276.lastVRRotationTime = tick()
		end
		return v277
	end
end
function v_u_30.CancelCameraFreeze(p286, p287) -- name: CancelCameraFreeze
	if not p287 then
		local v288 = p286.cameraTranslationConstraints.x
		local v289 = p286.cameraTranslationConstraints.z
		p286.cameraTranslationConstraints = Vector3.new(v288, 1, v289)
	end
	if p286.cameraFrozen then
		p286.trackingHumanoid = nil
		p286.cameraFrozen = false
	end
end
function v_u_30.StartCameraFreeze(p290, p291, p292) -- name: StartCameraFreeze
	if not p290.cameraFrozen then
		p290.humanoidJumpOrigin = p291
		p290.trackingHumanoid = p292
		local v293 = p290.cameraTranslationConstraints.x
		local v294 = p290.cameraTranslationConstraints.z
		p290.cameraTranslationConstraints = Vector3.new(v293, 0, v294)
		p290.cameraFrozen = true
	end
end
function v_u_30.OnNewCameraSubject(p_u_295) -- name: OnNewCameraSubject
	-- upvalues: (copy) v_u_27
	if p_u_295.subjectStateChangedConn then
		p_u_295.subjectStateChangedConn:Disconnect()
		p_u_295.subjectStateChangedConn = nil
	end
	local v_u_296 = workspace.CurrentCamera
	if v_u_296 then
		v_u_296 = workspace.CurrentCamera.CameraSubject
	end
	if p_u_295.trackingHumanoid ~= v_u_296 then
		p_u_295:CancelCameraFreeze()
	end
	if v_u_296 and v_u_296:IsA("Humanoid") then
		p_u_295.subjectStateChangedConn = v_u_296.StateChanged:Connect(function(_, p297)
			-- upvalues: (ref) v_u_27, (copy) p_u_295, (copy) v_u_296
			if v_u_27.VREnabled and (p297 == Enum.HumanoidStateType.Jumping and not p_u_295.inFirstPerson) then
				p_u_295:StartCameraFreeze(p_u_295:GetSubjectPosition(), v_u_296)
			elseif p297 ~= Enum.HumanoidStateType.Jumping and p297 ~= Enum.HumanoidStateType.Freefall then
				p_u_295:CancelCameraFreeze(true)
			end
		end)
	end
end
function v_u_30.GetVRFocus(p298, p299, p300) -- name: GetVRFocus
	local v301 = p298.LastCameraFocus or p299
	if not p298.cameraFrozen then
		local v302 = p298.cameraTranslationConstraints.x
		local v303 = p298.cameraTranslationConstraints.y + 0.42 * p300
		local v304 = math.min(1, v303)
		local v305 = p298.cameraTranslationConstraints.z
		p298.cameraTranslationConstraints = Vector3.new(v302, v304, v305)
	end
	local v306
	if p298.cameraFrozen and (p298.humanoidJumpOrigin and p298.humanoidJumpOrigin.y > v301.y) then
		local v307 = CFrame.new
		local v308 = p299.x
		local v309 = p298.humanoidJumpOrigin.y
		local v310 = v301.y + 5 * p300
		local v311 = math.min(v309, v310)
		local v312 = p299.z
		v306 = v307((Vector3.new(v308, v311, v312)))
	else
		local v313 = CFrame.new
		local v314 = p299.x
		local v315 = v301.y
		local v316 = p299.z
		v306 = v313(Vector3.new(v314, v315, v316):lerp(p299, p298.cameraTranslationConstraints.y))
	end
	if p298.cameraFrozen then
		if p298.inFirstPerson then
			p298:CancelCameraFreeze()
		end
		if p298.humanoidJumpOrigin and p299.y < p298.humanoidJumpOrigin.y - 0.5 then
			p298:CancelCameraFreeze()
		end
	end
	return v306
end
function v_u_30.GetRotateAmountValue(_, p317) -- name: GetRotateAmountValue
	-- upvalues: (copy) v_u_24, (copy) v_u_2, (copy) v_u_3, (copy) v_u_4
	local v318 = p317 or v_u_24:GetCore("VRRotationIntensity")
	if v318 then
		if v318 == "Low" then
			return v_u_2
		end
		if v318 == "High" then
			return v_u_3
		end
	end
	return v_u_4
end
function v_u_30.GetRepeatDelayValue(_, p319) -- name: GetRepeatDelayValue
	-- upvalues: (copy) v_u_24
	local v320 = p319 or v_u_24:GetCore("VRRotationIntensity")
	if v320 then
		if v320 == "Low" then
			return 0.1
		end
		if v320 == "High" then
			return 0.4
		end
	end
	return 0
end
function v_u_30.Update(_, _) -- name: Update
	error("BaseCamera:Update() This is a virtual function that should never be getting called.", 2)
end
return v_u_30