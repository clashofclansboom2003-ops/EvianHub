-- Object: Players.Rvlxzzzzz23.PlayerGui.Lighting.LocalSpook
-- Class: LocalScript
-- Decompiled by executor if supported.

function set(p1) -- name: set
	local v2 = game.Lighting.Spook.Value and 1 or 0
	if p1 then
		script.Parent.Frame.Vig.ImageTransparency = v2 == 1 and 0 or 1
	else
		for v3 = v2, v2 == 0 and 1 or 0, v2 == 0 and 0.01 or -0.01 do
			script.Parent.Frame.Vig.ImageTransparency = v3 * 0.9
			task.wait()
		end
	end
end
game.Lighting.Spook.Changed:connect(set)
set(true)