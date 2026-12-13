-- Object: Players.Rvlxzzzzz23.PlayerGui.LoadSaveGUI.LoadSaveClient.LocalScript
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game.Players.LocalPlayer
local v_u_2 = nil
local v_u_3 = nil
local v_u_4 = script.Parent.CurrentSaveSlot
local function v7(p5, p6) -- name: OnInvoke
	-- upvalues: (ref) v_u_2, (ref) v_u_3, (copy) v_u_4, (copy) v_u_1
	if v_u_2 then
		if p6 == v_u_2 then
			v_u_3 = p5
			v_u_4.Value = p5
			return
		end
		game.ReplicatedStorage.Transactions.AddLog:InvokeServer("Exploit", v_u_1.Name .. " attempted to set currentsave value with wrong pass " .. tostring(p6))
		print("K7" .. debug.traceback())
		v_u_1:Kick()
	elseif p6 == "zebras" then
		v_u_2 = p5
		return
	end
end
v_u_4.Set.OnInvoke = v7
v_u_4.Changed:connect(function()
	-- upvalues: (copy) v_u_4, (ref) v_u_3, (copy) v_u_1
	if v_u_4.Value ~= v_u_3 then
		game.ReplicatedStorage.Transactions.AddLog:InvokeServer("Exploit", v_u_1.Name .. " attempted to locally force set currentsave value")
		print("K8" .. debug.traceback())
		v_u_1:Kick()
	end
end)
local v_u_8 = false
function ban(p9) -- name: ban
	-- upvalues: (ref) v_u_8
	if not v_u_8 then
		v_u_8 = true
		game.ReplicatedStorage.Interaction.Ban:FireServer(p9)
	end
end
if not (game.ReplicatedStorage.Transactions.GetPermissions:InvokeServer() or {}).ExploitCheckExempt then
	game.Players.LocalPlayer.Backpack.ChildAdded:connect(function(p10)
		if p10:IsA("HopperBin") then
			p10:Destroy()
		end
	end)
	for _, v_u_11 in pairs(game.Workspace.Water:GetChildren()) do
		if not v_u_11:IsA("Part") or v_u_11.CanCollide then
			continue
		end
		v_u_11.Changed:connect(function()
			-- upvalues: (copy) v_u_11
			local _ = v_u_11.CanCollide
		end)
	end
	for _, v_u_12 in pairs(game.Workspace.Region_MazeCave:GetChildren()) do
		if not (v_u_12:IsA("Part") and v_u_12.Locked) then
			continue
		end
		v_u_12.Changed:connect(function()
			-- upvalues: (copy) v_u_12
			if not v_u_12.Locked then
				ban("Maze unlock")
			end
		end)
	end
	game.Workspace:WaitForChild("PlayerModels").ChildAdded:connect(function(p_u_13)
		task.wait()
		if p_u_13:FindFirstChild("Configuration") and p_u_13.Configuration:FindFirstChild("MaxSpeed") then
			local v_u_14 = p_u_13.Configuration.MaxSpeed.Value
			p_u_13.Configuration.MaxSpeed.Changed:connect(function()
				-- upvalues: (copy) p_u_13, (copy) v_u_14
				local _ = p_u_13.Configuration.MaxSpeed.Value == v_u_14
			end)
		end
	end)
end
function backpackClean() -- name: backpackClean
	for _, v15 in pairs(game.Players:GetPlayers()) do
		if v15 == game.Players.LocalPlayer or not v15:FindFirstChild("Backpack") then
			continue
		end
		v15.Backpack:Destroy()
	end
end
game.Players.PlayerAdded:connect(backpackClean)
backpackClean()
task.wait(2)
local function v18() -- name: kick
	game.Players.LocalPlayer:Kick()
	while true do
		repeat
			local v16 = tick()
			local v17 = math.sin(v16)
			math.cos(v17)
		until math.random(1, 1000) == 1
		task.wait()
	end
end
local v19 = game.ReplicatedStorage.Interaction:FindFirstChild("Ban")
if v19 then
	v19.AncestryChanged:Connect(v18)
else
	v18()
end