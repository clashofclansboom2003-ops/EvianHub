-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.CameraModule.TransparencyController
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = require(script.Parent:WaitForChild("CameraUtils"))
local v_u_2 = {}
v_u_2.__index = v_u_2
function v_u_2.new() -- name: new
	-- upvalues: (copy) v_u_2
	local v3 = v_u_2
	local v4 = setmetatable({}, v3)
	v4.lastUpdate = tick()
	v4.transparencyDirty = false
	v4.enabled = false
	v4.lastTransparency = nil
	v4.descendantAddedConn = nil
	v4.descendantRemovingConn = nil
	v4.toolDescendantAddedConns = {}
	v4.toolDescendantRemovingConns = {}
	v4.cachedParts = {}
	return v4
end
function v_u_2.HasToolAncestor(p5, p6) -- name: HasToolAncestor
	if p6.Parent == nil then
		return false
	else
		return p6.Parent:IsA("Tool") or p5:HasToolAncestor(p6.Parent)
	end
end
function v_u_2.IsValidPartToModify(p7, p8) -- name: IsValidPartToModify
	if p8:IsA("BasePart") or p8:IsA("Decal") then
		return not p7:HasToolAncestor(p8)
	else
		return false
	end
end
function v_u_2.CachePartsRecursive(p9, p10) -- name: CachePartsRecursive
	if p10 then
		if p9:IsValidPartToModify(p10) then
			p9.cachedParts[p10] = true
			p9.transparencyDirty = true
		end
		for _, v11 in pairs(p10:GetChildren()) do
			p9:CachePartsRecursive(v11)
		end
	end
end
function v_u_2.TeardownTransparency(p12) -- name: TeardownTransparency
	for v13, _ in pairs(p12.cachedParts) do
		v13.LocalTransparencyModifier = 0
	end
	p12.cachedParts = {}
	p12.transparencyDirty = true
	p12.lastTransparency = nil
	if p12.descendantAddedConn then
		p12.descendantAddedConn:disconnect()
		p12.descendantAddedConn = nil
	end
	if p12.descendantRemovingConn then
		p12.descendantRemovingConn:disconnect()
		p12.descendantRemovingConn = nil
	end
	for v14, v15 in pairs(p12.toolDescendantAddedConns) do
		v15:Disconnect()
		p12.toolDescendantAddedConns[v14] = nil
	end
	for v16, v17 in pairs(p12.toolDescendantRemovingConns) do
		v17:Disconnect()
		p12.toolDescendantRemovingConns[v16] = nil
	end
end
function v_u_2.SetupTransparency(p_u_18, p_u_19) -- name: SetupTransparency
	p_u_18:TeardownTransparency()
	if p_u_18.descendantAddedConn then
		p_u_18.descendantAddedConn:disconnect()
	end
	p_u_18.descendantAddedConn = p_u_19.DescendantAdded:Connect(function(p20)
		-- upvalues: (copy) p_u_18, (copy) p_u_19
		if p_u_18:IsValidPartToModify(p20) then
			p_u_18.cachedParts[p20] = true
			p_u_18.transparencyDirty = true
		elseif p20:IsA("Tool") then
			if p_u_18.toolDescendantAddedConns[p20] then
				p_u_18.toolDescendantAddedConns[p20]:Disconnect()
			end
			p_u_18.toolDescendantAddedConns[p20] = p20.DescendantAdded:Connect(function(p21)
				-- upvalues: (ref) p_u_18
				p_u_18.cachedParts[p21] = nil
				if p21:IsA("BasePart") or p21:IsA("Decal") then
					p21.LocalTransparencyModifier = 0
				end
			end)
			if p_u_18.toolDescendantRemovingConns[p20] then
				p_u_18.toolDescendantRemovingConns[p20]:disconnect()
			end
			p_u_18.toolDescendantRemovingConns[p20] = p20.DescendantRemoving:Connect(function(p22)
				-- upvalues: (ref) p_u_19, (ref) p_u_18
				wait()
				if p_u_19 and (p22 and (p22:IsDescendantOf(p_u_19) and p_u_18:IsValidPartToModify(p22))) then
					p_u_18.cachedParts[p22] = true
					p_u_18.transparencyDirty = true
				end
			end)
		end
	end)
	if p_u_18.descendantRemovingConn then
		p_u_18.descendantRemovingConn:disconnect()
	end
	p_u_18.descendantRemovingConn = p_u_19.DescendantRemoving:connect(function(p23)
		-- upvalues: (copy) p_u_18
		if p_u_18.cachedParts[p23] then
			p_u_18.cachedParts[p23] = nil
			p23.LocalTransparencyModifier = 0
		end
	end)
	p_u_18:CachePartsRecursive(p_u_19)
end
function v_u_2.Enable(p24, p25) -- name: Enable
	if p24.enabled ~= p25 then
		p24.enabled = p25
		p24:Update()
	end
end
function v_u_2.SetSubject(p26, p27) -- name: SetSubject
	local v28
	if p27 and p27:IsA("Humanoid") then
		v28 = p27.Parent
	else
		v28 = nil
	end
	if p27 and (p27:IsA("VehicleSeat") and p27.Occupant) then
		v28 = p27.Occupant.Parent
	end
	if v28 then
		p26:SetupTransparency(v28)
	else
		p26:TeardownTransparency()
	end
end
function v_u_2.Update(p29) -- name: Update
	-- upvalues: (copy) v_u_1
	local v30 = false
	local v31 = tick()
	local v32 = workspace.CurrentCamera
	if v32 then
		local v33
		if p29.enabled then
			local v34 = (v32.Focus.p - v32.CoordinateFrame.p).magnitude
			local v35 = v34 < 2 and 1 - (v34 - 0.5) / 1.5 or 0
			local v36 = v35 < 0.5 and 0 or v35
			if p29.lastTransparency then
				local v37 = v36 - p29.lastTransparency
				if not v30 and (v36 < 1 and p29.lastTransparency < 0.95) then
					local v38 = 2.8 * (v31 - p29.lastUpdate)
					local v39 = -v38
					v37 = math.clamp(v37, v39, v38)
				end
				v36 = p29.lastTransparency + v37
			else
				p29.transparencyDirty = true
			end
			local v40 = v_u_1.Round(v36, 2)
			v33 = math.clamp(v40, 0, 1)
		else
			v33 = 0
		end
		if p29.transparencyDirty or p29.lastTransparency ~= v33 then
			for v41, _ in pairs(p29.cachedParts) do
				v41.LocalTransparencyModifier = v33
			end
			p29.transparencyDirty = false
			p29.lastTransparency = v33
		end
	end
	p29.lastUpdate = v31
end
return v_u_2