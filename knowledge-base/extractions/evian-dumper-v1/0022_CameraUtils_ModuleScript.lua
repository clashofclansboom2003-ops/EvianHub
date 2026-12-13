-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.CameraModule.CameraUtils
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = {}
local v2, v3 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserCameraToggle")
end)
local v_u_4 = v2 and v3
local v_u_5 = {}
v_u_5.__index = v_u_5
function v_u_5.new(p6, p7) -- name: new
	-- upvalues: (copy) v_u_5
	local v8 = v_u_5
	return setmetatable({
		["freq"] = nil,
		["goal"] = nil,
		["pos"] = nil,
		["vel"] = 0,
		["freq"] = p6,
		["goal"] = p7,
		["pos"] = p7
	}, v8)
end
function v_u_5.step(p9, p10) -- name: step
	local v11 = p9.freq * 2 * 3.141592653589793
	local v12 = p9.goal
	local v13 = p9.pos
	local v14 = p9.vel
	local v15 = v13 - v12
	local v16 = -v11 * p10
	local v17 = math.exp(v16)
	local v18 = (v15 * (1 + v11 * p10) + v14 * p10) * v17 + v12
	local v19 = (v14 * (1 - v11 * p10) - v15 * (v11 * v11 * p10)) * v17
	p9.pos = v18
	p9.vel = v19
	return v18
end
v_u_1.Spring = v_u_5
function v_u_1.map(p20, p21, p22, p23, p24) -- name: map
	return (p20 - p21) * (p24 - p23) / (p22 - p21) + p23
end
function v_u_1.Round(p25, p26) -- name: Round
	local v27 = 10 ^ p26
	local v28 = p25 * v27 + 0.5
	return math.floor(v28) / v27
end
function v_u_1.IsFinite(p29) -- name: IsFinite
	local v30
	if p29 == p29 and p29 ~= (1 / 0) then
		v30 = p29 ~= (-1 / 0)
	else
		v30 = false
	end
	return v30
end
function v_u_1.IsFiniteVector3(p31) -- name: IsFiniteVector3
	-- upvalues: (copy) v_u_1
	local v32 = v_u_1.IsFinite(p31.X) and v_u_1.IsFinite(p31.Y)
	if v32 then
		v32 = v_u_1.IsFinite(p31.Z)
	end
	return v32
end
function v_u_1.GetAngleBetweenXZVectors(p33, p34) -- name: GetAngleBetweenXZVectors
	local v35 = p34.X * p33.Z - p34.Z * p33.X
	local v36 = p34.X * p33.X + p34.Z * p33.Z
	return math.atan2(v35, v36)
end
function v_u_1.RotateVectorByAngleAndRound(p37, p38, p39) -- name: RotateVectorByAngleAndRound
	if p37.Magnitude <= 0 then
		return 0
	end
	local v40 = p37.unit
	local v41 = v40.z
	local v42 = v40.x
	local v43 = math.atan2(v41, v42)
	local v44 = v40.z
	local v45 = v40.x
	local v46 = (math.atan2(v44, v45) + p38) / p39 + 0.5
	return math.floor(v46) * p39 - v43
end
function v_u_1.GamepadLinearToCurve(p47) -- name: GamepadLinearToCurve
	local v48 = Vector2.new
	local v49 = p47.x
	local v50 = v49 < 0 and -1 or 1
	local v51 = math.abs(v49)
	local v52 = (math.abs(v51) * 2 - 1) * 1.1 - 0.1
	local v53 = math.clamp(v52, -1, 1)
	local v54
	if v53 >= 0 then
		v54 = 0.35 * v53 / (0.35 - v53 + 1)
	else
		v54 = -(0.8 * -v53 / (0.8 + v53 + 1))
	end
	local v55 = (v54 / 2 + 0.5) * v50
	local v56 = math.clamp(v55, -1, 1)
	local v57 = p47.y
	local v58 = v57 < 0 and -1 or 1
	local v59 = math.abs(v57)
	local v60 = (math.abs(v59) * 2 - 1) * 1.1 - 0.1
	local v61 = math.clamp(v60, -1, 1)
	local v62
	if v61 >= 0 then
		v62 = 0.35 * v61 / (0.35 - v61 + 1)
	else
		v62 = -(0.8 * -v61 / (0.8 + v61 + 1))
	end
	local v63 = (v62 / 2 + 0.5) * v58
	return v48(v56, (math.clamp(v63, -1, 1)))
end
function v_u_1.ConvertCameraModeEnumToStandard(p64) -- name: ConvertCameraModeEnumToStandard
	-- upvalues: (ref) v_u_4
	if p64 == Enum.TouchCameraMovementMode.Default then
		return Enum.ComputerCameraMovementMode.Follow
	elseif p64 == Enum.ComputerCameraMovementMode.Default then
		return Enum.ComputerCameraMovementMode.Classic
	elseif p64 == Enum.TouchCameraMovementMode.Classic or (p64 == Enum.DevTouchCameraMovementMode.Classic or (p64 == Enum.DevComputerCameraMovementMode.Classic or p64 == Enum.ComputerCameraMovementMode.Classic)) then
		return Enum.ComputerCameraMovementMode.Classic
	elseif p64 == Enum.TouchCameraMovementMode.Follow or (p64 == Enum.DevTouchCameraMovementMode.Follow or (p64 == Enum.DevComputerCameraMovementMode.Follow or p64 == Enum.ComputerCameraMovementMode.Follow)) then
		return Enum.ComputerCameraMovementMode.Follow
	elseif p64 == Enum.TouchCameraMovementMode.Orbital or (p64 == Enum.DevTouchCameraMovementMode.Orbital or (p64 == Enum.DevComputerCameraMovementMode.Orbital or p64 == Enum.ComputerCameraMovementMode.Orbital)) then
		return Enum.ComputerCameraMovementMode.Orbital
	elseif v_u_4 and (p64 == Enum.ComputerCameraMovementMode.CameraToggle or p64 == Enum.DevComputerCameraMovementMode.CameraToggle) then
		return Enum.ComputerCameraMovementMode.CameraToggle
	elseif p64 == Enum.DevTouchCameraMovementMode.UserChoice or p64 == Enum.DevComputerCameraMovementMode.UserChoice then
		return Enum.DevComputerCameraMovementMode.UserChoice
	else
		return Enum.ComputerCameraMovementMode.Classic
	end
end
return v_u_1