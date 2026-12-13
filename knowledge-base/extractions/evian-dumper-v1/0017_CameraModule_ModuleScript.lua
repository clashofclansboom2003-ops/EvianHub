-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.CameraModule
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = {}
v_u_1.__index = v_u_1
local v2, v3 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserCameraToggle")
end)
local v_u_4 = v2 and v3
local v_u_5 = {
	"CameraMinZoomDistance",
	"CameraMaxZoomDistance",
	"CameraMode",
	"DevCameraOcclusionMode",
	"DevComputerCameraMode",
	"DevTouchCameraMode",
	"DevComputerMovementMode",
	"DevTouchMovementMode",
	"DevEnableMouseLock"
}
local v_u_6 = {
	"ComputerCameraMovementMode",
	"ComputerMovementMode",
	"ControlMode",
	"GamepadCameraSensitivity",
	"MouseSensitivity",
	"RotationType",
	"TouchCameraMovementMode",
	"TouchMovementMode"
}
local v_u_7 = game:GetService("Players")
local v_u_8 = game:GetService("RunService")
local v_u_9 = game:GetService("UserInputService")
local v_u_10 = UserSettings():GetService("UserGameSettings")
local v_u_11 = require(script:WaitForChild("CameraUtils"))
local v_u_12 = require(script:WaitForChild("ClassicCamera"))
local v_u_13 = require(script:WaitForChild("OrbitalCamera"))
local v_u_14 = require(script:WaitForChild("LegacyCamera"))
local v_u_15 = require(script:WaitForChild("Invisicam"))
local v_u_16 = require(script:WaitForChild("Poppercam"))
local v_u_17 = require(script:WaitForChild("TransparencyController"))
local v_u_18 = require(script:WaitForChild("MouseLockController"))
local v_u_19 = {}
local v_u_20 = {}
local v21 = v_u_7.LocalPlayer:WaitForChild("PlayerScripts")
v21:RegisterTouchCameraMovementMode(Enum.TouchCameraMovementMode.Default)
v21:RegisterTouchCameraMovementMode(Enum.TouchCameraMovementMode.Follow)
v21:RegisterTouchCameraMovementMode(Enum.TouchCameraMovementMode.Classic)
v21:RegisterComputerCameraMovementMode(Enum.ComputerCameraMovementMode.Default)
v21:RegisterComputerCameraMovementMode(Enum.ComputerCameraMovementMode.Follow)
v21:RegisterComputerCameraMovementMode(Enum.ComputerCameraMovementMode.Classic)
if v_u_4 then
	v21:RegisterComputerCameraMovementMode(Enum.ComputerCameraMovementMode.CameraToggle)
end
function v_u_1.new() -- name: new
	-- upvalues: (copy) v_u_1, (copy) v_u_7, (copy) v_u_17, (copy) v_u_9, (copy) v_u_18, (copy) v_u_8, (copy) v_u_5, (copy) v_u_6, (copy) v_u_10
	local v22 = v_u_1
	local v_u_23 = setmetatable({}, v22)
	v_u_23.activeCameraController = nil
	v_u_23.activeOcclusionModule = nil
	v_u_23.activeTransparencyController = nil
	v_u_23.activeMouseLockController = nil
	v_u_23.currentComputerCameraMovementMode = nil
	v_u_23.cameraSubjectChangedConn = nil
	v_u_23.cameraTypeChangedConn = nil
	for _, v24 in pairs(v_u_7:GetPlayers()) do
		v_u_23:OnPlayerAdded(v24)
	end
	v_u_7.PlayerAdded:Connect(function(p25)
		-- upvalues: (copy) v_u_23
		v_u_23:OnPlayerAdded(p25)
	end)
	v_u_23.activeTransparencyController = v_u_17.new()
	v_u_23.activeTransparencyController:Enable(true)
	if not v_u_9.TouchEnabled then
		v_u_23.activeMouseLockController = v_u_18.new()
		local v26 = v_u_23.activeMouseLockController:GetBindableToggleEvent()
		if v26 then
			v26:Connect(function()
				-- upvalues: (copy) v_u_23
				v_u_23:OnMouseLockToggled()
			end)
		end
	end
	v_u_23:ActivateCameraController(v_u_23:GetCameraControlChoice())
	v_u_23:ActivateOcclusionModule(v_u_7.LocalPlayer.DevCameraOcclusionMode)
	v_u_23:OnCurrentCameraChanged()
	v_u_8:BindToRenderStep("cameraRenderUpdate", Enum.RenderPriority.Camera.Value, function(p27)
		-- upvalues: (copy) v_u_23
		v_u_23:Update(p27)
	end)
	for _, v_u_28 in pairs(v_u_5) do
		v_u_7.LocalPlayer:GetPropertyChangedSignal(v_u_28):Connect(function()
			-- upvalues: (copy) v_u_23, (copy) v_u_28
			v_u_23:OnLocalPlayerCameraPropertyChanged(v_u_28)
		end)
	end
	for _, v_u_29 in pairs(v_u_6) do
		v_u_10:GetPropertyChangedSignal(v_u_29):Connect(function()
			-- upvalues: (copy) v_u_23, (copy) v_u_29
			v_u_23:OnUserGameSettingsPropertyChanged(v_u_29)
		end)
	end
	game.Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		-- upvalues: (copy) v_u_23
		v_u_23:OnCurrentCameraChanged()
	end)
	v_u_23.lastInputType = v_u_9:GetLastInputType()
	v_u_9.LastInputTypeChanged:Connect(function(p30)
		-- upvalues: (copy) v_u_23
		v_u_23.lastInputType = p30
	end)
	return v_u_23
end
function v_u_1.GetCameraMovementModeFromSettings(_) -- name: GetCameraMovementModeFromSettings
	-- upvalues: (copy) v_u_7, (copy) v_u_11, (copy) v_u_9, (copy) v_u_10
	if v_u_7.LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
		return v_u_11.ConvertCameraModeEnumToStandard(Enum.ComputerCameraMovementMode.Classic)
	else
		local v31, v32
		if v_u_9.TouchEnabled then
			v31 = v_u_11.ConvertCameraModeEnumToStandard(v_u_7.LocalPlayer.DevTouchCameraMode)
			v32 = v_u_11.ConvertCameraModeEnumToStandard(v_u_10.TouchCameraMovementMode)
		else
			v31 = v_u_11.ConvertCameraModeEnumToStandard(v_u_7.LocalPlayer.DevComputerCameraMode)
			v32 = v_u_11.ConvertCameraModeEnumToStandard(v_u_10.ComputerCameraMovementMode)
		end
		if v31 == Enum.DevComputerCameraMovementMode.UserChoice then
			return v32
		else
			return v31
		end
	end
end
function v_u_1.ActivateOcclusionModule(p33, p34) -- name: ActivateOcclusionModule
	-- upvalues: (copy) v_u_16, (copy) v_u_15, (copy) v_u_20, (copy) v_u_7
	local v35
	if p34 == Enum.DevCameraOcclusionMode.Zoom then
		v35 = v_u_16
	else
		if p34 ~= Enum.DevCameraOcclusionMode.Invisicam then
			warn("CameraScript ActivateOcclusionModule called with unsupported mode")
			return
		end
		v35 = v_u_15
	end
	if p33.activeOcclusionModule and p33.activeOcclusionModule:GetOcclusionMode() == p34 then
		if not p33.activeOcclusionModule:GetEnabled() then
			p33.activeOcclusionModule:Enable(true)
		end
	else
		local v36 = p33.activeOcclusionModule
		p33.activeOcclusionModule = v_u_20[v35]
		if not p33.activeOcclusionModule then
			p33.activeOcclusionModule = v35.new()
			if p33.activeOcclusionModule then
				v_u_20[v35] = p33.activeOcclusionModule
			end
		end
		if p33.activeOcclusionModule then
			if p33.activeOcclusionModule:GetOcclusionMode() ~= p34 then
				warn("CameraScript ActivateOcclusionModule mismatch: ", p33.activeOcclusionModule:GetOcclusionMode(), "~=", p34)
			end
			if v36 then
				if v36 == p33.activeOcclusionModule then
					warn("CameraScript ActivateOcclusionModule failure to detect already running correct module")
				else
					v36:Enable(false)
				end
			end
			if p34 == Enum.DevCameraOcclusionMode.Invisicam then
				if v_u_7.LocalPlayer.Character then
					p33.activeOcclusionModule:CharacterAdded(v_u_7.LocalPlayer.Character, v_u_7.LocalPlayer)
				end
			else
				for _, v37 in pairs(v_u_7:GetPlayers()) do
					if not (v37 and v37.Character) then
						continue
					end
					p33.activeOcclusionModule:CharacterAdded(v37.Character, v37)
				end
				p33.activeOcclusionModule:OnCameraSubjectChanged(game.Workspace.CurrentCamera.CameraSubject)
			end
			p33.activeOcclusionModule:Enable(true)
		end
	end
end
function v_u_1.ActivateCameraController(p38, p39, p40) -- name: ActivateCameraController
	-- upvalues: (copy) v_u_14, (ref) v_u_4, (copy) v_u_12, (copy) v_u_13, (copy) v_u_19
	local v41 = nil
	if p40 ~= nil then
		if p40 == Enum.CameraType.Scriptable then
			if p38.activeCameraController then
				p38.activeCameraController:Enable(false)
				p38.activeCameraController = nil
				return
			end
		elseif p40 == Enum.CameraType.Custom then
			p39 = p38:GetCameraMovementModeFromSettings()
		elseif p40 == Enum.CameraType.Track then
			p39 = Enum.ComputerCameraMovementMode.Classic
		elseif p40 == Enum.CameraType.Follow then
			p39 = Enum.ComputerCameraMovementMode.Follow
		elseif p40 == Enum.CameraType.Orbital then
			p39 = Enum.ComputerCameraMovementMode.Orbital
		elseif p40 == Enum.CameraType.Attach or (p40 == Enum.CameraType.Watch or p40 == Enum.CameraType.Fixed) then
			v41 = v_u_14
		else
			warn("CameraScript encountered an unhandled Camera.CameraType value: ", p40)
		end
	end
	if not v41 then
		if p39 == Enum.ComputerCameraMovementMode.Classic or (p39 == Enum.ComputerCameraMovementMode.Follow or (p39 == Enum.ComputerCameraMovementMode.Default or v_u_4 and p39 == Enum.ComputerCameraMovementMode.CameraToggle)) then
			v41 = v_u_12
		else
			if p39 ~= Enum.ComputerCameraMovementMode.Orbital then
				warn("ActivateCameraController did not select a module.")
				return
			end
			v41 = v_u_13
		end
	end
	local v42
	if v_u_19[v41] then
		v42 = v_u_19[v41]
	else
		v42 = v41.new()
		v_u_19[v41] = v42
	end
	if p38.activeCameraController then
		if p38.activeCameraController == v42 then
			if not p38.activeCameraController:GetEnabled() then
				p38.activeCameraController:Enable(true)
			end
		else
			p38.activeCameraController:Enable(false)
			p38.activeCameraController = v42
			p38.activeCameraController:Enable(true)
		end
	elseif v42 ~= nil then
		p38.activeCameraController = v42
		p38.activeCameraController:Enable(true)
	end
	if p38.activeCameraController then
		if p39 ~= nil then
			p38.activeCameraController:SetCameraMovementMode(p39)
			return
		end
		if p40 ~= nil then
			p38.activeCameraController:SetCameraType(p40)
		end
	end
end
function v_u_1.OnCameraSubjectChanged(p43) -- name: OnCameraSubjectChanged
	if p43.activeTransparencyController then
		p43.activeTransparencyController:SetSubject(game.Workspace.CurrentCamera.CameraSubject)
	end
	if p43.activeOcclusionModule then
		p43.activeOcclusionModule:OnCameraSubjectChanged(game.Workspace.CurrentCamera.CameraSubject)
	end
end
function v_u_1.OnCameraTypeChanged(p44, p45) -- name: OnCameraTypeChanged
	-- upvalues: (copy) v_u_9
	if p45 == Enum.CameraType.Scriptable and v_u_9.MouseBehavior == Enum.MouseBehavior.LockCenter then
		v_u_9.MouseBehavior = Enum.MouseBehavior.Default
	end
	p44:ActivateCameraController(nil, p45)
end
function v_u_1.OnCurrentCameraChanged(p_u_46) -- name: OnCurrentCameraChanged
	local v_u_47 = game.Workspace.CurrentCamera
	if v_u_47 then
		if p_u_46.cameraSubjectChangedConn then
			p_u_46.cameraSubjectChangedConn:Disconnect()
		end
		if p_u_46.cameraTypeChangedConn then
			p_u_46.cameraTypeChangedConn:Disconnect()
		end
		p_u_46.cameraSubjectChangedConn = v_u_47:GetPropertyChangedSignal("CameraSubject"):Connect(function()
			-- upvalues: (copy) p_u_46, (copy) v_u_47
			p_u_46:OnCameraSubjectChanged(v_u_47.CameraSubject)
		end)
		p_u_46.cameraTypeChangedConn = v_u_47:GetPropertyChangedSignal("CameraType"):Connect(function()
			-- upvalues: (copy) p_u_46, (copy) v_u_47
			p_u_46:OnCameraTypeChanged(v_u_47.CameraType)
		end)
		p_u_46:OnCameraSubjectChanged(v_u_47.CameraSubject)
		p_u_46:OnCameraTypeChanged(v_u_47.CameraType)
	end
end
function v_u_1.OnLocalPlayerCameraPropertyChanged(p48, p49) -- name: OnLocalPlayerCameraPropertyChanged
	-- upvalues: (copy) v_u_7, (copy) v_u_11
	if p49 == "CameraMode" then
		if v_u_7.LocalPlayer.CameraMode ~= Enum.CameraMode.LockFirstPerson then
			if v_u_7.LocalPlayer.CameraMode == Enum.CameraMode.Classic then
				local v50 = p48:GetCameraMovementModeFromSettings()
				p48:ActivateCameraController(v_u_11.ConvertCameraModeEnumToStandard(v50))
			else
				warn("Unhandled value for property player.CameraMode: ", v_u_7.LocalPlayer.CameraMode)
			end
		end
		if not p48.activeCameraController or p48.activeCameraController:GetModuleName() ~= "ClassicCamera" then
			p48:ActivateCameraController(v_u_11.ConvertCameraModeEnumToStandard(Enum.DevComputerCameraMovementMode.Classic))
		end
		if p48.activeCameraController then
			p48.activeCameraController:UpdateForDistancePropertyChange()
			return
		end
	else
		if p49 == "DevComputerCameraMode" or p49 == "DevTouchCameraMode" then
			local v51 = p48:GetCameraMovementModeFromSettings()
			p48:ActivateCameraController(v_u_11.ConvertCameraModeEnumToStandard(v51))
			return
		end
		if p49 == "DevCameraOcclusionMode" then
			p48:ActivateOcclusionModule(v_u_7.LocalPlayer.DevCameraOcclusionMode)
			return
		end
		if p49 == "CameraMinZoomDistance" or p49 == "CameraMaxZoomDistance" then
			if p48.activeCameraController then
				p48.activeCameraController:UpdateForDistancePropertyChange()
				return
			end
		else
			if p49 == "DevTouchMovementMode" then
				return
			end
			if p49 == "DevComputerMovementMode" then
				return
			end
			local _ = p49 == "DevEnableMouseLock"
		end
	end
end
function v_u_1.OnUserGameSettingsPropertyChanged(p52, p53) -- name: OnUserGameSettingsPropertyChanged
	-- upvalues: (copy) v_u_11
	if p53 == "ComputerCameraMovementMode" then
		local v54 = p52:GetCameraMovementModeFromSettings()
		p52:ActivateCameraController(v_u_11.ConvertCameraModeEnumToStandard(v54))
	end
end
function v_u_1.Update(p55, p56) -- name: Update
	-- upvalues: (ref) v_u_4
	if p55.activeCameraController then
		if v_u_4 then
			p55.activeCameraController:UpdateMouseBehavior()
		end
		local v57, v58 = p55.activeCameraController:Update(p56)
		p55.activeCameraController:ApplyVRTransform()
		if p55.activeOcclusionModule then
			v57, v58 = p55.activeOcclusionModule:Update(p56, v57, v58)
		end
		game.Workspace.CurrentCamera.CFrame = v57
		game.Workspace.CurrentCamera.Focus = v58
		if p55.activeTransparencyController then
			p55.activeTransparencyController:Update()
		end
	end
end
function v_u_1.GetCameraControlChoice(p59) -- name: GetCameraControlChoice
	-- upvalues: (copy) v_u_7, (copy) v_u_9, (copy) v_u_11, (copy) v_u_10
	local v60 = v_u_7.LocalPlayer
	if v60 then
		if p59.lastInputType == Enum.UserInputType.Touch or v_u_9.TouchEnabled then
			if v60.DevTouchCameraMode == Enum.DevTouchCameraMovementMode.UserChoice then
				return v_u_11.ConvertCameraModeEnumToStandard(v_u_10.TouchCameraMovementMode)
			else
				return v_u_11.ConvertCameraModeEnumToStandard(v60.DevTouchCameraMode)
			end
		else
			if v60.DevComputerCameraMode ~= Enum.DevComputerCameraMovementMode.UserChoice then
				return v_u_11.ConvertCameraModeEnumToStandard(v60.DevComputerCameraMode)
			end
			local v61 = v_u_11.ConvertCameraModeEnumToStandard(v_u_10.ComputerCameraMovementMode)
			return v_u_11.ConvertCameraModeEnumToStandard(v61)
		end
	else
		return
	end
end
function v_u_1.OnCharacterAdded(p62, p63, p64) -- name: OnCharacterAdded
	if p62.activeOcclusionModule then
		p62.activeOcclusionModule:CharacterAdded(p63, p64)
	end
end
function v_u_1.OnCharacterRemoving(p65, p66, p67) -- name: OnCharacterRemoving
	if p65.activeOcclusionModule then
		p65.activeOcclusionModule:CharacterRemoving(p66, p67)
	end
end
function v_u_1.OnPlayerAdded(p_u_68, p_u_69) -- name: OnPlayerAdded
	p_u_69.CharacterAdded:Connect(function(p70)
		-- upvalues: (copy) p_u_68, (copy) p_u_69
		p_u_68:OnCharacterAdded(p70, p_u_69)
	end)
	p_u_69.CharacterRemoving:Connect(function(p71)
		-- upvalues: (copy) p_u_68, (copy) p_u_69
		p_u_68:OnCharacterRemoving(p71, p_u_69)
	end)
end
function v_u_1.OnMouseLockToggled(p72) -- name: OnMouseLockToggled
	if p72.activeMouseLockController then
		local v73 = p72.activeMouseLockController:GetIsMouseLocked()
		local v74 = p72.activeMouseLockController:GetMouseLockOffset()
		if p72.activeCameraController then
			p72.activeCameraController:SetIsMouseLocked(v73)
			p72.activeCameraController:SetMouseLockOffset(v74)
		end
	end
end
return v_u_1.new()