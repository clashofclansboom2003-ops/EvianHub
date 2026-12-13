-- Object: ReplicatedStorage.Util.PhysicsUtil
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = {}
local v_u_2 = game:GetService("RunService"):IsClient()
function v_u_1.TeleportCharacter(p3, p4) -- name: TeleportCharacter
	-- upvalues: (copy) v_u_1, (copy) v_u_2
	local v5 = p3.PrimaryPart
	local v6 = v_u_1.GetVehicle(p3)
	if v6 then
		for _, v7 in pairs(v6:GetDescendants()) do
			if v_u_2 or (not v7:IsA("Attachment") or v7.Name ~= "HitchAttachment") then
				if not v_u_2 or (v7.Name ~= "HitchedTrailer" or not (v7:IsA("ObjectValue") and (v7.Value and v7.Value:FindFirstChild("ButtonRemote_HitchButton")))) then
					continue
				end
				game.ReplicatedStorage.Interaction.RemoteProxy:FireServer(v7.Value.ButtonRemote_HitchButton)
			else
				v7:Destroy()
			end
		end
		v6:PivotTo(p4 * v5.CFrame:toObjectSpace(v6.PrimaryPart.CFrame))
	end
	p3:PivotTo(p4)
end
function v_u_1.GetVehicle(p8) -- name: GetVehicle
	local v9 = p8.Humanoid.SeatPart
	if v9 and not v9.Anchored then
		return v9.Parent
	end
end
function v_u_1.GetMechanismAssemblyParts(p10) -- name: GetMechanismAssemblyParts
	local v11 = p10.PrimaryPart or (p10:FindFirstChild("Main") or p10:FindFirstChildWhichIsA("BasePart"))
	if not v11 then
		warn("Couldn\'t find main part for mechanism: ", p10)
		return {}
	end
	local v12 = {
		[v11] = v11:GetConnectedParts(true)
	}
	local v13 = { v11 }
	for _, v14 in pairs(p10:GetDescendants()) do
		if not v14:IsA("BasePart") then
			continue
		end
		local v15 = false
		for v16, v17 in pairs(v12) do
			if not table.find(v17, v14) and v14 ~= v16 then
				continue
			end
			v15 = true
		end
		if v15 then
			break
		end
		table.insert(v13, v14)
		v12[v14] = v14:GetConnectedParts(true)
	end
	return v13
end
return v_u_1