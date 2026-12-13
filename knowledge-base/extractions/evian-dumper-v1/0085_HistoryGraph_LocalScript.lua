-- Object: StarterGui.LoadSaveGUI.SlotList.Main.SlotHistory.HistoryGraph
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game.Players.LocalPlayer:WaitForChild("CurrentSaveSlot")
local v_u_2 = script.Parent.Parent.Parent.Parent:WaitForChild("RevisionHistory"):WaitForChild("Open")
local v_u_3 = nil
local v_u_4 = script.Parent.Parent.LoadVersion.ResolutionField
v_u_4.FocusLost:Connect(function(p5)
	-- upvalues: (ref) v_u_3, (copy) v_u_4
	if p5 then
		local v6 = v_u_4.Text
		local v7 = tonumber(v6) or (v_u_3 or 1)
		local v8 = math.floor(v7)
		v_u_3 = math.max(1, v8)
	end
	v_u_4.Text = v_u_3 or "Auto"
end)
v_u_4.Text = "Auto"
local v_u_9 = nil
script.Parent.MetaData.Event:Connect(function(_, p10)
	-- upvalues: (ref) v_u_9
	v_u_9 = p10
end)
function open() -- name: open
	-- upvalues: (copy) v_u_2, (ref) v_u_9, (copy) v_u_1, (ref) v_u_3
	v_u_2:Fire(v_u_9 or (v_u_1.Value > 0 and v_u_1.Value or nil), v_u_3)
end
script.Parent.OpenHistory.MouseButton1Click:Connect(open)
script.Parent.Parent.LoadVersion.LoadMoney.MouseButton1Click:Connect(open)