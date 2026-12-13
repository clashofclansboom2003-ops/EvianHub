-- Object: Players.Rvlxzzzzz23.PlayerGui.Scripts.SetSelectedButton
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = require(script.Parent:WaitForChild("UserInput"))
function module(p2) -- name: module
	-- upvalues: (copy) v_u_1
	if v_u_1.IsGamePadEnabled() then
		game:GetService("GuiService").SelectedObject = p2
	end
end
return module