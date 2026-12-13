-- Object: Players.Rvlxzzzzz23.PlayerGui.Scripts.SetSelectedButton.UpdateSelectedButton
-- Class: LocalScript
-- Decompiled by executor if supported.

local v1 = game:GetService("GuiService")
local v2 = script.Parent.ButtonIsSelected
local v3 = script.Parent.SelectedButton
v1.AutoSelectGuiEnabled = false
v1.GuiNavigationEnabled = true
function absoluteVisible(p4) -- name: absoluteVisible
	if p4:IsA("GuiObject") then
		return not p4.Visible or p4.Parent and absoluteVisible(p4.Parent) or not p4.Parent and false
	else
		return p4:IsA("ScreenGui") and true or false
	end
end
while true do
	task.wait()
	local v5 = v1.SelectedObject
	v3.Value = v5
	if v5 and not absoluteVisible(v5) then
		v1.SelectedObject = nil
		v5 = nil
	end
	v2.Value = v5 and true or false
end