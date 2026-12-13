-- Object: StarterPlayer.StarterPlayerScripts.ClientDpadZoom
-- Class: LocalScript
-- Decompiled by executor if supported.

local v1 = game:GetService("UserInputService")
local v_u_2 = game:GetService("RunService")
local v_u_3 = require(script.Parent:WaitForChild("PlayerModule")):GetCameras()
local v_u_4 = 0
local function v_u_11(p5) -- name: zoom
	-- upvalues: (ref) v_u_4, (copy) v_u_3, (copy) v_u_2
	v_u_4 = p5 * -1
	local v6 = tick()
	while v_u_4 ~= 0 do
		local v7 = v_u_3.activeCameraController
		if not v7 then
			v_u_4 = 0
			return
		end
		local v8
		if v7.inFirstPerson and v_u_4 > 0 then
			v8 = 1
		else
			local v9 = tick() - v6
			local v10 = 5 + v9 / 0.7 * 8
			v8 = v7.currentSubjectDistance + v_u_4 * v10 * v9
		end
		v7:SetCameraToSubjectDistance(v8)
		v_u_2.Stepped:Wait()
	end
end
v1.InputBegan:Connect(function(p12, p13) -- name: inputBegan
	-- upvalues: (copy) v_u_11
	if not p13 then
		if p12.KeyCode == Enum.KeyCode.DPadUp then
			v_u_11(1)
			return
		end
		if p12.KeyCode == Enum.KeyCode.DPadDown then
			v_u_11(-1)
		end
	end
end)
v1.InputEnded:Connect(function(p14, p15) -- name: inputEnded
	-- upvalues: (copy) v_u_11
	if not p15 then
		if p14.KeyCode == Enum.KeyCode.DPadUp then
			v_u_11(0)
			return
		end
		if p14.KeyCode == Enum.KeyCode.DPadDown then
			v_u_11(0)
		end
	end
end)