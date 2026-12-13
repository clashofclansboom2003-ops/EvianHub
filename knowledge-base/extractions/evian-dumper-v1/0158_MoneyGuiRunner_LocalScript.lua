-- Object: Players.Rvlxzzzzz23.PlayerGui.MoneyDisplayGui.MoneyGuiRunner
-- Class: LocalScript
-- Decompiled by executor if supported.

game:GetService("StarterGui")
local v1 = game.Players.LocalPlayer
local v2 = v1:WaitForChild("PlayerGui")
local v_u_3 = v1:WaitForChild("leaderstats"):WaitForChild("Money")
local v_u_4 = script.Parent:WaitForChild("Text")
local v_u_5 = v_u_4:WaitForChild("DropShadow")
local _ = workspace.CurrentCamera
local function v_u_8(p6) -- name: comma_value
	repeat
		local v7
		p6, v7 = string.gsub(p6, "^(-?%d+)(%d%d%d)", "%1,%2")
	until v7 == 0
	return p6
end
v_u_3.Changed:Connect(function() -- name: updateValue
	-- upvalues: (copy) v_u_4, (copy) v_u_8, (copy) v_u_3, (copy) v_u_5
	v_u_4.Text = "$" .. v_u_8(v_u_3.Value)
	v_u_5.Text = v_u_4.Text
end)
v_u_4.Text = "$" .. v_u_8(v_u_3.Value)
v_u_5.Text = v_u_4.Text
v_u_4.Visible = true
v2:SetTopbarTransparency(1)
task.wait(1)
v_u_4.Position = UDim2.new(1, -60, 0, 6)