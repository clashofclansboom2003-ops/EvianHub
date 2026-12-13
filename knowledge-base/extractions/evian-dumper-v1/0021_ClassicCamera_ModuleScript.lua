-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.CameraModule.ClassicCamera
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = Vector2.new(0, 0)
local v_u_2 = 0
local v_u_3 = CFrame.fromOrientation(-0.2617993877991494, 0, 0)
local v4, v5 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserCameraToggle")
end)
local v_u_6 = v4 and v5
local v_u_7 = game:GetService("Players")
local v_u_8 = game:GetService("VRService")
local v_u_9 = require(script.Parent:WaitForChild("CameraInput"))
local v_u_10 = require(script.Parent:WaitForChild("CameraUtils"))
local v_u_11 = require(script.Parent:WaitForChild("BaseCamera"))
local v_u_12 = setmetatable({}, v_u_11)
v_u_12.__index = v_u_12
function v_u_12.new() -- name: new
	-- upvalues: (copy) v_u_11, (copy) v_u_12, (copy) v_u_10
	local v13 = v_u_11.new()
	local v14 = v_u_12
	local v15 = setmetatable(v13, v14)
	v15.isFollowCamera = false
	v15.isCameraToggle = false
	v15.lastUpdate = tick()
	v15.cameraToggleSpring = v_u_10.Spring.new(5, 0)
	return v15
end
function v_u_12.GetCameraToggleOffset(p16, p17) -- name: GetCameraToggleOffset
	-- upvalues: (ref) v_u_6, (copy) v_u_9, (copy) v_u_10
	local v18 = v_u_6
	assert(v18)
	if not p16.isCameraToggle then
		return Vector3.new()
	end
	local v19 = p16.currentSubjectDistance
	if v_u_9.getTogglePan() then
		local v20 = p16.cameraToggleSpring
		local v21 = v_u_10.map(v19, 0.5, p16.FIRST_PERSON_DISTANCE_THRESHOLD, 0, 1)
		v20.goal = math.clamp(v21, 0, 1)
	else
		p16.cameraToggleSpring.goal = 0
	end
	local v22 = v_u_10.map(v19, 0.5, 64, 0, 1)
	local v23 = math.clamp(v22, 0, 1) + 1
	local v24 = p16.cameraToggleSpring:step(p17) * v23
	return Vector3.new(0, v24, 0)
end
function v_u_12.SetCameraMovementMode(p25, p26) -- name: SetCameraMovementMode
	-- upvalues: (copy) v_u_11
	v_u_11.SetCameraMovementMode(p25, p26)
	p25.isFollowCamera = p26 == Enum.ComputerCameraMovementMode.Follow
	p25.isCameraToggle = p26 == Enum.ComputerCameraMovementMode.CameraToggle
end
function v_u_12.Update(p27) -- name: Update
	-- upvalues: (copy) v_u_3, (copy) v_u_7, (copy) v_u_1, (ref) v_u_2, (copy) v_u_10, (copy) v_u_8, (ref) v_u_6
	local v28 = tick()
	local v29 = v28 - p27.lastUpdate
	local v30 = workspace.CurrentCamera
	local v31 = v30.CFrame
	local v32 = v30.Focus
	local v33
	if p27.resetCameraAngle then
		local v34 = p27:GetHumanoidRootPart()
		if v34 then
			v33 = (v34.CFrame * v_u_3).lookVector
		else
			v33 = v_u_3.lookVector
		end
		p27.resetCameraAngle = false
	else
		v33 = nil
	end
	local v35 = v_u_7.LocalPlayer
	local v36 = p27:GetHumanoid()
	local v37 = v30.CameraSubject
	local v38
	if v37 then
		v38 = v37:IsA("VehicleSeat")
	else
		v38 = v37
	end
	local v39
	if v37 then
		v39 = v37:IsA("SkateboardPlatform")
	else
		v39 = v37
	end
	local v40
	if v36 then
		v40 = v36:GetState() == Enum.HumanoidStateType.Climbing
	else
		v40 = v36
	end
	if p27.lastUpdate == nil or v29 > 1 then
		p27.lastCameraTransform = nil
	end
	if p27.lastUpdate then
		local v41 = p27:UpdateGamepad()
		if p27:ShouldUseVRRotation() then
			p27.rotateInput = p27.rotateInput + p27:GetVRRotationInput()
		else
			local v42 = math.min(0.1, v29)
			if v41 ~= v_u_1 then
				p27.rotateInput = p27.rotateInput + v41 * v42
			end
			local v43 = 0
			if not (v38 or v39) then
				v43 = v43 + (p27.turningLeft and -120 or 0) + (p27.turningRight and 120 or 0)
			end
			if v43 ~= 0 then
				local v44 = p27.rotateInput
				local v45 = Vector2.new
				local v46 = v43 * v42
				p27.rotateInput = v44 + v45(math.rad(v46), 0)
			end
		end
	end
	local v47 = p27:GetCameraHeight()
	if p27.userPanningTheCamera then
		v_u_2 = 0
		p27.lastUserPanCamera = tick()
	end
	local v48 = v28 - p27.lastUserPanCamera < 2
	local v49 = p27:GetSubjectPosition()
	if v49 and (v35 and v30) then
		local v50 = p27:GetCameraToSubjectDistance()
		local v51 = v50 < 0.5 and 0.5 or v50
		if p27:GetIsMouseLocked() and not p27:IsInFirstPerson() then
			local v52 = p27:CalculateNewLookCFrame(v33)
			local v53 = p27:GetMouseLockOffset()
			local v54 = v53.X * v52.rightVector + v53.Y * v52.upVector + v53.Z * v52.lookVector
			if v_u_10.IsFiniteVector3(v54) then
				v49 = v49 + v54
			end
		elseif not p27.userPanningTheCamera and p27.lastCameraTransform then
			local v55 = p27:IsInFirstPerson()
			if (v38 or (v39 or p27.isFollowCamera and v40)) and (p27.lastUpdate and (v36 and v36.Torso)) then
				if v55 then
					if p27.lastSubjectCFrame and (v38 or v39) and v37:IsA("BasePart") then
						local v56 = -v_u_10.GetAngleBetweenXZVectors(p27.lastSubjectCFrame.lookVector, v37.CFrame.lookVector)
						if v_u_10.IsFinite(v56) then
							p27.rotateInput = p27.rotateInput + Vector2.new(v56, 0)
						end
						v_u_2 = 0
					end
				elseif not v48 then
					local v57 = v36.Torso.CFrame.lookVector
					if v39 then
						v57 = v37.CFrame.lookVector
					end
					local v58 = v_u_2 + 3.839724354387525 * v29
					v_u_2 = math.clamp(v58, 0, 4.363323129985824)
					local v59 = v_u_2 * v29
					local v60 = math.clamp(v59, 0, 1)
					local v61 = p27:IsInFirstPerson() and not (p27.isFollowCamera and p27.isClimbing) and 1 or v60
					local v62 = v_u_10.GetAngleBetweenXZVectors(v57, p27:GetCameraLookVector())
					if v_u_10.IsFinite(v62) and math.abs(v62) > 0.0001 then
						p27.rotateInput = p27.rotateInput + Vector2.new(v62 * v61, 0)
					end
				end
			elseif p27.isFollowCamera and not (v55 or (v48 or v_u_8.VREnabled)) then
				local v63 = -(p27.lastCameraTransform.p - v49)
				local v64 = v_u_10.GetAngleBetweenXZVectors(v63, p27:GetCameraLookVector())
				if v_u_10.IsFinite(v64) and (math.abs(v64) > 0.0001 and math.abs(v64) > 0.4 * v29) then
					p27.rotateInput = p27.rotateInput + Vector2.new(v64, 0)
				end
			end
		end
		if p27.isFollowCamera then
			local v65 = p27:CalculateNewLookVector(v33)
			p27.rotateInput = v_u_1
			if v_u_8.VREnabled then
				v32 = p27:GetVRFocus(v49, v29)
			else
				v32 = CFrame.new(v49)
			end
			v31 = CFrame.new(v32.p - v51 * v65, v32.p) + Vector3.new(0, v47, 0)
		else
			local v66 = v_u_8.VREnabled
			if v66 then
				v32 = p27:GetVRFocus(v49, v29)
			else
				v32 = CFrame.new(v49)
			end
			local v67 = v32.p
			if v66 and not p27:IsInFirstPerson() then
				local v68 = (v49 - v30.CFrame.p).magnitude
				if v51 < v68 or p27.rotateInput.x ~= 0 then
					local v69 = math.min(v68, v51)
					local v70 = p27:CalculateNewLookVectorVR() * v69
					local v71 = v67 - v70
					local v72 = v30.CFrame.lookVector
					if p27.rotateInput.x == 0 then
						v70 = v72
					end
					local v73 = v71.x + v70.x
					local v74 = v71.y
					local v75 = v71.z + v70.z
					local v76 = Vector3.new(v73, v74, v75)
					p27.rotateInput = v_u_1
					v31 = CFrame.new(v71, v76) + Vector3.new(0, v47, 0)
				end
			else
				local v77 = p27:CalculateNewLookVector(v33)
				p27.rotateInput = v_u_1
				v31 = CFrame.new(v67 - v51 * v77, v67)
			end
		end
		if v_u_6 then
			local v78 = p27:GetCameraToggleOffset(v29)
			v32 = v32 + v78
			v31 = v31 + v78
		end
		p27.lastCameraTransform = v31
		p27.lastCameraFocus = v32
		if (v38 or v39) and v37:IsA("BasePart") then
			p27.lastSubjectCFrame = v37.CFrame
		else
			p27.lastSubjectCFrame = nil
		end
	end
	p27.lastUpdate = v28
	return v31, v32
end
function v_u_12.EnterFirstPerson(p79) -- name: EnterFirstPerson
	p79.inFirstPerson = true
	p79:UpdateMouseBehavior()
end
function v_u_12.LeaveFirstPerson(p80) -- name: LeaveFirstPerson
	p80.inFirstPerson = false
	p80:UpdateMouseBehavior()
end
return v_u_12