-- Object: Players.Rvlxzzzzz23.PlayerGui.ClientSounds.RemoteClientSound
-- Class: LocalScript
-- Decompiled by executor if supported.

game.ReplicatedStorage:WaitForChild("Interaction"):WaitForChild("RemoteClientSound").OnClientEvent:Connect(function(p1) -- name: play
	local v2 = script.Parent:FindFirstChild(p1)
	if v2 then
		v2:Play()
	else
		warn("Couldn\'t find client sound: ", p1)
	end
end)