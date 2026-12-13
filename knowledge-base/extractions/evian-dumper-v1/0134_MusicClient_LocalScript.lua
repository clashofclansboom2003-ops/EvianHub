-- Object: Players.Rvlxzzzzz23.PlayerGui.Scripts.MusicClient
-- Class: LocalScript
-- Decompiled by executor if supported.

game:GetService("RunService")
local v1 = require(game.Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("ClientUserSettings"))
local v_u_2 = game.Players.LocalPlayer
local v_u_3 = v_u_2.Character or v_u_2.CharacterAdded:wait()
local v_u_4 = v_u_3:WaitForChild("HumanoidRootPart")
local v_u_5 = script.Alternate
game.ReplicatedStorage.Interaction.ActivateAlternate.OnClientEvent:connect(function(p6)
	-- upvalues: (copy) v_u_5
	v_u_5.Value = p6
end)
v_u_2.CharacterAdded:connect(function()
	-- upvalues: (ref) v_u_3, (copy) v_u_2, (ref) v_u_4
	v_u_3 = v_u_2.Character
	v_u_4 = v_u_3:WaitForChild("HumanoidRootPart")
end)
task.wait(1)
local v_u_7 = v_u_2.PlayerGui.ClientSounds
local v_u_8 = v_u_2:FindFirstChild("Music") or script.Music
v_u_8.Parent = v_u_2
local v_u_9 = script.Parent.CurrentRegion
v1.SettingsUpdated:Connect(function(p10)
	-- upvalues: (copy) v_u_8
	v_u_8.Value = p10.MusicEnabled
end)
v_u_8.Value = v1.GetSettings().MusicEnabled
function fadeOut(p11, p12) -- name: fadeOut
	for v13 = p11.Volume, 0, -p11.Volume / (p12 / 0.03) do
		p11.Volume = v13
		task.wait()
	end
	p11:Destroy()
end
local v_u_14 = nil
function doMusic() -- name: doMusic
	-- upvalues: (copy) v_u_2, (copy) v_u_7, (copy) v_u_8, (copy) v_u_5, (ref) v_u_14, (copy) v_u_9
	if v_u_2.Character and v_u_2.Character.Parent then
		if v_u_8.Value or v_u_5.Value then
			if v_u_14 then
				local v15 = v_u_14
				v_u_14 = nil
				fadeOut(v15, 0.4)
			end
			if not v_u_14 then
				if v_u_5.Value and v_u_7[v_u_9.Value]:FindFirstChild("Alternate") then
					local v16 = v_u_7:FindFirstChild(v_u_9.Value)
					if v16 then
						v16 = v_u_7[v_u_9.Value].Alternate:clone()
					end
					v_u_14 = v16
				else
					local v17 = v_u_7:FindFirstChild(v_u_9.Value)
					if v17 then
						v17 = v_u_7[v_u_9.Value]:clone()
					end
					v_u_14 = v17
				end
				if v_u_14 then
					v_u_14.Parent = v_u_7
					v_u_14:Play()
					return
				end
			end
		elseif v_u_14 then
			local v18 = v_u_14
			v_u_14 = nil
			fadeOut(v18, 0.2)
		end
	else
		fadeOut(v_u_7, 0.1)
	end
end
local v_u_19 = v_u_14
for _, v_u_20 in pairs(game.ReplicatedStorage.Regions.Music:GetChildren()) do
	local v_u_21 = v_u_20:clone()
	v_u_20.Changed:connect(function()
		-- upvalues: (copy) v_u_21, (copy) v_u_20, (ref) v_u_19
		v_u_21.SoundId = v_u_20.SoundId
		v_u_21.Volume = v_u_20.Volume
		v_u_21.PlaybackSpeed = v_u_20.PlaybackSpeed
		if v_u_19 and v_u_19.Name == v_u_21.Name then
			doMusic()
		end
	end)
	v_u_21.Parent = v_u_7
end
v_u_9.Changed:connect(doMusic)
v_u_8.Changed:connect(function()
	-- upvalues: (copy) v_u_5, (ref) v_u_19
	if v_u_5.Value and v_u_19 then
		v_u_19.Volume = v_u_19.Volume + 1
	else
		doMusic()
	end
end)
v_u_5.Changed:connect(function()
	-- upvalues: (copy) v_u_5, (copy) v_u_8
	if v_u_5.Value and not v_u_8.Value then
		doMusic()
	end
end)