-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.CameraModule.CameraToggleStateController
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v1 = game:GetService("Players")
local v_u_2 = game:GetService("UserInputService")
local v_u_3 = UserSettings():GetService("UserGameSettings")
local v4 = v1.LocalPlayer
if not v4 then
	v1:GetPropertyChangedSignal("LocalPlayer"):Wait()
	v4 = v1.LocalPlayer
end
local v_u_5 = v4:GetMouse()
local v_u_6 = require(script.Parent:WaitForChild("CameraInput"))
local v_u_7 = require(script.Parent:WaitForChild("CameraUI"))
local v_u_8 = false
local v_u_9 = tick()
local v_u_10 = false
local v_u_11 = false
local v_u_12 = false
v_u_7.setCameraModeToastEnabled(false)
return function(p13)
	-- upvalues: (copy) v_u_6, (ref) v_u_8, (ref) v_u_10, (ref) v_u_9, (copy) v_u_7, (ref) v_u_12, (ref) v_u_11, (copy) v_u_5, (copy) v_u_2, (copy) v_u_3
	local v14 = v_u_6.getTogglePan()
	if p13 and v14 ~= v_u_8 then
		v_u_10 = true
	end
	if v_u_8 ~= v14 or tick() - v_u_9 > 3 then
		local v15
		if v14 then
			v15 = tick() - v_u_9 < 3
		else
			v15 = v14
		end
		v_u_7.setCameraModeToastOpen(v15)
		if v14 then
			v_u_10 = false
		end
		v_u_9 = tick()
		v_u_8 = v14
	end
	if p13 ~= v_u_12 then
		if p13 then
			v_u_11 = v_u_6.getTogglePan()
			v_u_6.setTogglePan(true)
		elseif not v_u_10 then
			v_u_6.setTogglePan(v_u_11)
		end
	end
	if p13 then
		if v_u_6.getTogglePan() then
			v_u_5.Icon = "rbxasset://textures/Cursors/CrossMouseIcon.png"
			v_u_2.MouseBehavior = Enum.MouseBehavior.LockCenter
			v_u_3.RotationType = Enum.RotationType.CameraRelative
		else
			v_u_5.Icon = ""
			v_u_2.MouseBehavior = Enum.MouseBehavior.Default
			v_u_3.RotationType = Enum.RotationType.CameraRelative
		end
	elseif v_u_6.getTogglePan() then
		v_u_5.Icon = "rbxasset://textures/Cursors/CrossMouseIcon.png"
		v_u_2.MouseBehavior = Enum.MouseBehavior.LockCenter
		v_u_3.RotationType = Enum.RotationType.MovementRelative
	elseif v_u_6.getHoldPan() then
		v_u_5.Icon = ""
		v_u_2.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
		v_u_3.RotationType = Enum.RotationType.MovementRelative
	else
		v_u_5.Icon = ""
		v_u_2.MouseBehavior = Enum.MouseBehavior.Default
		v_u_3.RotationType = Enum.RotationType.MovementRelative
	end
	v_u_12 = p13
end