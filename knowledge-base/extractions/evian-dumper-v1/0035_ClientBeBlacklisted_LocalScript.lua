-- Object: StarterPlayer.StarterPlayerScripts.ClientBeBlacklisted
-- Class: LocalScript
-- Decompiled by executor if supported.

game:GetService("RunService")
game:GetService("UserInputService")
local v_u_1 = require(game.ReplicatedStorage.Interaction.InteractionPermission)
local v2 = require(game.Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("ClientUserSettings"))
local v_u_3 = game.Players.LocalPlayer
local v_u_4 = v_u_3.Character or v_u_3.CharacterAdded:wait()
v_u_3.CharacterAdded:connect(function()
	-- upvalues: (ref) v_u_4, (copy) v_u_3
	v_u_4 = v_u_3.Character
end)
local v_u_5 = {}
local v_u_6 = {}
function makeWalls(p_u_7) -- name: makeWalls
	-- upvalues: (ref) v_u_4, (copy) v_u_3, (copy) v_u_6
	local v8 = {
		["Player"] = p_u_7,
		["WallParts"] = {}
	}
	for _, v9 in pairs(workspace.Properties:GetChildren()) do
		if v9.Owner.Value ~= p_u_7 then
			continue
		end
		for _, v10 in pairs(v9:GetChildren()) do
			if not v10:IsA("BasePart") then
				continue
			end
			for v11 = 0, 3 do
				local v12 = Instance.new("Part")
				v12.Name = "BlacklistWall"
				v12.Anchored = true
				v12.Transparency = workspace:FindFirstChild("IsTest") and 0.5 or 1
				v12.BrickColor = BrickColor.Red()
				local v13 = v10.Size.X + 20
				v12.Size = Vector3.new(v13, 1000, 2)
				v12.CFrame = v10.CFrame * CFrame.Angles(0, 1.5707963267948966 * v11, 0) * CFrame.new(0, 500, v10.Size.X / 2 + 10)
				v12.Parent = workspace.Effects
				v12.Touched:connect(function(p14)
					-- upvalues: (ref) v_u_4, (ref) v_u_3, (copy) p_u_7
					if p14.Parent == v_u_4 then
						v_u_3.PlayerGui.ClientSounds.Err:Play()
						game.ReplicatedStorage.Notices.SendUserNotice:Fire(p_u_7.Name .. " doesn\'t want visitors now!")
					end
				end)
				local v15 = v8.WallParts
				table.insert(v15, v12)
			end
		end
	end
	local v16 = v_u_6
	table.insert(v16, v8)
end
function removeWalls(p17) -- name: removeWalls
	for _, v18 in pairs(p17.WallParts) do
		v18:Destroy()
	end
end
function checkIfPlayerNeedsToBeKicked(p19) -- name: checkIfPlayerNeedsToBeKicked
	-- upvalues: (ref) v_u_4, (copy) v_u_3
	for _, v20 in pairs(workspace.Properties:GetChildren()) do
		if v20.Owner.Value ~= p19 then
			continue
		end
		for _, v21 in pairs(v20:GetChildren()) do
			if not v21:IsA("BasePart") then
				continue
			end
			local v22 = v_u_4:FindFirstChild("HumanoidRootPart")
			if not v22 then
				continue
			end
			local v23 = v22.Position
			local v24 = v21.Position
			local v25 = v23.X - v24.X
			local v26 = math.abs(v25)
			local v27 = v23.Z - v24.Z
			local v28 = math.abs(v27)
			if math.max(v26, v28) >= v21.Size.X / 2 + 10 then
				continue
			end
			v_u_4.Humanoid.Jump = true
			v_u_3.PlayerGui.ClientSounds.Err:Play()
			game.ReplicatedStorage.Notices.SendUserNotice:Fire(p19.Name .. " doesn\'t want visitors now!")
			return
		end
	end
end
local v_u_29 = false
local v_u_30 = false
function updateListBlackList(p31) -- name: updateListBlackList
	-- upvalues: (ref) v_u_30, (ref) v_u_29, (copy) v_u_3, (copy) v_u_1, (copy) v_u_5, (copy) v_u_6
	v_u_30 = v_u_30 or p31
	if v_u_29 then
		return
	else
		v_u_29 = true
		task.wait(0.5)
		v_u_29 = false
		local v32 = v_u_30
		v_u_30 = false
		for _, v33 in pairs(game.Players:GetPlayers()) do
			if v33 == v_u_3 then
				continue
			end
			if v_u_1:IsInteractionTypePermitted(v_u_3, v33, "Visit") then
				v32 = v32 or v_u_5[v33] == "Yes"
				v_u_5[v33] = "No"
			else
				v32 = v32 or v_u_5[v33] == "No"
				v_u_5[v33] = "Yes"
			end
		end
		if v32 then
			for v34 = #v_u_6, 1, -1 do
				removeWalls(v_u_6[v34])
				table.remove(v_u_6, v34)
			end
			for v35, v36 in pairs(v_u_5) do
				if v35.Parent then
					if v36 ~= "Yes" then
						continue
					end
					makeWalls(v35)
					checkIfPlayerNeedsToBeKicked(v35)
				else
					v_u_5[v35] = nil
				end
			end
		end
	end
end
v2.PermissionsUpdated:Connect(function()
	updateListBlackList()
end)
game.Players.DescendantAdded:connect(updateListBlackList)
game.Players.DescendantRemoving:connect(updateListBlackList)
game.Workspace.Properties.DescendantAdded:connect(function()
	updateListBlackList(true)
end)
for _, v37 in pairs(workspace.Properties:GetChildren()) do
	if not v37:FindFirstChild("Owner") then
		continue
	end
	v37.Owner.Changed:connect(function()
		updateListBlackList(true)
	end)
end