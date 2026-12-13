-- Object: Players.Rvlxzzzzz23.PlayerGui.Scripts.SetPlatformControls
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = require(script.Parent:WaitForChild("UserInput"))
function module(p2) -- name: module
	-- upvalues: (copy) v_u_1
	for _, v3 in pairs(p2) do
		setButton(v3, v_u_1.Device == "Gamepad")
	end
end
function setButton(p4, p5) -- name: setButton
	if p5 then
		p4.PlatformButton.Visible = true
		p4.TextLabel.Size = UDim2.new(1, -p4.PlatformButton.Size.X.Offset, 1, 0)
		p4.TextLabel.Position = UDim2.new(0, p4.PlatformButton.Size.X.Offset, 0, 0)
	else
		p4.PlatformButton.Visible = false
		p4.TextLabel.Size = UDim2.new(1, 0, 1, 0)
		p4.TextLabel.Position = UDim2.new(0, 0, 0, 0)
	end
end
return module