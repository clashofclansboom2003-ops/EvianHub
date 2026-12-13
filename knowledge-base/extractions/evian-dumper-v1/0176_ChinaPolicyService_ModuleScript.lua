-- Object: ReplicatedStorage.ChinaPolicyService
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v1 = {}
local v2 = game:GetService("RunService")
local v_u_3 = game:GetService("Players")
local v_u_4 = game:GetService("PolicyService")
local v_u_5 = false
local v_u_6 = Instance.new("BindableEvent")
local v_u_7 = Instance.new("BindableEvent")
local v_u_8 = false
local function v_u_14(p9, p10) -- name: retry
	for v11 = 1, p9 do
		local v12, v13 = pcall(p10)
		if v12 then
			return v13
		end
		task.wait(v11 / 2)
	end
end
local v_u_15 = {}
local function v_u_18(p_u_16) -- name: getPolicyActive
	-- upvalues: (copy) v_u_15, (ref) v_u_8, (copy) v_u_14, (copy) v_u_4, (copy) v_u_3
	if v_u_15[p_u_16] == nil then
		local v17
		if v_u_8 then
			v17 = true
		else
			v17 = v_u_14(3, function()
				-- upvalues: (ref) v_u_4, (copy) p_u_16
				return v_u_4:GetPolicyInfoForPlayerAsync(p_u_16).IsSubjectToChinaPolicies
			end)
			if not v17 and p_u_16.UserId > 0 then
				v17 = v_u_14(3, function()
					-- upvalues: (copy) p_u_16
					return p_u_16:IsInGroup(9170755)
				end)
			end
		end
		if p_u_16.Parent == v_u_3 then
			v_u_15[p_u_16] = v17 or false
		end
	end
	return v_u_15[p_u_16]
end
v_u_3.PlayerRemoving:Connect(function(p19)
	-- upvalues: (copy) v_u_15
	v_u_15[p19] = nil
end)
local v_u_20
if v2:IsServer() then
	v_u_20 = v_u_8
	if v_u_20 then
		v_u_5 = true
	else
		local v_u_21 = nil
		local function v23(p22) -- name: onPlayerAdded
			-- upvalues: (ref) v_u_21, (ref) v_u_20, (copy) v_u_18, (ref) v_u_5, (copy) v_u_6, (copy) v_u_7
			if v_u_21 then
				v_u_21:Disconnect()
				v_u_21 = nil
				v_u_20 = v_u_18(p22)
				v_u_5 = true
				if v_u_20 then
					v_u_6:Fire(v_u_20)
				end
				v_u_7:Fire(v_u_20)
			end
		end
		v_u_21 = v_u_3.PlayerAdded:Connect(v23)
		if #v_u_3:GetPlayers() > 0 then
			local v24 = v_u_3:GetPlayers()[1]
			if v_u_21 then
				v_u_21:Disconnect()
				v_u_21 = nil
				local v25 = v_u_18(v24)
				local v26 = true
				if v25 then
					v_u_6:Fire(v25)
				end
				v_u_7:Fire(v25)
				v_u_5 = v26
				v_u_20 = v25
			end
		end
	end
else
	v_u_20 = v_u_18(v_u_3.LocalPlayer)
	v_u_5 = true
end
function v1.IsActive(_) -- name: IsActive
	-- upvalues: (ref) v_u_20
	return v_u_20
end
function v1.IsReady(_) -- name: IsReady
	-- upvalues: (ref) v_u_5
	return v_u_5
end
function v1.WaitForReady(_) -- name: WaitForReady
	-- upvalues: (ref) v_u_5, (ref) v_u_20, (copy) v_u_7
	if v_u_5 then
		return v_u_20
	else
		return v_u_7.Event:Wait()
	end
end
v1.Changed = v_u_6.Event
function v1.IsActiveForPlayer(_, p27) -- name: IsActiveForPlayer
	-- upvalues: (copy) v_u_18
	if typeof(p27) ~= "Instance" or not p27:IsA("Player") then
		error("bad argument #1 to \'IsActiveForPlayer\' (Player expected, got " .. typeof(p27) .. ")", 2)
	end
	return v_u_18(p27)
end
return v1