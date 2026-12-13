-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.CameraModule.LegacyCamera
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = Vector2.new(0, 0)
local v_u_2 = require(script.Parent:WaitForChild("CameraUtils"))
local v_u_3 = game:GetService("Players")
local v_u_4 = require(script.Parent:WaitForChild("BaseCamera"))
local v_u_5 = setmetatable({}, v_u_4)
v_u_5.__index = v_u_5
function v_u_5.new() -- name: new
	-- upvalues: (copy) v_u_4, (copy) v_u_5
	local v6 = v_u_4.new()
	local v7 = v_u_5
	local v8 = setmetatable(v6, v7)
	v8.cameraType = Enum.CameraType.Fixed
	v8.lastUpdate = tick()
	v8.lastDistanceToSubject = nil
	return v8
end
function v_u_5.GetModuleName(_) -- name: GetModuleName
	return "LegacyCamera"
end
function v_u_5.SetCameraToSubjectDistance(p9, p10) -- name: SetCameraToSubjectDistance
	-- upvalues: (copy) v_u_4
	return v_u_4.SetCameraToSubjectDistance(p9, p10)
end
function v_u_5.Update(p11, _) -- name: Update
	-- upvalues: (copy) v_u_3, (copy) v_u_1, (copy) v_u_2
	if p11.cameraType then
		local v12 = tick()
		local v13 = v12 - p11.lastUpdate
		local v14 = workspace.CurrentCamera
		local v15 = v14.CFrame
		local v16 = v14.Focus
		local v17 = v_u_3.LocalPlayer
		if p11.lastUpdate == nil or v13 > 1 then
			p11.lastDistanceToSubject = nil
		end
		local v18 = p11:GetSubjectPosition()
		if p11.cameraType == Enum.CameraType.Fixed then
			if p11.lastUpdate then
				local v19 = v12 - p11.lastUpdate
				local v20 = math.min(0.1, v19)
				local v21 = p11:UpdateGamepad()
				p11.rotateInput = p11.rotateInput + v21 * v20
			end
			if v18 and (v17 and v14) then
				local v22 = p11:GetCameraToSubjectDistance()
				local v23 = p11:CalculateNewLookVector()
				p11.rotateInput = v_u_1
				v16 = v14.Focus
				v15 = CFrame.new(v14.CFrame.p, v14.CFrame.p + v22 * v23)
			end
		elseif p11.cameraType == Enum.CameraType.Attach then
			if v18 and v14 then
				local v24 = p11:GetCameraToSubjectDistance()
				local v25 = p11:GetHumanoid()
				if p11.lastUpdate and (v25 and v25.RootPart) then
					local v26 = v12 - p11.lastUpdate
					local v27 = math.min(0.1, v26)
					local v28 = p11:UpdateGamepad()
					p11.rotateInput = p11.rotateInput + v28 * v27
					local v29 = v25.RootPart.CFrame.lookVector
					local v30 = v_u_2.GetAngleBetweenXZVectors(v29, p11:GetCameraLookVector())
					if v_u_2.IsFinite(v30) then
						p11.rotateInput = Vector2.new(v30, p11.rotateInput.Y)
					end
				end
				local v31 = p11:CalculateNewLookVector()
				p11.rotateInput = v_u_1
				v16 = CFrame.new(v18)
				v15 = CFrame.new(v18 - v24 * v31, v18)
			end
		else
			if p11.cameraType ~= Enum.CameraType.Watch then
				return v14.CFrame, v14.Focus
			end
			if v18 and (v17 and v14) then
				local v32 = p11:GetHumanoid()
				local v33
				if v32 and v32.RootPart then
					local v34 = v18 - v14.CFrame.p
					v33 = v34.unit
					if p11.lastDistanceToSubject and p11.lastDistanceToSubject == p11:GetCameraToSubjectDistance() then
						p11:SetCameraToSubjectDistance(v34.magnitude)
					end
				else
					v33 = nil
				end
				local v35 = p11:GetCameraToSubjectDistance()
				local v36 = p11:CalculateNewLookVector(v33)
				p11.rotateInput = v_u_1
				v16 = CFrame.new(v18)
				v15 = CFrame.new(v18 - v35 * v36, v18)
				p11.lastDistanceToSubject = v35
			end
		end
		p11.lastUpdate = v12
		return v15, v16
	end
end
return v_u_5