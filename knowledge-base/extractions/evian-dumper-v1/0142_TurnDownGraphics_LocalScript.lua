-- Object: Players.Rvlxzzzzz23.PlayerGui.Scripts.TurnDownGraphics
-- Class: LocalScript
-- Decompiled by executor if supported.

local v1 = game:GetService("RunService")
local v2 = 0
task.wait()
if script.Parent.Parent.ServerInitializing.Initializing.Value then
	script.Parent.Parent.ServerInitializing.Initializing.Changed:wait()
end
while true do
	local v3 = tick()
	local v4 = 100
	while tick() - v2 > 600 and v4 > 0.125 do
		local v5 = tick()
		v1.RenderStepped:wait()
		v4 = tick() - v5
		if tick() - v3 > 20 then
			game.ReplicatedStorage.Notices.SendUserNotice:Fire("It looks like your are experiencing a low framerate. Try turning down your graphics quality by going the ROBLOX menu -> Game Settings -> Graphics Quality")
			v2 = tick()
		end
		task.wait(1)
	end
	task.wait(1)
end