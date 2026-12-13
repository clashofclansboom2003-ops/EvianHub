-- Object: ReplicatedStorage.Regions.RegionModule
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = {}
local v2 = {}
for v3 = 10, 0, -1 do
	for _, v4 in pairs(game.ReplicatedStorage.Regions:GetChildren()) do
		if not v4:IsA("BasePart") or v4.Priority.Value ~= v3 then
			continue
		end
		local v5 = {
			["CFrame"] = v4.CFrame,
			["Size"] = v4.Size,
			["Name"] = v4.Name
		}
		table.insert(v_u_1, v5)
	end
end
function v2.PosIsInRegion(_, p6, p7) -- name: PosIsInRegion
	-- upvalues: (copy) v_u_1
	for _, v8 in pairs(v_u_1) do
		if v8.Name ~= p7 then
			continue
		end
		local v9 = v8.CFrame:pointToObjectSpace(p6)
		if v9.X >= v8.Size.X / 2 or (v9.X <= v8.Size.X / -2 or (v9.Z >= v8.Size.Z / 2 or (v9.Z <= v8.Size.Z / -2 or (v9.Y >= v8.Size.Y / 2 or v9.Y <= v8.Size.Y / -2)))) then
			continue
		end
		return true
	end
end
function v2.GetRegion(_, p10) -- name: GetRegion
	-- upvalues: (copy) v_u_1
	for _, v11 in pairs(v_u_1) do
		local v12 = v11.CFrame:pointToObjectSpace(p10)
		if v12.X >= v11.Size.X / 2 or (v12.X <= v11.Size.X / -2 or (v12.Z >= v11.Size.Z / 2 or (v12.Z <= v11.Size.Z / -2 or (v12.Y >= v11.Size.Y / 2 or v12.Y <= v11.Size.Y / -2)))) then
			continue
		end
		return v11
	end
end
return v2