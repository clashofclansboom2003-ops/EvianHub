-- Object: Players.Rvlxzzzzz23.PlayerGui.VehicleControl.VehicleControl
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("RunService")
local v_u_2 = game.Players.LocalPlayer
local v_u_3 = v_u_2.Character or v_u_2.CharacterAdded:wait()
local v_u_4 = v_u_3:WaitForChild("Humanoid")
local v_u_5 = script.Parent:WaitForChild("TouchLightsToggle")
local v_u_6 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_7 = require(script.Parent.Parent:WaitForChild("Scripts"):WaitForChild("UserInput"))
local v_u_8 = nil
local v_u_9 = nil
local v_u_10 = nil
local v_u_11 = 0
local v_u_12 = 0
local v_u_13 = 0
local v_u_14 = 0
function newCharacter() -- name: newCharacter
	-- upvalues: (ref) v_u_3, (copy) v_u_2, (ref) v_u_4, (ref) v_u_8, (copy) v_u_5, (copy) v_u_7, (ref) v_u_9, (ref) v_u_14
	v_u_3 = v_u_2.Character
	v_u_4 = v_u_3:WaitForChild("Humanoid")
	v_u_4.StateChanged:connect(function(_, p15)
		-- upvalues: (ref) v_u_8, (ref) v_u_5, (ref) v_u_7, (ref) v_u_9, (ref) v_u_4, (ref) v_u_14
		if v_u_8 and p15 ~= Enum.HumanoidStateType.Seated then
			steerWheels(0)
			powerWheels(0)
			stopSounds()
			v_u_8 = nil
			v_u_5.Visible = false
			v_u_7.SetBackpackEnabled(true)
			if v_u_9 then
				v_u_9:Disconnect()
				v_u_9 = nil
				return
			end
		elseif not v_u_8 and (p15 == Enum.HumanoidStateType.Seated and (v_u_4.SeatPart and v_u_4.SeatPart.Name == "DriveSeat")) then
			v_u_8 = v_u_4.SeatPart.Parent
			if v_u_7.Device == "Touch" then
				v_u_5.Visible = true
			end
			v_u_7.SetBackpackEnabled(false)
			v_u_9 = v_u_8.Configuration.MaxSpeed.Changed:Connect(function()
				-- upvalues: (ref) v_u_14
				powerWheels(v_u_14)
			end)
			runSounds()
		end
	end)
end
newCharacter()
v_u_2.CharacterAdded:connect(newCharacter)
function steerWheels(p_u_16) -- name: steerWheels
	-- upvalues: (ref) v_u_8, (ref) v_u_10, (copy) v_u_1
	if v_u_8 and (v_u_8.Parent and v_u_8:FindFirstChild("SteerMotors")) then
		v_u_10 = tick()
		local v_u_17 = v_u_10
		for _, v_u_18 in pairs(v_u_8.SteerMotors:GetChildren()) do
			local v_u_19 = v_u_18.Motor.Value
			if not (v_u_19 and v_u_8) then
				continue
			end
			coroutine.resume(coroutine.create(function()
				-- upvalues: (copy) v_u_19, (ref) v_u_8, (copy) v_u_18, (copy) p_u_16, (copy) v_u_17, (ref) v_u_10, (ref) v_u_1
				v_u_19.DesiredAngle = v_u_8.Configuration.SteerAngle.Value * v_u_18.DirectionFactor.Value * p_u_16
				v_u_19.MaxVelocity = 6 * v_u_8.Configuration.SteerVelocity.Value
				while v_u_8 and (v_u_19.DesiredAngle < 0 and v_u_19.CurrentAngle > 0 or v_u_19.DesiredAngle > 0 and (v_u_19.CurrentAngle < 0 and (v_u_17 == v_u_10 and p_u_16 ~= 0))) do
					v_u_1.RenderStepped:wait()
				end
				if v_u_17 == v_u_10 and v_u_8 then
					v_u_19.MaxVelocity = (p_u_16 == 0 and 2 or 1) * v_u_8.Configuration.SteerVelocity.Value
				end
			end))
		end
	end
end
function powerWheels(p20) -- name: powerWheels
	-- upvalues: (ref) v_u_8
	if v_u_8 and (v_u_8.Parent and v_u_8:FindFirstChild("PowerWheels")) then
		for _, v21 in pairs(v_u_8.PowerWheels:GetChildren()) do
			local v22 = v21.Wheel.Value
			if not v22 then
				continue
			end
			v22.MotorMaxTorque = p20 == 0 and 10000 or v_u_8.Configuration.MaxSpeed.Value * math.abs(p20) * 600000
			v22.AngularVelocity = v_u_8.Configuration.MaxSpeed.Value * v21.DirectionFactor.Value * p20 * 35
		end
	end
end
function steerChanged() -- name: steerChanged
	-- upvalues: (ref) v_u_12
	steerWheels(v_u_12)
end
function throttleChanged() -- name: throttleChanged
	-- upvalues: (ref) v_u_13, (ref) v_u_11, (ref) v_u_14, (copy) v_u_1, (ref) v_u_8
	local v23 = tick()
	v_u_13 = v23
	local v24 = v_u_11 - v_u_14
	local v25 = math.sign(v24)
	local v26 = v_u_11
	local v27 = v_u_14
	local v28
	if math.sign(v26) == math.sign(v27) then
		v28 = v_u_14
	else
		v28 = v25 * 0.3
	end
	local v29 = v_u_11
	local v30
	if math.abs(v29) < 0.05 then
		v30 = 0
		v_u_11 = 0
	else
		local v31 = v_u_11
		v30 = math.abs(v31) < 0.4 and 0 or v28
	end
	for v32 = v30, v_u_11, v25 * 0.008 do
		powerWheels(v32)
		v_u_14 = v32
		v_u_1.RenderStepped:wait()
		if v23 == v_u_13 and v_u_8 then
			continue
		end
		return
	end
end
function runSounds() -- name: runSounds
	-- upvalues: (ref) v_u_8, (ref) v_u_14
	if v_u_8:FindFirstChild("RunSounds") then
		v_u_8.RunSounds:FireServer("Startup")
		task.wait(1)
		local v33 = v_u_8
		if v33 then
			v33 = (1 - v_u_8.Configuration.SoundPitchRange.MinValue) / (v_u_8.Configuration.SoundPitchRange.MaxValue - v_u_8.Configuration.SoundPitchRange.MinValue)
		end
		while v_u_8 do
			local v34 = v_u_14
			v33 = v33 + (math.abs(v34) - v33) * 0.1
			v_u_8.RunSounds:FireServer("Set Pitch", v33)
			task.wait()
		end
	end
end
function stopSounds() -- name: stopSounds
	-- upvalues: (ref) v_u_8
	if v_u_8:FindFirstChild("RunSounds") then
		v_u_8.RunSounds:FireServer("Cut")
	end
end
v_u_7.SteerChange(function(p35)
	-- upvalues: (ref) v_u_8, (ref) v_u_12
	if v_u_8 then
		v_u_12 = p35
		steerChanged()
	end
end)
v_u_7.ThrottleChange(function(p36)
	-- upvalues: (ref) v_u_8, (ref) v_u_11
	if v_u_8 then
		v_u_11 = p36
		throttleChanged()
	end
end)
local function v38() -- name: toggleLights
	-- upvalues: (ref) v_u_8
	local v37 = v_u_8 and v_u_8:FindFirstChild("LampRemote", true)
	if v37 then
		game.ReplicatedStorage.Interaction.RemoteProxy:FireServer(v37)
	end
end
v_u_7.VehicleToggleLights(v38)
v_u_5.MouseButton1Click:Connect(function()
	-- upvalues: (copy) v_u_6, (copy) v_u_5, (ref) v_u_8
	if v_u_6.Bump(v_u_5) then
		local v39 = v_u_8 and v_u_8:FindFirstChild("LampRemote", true)
		if v39 then
			game.ReplicatedStorage.Interaction.RemoteProxy:FireServer(v39)
		end
	end
end)