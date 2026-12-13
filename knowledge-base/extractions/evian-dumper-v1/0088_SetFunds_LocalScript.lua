-- Object: StarterGui.LoadSaveGUI.SlotList.Main.SetFunds.SetFunds
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = script.Parent.FundsSet
local v_u_2 = 0
v_u_1.FocusLost:connect(function(p3)
	-- upvalues: (copy) v_u_1, (ref) v_u_2
	if p3 then
		local v4 = v_u_1.Text
		p3 = tonumber(v4)
	end
	if p3 then
		v_u_1.Text = "SETTING"
		game.ReplicatedStorage.Transactions.ClientToServer.ASet:InvokeServer(p3)
	else
		v_u_1.Text = v_u_2
	end
end)
game.ReplicatedStorage.Transactions.ServerToClient.FundsChanged.OnClientEvent:connect(function(p5)
	-- upvalues: (copy) v_u_1, (ref) v_u_2
	task.wait()
	v_u_1.Text = p5
	v_u_2 = p5
end)