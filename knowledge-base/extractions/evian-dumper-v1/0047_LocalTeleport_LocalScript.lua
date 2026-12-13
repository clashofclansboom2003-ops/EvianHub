-- Object: StarterGui.Scripts.Respawn.Teleport.LocalTeleport
-- Class: LocalScript
-- Decompiled by executor if supported.

local _ = game.Players.LocalPlayer
local v_u_1 = require(game.ReplicatedStorage:WaitForChild("Util"):WaitForChild("PhysicsUtil"))
bin = script.Parent
function teleportPlayer(p2) -- name: teleportPlayer
	-- upvalues: (copy) v_u_1
	local v3 = game.Players.LocalPlayer
	if v3 ~= nil and v3.Character ~= nil then
		local v4 = v3.Character
		local v5 = v4.HumanoidRootPart
		local v6 = v_u_1.TeleportCharacter
		local v7 = CFrame.new
		local v8 = p2.x
		local v9 = p2.y + 7
		local v10 = p2.z
		v6(v4, v7((Vector3.new(v8, v9, v10))) * (v5.CFrame - v5.CFrame.p))
	end
end
enabled = true
function onButton1Down(p11) -- name: onButton1Down
	if enabled then
		if game.Players.LocalPlayer ~= nil then
			enabled = false
			local v12 = p11.Hit
			local _ = v12.lookVector
			teleportPlayer(v12.p)
			enabled = true
		end
	else
		return
	end
end
function onSelected(p_u_13) -- name: onSelected
	p_u_13.Icon = "rbxasset://textures\\ArrowCursor.png"
	p_u_13.Button1Down:connect(function()
		-- upvalues: (copy) p_u_13
		onButton1Down(p_u_13)
	end)
end
bin.Selected:connect(onSelected)