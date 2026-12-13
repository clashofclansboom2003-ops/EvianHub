-- Object: ReplicatedStorage.Interaction.InteractionPermission
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("RunService"):IsServer()
local v2 = require(game.ReplicatedStorage:WaitForChild("Util"):WaitForChild("TransientFunctionCache"))
local v_u_3 = v_u_1 and require(game.ServerScriptService.Stats.UserSettings) or require(game.Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("ClientUserSettings"))
local v_u_4 = {
	["Collisions"] = true,
	["Sit"] = true,
	["Save"] = true
}
local v_u_5 = {
	["MutualPermissions"] = v_u_4
}
local v_u_6 = nil
if v_u_1 then
	function game.ReplicatedStorage.Interaction.ClientGetUserPermissions.OnServerInvoke(p7, p8, p9)
		-- upvalues: (copy) v_u_5
		local v10 = game.Players:GetPlayerByUserId(p8)
		if v10 then
			return v_u_5:IsInteractionTypePermitted(p7, v10, p9)
		else
			return false
		end
	end
else
	v_u_6 = v2:New(function(...)
		return game.ReplicatedStorage.Interaction.ClientGetUserPermissions:InvokeServer(...)
	end, 1, {
		["ReturnOldResultInsteadOfYielding"] = true
	})
end
function v_u_5.UserCanInteract(p11, p12, p13, p14) -- name: UserCanInteract
	-- upvalues: (copy) v_u_1, (ref) v_u_6
	if p13 then
		if p13:FindFirstChild("DestroyTag") then
			return false
		elseif p13:FindFirstChild("NoInteract") then
			return false
		else
			local v15 = p13:FindFirstChild("Owner")
			if v15 then
				if v15.Value == p12 then
					if p12:FindFirstChild("CurrentlySavingOrLoading") and not p12.CurrentlySavingOrLoading.HardReload.Value then
						return true
					else
						return false, p12
					end
				else
					if p13:FindFirstChild("BoxItemName") and (p13.Owner:FindFirstChild("LastInteraction") and workspace.DistributedGameTime - p13.Owner.LastInteraction.Value > 4) then
						return true
					end
					local v16 = v15.Value
					if v16 and not v16:IsA("Player") then
						v16 = nil
					end
					if not (v16 and (v16.Parent and v16.Character)) then
						return (not v15:FindFirstChild("OwnerString") or v15.OwnerString.Value == "") and true or false
					end
					if not v16:FindFirstChild("CurrentlySavingOrLoading") or (v16.CurrentlySavingOrLoading.Value or v16.CurrentlySavingOrLoading.HardReload.Value) then
						return false
					end
					if v_u_1 then
						if p13:IsA("Tool") and p13.Parent == p12.Character then
							return true
						end
						if p11:IsInteractionTypePermitted(p12, v16, p14) then
							return true
						end
					else
						if not p14 then
							warn("Nil client interactiont type: ")
							print(debug.traceback())
						end
						local v17 = v_u_6
						local v18 = v16.UserId
						if v17:Get(tostring(v18), p14) then
							return true
						end
					end
					return false, v16
				end
			else
				warn("No item owner found for " .. p13:GetFullName())
				return true
			end
		end
	else
		warn("Attempt to call permission on nil value from " .. p12.Name)
		return false
	end
end
function v_u_5.IsInteractionTypePermitted(p19, p20, p21, p22) -- name: IsInteractionTypePermitted
	-- upvalues: (copy) v_u_4
	if p20 == p21 then
		return true
	end
	if not p22 then
		warn("No permission type given for IsInteractionTypePermitted: ", debug.traceback())
		return false
	end
	if typeof(p22) == "table" then
		for _, v23 in pairs(p22) do
			if not p19:IsInteractionTypePermitted(p20, p21, v23) then
				continue
			end
			return true
		end
		return false
	end
	if v_u_4[p22] then
		local v24 = p19:GetUserPermissions(p21, p20)
		local v25
		if v24 then
			local v26 = v24.GlobalPermissions or {}
			v25 = v24[p22] or v26[p22]
		else
			v25 = false
		end
		if not v25 then
			return false
		end
	end
	local v27 = p19:GetUserPermissions(p20, p21)
	if not v27 then
		return false
	end
	local v28 = v27.GlobalPermissions or {}
	return v27[p22] or v28[p22]
end
function v_u_5.GetTimeSinceLastPermissionUpdate(p29, p30, p31) -- name: GetTimeSinceLastPermissionUpdate
	if typeof(p31) ~= "Player" then
		p31 = p31:FindFirstChild("Owner")
		if p31 then
			p31 = p31.Value
		end
	end
	if not p31 then
		return 0
	end
	if p30 == p31 then
		return 0
	end
	local v32 = p29:GetUserPermissions(p30, p31).LastUpdate
	local v33 = p29:GetUserPermissions(p31, p30)
	if v33 and (v33.LastUpdate and (not v32 or v32 < v33.LastUpdate)) then
		v32 = v33.LastUpdate
	end
	return not v32 and 0 or os.time() - v32
end
function v_u_5.GetUserPermissions(_, p34, p35) -- name: GetUserPermissions
	-- upvalues: (copy) v_u_1, (copy) v_u_3
	if v_u_1 then
		local v36 = v_u_3.Get(p35)
		if not v36 then
			return {}
		end
		local v37 = v36.UserPermissionList
		local v38 = p34.UserId
		local v39 = v37[tostring(v38)] or {}
		v39.GlobalPermissions = v36.GlobalPermissionList
		v39.LastUpdate = v36.LastPermissionsUpdate
		return v39
	end
	if p35 == game.Players.LocalPlayer then
		local v40 = v_u_3.GetSettings()
		local v41 = {}
		local v42 = pairs
		local v43
		if v40.UserPermissionList then
			local v44 = v40.UserPermissionList
			local v45 = p34.UserId
			v43 = v44[tostring(v45)] or {}
		else
			v43 = {}
		end
		for v46, v47 in v42(v43) do
			v41[v46] = v47
		end
		v41.GlobalPermissions = v40.GlobalPermissionList
		v41.LastUpdate = v40.LastPermissionsUpdate
		return v41
	end
	if p34 == game.Players.LocalPlayer then
		local v48 = v_u_3.GetPermissions()
		local v49 = p35.UserId
		return v48[tostring(v49)] or {}
	end
end
return v_u_5