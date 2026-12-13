-- Object: ReplicatedStorage.Interaction.CanPlace
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = {}
local v_u_2 = require(game.ReplicatedStorage.Interaction.InteractionPermission)
function v_u_1.GetPlayerLand(_, p3, p4) -- name: GetPlayerLand
	-- upvalues: (copy) v_u_2
	local v5 = {}
	for _, v6 in pairs(workspace.Properties:GetChildren()) do
		if not (v6.Owner.Value and v_u_2:UserCanInteract(p3, v6, p4)) then
			continue
		end
		for _, v7 in pairs(v6:GetChildren()) do
			if not v7:IsA("BasePart") then
				continue
			end
			local v8 = {}
			local v9 = v7.Position.X + v7.Size.X / 2
			local v10 = v7.Position.X - v7.Size.X / 2
			local v11 = math.min(v9, v10)
			local v12 = v7.Position.Y
			local v13 = v7.Position.Z + v7.Size.Z / 2
			local v14 = v7.Position.Z - v7.Size.Z / 2
			local v15 = math.min(v13, v14)
			v8.minBounds = Vector3.new(v11, v12, v15)
			local v16 = v7.Position.X + v7.Size.X / 2
			local v17 = v7.Position.X - v7.Size.X / 2
			local v18 = math.max(v16, v17)
			local v19 = v7.Position.Y + 100
			local v20 = v7.Position.Z + v7.Size.Z / 2
			local v21 = v7.Position.Z - v7.Size.Z / 2
			local v22 = math.max(v20, v21)
			v8.maxBounds = Vector3.new(v18, v19, v22)
			v8.owner = v6.Owner.Value
			table.insert(v5, v8)
		end
	end
	return v5
end
local function v_u_29(p23, p24) -- name: posIsInland
	local v25 = false
	local v26 = nil
	for _, v27 in pairs(p24) do
		local v28
		if p23.X >= v27.minBounds.X and (p23.X <= v27.maxBounds.X and (p23.Z >= v27.minBounds.Z and p23.Z <= v27.maxBounds.Z)) then
			v28 = p23.Y >= v27.minBounds.Y
		else
			v28 = false
		end
		v25 = v25 or v28
		if not v28 then
			continue
		end
		v26 = v27.owner
	end
	return v25, v26
end
function v_u_1.CanPlace(_, p30, p31, p32) -- name: CanPlace
	-- upvalues: (copy) v_u_1, (copy) v_u_29
	if not p31 then
		return false
	end
	local v33 = p32.PermissionType
	local v34 = p32.Land or v_u_1:GetPlayerLand(p30, v33)
	if #v34 == 0 then
		return false
	end
	local v35 = true
	if typeof(p31) == "Vector3" then
		return v_u_29(p31, v34)
	end
	local v36 = p30
	for _, v37 in pairs(p31:GetChildren()) do
		if v37:IsA("BasePart") then
			local v38
			v38, v36 = v_u_29(v37.Position, v34)
			v35 = v35 and v38
		elseif v37:IsA("Model") then
			local v39, v40 = v_u_1:CanPlace(p30, v37, p32)
			v35 = v35 and v39
			v36 = v40 or v36
		end
		if v35 then
			continue
		end
	end
	return v35, v36
end
return v_u_1