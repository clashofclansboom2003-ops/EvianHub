-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.CameraModule.CameraInput
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("UserInputService")
local v_u_2 = Instance.new("BindableEvent")
local v_u_3 = Instance.new("BindableEvent")
local v_u_4 = v_u_2.Event
local v_u_5 = v_u_3.Event
v_u_1.InputBegan:Connect(function(p6, p7)
	-- upvalues: (copy) v_u_2
	if not p7 and p6.UserInputType == Enum.UserInputType.MouseButton2 then
		v_u_2:Fire()
	end
end)
v_u_1.InputEnded:Connect(function(p8, _)
	-- upvalues: (copy) v_u_3
	if p8.UserInputType == Enum.UserInputType.MouseButton2 then
		v_u_3:Fire()
	end
end)
local v_u_9 = false
local v_u_10 = false
local v_u_11 = 0
local v13 = {
	["getHoldPan"] = function() -- name: getHoldPan
		-- upvalues: (ref) v_u_9
		return v_u_9
	end,
	["getTogglePan"] = function() -- name: getTogglePan
		-- upvalues: (ref) v_u_10
		return v_u_10
	end,
	["getPanning"] = function() -- name: getPanning
		-- upvalues: (ref) v_u_10, (ref) v_u_9
		return v_u_10 or v_u_9
	end,
	["setTogglePan"] = function(p12) -- name: setTogglePan
		-- upvalues: (ref) v_u_10
		v_u_10 = p12
	end
}
local v_u_14 = false
local v_u_15 = nil
local v_u_16 = nil
function v13.enableCameraToggleInput() -- name: enableCameraToggleInput
	-- upvalues: (ref) v_u_14, (ref) v_u_9, (ref) v_u_10, (ref) v_u_15, (ref) v_u_16, (ref) v_u_4, (ref) v_u_11, (ref) v_u_5, (copy) v_u_1
	if not v_u_14 then
		v_u_14 = true
		v_u_9 = false
		v_u_10 = false
		if v_u_15 then
			v_u_15:Disconnect()
		end
		if v_u_16 then
			v_u_16:Disconnect()
		end
		v_u_15 = v_u_4:Connect(function()
			-- upvalues: (ref) v_u_9, (ref) v_u_11
			v_u_9 = true
			v_u_11 = tick()
		end)
		v_u_16 = v_u_5:Connect(function()
			-- upvalues: (ref) v_u_9, (ref) v_u_11, (ref) v_u_10, (ref) v_u_1
			v_u_9 = false
			if tick() - v_u_11 < 0.3 and (v_u_10 or v_u_1:GetMouseDelta().Magnitude < 2) then
				v_u_10 = not v_u_10
			end
		end)
	end
end
function v13.disableCameraToggleInput() -- name: disableCameraToggleInput
	-- upvalues: (ref) v_u_14, (ref) v_u_15, (ref) v_u_16
	if v_u_14 then
		v_u_14 = false
		if v_u_15 then
			v_u_15:Disconnect()
			v_u_15 = nil
		end
		if v_u_16 then
			v_u_16:Disconnect()
			v_u_16 = nil
		end
	end
end
return v13