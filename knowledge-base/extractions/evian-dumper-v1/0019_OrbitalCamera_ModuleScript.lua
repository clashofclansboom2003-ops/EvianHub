-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.CameraModule.OrbitalCamera
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = Vector2.new(0, 0)
local v_u_2 = require(script.Parent:WaitForChild("CameraUtils"))
local v_u_3 = game:GetService("Players")
local v_u_4 = game:GetService("VRService")
local v_u_5 = require(script.Parent:WaitForChild("BaseCamera"))
local v_u_6 = setmetatable({}, v_u_5)
v_u_6.__index = v_u_6
function v_u_6.new() -- name: new
	-- upvalues: (copy) v_u_5, (copy) v_u_6
	local v7 = v_u_5.new()
	local v8 = v_u_6
	local v9 = setmetatable(v7, v8)
	v9.lastUpdate = tick()
	v9.changedSignalConnections = {}
	v9.refAzimuthRad = nil
	v9.curAzimuthRad = nil
	v9.minAzimuthAbsoluteRad = nil
	v9.maxAzimuthAbsoluteRad = nil
	v9.useAzimuthLimits = nil
	v9.curElevationRad = nil
	v9.minElevationRad = nil
	v9.maxElevationRad = nil
	v9.curDistance = nil
	v9.minDistance = nil
	v9.maxDistance = nil
	v9.r3ButtonDown = false
	v9.l3ButtonDown = false
	v9.gamepadDollySpeedMultiplier = 1
	v9.lastUserPanCamera = tick()
	v9.externalProperties = {}
	v9.externalProperties.InitialDistance = 25
	v9.externalProperties.MinDistance = 10
	v9.externalProperties.MaxDistance = 100
	v9.externalProperties.InitialElevation = 35
	v9.externalProperties.MinElevation = 35
	v9.externalProperties.MaxElevation = 35
	v9.externalProperties.ReferenceAzimuth = -45
	v9.externalProperties.CWAzimuthTravel = 90
	v9.externalProperties.CCWAzimuthTravel = 90
	v9.externalProperties.UseAzimuthLimits = false
	v9:LoadNumberValueParameters()
	return v9
end
function v_u_6.LoadOrCreateNumberValueParameter(p_u_10, p_u_11, p12, p_u_13) -- name: LoadOrCreateNumberValueParameter
	local v14 = script:FindFirstChild(p_u_11)
	if v14 and v14:isA(p12) then
		p_u_10.externalProperties[p_u_11] = v14.Value
	else
		if p_u_10.externalProperties[p_u_11] == nil then
			print("externalProperties table has no entry for ", p_u_11)
			return
		end
		v14 = Instance.new(p12)
		v14.Name = p_u_11
		v14.Parent = script
		v14.Value = p_u_10.externalProperties[p_u_11]
	end
	if p_u_13 then
		if p_u_10.changedSignalConnections[p_u_11] then
			p_u_10.changedSignalConnections[p_u_11]:Disconnect()
		end
		p_u_10.changedSignalConnections[p_u_11] = v14.Changed:Connect(function(p15)
			-- upvalues: (copy) p_u_10, (copy) p_u_11, (copy) p_u_13
			p_u_10.externalProperties[p_u_11] = p15
			p_u_13(p_u_10)
		end)
	end
end
function v_u_6.SetAndBoundsCheckAzimuthValues(p16) -- name: SetAndBoundsCheckAzimuthValues
	local v17 = p16.externalProperties.ReferenceAzimuth
	local v18 = math.rad(v17)
	local v19 = p16.externalProperties.CWAzimuthTravel
	local v20 = math.rad(v19)
	p16.minAzimuthAbsoluteRad = v18 - math.abs(v20)
	local v21 = p16.externalProperties.ReferenceAzimuth
	local v22 = math.rad(v21)
	local v23 = p16.externalProperties.CCWAzimuthTravel
	local v24 = math.rad(v23)
	p16.maxAzimuthAbsoluteRad = v22 + math.abs(v24)
	p16.useAzimuthLimits = p16.externalProperties.UseAzimuthLimits
	if p16.useAzimuthLimits then
		local v25 = p16.curAzimuthRad
		local v26 = p16.minAzimuthAbsoluteRad
		p16.curAzimuthRad = math.max(v25, v26)
		local v27 = p16.curAzimuthRad
		local v28 = p16.maxAzimuthAbsoluteRad
		p16.curAzimuthRad = math.min(v27, v28)
	end
end
function v_u_6.SetAndBoundsCheckElevationValues(p29) -- name: SetAndBoundsCheckElevationValues
	local v30 = p29.externalProperties.MinElevation
	local v31 = math.max(v30, -80)
	local v32 = p29.externalProperties.MaxElevation
	local v33 = math.min(v32, 80)
	local v34 = math.min(v31, v33)
	p29.minElevationRad = math.rad(v34)
	local v35 = math.max(v31, v33)
	p29.maxElevationRad = math.rad(v35)
	local v36 = p29.curElevationRad
	local v37 = p29.minElevationRad
	p29.curElevationRad = math.max(v36, v37)
	local v38 = p29.curElevationRad
	local v39 = p29.maxElevationRad
	p29.curElevationRad = math.min(v38, v39)
end
function v_u_6.SetAndBoundsCheckDistanceValues(p40) -- name: SetAndBoundsCheckDistanceValues
	p40.minDistance = p40.externalProperties.MinDistance
	p40.maxDistance = p40.externalProperties.MaxDistance
	local v41 = p40.curDistance
	local v42 = p40.minDistance
	p40.curDistance = math.max(v41, v42)
	local v43 = p40.curDistance
	local v44 = p40.maxDistance
	p40.curDistance = math.min(v43, v44)
end
function v_u_6.LoadNumberValueParameters(p45) -- name: LoadNumberValueParameters
	p45:LoadOrCreateNumberValueParameter("InitialElevation", "NumberValue", nil)
	p45:LoadOrCreateNumberValueParameter("InitialDistance", "NumberValue", nil)
	p45:LoadOrCreateNumberValueParameter("ReferenceAzimuth", "NumberValue", p45.SetAndBoundsCheckAzimuthValue)
	p45:LoadOrCreateNumberValueParameter("CWAzimuthTravel", "NumberValue", p45.SetAndBoundsCheckAzimuthValues)
	p45:LoadOrCreateNumberValueParameter("CCWAzimuthTravel", "NumberValue", p45.SetAndBoundsCheckAzimuthValues)
	p45:LoadOrCreateNumberValueParameter("MinElevation", "NumberValue", p45.SetAndBoundsCheckElevationValues)
	p45:LoadOrCreateNumberValueParameter("MaxElevation", "NumberValue", p45.SetAndBoundsCheckElevationValues)
	p45:LoadOrCreateNumberValueParameter("MinDistance", "NumberValue", p45.SetAndBoundsCheckDistanceValues)
	p45:LoadOrCreateNumberValueParameter("MaxDistance", "NumberValue", p45.SetAndBoundsCheckDistanceValues)
	p45:LoadOrCreateNumberValueParameter("UseAzimuthLimits", "BoolValue", p45.SetAndBoundsCheckAzimuthValues)
	local v46 = p45.externalProperties.ReferenceAzimuth
	p45.curAzimuthRad = math.rad(v46)
	local v47 = p45.externalProperties.InitialElevation
	p45.curElevationRad = math.rad(v47)
	p45.curDistance = p45.externalProperties.InitialDistance
	p45:SetAndBoundsCheckAzimuthValues()
	p45:SetAndBoundsCheckElevationValues()
	p45:SetAndBoundsCheckDistanceValues()
end
function v_u_6.GetModuleName(_) -- name: GetModuleName
	return "OrbitalCamera"
end
function v_u_6.SetInitialOrientation(p48, p49) -- name: SetInitialOrientation
	-- upvalues: (copy) v_u_2
	if p49 and p49.RootPart then
		local v50 = (p49.RootPart.CFrame.lookVector - Vector3.new(0, 0.23, 0)).unit
		local v51 = v_u_2.GetAngleBetweenXZVectors(v50, p48:GetCameraLookVector())
		local v52 = p48:GetCameraLookVector().y
		local v53 = math.asin(v52)
		local v54 = v50.y
		local v55 = v53 - math.asin(v54)
		local v56 = not v_u_2.IsFinite(v51) and 0 or v51
		local v57 = not v_u_2.IsFinite(v55) and 0 or v55
		p48.rotateInput = Vector2.new(v56, v57)
	else
		warn("OrbitalCamera could not set initial orientation due to missing humanoid")
	end
end
function v_u_6.GetCameraToSubjectDistance(p58) -- name: GetCameraToSubjectDistance
	return p58.curDistance
end
function v_u_6.SetCameraToSubjectDistance(p59, p60) -- name: SetCameraToSubjectDistance
	-- upvalues: (copy) v_u_3
	print("OrbitalCamera SetCameraToSubjectDistance ", p60)
	if v_u_3.LocalPlayer then
		local v61 = p59.minDistance
		local v62 = p59.maxDistance
		p59.currentSubjectDistance = math.clamp(p60, v61, v62)
		local v63 = p59.currentSubjectDistance
		local v64 = p59.FIRST_PERSON_DISTANCE_THRESHOLD
		p59.currentSubjectDistance = math.max(v63, v64)
	end
	p59.inFirstPerson = false
	p59:UpdateMouseBehavior()
	return p59.currentSubjectDistance
end
function v_u_6.CalculateNewLookVector(p65, p66, p67) -- name: CalculateNewLookVector
	local v68 = p66 or p65:GetCameraLookVector()
	local v69 = v68.y
	local v70 = math.asin(v69)
	local v71 = p67.y
	local v72 = v70 - 1.3962634015954636
	local v73 = v70 - -1.3962634015954636
	local v74 = math.clamp(v71, v72, v73)
	local v75 = Vector2.new(p67.x, v74)
	local v76 = CFrame.new(Vector3.new(0, 0, 0), v68)
	return (CFrame.Angles(0, -v75.x, 0) * v76 * CFrame.Angles(-v75.y, 0, 0)).lookVector
end
function v_u_6.GetGamepadPan(p77, _, p78, p79) -- name: GetGamepadPan
	-- upvalues: (copy) v_u_1
	if p79.UserInputType ~= p77.activeGamepad or p79.KeyCode ~= Enum.KeyCode.Thumbstick2 then
		return Enum.ContextActionResult.Pass
	end
	if p77.r3ButtonDown or p77.l3ButtonDown then
		if p79.Position.Y > 0.2 then
			p77.gamepadDollySpeedMultiplier = 0.96
		elseif p79.Position.Y < -0.2 then
			p77.gamepadDollySpeedMultiplier = 1.04
		else
			p77.gamepadDollySpeedMultiplier = 1
		end
	else
		if p78 == Enum.UserInputState.Cancel then
			p77.gamepadPanningCamera = v_u_1
			return
		end
		if Vector2.new(p79.Position.X, -p79.Position.Y).magnitude > 0.2 then
			p77.gamepadPanningCamera = Vector2.new(p79.Position.X, -p79.Position.Y)
		else
			p77.gamepadPanningCamera = v_u_1
		end
	end
	return Enum.ContextActionResult.Sink
end
function v_u_6.DoGamepadZoom(p80, _, p81, p82) -- name: DoGamepadZoom
	if p82.UserInputType ~= p80.activeGamepad or p82.KeyCode ~= Enum.KeyCode.ButtonR3 and p82.KeyCode ~= Enum.KeyCode.ButtonL3 then
		return Enum.ContextActionResult.Pass
	end
	if p81 == Enum.UserInputState.Begin then
		p80.r3ButtonDown = p82.KeyCode == Enum.KeyCode.ButtonR3
		p80.l3ButtonDown = p82.KeyCode == Enum.KeyCode.ButtonL3
	elseif p81 == Enum.UserInputState.End then
		if p82.KeyCode == Enum.KeyCode.ButtonR3 then
			p80.r3ButtonDown = false
		elseif p82.KeyCode == Enum.KeyCode.ButtonL3 then
			p80.l3ButtonDown = false
		end
		if not (p80.r3ButtonDown or p80.l3ButtonDown) then
			p80.gamepadDollySpeedMultiplier = 1
		end
	end
	return Enum.ContextActionResult.Sink
end
function v_u_6.BindGamepadInputActions(p_u_83) -- name: BindGamepadInputActions
	p_u_83:BindAction("OrbitalCamGamepadPan", function(p84, p85, p86)
		-- upvalues: (copy) p_u_83
		return p_u_83:GetGamepadPan(p84, p85, p86)
	end, false, Enum.KeyCode.Thumbstick2)
	p_u_83:BindAction("OrbitalCamGamepadZoom", function(p87, p88, p89)
		-- upvalues: (copy) p_u_83
		return p_u_83:DoGamepadZoom(p87, p88, p89)
	end, false, Enum.KeyCode.ButtonR3, Enum.KeyCode.ButtonL3)
end
function v_u_6.Update(p90, _) -- name: Update
	-- upvalues: (copy) v_u_3, (copy) v_u_1, (copy) v_u_4
	local v91 = tick()
	local v92 = v91 - p90.lastUpdate
	local v93 = p90.UserPanningTheCamera == true
	local v94 = workspace.CurrentCamera
	local v95 = v94.CFrame
	local v96 = v94.Focus
	local v97 = v_u_3.LocalPlayer
	local v98
	if v94 then
		v98 = v94.CameraSubject
	else
		v98 = v94
	end
	local v99
	if v98 then
		v99 = v98:IsA("VehicleSeat")
	else
		v99 = v98
	end
	local v100
	if v98 then
		v100 = v98:IsA("SkateboardPlatform")
	else
		v100 = v98
	end
	if p90.lastUpdate == nil or v92 > 1 then
		p90.lastCameraTransform = nil
	end
	if p90.lastUpdate then
		local v101 = p90:UpdateGamepad()
		if p90:ShouldUseVRRotation() then
			p90.RotateInput = p90.RotateInput + p90:GetVRRotationInput()
		else
			local v102 = math.min(0.1, v92)
			if v101 ~= v_u_1 then
				p90.rotateInput = p90.rotateInput + v101 * v102
				v93 = true
			end
			local v103 = 0
			if not (v99 or v100) then
				v103 = v103 + (p90.TurningLeft and -120 or 0) + (p90.TurningRight and 120 or 0)
			end
			if v103 ~= 0 then
				local v104 = p90.rotateInput
				local v105 = Vector2.new
				local v106 = v103 * v102
				p90.rotateInput = v104 + v105(math.rad(v106), 0)
				v93 = true
			end
		end
	end
	if v93 then
		p90.lastUserPanCamera = tick()
	end
	local v107 = p90:GetSubjectPosition()
	if v107 and (v97 and v94) then
		if p90.gamepadDollySpeedMultiplier ~= 1 then
			p90:SetCameraToSubjectDistance(p90.currentSubjectDistance * p90.gamepadDollySpeedMultiplier)
		end
		local v108 = v_u_4.VREnabled
		v96 = v108 and p90:GetVRFocus(v107, v92) or CFrame.new(v107)
		local v109 = v96.p
		if v108 and not p90:IsInFirstPerson() then
			local v110 = p90:GetCameraHeight()
			local v111 = v107 - v94.CFrame.p
			local v112 = v111.magnitude
			if p90.currentSubjectDistance < v112 or p90.rotateInput.x ~= 0 then
				local v113 = p90.currentSubjectDistance
				local v114 = math.min(v112, v113)
				local v115 = p90:CalculateNewLookVector(v111.unit * Vector3.new(1, 0, 1), Vector2.new(p90.rotateInput.x, 0)) * v114
				local v116 = v109 - v115
				local v117 = v94.CFrame.lookVector
				if p90.rotateInput.x == 0 then
					v115 = v117
				end
				local v118 = v116.x + v115.x
				local v119 = v116.y
				local v120 = v116.z + v115.z
				local v121 = Vector3.new(v118, v119, v120)
				p90.RotateInput = v_u_1
				v95 = CFrame.new(v116, v121) + Vector3.new(0, v110, 0)
			end
		else
			p90.curAzimuthRad = p90.curAzimuthRad - p90.rotateInput.x
			if p90.useAzimuthLimits then
				local v122 = p90.curAzimuthRad
				local v123 = p90.minAzimuthAbsoluteRad
				local v124 = p90.maxAzimuthAbsoluteRad
				p90.curAzimuthRad = math.clamp(v122, v123, v124)
			else
				local v125
				if p90.curAzimuthRad == 0 then
					v125 = 0
				else
					local v126 = p90.curAzimuthRad
					local v127 = math.sign(v126)
					local v128 = p90.curAzimuthRad
					v125 = v127 * (math.abs(v128) % 6.283185307179586) or 0
				end
				p90.curAzimuthRad = v125
			end
			local v129 = p90.curElevationRad + p90.rotateInput.y
			local v130 = p90.minElevationRad
			local v131 = p90.maxElevationRad
			p90.curElevationRad = math.clamp(v129, v130, v131)
			local v132 = v107 + p90.currentSubjectDistance * (CFrame.fromEulerAnglesYXZ(-p90.curElevationRad, p90.curAzimuthRad, 0) * Vector3.new(0, 0, 1))
			v95 = CFrame.new(v132, v107)
			p90.rotateInput = v_u_1
		end
		p90.lastCameraTransform = v95
		p90.lastCameraFocus = v96
		if (v99 or v100) and v98:IsA("BasePart") then
			p90.lastSubjectCFrame = v98.CFrame
		else
			p90.lastSubjectCFrame = nil
		end
	end
	p90.lastUpdate = v91
	return v95, v96
end
return v_u_6