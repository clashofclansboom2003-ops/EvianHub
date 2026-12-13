-- Object: Players.Rvlxzzzzz23.PlayerGui.Scripts.Respawn
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game.Players.LocalPlayer
local v_u_2 = v_u_1.Character or v_u_1.CharacterAdded:wait()
local v_u_3 = script.Teleport
v_u_3.Parent = nil
function respawn() -- name: respawn
	-- upvalues: (ref) v_u_2, (copy) v_u_1, (copy) v_u_3
	v_u_2 = v_u_1.Character
	task.wait()
	if (game.ReplicatedStorage.Transactions.GetPermissions:InvokeServer() or {}).TeleportTool then
		task.wait(0.5)
		v_u_3:Clone().Parent = game.Players.LocalPlayer.Backpack
	end
end
v_u_1.CharacterAdded:connect(respawn)
script.ManualRespawn.Event:connect(respawn)
respawn()