-- Object: ReplicatedStorage.Ragdoll
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v1 = {}
local v_u_2 = game:GetService("Players")
local v3 = game:GetService("RunService")
local v_u_4 = game:GetService("CollectionService")
game:GetService("StarterGui")
local v_u_5 = require(script:WaitForChild("RigTypes"))
if not v3:IsServer() then
	script:WaitForChild("Event").OnClientEvent:Connect(function(p6, p7)
		local v8 = p6:FindFirstChild("Head")
		if v8 then
			workspace.CurrentCamera.CameraSubject = v8
		end
		p7:ChangeState(Enum.HumanoidStateType.Physics)
	end)
	function v1.Activate(_) -- name: Activate
		error("Ragdoll::Activate cannot be used from the client", 2)
	end
	function v1.SetPlayerDefault(_) -- name: SetPlayerDefault
		error("Ragdoll::SetPlayerDefault cannot be used from the client", 2)
	end
	return v1
end
local v_u_9 = Instance.new("RemoteEvent")
v_u_9.Name = "Event"
v_u_9.Parent = script
local v_u_10 = false
local function v_u_20(p11, p12) -- name: activateRagdoll
	-- upvalues: (copy) v_u_4, (copy) v_u_5, (copy) v_u_2, (copy) v_u_9
	assert(p12:IsDescendantOf(p11))
	if not v_u_4:HasTag(p11, "__Ragdoll_Active") then
		v_u_4:AddTag(p11, "__Ragdoll_Active")
		local v13 = v_u_5:GetAttachments(p11, p12)
		local v14 = v_u_2:GetPlayerFromCharacter(p11)
		if v14 then
			v_u_9:FireClient(v14, p11, p12)
		end
		p12:ChangeState(Enum.HumanoidStateType.Physics)
		for v15, v16 in pairs(v13) do
			local v17 = p11:FindFirstChild(v15)
			if not v17 then
				continue
			end
			local v18 = Instance.new("BallSocketConstraint")
			v18.Attachment0 = v16[1]
			v18.Attachment1 = v16[2]
			if v17.Name == "Head" then
				v18.LimitsEnabled = true
				v18.UpperAngle = 60
				v18.TwistLimitsEnabled = true
				v18.TwistLowerAngle = -60
				v18.TwistUpperAngle = 60
			end
			v18.Parent = v17
		end
		for _, v19 in pairs(p11:GetDescendants()) do
			if not v19:IsA("Motor6D") then
				continue
			end
			v19:Destroy()
		end
	end
end
local function v_u_25(p_u_21) -- name: onCharacterAdded
	-- upvalues: (ref) v_u_10, (copy) v_u_20
	local v_u_22 = p_u_21:FindFirstChildOfClass("Humanoid")
	if v_u_22 then
		v_u_22.BreakJointsOnDeath = not v_u_10
		v_u_22.Died:Connect(function()
			-- upvalues: (ref) v_u_10, (copy) v_u_22, (ref) v_u_20, (copy) p_u_21
			if v_u_10 then
				v_u_22.BreakJointsOnDeath = false
				v_u_20(p_u_21, v_u_22)
			end
		end)
	else
		p_u_21.ChildAdded:Connect(function(p_u_23)
			-- upvalues: (copy) p_u_21, (ref) v_u_10, (ref) v_u_20
			if p_u_23:IsA("Humanoid") then
				local v_u_24 = p_u_21
				p_u_23.BreakJointsOnDeath = not v_u_10
				p_u_23.Died:Connect(function()
					-- upvalues: (ref) v_u_10, (copy) p_u_23, (ref) v_u_20, (copy) v_u_24
					if v_u_10 then
						p_u_23.BreakJointsOnDeath = false
						v_u_20(v_u_24, p_u_23)
					end
				end)
			end
		end)
	end
end
local function v31(p26) -- name: onPlayerAdded
	-- upvalues: (copy) v_u_25, (ref) v_u_10, (copy) v_u_20
	p26.CharacterAdded:Connect(v_u_25)
	if p26.Character then
		local v_u_27 = p26.Character
		local v_u_28 = v_u_27:FindFirstChildOfClass("Humanoid")
		if v_u_28 then
			v_u_28.BreakJointsOnDeath = not v_u_10
			v_u_28.Died:Connect(function()
				-- upvalues: (ref) v_u_10, (copy) v_u_28, (ref) v_u_20, (copy) v_u_27
				if v_u_10 then
					v_u_28.BreakJointsOnDeath = false
					v_u_20(v_u_27, v_u_28)
				end
			end)
			return
		end
		v_u_27.ChildAdded:Connect(function(p_u_29)
			-- upvalues: (copy) v_u_27, (ref) v_u_10, (ref) v_u_20
			if p_u_29:IsA("Humanoid") then
				local v_u_30 = v_u_27
				p_u_29.BreakJointsOnDeath = not v_u_10
				p_u_29.Died:Connect(function()
					-- upvalues: (ref) v_u_10, (copy) p_u_29, (ref) v_u_20, (copy) v_u_30
					if v_u_10 then
						p_u_29.BreakJointsOnDeath = false
						v_u_20(v_u_30, p_u_29)
					end
				end)
			end
		end)
	end
end
v_u_2.PlayerAdded:Connect(v31)
local v_u_32 = v_u_10
for _, v33 in pairs(v_u_2:GetPlayers()) do
	v33.CharacterAdded:Connect(v_u_25)
	if not v33.Character then
		continue
	end
	local v_u_34 = v33.Character
	local v_u_35 = v_u_34:FindFirstChildOfClass("Humanoid")
	if v_u_35 then
		v_u_35.BreakJointsOnDeath = not v_u_32
		v_u_35.Died:Connect(function()
			-- upvalues: (ref) v_u_32, (copy) v_u_35, (copy) v_u_20, (copy) v_u_34
			if v_u_32 then
				v_u_35.BreakJointsOnDeath = false
				v_u_20(v_u_34, v_u_35)
			end
		end)
	else
		v_u_34.ChildAdded:Connect(function(p_u_36)
			-- upvalues: (copy) v_u_34, (ref) v_u_32, (copy) v_u_20
			if p_u_36:IsA("Humanoid") then
				local v_u_37 = v_u_34
				p_u_36.BreakJointsOnDeath = not v_u_32
				p_u_36.Died:Connect(function()
					-- upvalues: (ref) v_u_32, (copy) p_u_36, (ref) v_u_20, (copy) v_u_37
					if v_u_32 then
						p_u_36.BreakJointsOnDeath = false
						v_u_20(v_u_37, p_u_36)
					end
				end)
			end
		end)
	end
end
function v1.Activate(_, p38) -- name: Activate
	-- upvalues: (copy) v_u_20
	if typeof(p38) ~= "Instance" or not p38:IsA("Model") then
		error("bad argument #1 to \'Activate\' (Model expected, got " .. typeof(p38) .. ")", 2)
	end
	local v39 = p38:FindFirstChildOfClass("Humanoid")
	if not v39 then
		return warn("[Ragdoll] Could not ragdoll " .. p38:GetFullName() .. " because it has no Humanoid")
	end
	v_u_20(p38, v39)
end
function v1.SetPlayerDefault(_, p40) -- name: SetPlayerDefault
	-- upvalues: (ref) v_u_32, (copy) v_u_2
	if p40 ~= nil and typeof(p40) ~= "boolean" then
		error("bad argument #1 to \'SetPlayerDefault\' (boolean expected, got " .. typeof(p40) .. ")", 2)
	end
	v_u_32 = p40
	for _, v41 in pairs(v_u_2:GetPlayers()) do
		if not v41.Character then
			continue
		end
		local v42 = v41.Character:FindFirstChildOfClass("Humanoid")
		if not v42 then
			continue
		end
		v42.BreakJointsOnDeath = not v_u_32
	end
end
return v1