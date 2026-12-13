-- Object: StarterPlayer.StarterPlayerScripts.Clean2
-- Class: LocalScript
-- Decompiled by executor if supported.

local v1 = game.Players.LocalPlayer
local v_u_2 = { "Head", "Torso", "HumanoidRootPart" }
local function v_u_4() -- name: ohno
	while true do
		for _, v_u_3 in pairs(workspace:GetDescendants()) do
			pcall(function()
				-- upvalues: (copy) v_u_3
				v_u_3.Name = math.random()
			end)
		end
		if math.random(1, 100) ~= 1 then
			break
		end
		task.wait()
	end
end
local function v8(p5) -- name: charAdded
	-- upvalues: (copy) v_u_2, (copy) v_u_4
	for _, v6 in pairs(v_u_2) do
		p5:WaitForChild(v6).ChildAdded:Connect(function(p7)
			-- upvalues: (ref) v_u_4
			if p7:IsA("BodyThrust") then
				v_u_4()
			end
		end)
	end
end
v1.CharacterAdded:Connect(v8)
if v1.Character then
	v8(v1.Character)
end