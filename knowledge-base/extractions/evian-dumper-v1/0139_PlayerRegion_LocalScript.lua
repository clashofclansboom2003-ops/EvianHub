-- Object: Players.Rvlxzzzzz23.PlayerGui.Scripts.PlayerRegion
-- Class: LocalScript
-- Decompiled by executor if supported.

game:GetService("RunService")
local v_u_1 = game.Players.LocalPlayer
local v_u_2 = v_u_1.Character or v_u_1.CharacterAdded:wait()
local v_u_3 = v_u_1.Character:WaitForChild("Humanoid")
local v_u_4 = v_u_2:WaitForChild("HumanoidRootPart")
v_u_1.CharacterAdded:connect(function()
	-- upvalues: (ref) v_u_2, (copy) v_u_1, (ref) v_u_3, (ref) v_u_4
	v_u_2 = v_u_1.Character
	v_u_3 = v_u_2:WaitForChild("Humanoid")
	v_u_4 = v_u_2:WaitForChild("HumanoidRootPart")
end)
local v5 = script.Parent.CurrentRegion
local v6 = require(game.ReplicatedStorage.Regions.RegionModule)
task.wait(1)
local v7 = v_u_3
local v8 = v_u_4
local v9 = v_u_2
local v10 = nil
while task.wait(0.2) do
	local v11
	if v9 and (v8 and (v9.Parent and v8.Parent)) then
		v11 = v6:GetRegion(v8.Position)
		if v11 and (not v10 or v10.Name ~= v11.Name) then
			v5.Value = v11.Name
			game.ReplicatedStorage.Regions.ClientChangedRegion:FireServer(v11.Name)
		else
			v11 = v10
		end
		if v7.Health <= 0 then
			game.ReplicatedStorage.Regions.ClientChangedRegion:FireServer("")
		end
	else
		v11 = v10
	end
	v10 = v11
end