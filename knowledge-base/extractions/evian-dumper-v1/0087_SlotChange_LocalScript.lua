-- Object: StarterGui.LoadSaveGUI.SlotList.Main.LoadVersion.SlotChange
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game.Players.LocalPlayer:WaitForChild("CurrentSaveSlot")
v_u_1.Changed:connect(function()
	-- upvalues: (copy) v_u_1
	if v_u_1.Value == -1 then
		script.Parent.Visible = false
	else
		script.Parent.Visible = true
	end
end)
script.Parent.Visible = false