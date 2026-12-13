-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.CameraModule.ZoomController.Popper
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v1 = game:GetService("Players")
local v_u_2 = game.Workspace.CurrentCamera
local v_u_3 = math.min
local v_u_4 = math.tan
local v_u_5 = math.rad
local v_u_6 = Ray.new
local v_u_7 = nil
local v_u_8 = nil
local function v12() -- name: updateProjection
	-- upvalues: (copy) v_u_2, (copy) v_u_5, (ref) v_u_8, (copy) v_u_4, (ref) v_u_7
	local v9 = v_u_5(v_u_2.FieldOfView)
	local v10 = v_u_2.ViewportSize
	local v11 = v10.X / v10.Y
	v_u_8 = v_u_4(v9 / 2) * 2
	v_u_7 = v11 * v_u_8
end
v_u_2:GetPropertyChangedSignal("FieldOfView"):Connect(v12)
v_u_2:GetPropertyChangedSignal("ViewportSize"):Connect(v12)
local v13 = v_u_5(v_u_2.FieldOfView)
local v14 = v_u_2.ViewportSize
local v15 = v14.X / v14.Y
v_u_8 = v_u_4(v13 / 2) * 2
v_u_7 = v15 * v_u_8
local v_u_16 = v_u_2.NearPlaneZ
v_u_2:GetPropertyChangedSignal("NearPlaneZ"):Connect(function()
	-- upvalues: (ref) v_u_16, (copy) v_u_2
	v_u_16 = v_u_2.NearPlaneZ
end)
local v_u_17 = {}
local v_u_18 = {}
local function v29(p_u_19) -- name: playerAdded
	-- upvalues: (copy) v_u_18, (ref) v_u_17
	local function v23(p20) -- name: characterAdded
		-- upvalues: (ref) v_u_18, (copy) p_u_19, (ref) v_u_17
		v_u_18[p_u_19] = p20
		local v21 = 1
		v_u_17 = {}
		for _, v22 in pairs(v_u_18) do
			v_u_17[v21] = v22
			v21 = v21 + 1
		end
	end
	local function v26() -- name: characterRemoving
		-- upvalues: (ref) v_u_18, (copy) p_u_19, (ref) v_u_17
		v_u_18[p_u_19] = nil
		local v24 = 1
		v_u_17 = {}
		for _, v25 in pairs(v_u_18) do
			v_u_17[v24] = v25
			v24 = v24 + 1
		end
	end
	p_u_19.CharacterAdded:Connect(v23)
	p_u_19.CharacterRemoving:Connect(v26)
	if p_u_19.Character then
		v_u_18[p_u_19] = p_u_19.Character
		local v27 = 1
		v_u_17 = {}
		for _, v28 in pairs(v_u_18) do
			v_u_17[v27] = v28
			v27 = v27 + 1
		end
	end
end
local function v33(p30) -- name: playerRemoving
	-- upvalues: (copy) v_u_18, (ref) v_u_17
	v_u_18[p30] = nil
	local v31 = 1
	v_u_17 = {}
	for _, v32 in pairs(v_u_18) do
		v_u_17[v31] = v32
		v31 = v31 + 1
	end
end
v1.PlayerAdded:Connect(v29)
v1.PlayerRemoving:Connect(v33)
local v_u_34 = v_u_8
local v_u_35 = v_u_7
local v_u_36 = v_u_16
for _, v37 in ipairs(v1:GetPlayers()) do
	v29(v37)
end
local v38 = 1
v_u_17 = {}
local v_u_39 = v_u_17
for _, v40 in pairs(v_u_18) do
	v_u_39[v38] = v40
	v38 = v38 + 1
end
local v_u_41 = nil
local v_u_42 = nil
v_u_2:GetPropertyChangedSignal("CameraSubject"):Connect(function()
	-- upvalues: (copy) v_u_2, (ref) v_u_42
	local v43 = v_u_2.CameraSubject
	if v43:IsA("Humanoid") then
		v_u_42 = v43.RootPart
		return
	elseif v43:IsA("BasePart") then
		v_u_42 = v43
	else
		v_u_42 = nil
	end
end)
local v_u_44 = {
	Vector2.new(0.4, 0),
	Vector2.new(-0.4, 0),
	Vector2.new(0, -0.4),
	Vector2.new(0, 0.4),
	Vector2.new(0, 0.2)
}
local function v_u_54(p45, p46) -- name: getCollisionPoint
	-- upvalues: (ref) v_u_39, (copy) v_u_6
	local v47 = #v_u_39
	local v48, v49 = workspace:FindPartOnRayWithIgnoreList(v_u_6(p45, p46), v_u_39, false, true)
	if v48 then
		if v48.CanCollide then
			local v50 = v_u_39
			for v51 = #v50, v47 + 1, -1 do
				v50[v51] = nil
			end
			return v49, true
		end
		v_u_39[#v_u_39 + 1] = v48
	end
	if v48 then
		continue
	end
	local v52 = v_u_39
	for v53 = #v52, v47 + 1, -1 do
		v52[v53] = nil
	end
	return p45 + p46, false
end
local function v_u_74(p55, p56, p57, p58) -- name: queryPoint
	-- upvalues: (ref) v_u_39, (ref) v_u_36, (copy) v_u_6, (ref) v_u_41
	debug.profilebegin("queryPoint")
	local v59 = #v_u_39
	local v60 = p57 + v_u_36
	local v61 = p55 + p56 * v60
	local v62 = p55
	local v63 = (1 / 0)
	local v64 = (1 / 0)
	while true do
		local v65, v66 = workspace:FindPartOnRayWithIgnoreList(v_u_6(p55, v61 - p55), v_u_39, false, true)
		local v67
		if v65 then
			local v68 = 1 - (1 - v65.Transparency) * (1 - v65.LocalTransparencyModifier) < 0.25 and v65.CanCollide
			if v68 then
				if v_u_41 == (v65:GetRootPart() or v65) then
					v68 = false
				else
					v68 = not v65:IsA("TrussPart")
				end
			end
			if v68 then
				local v69 = { v65 }
				local v70 = workspace:FindPartOnRayWithWhitelist(v_u_6(v61, v66 - v61), v69, true)
				v67 = (v66 - v62).Magnitude
				if v70 then
					local v71
					if p58 then
						v71 = workspace:FindPartOnRayWithWhitelist(v_u_6(p58, v61 - p58), v69, true) or workspace:FindPartOnRayWithWhitelist(v_u_6(v61, p58 - v61), v69, true)
					else
						v71 = false
					end
					if v71 then
						v63 = v67
						v67 = v64
					elseif v60 >= v64 then
						v67 = v64
					end
				else
					v63 = v67
					v67 = v64
				end
			else
				v67 = v64
			end
			v_u_39[#v_u_39 + 1] = v65
			p55 = v66 - p56 * 0.001
		else
			v67 = v64
		end
		if v63 < (1 / 0) or not v65 then
			local v72 = v_u_39
			for v73 = #v72, v59 + 1, -1 do
				v72[v73] = nil
			end
			debug.profileend()
			return v67 - v_u_36, v63 - v_u_36
		end
		v64 = v67
	end
end
local function v_u_89(p75, p76) -- name: queryViewport
	-- upvalues: (copy) v_u_2, (ref) v_u_35, (ref) v_u_34, (ref) v_u_36, (copy) v_u_74
	debug.profilebegin("queryViewport")
	local v77 = p75.p
	local v78 = p75.rightVector
	local v79 = p75.upVector
	local v80 = -p75.lookVector
	local v81 = v_u_2.ViewportSize
	local v82 = (1 / 0)
	local v83 = (1 / 0)
	for v84 = 0, 1 do
		local v85 = v78 * ((v84 - 0.5) * v_u_35)
		for v86 = 0, 1 do
			local v87, v88 = v_u_74(v77 + v_u_36 * (v85 + v79 * ((v86 - 0.5) * v_u_34)), v80, p76, v_u_2:ViewportPointToRay(v81.x * v84, v81.y * v86).Origin)
			if v88 >= v82 then
				v88 = v82
			end
			if v87 < v83 then
				v83 = v87
				v82 = v88
			else
				v82 = v88
			end
		end
	end
	debug.profileend()
	return v83, v82
end
local function v_u_103(p90, p91, p92) -- name: testPromotion
	-- upvalues: (copy) v_u_54, (copy) v_u_3, (copy) v_u_74, (copy) v_u_44
	debug.profilebegin("testPromotion")
	local v93 = p90.p
	local v94 = p90.rightVector
	local v95 = p90.upVector
	local v96 = -p90.lookVector
	debug.profilebegin("extrapolate")
	local v97 = (v_u_54(v93, p92.posVelocity * 1.25) - v93).Magnitude
	local v98 = p92.posVelocity.magnitude
	for v99 = 0, v_u_3(1.25, p92.rotVelocity.magnitude + v97 / v98), 0.0625 do
		local v100 = p92.extrapolate(v99)
		if p91 > v_u_74(v100.p, -v100.lookVector, p91) then
			continue
		end
		return false
	end
	debug.profileend()
	debug.profilebegin("testOffsets")
	for _, v101 in ipairs(v_u_44) do
		local v102 = v_u_54(v93, v94 * v101.x + v95 * v101.y)
		if v_u_74(v102, (v93 + v96 * p91 - v102).Unit, p91) ~= (1 / 0) then
			continue
		end
		return false
	end
	debug.profileend()
	debug.profileend()
	return true
end
return function(p104, p105, p106) -- name: Popper
	-- upvalues: (ref) v_u_41, (ref) v_u_42, (copy) v_u_89, (copy) v_u_103
	debug.profilebegin("popper")
	v_u_41 = v_u_42 and v_u_42:GetRootPart() or v_u_42
	local v107, v108 = v_u_89(p104, p105)
	if v108 >= p105 then
		v108 = p105
	end
	if v107 < v108 then
		if not v_u_103(p104, p105, p106) then
			v107 = v108
		end
	else
		v107 = v108
	end
	v_u_41 = nil
	debug.profileend()
	return v107
end