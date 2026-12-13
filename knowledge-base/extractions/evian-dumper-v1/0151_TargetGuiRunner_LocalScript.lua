-- Object: Players.Rvlxzzzzz23.PlayerGui.TargetGui.TargetGuiRunner
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = script.Parent:WaitForChild("Cross")
local v_u_2 = script.Parent:WaitForChild("Active")
local v_u_3 = game:GetService("UserInputService")
local v_u_4 = require(game.Players.LocalPlayer.PlayerGui:WaitForChild("Scripts"):WaitForChild("UserInput"))
local v_u_5 = 0
v_u_2.Changed:connect(function(p6)
	-- upvalues: (copy) v_u_1, (ref) v_u_5, (copy) v_u_2
	if not (p6 and script.Parent.Enabled) then
		for _, v7 in pairs(v_u_1:GetChildren()) do
			v7.BackgroundColor3 = Color3.new(1, 1, 1)
			v7.BackgroundTransparency = 0.5
		end
	end
	v_u_5 = tick()
	local v8 = v_u_5
	local v9 = 0
	if v_u_2.Value then
		local v10 = -math.cos(v9) / 2 + 0.5
		for _, v11 in pairs(v_u_1:GetChildren()) do
			v11.BackgroundColor3 = Color3.new(v10 * 0.1 + 0.6, 1, v10 * 0.7)
			v11.BackgroundTransparency = v10 * 0.5 + 0
		end
		task.wait()
		v9 = v9 + 0.5
		if v_u_5 == v8 then
			break
		end
	end
end)
v_u_4.BindDeviceUpdateCallback(function() -- name: update
	-- upvalues: (copy) v_u_4, (copy) v_u_3, (copy) v_u_1
	local v12
	if v_u_4.Device == "Gamepad" or v_u_4.Device == "Touch" then
		v12 = not v_u_4.LastInputSoaked
	else
		v12 = false
	end
	script.Parent.Enabled = v12
	v_u_3.MouseIconEnabled = not v12
	local v13 = v_u_4.MouseLocation
	v_u_1.Position = UDim2.new(0, v13.X, 0, v13.Y)
end)