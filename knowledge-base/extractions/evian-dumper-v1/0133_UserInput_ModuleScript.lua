-- Object: Players.Rvlxzzzzz23.PlayerGui.Scripts.UserInput
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("UserInputService")
game:GetService("ContextActionService")
local v_u_2 = game:GetService("RunService")
local v3 = game:GetService("GuiService")
local v_u_4 = game:GetService("StarterGui")
local v_u_5 = game.Players.LocalPlayer
local v_u_6 = v_u_5.PlayerGui
local v7 = v_u_5.PlayerScripts
local v_u_8 = require(v7:WaitForChild("PlayerModule")):GetControls()
local v_u_9 = v_u_5.Character or v_u_5.CharacterAdded:wait()
local v_u_10 = game.Workspace.CurrentCamera
local v_u_11 = v3:GetGuiInset()
v_u_5.CharacterAdded:connect(function()
	-- upvalues: (ref) v_u_9, (copy) v_u_5
	v_u_9 = v_u_5.Character
end)
local v_u_12 = v_u_5:GetMouse()
local v_u_13 = {
	["Device"] = "PC",
	["MouseLocation"] = Vector2.new()
}
task.wait()
local _ = script.ScreenGui.AbsoluteSize.Y - v_u_12.ViewSizeY
function getMouseRay() -- name: getMouseRay
	-- upvalues: (copy) v_u_13, (copy) v_u_10
	local v14 = v_u_13.MouseLocation
	local v15 = v_u_10:ViewportPointToRay(v14.X, v14.Y, 0)
	return Ray.new(v15.Origin, v15.Direction * 900)
end
function getMouseHit() -- name: getMouseHit
	-- upvalues: (ref) v_u_9, (copy) v_u_12
	local v16 = { v_u_9, v_u_12.TargetFilter }
	local _, v17 = workspace:FindPartOnRayWithIgnoreList(getMouseRay(), v16)
	return CFrame.new(v17)
end
function getMouseTarget() -- name: getMouseTarget
	-- upvalues: (ref) v_u_9, (copy) v_u_12
	local v18 = { v_u_9, v_u_12.TargetFilter }
	local v19, _ = workspace:FindPartOnRayWithIgnoreList(getMouseRay(), v18)
	return v19
end
function getButton() -- name: getButton
	-- upvalues: (copy) v_u_1, (copy) v_u_11, (copy) v_u_6
	local v_u_20 = v_u_1:GetMouseLocation() - v_u_11
	local function v_u_24(p21) -- name: recurse
		-- upvalues: (copy) v_u_20, (copy) v_u_24
		for _, v22 in pairs(p21:GetChildren()) do
			if not (v22:IsA("GuiObject") and v22.Visible) then
				continue
			end
			if v22:IsA("GuiButton") and (v_u_20.X >= v22.AbsolutePosition.X and (v_u_20.Y >= v22.AbsolutePosition.Y and (v_u_20.X < v22.AbsolutePosition.X + v22.AbsoluteSize.X and v_u_20.Y < v22.AbsolutePosition.Y + v22.AbsoluteSize.Y))) then
				return v22
			end
			local v23 = v_u_24(v22)
			if not v23 then
				continue
			end
			return v23
		end
	end
	for _, v25 in pairs(v_u_6:GetChildren()) do
		if not (v25:IsA("LayerCollector") and v25.Enabled) then
			continue
		end
		local v26 = v_u_24(v25)
		if not v26 then
			continue
		end
		return v26
	end
end
function getMoveVector() -- name: getMoveVector
	-- upvalues: (copy) v_u_8
	return v_u_8:GetMoveVector()
end
local v_u_27 = false
local v_u_28 = false
local v_u_29 = false
local v_u_30 = false
local v_u_31 = false
local v_u_32 = false
function setKey(p33) -- name: setKey
	-- upvalues: (ref) v_u_27, (ref) v_u_28, (ref) v_u_30, (ref) v_u_29, (ref) v_u_31, (ref) v_u_32
	if p33.KeyCode == Enum.KeyCode.A or p33.KeyCode == Enum.KeyCode.Left then
		v_u_27 = p33.UserInputState == Enum.UserInputState.Begin
		return
	elseif p33.KeyCode == Enum.KeyCode.D or p33.KeyCode == Enum.KeyCode.Right then
		v_u_28 = p33.UserInputState == Enum.UserInputState.Begin
		return
	elseif p33.KeyCode == Enum.KeyCode.S or p33.KeyCode == Enum.KeyCode.Down then
		v_u_30 = p33.UserInputState == Enum.UserInputState.Begin
		return
	elseif p33.KeyCode == Enum.KeyCode.W or p33.KeyCode == Enum.KeyCode.Up then
		v_u_29 = p33.UserInputState == Enum.UserInputState.Begin
		return
	elseif p33.KeyCode == Enum.KeyCode.Q then
		v_u_31 = p33.UserInputState == Enum.UserInputState.Begin
	elseif p33.KeyCode == Enum.KeyCode.E then
		v_u_32 = p33.UserInputState == Enum.UserInputState.Begin
	end
end
function getThrottleFromKeys() -- name: getThrottleFromKeys
	-- upvalues: (ref) v_u_30, (ref) v_u_29
	local v34 = 0
	if v_u_30 then
		v34 = v34 - 1
	end
	if v_u_29 then
		v34 = v34 + 1
	end
	return v34
end
function getSteerFromKeys() -- name: getSteerFromKeys
	-- upvalues: (ref) v_u_27, (ref) v_u_28
	local v35 = 0
	if v_u_27 then
		v35 = v35 - 1
	end
	if v_u_28 then
		v35 = v35 + 1
	end
	return v35
end
function getTwistFromKeys() -- name: getTwistFromKeys
	-- upvalues: (ref) v_u_31, (ref) v_u_32
	local v36 = 0
	if v_u_31 then
		v36 = v36 - 1
	end
	if v_u_32 then
		v36 = v36 + 1
	end
	return v36
end
function steerChange(p_u_37) -- name: steerChange
	-- upvalues: (copy) v_u_1, (copy) v_u_2, (copy) v_u_13
	v_u_1.InputBegan:connect(function(p38, p39)
		-- upvalues: (copy) p_u_37
		if p39 and (p38.KeyCode ~= Enum.KeyCode.Left and p38.KeyCode ~= Enum.KeyCode.Right) then
			return
		elseif p38.UserInputType == Enum.UserInputType.Keyboard then
			if p38.KeyCode == Enum.KeyCode.A or (p38.KeyCode == Enum.KeyCode.D or (p38.KeyCode == Enum.KeyCode.Left or p38.KeyCode == Enum.KeyCode.Right)) then
				setKey(p38)
				p_u_37(getSteerFromKeys())
			end
		end
	end)
	v_u_1.InputEnded:connect(function(p40, p41)
		-- upvalues: (copy) p_u_37
		if p41 and (p40.KeyCode ~= Enum.KeyCode.Left and p40.KeyCode ~= Enum.KeyCode.Right) then
			return
		elseif p40.UserInputType == Enum.UserInputType.Keyboard then
			if p40.KeyCode == Enum.KeyCode.A or (p40.KeyCode == Enum.KeyCode.D or (p40.KeyCode == Enum.KeyCode.Left or p40.KeyCode == Enum.KeyCode.Right)) then
				setKey(p40)
				p_u_37(getSteerFromKeys())
			end
		end
	end)
	v_u_1.InputChanged:connect(function(p42, _)
		-- upvalues: (copy) p_u_37
		if p42.UserInputType == Enum.UserInputType.Gamepad1 then
			if p42.KeyCode == Enum.KeyCode.Thumbstick1 then
				p_u_37(scaleDeadzone(p42.Position).X)
			end
		end
	end)
	v_u_2.Stepped:Connect(function()
		-- upvalues: (ref) v_u_13, (copy) p_u_37
		if v_u_13.Device == "Touch" then
			local v43 = p_u_37
			local v44 = getMoveVector().X
			v43((math.clamp(v44, -1, 1)))
		end
	end)
end
local v_u_45 = 0
local v_u_46 = 0
function throttleChange(p_u_47) -- name: throttleChange
	-- upvalues: (copy) v_u_1, (ref) v_u_45, (ref) v_u_46, (copy) v_u_2, (copy) v_u_13
	v_u_1.InputBegan:connect(function(p48, p49)
		-- upvalues: (copy) p_u_47, (ref) v_u_45, (ref) v_u_46
		if p48.UserInputType == Enum.UserInputType.Gamepad1 or p48.UserInputType == Enum.UserInputType.Keyboard and not p49 then
			if p48.KeyCode == Enum.KeyCode.W or (p48.KeyCode == Enum.KeyCode.S or (p48.KeyCode == Enum.KeyCode.Down or p48.KeyCode == Enum.KeyCode.Up)) then
				setKey(p48)
				p_u_47(getThrottleFromKeys())
				return
			elseif p48.KeyCode == Enum.KeyCode.ButtonR2 then
				v_u_45 = p48.Position.Z
				p_u_47(p48.Position.Z)
			elseif p48.KeyCode == Enum.KeyCode.ButtonL2 then
				v_u_46 = p48.Position.Z
				if v_u_45 < 0.05 then
					p_u_47(p48.Position.Z * -1)
				end
			end
		else
			return
		end
	end)
	v_u_1.InputEnded:connect(function(p50, p51)
		-- upvalues: (copy) p_u_47, (ref) v_u_45, (ref) v_u_46
		if p50.UserInputType == Enum.UserInputType.Gamepad1 or p50.UserInputType == Enum.UserInputType.Keyboard and not p51 then
			if p50.KeyCode == Enum.KeyCode.W or (p50.KeyCode == Enum.KeyCode.S or (p50.KeyCode == Enum.KeyCode.Down or p50.KeyCode == Enum.KeyCode.Up)) then
				setKey(p50)
				p_u_47(getThrottleFromKeys())
				return
			elseif p50.KeyCode == Enum.KeyCode.ButtonR2 then
				v_u_45 = p50.Position.Z
				if v_u_46 > 0.05 then
					p_u_47(v_u_46 * -1)
				else
					p_u_47(p50.Position.Z)
				end
			else
				if p50.KeyCode == Enum.KeyCode.ButtonL2 then
					v_u_46 = p50.Position.Z
					if v_u_45 < 0.05 then
						p_u_47(p50.Position.Z * -1)
					end
				end
				return
			end
		else
			return
		end
	end)
	v_u_1.InputChanged:connect(function(p52, _)
		-- upvalues: (ref) v_u_45, (copy) p_u_47, (ref) v_u_46
		if p52.UserInputType == Enum.UserInputType.Gamepad1 then
			if p52.KeyCode == Enum.KeyCode.ButtonR2 then
				v_u_45 = p52.Position.Z
				p_u_47(p52.Position.Z)
			elseif p52.KeyCode == Enum.KeyCode.ButtonL2 then
				v_u_46 = p52.Position.Z
				if v_u_45 < 0.05 then
					p_u_47(p52.Position.Z * -1)
				end
			end
		else
			return
		end
	end)
	v_u_2.Stepped:Connect(function()
		-- upvalues: (ref) v_u_13, (copy) p_u_47
		if v_u_13.Device == "Touch" then
			local v53 = getMoveVector()
			local v54 = -v53.Z / 0.1
			local v55 = math.clamp(v54, -1, 1)
			local v56 = p_u_47
			local v57 = v53.magnitude * v55
			v56((math.clamp(v57, -1, 1)))
		end
	end)
end
function vehicleToggleLights(p_u_58) -- name: vehicleToggleLights
	-- upvalues: (copy) v_u_1
	v_u_1.InputBegan:connect(function(p59, p60)
		-- upvalues: (copy) p_u_58
		if not p60 then
			if p59.KeyCode == Enum.KeyCode.L or p59.KeyCode == Enum.KeyCode.ButtonY then
				p_u_58()
			end
		end
	end)
end
local v_u_61 = false
function clickBegan(p_u_62, p_u_63) -- name: clickBegan
	-- upvalues: (copy) v_u_1, (ref) v_u_61
	v_u_1.InputBegan:connect(function(p64, _)
		-- upvalues: (ref) v_u_61, (copy) p_u_63, (copy) p_u_62
		if p64.UserInputType == Enum.UserInputType.Gamepad1 or p64.UserInputType == Enum.UserInputType.MouseButton1 then
			if p64.KeyCode == Enum.KeyCode.ButtonR2 then
				v_u_61 = true
			end
			if p64.KeyCode == Enum.KeyCode.ButtonR2 or p64.UserInputType == Enum.UserInputType.MouseButton1 then
				if p_u_63 then
					p_u_63(1)
				end
				p_u_62()
			end
		end
	end)
	v_u_1.InputChanged:connect(function(p65, _)
		-- upvalues: (ref) v_u_61, (copy) p_u_63
		if p65.UserInputType == Enum.UserInputType.Gamepad1 then
			if p65.KeyCode == Enum.KeyCode.ButtonR2 then
				task.wait(0.24)
				if v_u_61 and p_u_63 then
					p_u_63(p65.Position.Z)
				end
			end
		end
	end)
end
function clickEnded(p_u_66) -- name: clickEnded
	-- upvalues: (copy) v_u_1, (ref) v_u_61
	v_u_1.InputEnded:connect(function(p67, _)
		-- upvalues: (ref) v_u_61, (copy) p_u_66
		if p67.UserInputType == Enum.UserInputType.Gamepad1 or p67.UserInputType == Enum.UserInputType.MouseButton1 then
			if p67.KeyCode == Enum.KeyCode.ButtonR2 then
				v_u_61 = false
			end
			if p67.KeyCode == Enum.KeyCode.ButtonR2 or p67.UserInputType == Enum.UserInputType.MouseButton1 then
				p_u_66()
			end
		end
	end)
end
function rotate(p_u_68) -- name: rotate
	-- upvalues: (copy) v_u_1, (copy) v_u_2, (copy) v_u_13
	local v_u_69 = 0
	v_u_1.InputBegan:connect(function(p70, p71)
		-- upvalues: (ref) v_u_69, (copy) p_u_68
		if p70.UserInputType == Enum.UserInputType.Gamepad1 or p70.UserInputType == Enum.UserInputType.Keyboard and (not p71 or p70.KeyCode == Enum.KeyCode.LeftShift) then
			if p70.KeyCode == Enum.KeyCode.ButtonL2 then
				v_u_69 = p70.Position.Z
			elseif p70.KeyCode == Enum.KeyCode.LeftShift then
				v_u_69 = 1
			end
			if p70.KeyCode == Enum.KeyCode.W or (p70.KeyCode == Enum.KeyCode.A or (p70.KeyCode == Enum.KeyCode.S or (p70.KeyCode == Enum.KeyCode.D or (p70.KeyCode == Enum.KeyCode.Q or (p70.KeyCode == Enum.KeyCode.E or (p70.KeyCode == Enum.KeyCode.Down or (p70.KeyCode == Enum.KeyCode.Up or (p70.KeyCode == Enum.KeyCode.Left or (p70.KeyCode == Enum.KeyCode.Right or p70.KeyCode == Enum.KeyCode.LeftShift))))))))) then
				setKey(p70)
				if v_u_69 > 0 then
					local v72 = getSteerFromKeys()
					local v73 = getThrottleFromKeys()
					local v74 = getTwistFromKeys()
					p_u_68(Vector3.new(v72, v73, v74), v_u_69)
				end
			end
		end
	end)
	v_u_1.InputChanged:connect(function(p75, _)
		-- upvalues: (ref) v_u_69, (copy) p_u_68
		if p75.UserInputType == Enum.UserInputType.Gamepad1 or p75.UserInputType == Enum.UserInputType.Keyboard then
			if p75.KeyCode == Enum.KeyCode.ButtonL2 then
				v_u_69 = p75.Position.Z
			end
			if v_u_69 > 0 and p75.KeyCode == Enum.KeyCode.Thumbstick1 then
				p_u_68(scaleDeadzone(p75.Position), v_u_69)
			end
		end
	end)
	v_u_1.InputEnded:connect(function(p76, p77)
		-- upvalues: (ref) v_u_69, (copy) p_u_68
		if p76.UserInputType == Enum.UserInputType.Gamepad1 or p76.UserInputType == Enum.UserInputType.Keyboard and (not p77 or p76.KeyCode == Enum.KeyCode.LeftShift) then
			if p76.KeyCode == Enum.KeyCode.ButtonL2 then
				v_u_69 = p76.Position.Z
			elseif p76.KeyCode == Enum.KeyCode.LeftShift then
				v_u_69 = 0
			end
			if p76.KeyCode == Enum.KeyCode.W or (p76.KeyCode == Enum.KeyCode.A or (p76.KeyCode == Enum.KeyCode.S or (p76.KeyCode == Enum.KeyCode.D or (p76.KeyCode == Enum.KeyCode.Q or (p76.KeyCode == Enum.KeyCode.E or (p76.KeyCode == Enum.KeyCode.Down or (p76.KeyCode == Enum.KeyCode.Up or (p76.KeyCode == Enum.KeyCode.Left or (p76.KeyCode == Enum.KeyCode.Right or (p76.KeyCode == Enum.KeyCode.LeftShift or p76.KeyCode == Enum.KeyCode.ButtonL2)))))))))) then
				setKey(p76)
				if v_u_69 > 0 then
					local v78 = getSteerFromKeys()
					local v79 = getThrottleFromKeys()
					local v80 = getTwistFromKeys()
					p_u_68(Vector3.new(v78, v79, v80), v_u_69)
					return
				end
				if v_u_69 == 0 then
					p_u_68(Vector3.new(), v_u_69)
				end
			end
		end
	end)
	v_u_2.Stepped:Connect(function()
		-- upvalues: (ref) v_u_13, (copy) p_u_68
		if v_u_13.Device == "Touch" then
			local v81 = getMoveVector()
			local v82 = p_u_68
			local v83 = v81.X
			local v84 = v81.Z
			v82(Vector3.new(v83, v84), 1)
		end
	end)
end
local v_u_85 = false
local v_u_86 = 0
local v_u_87 = false
local v_u_88 = false
function cameraZoom(p_u_89) -- name: cameraZoom
	-- upvalues: (copy) v_u_1, (ref) v_u_87, (ref) v_u_88, (ref) v_u_86, (ref) v_u_85, (copy) v_u_2
	v_u_1.InputBegan:connect(function(p90, _)
		-- upvalues: (ref) v_u_87, (ref) v_u_88, (ref) v_u_86, (ref) v_u_85, (copy) p_u_89, (ref) v_u_2
		if p90.UserInputType == Enum.UserInputType.Gamepad1 then
			if p90.KeyCode == Enum.KeyCode.DPadUp then
				v_u_87 = true
			elseif p90.KeyCode == Enum.KeyCode.DPadDown then
				v_u_88 = true
			end
			if p90.KeyCode == Enum.KeyCode.DPadUp or p90.KeyCode == Enum.KeyCode.DPadDown then
				v_u_86 = tick()
				local v91 = v_u_86
				task.wait(0.1)
				while (v_u_87 or v_u_88) and v_u_86 == v91 do
					v_u_85 = true
					p_u_89((v_u_87 and -1 or v_u_88 and 1) * 0.5)
					v_u_2.RenderStepped:wait()
				end
				v_u_85 = false
			end
		else
			return
		end
	end)
	v_u_1.InputEnded:connect(function(p92, _)
		-- upvalues: (ref) v_u_87, (ref) v_u_88, (ref) v_u_85, (copy) p_u_89
		if p92.UserInputType == Enum.UserInputType.Gamepad1 then
			if p92.KeyCode == Enum.KeyCode.DPadUp or p92.KeyCode == Enum.KeyCode.DPadDown then
				local v93 = v_u_87 and -1 or v_u_88 and 1
				if not v_u_85 then
					p_u_89(v93 * 10)
				end
				if p92.KeyCode == Enum.KeyCode.DPadUp then
					v_u_87 = false
					return
				end
				if p92.KeyCode == Enum.KeyCode.DPadDown then
					v_u_88 = false
				end
			end
		end
	end)
end
function toggleFirstPerson(p_u_94) -- name: toggleFirstPerson
	-- upvalues: (copy) v_u_1
	v_u_1.InputBegan:connect(function(p95, _)
		-- upvalues: (copy) p_u_94
		if p95.UserInputType == Enum.UserInputType.Gamepad1 then
			if p95.KeyCode == Enum.KeyCode.ButtonR3 then
				p_u_94()
			end
		end
	end)
end
function gamePadEnabledChange(p_u_96) -- name: gamePadEnabledChange
	-- upvalues: (copy) v_u_1
	p_u_96(v_u_1.GamepadEnabled)
	v_u_1.GamepadConnected:connect(function()
		-- upvalues: (copy) p_u_96
		p_u_96(true)
	end)
	v_u_1.GamepadDisconnected:connect(function()
		-- upvalues: (copy) p_u_96
		p_u_96(false)
	end)
	script.Parent.UserOverrideGamepad.Changed:connect(function()
		-- upvalues: (copy) p_u_96, (ref) v_u_1
		local v97 = p_u_96
		local v98 = v_u_1.GamepadEnabled
		if v98 then
			v98 = not script.Parent.UserOverrideGamepad.Value
		end
		v97(v98, true)
	end)
end
function isGamePadEnabled() -- name: isGamePadEnabled
	-- upvalues: (copy) v_u_13
	return v_u_13.Device == "Gamepad"
end
function gamepadSelected(p_u_99) -- name: gamepadSelected
	-- upvalues: (copy) v_u_1
	v_u_1.InputBegan:connect(function(p100, _)
		-- upvalues: (copy) p_u_99
		if p100.UserInputType == Enum.UserInputType.Gamepad1 or p100.UserInputType == Enum.UserInputType.Keyboard then
			if p100.KeyCode == Enum.KeyCode.ButtonA then
				p_u_99()
			end
		end
	end)
end
function keyboardSelected(p_u_101) -- name: keyboardSelected
	-- upvalues: (copy) v_u_1
	v_u_1.InputBegan:connect(function(p102, p103)
		-- upvalues: (copy) p_u_101
		if p103 then
			return
		elseif p102.UserInputType == Enum.UserInputType.Gamepad1 or p102.UserInputType == Enum.UserInputType.Keyboard then
			if p102.KeyCode == Enum.KeyCode.E then
				p_u_101()
			end
		end
	end)
end
function cameraStick(p_u_104) -- name: cameraStick
	-- upvalues: (copy) v_u_1
	v_u_1.InputChanged:connect(function(p105, _)
		-- upvalues: (copy) p_u_104
		if p105.UserInputType == Enum.UserInputType.Gamepad1 then
			if p105.KeyCode == Enum.KeyCode.Thumbstick2 then
				local v106 = scaleDeadzone(p105.Position)
				p_u_104(Vector2.new(v106.X * -1, v106.Y) * 6)
			end
		end
	end)
end
function scaleDeadzone(p107) -- name: scaleDeadzone
	local v108 = p107.X
	local v109 = p107.Y
	local v110 = Vector3.new(v108, v109)
	if v110.magnitude < 0.2 then
		return Vector3.new()
	else
		return v110.unit * ((v110.magnitude - 0.2) / 0.8)
	end
end
function buttonA(p_u_111) -- name: buttonA
	-- upvalues: (copy) v_u_1
	v_u_1.InputBegan:connect(function(p112, p113)
		-- upvalues: (copy) p_u_111
		if p112.UserInputType == Enum.UserInputType.Gamepad1 or p112.UserInputType == Enum.UserInputType.Keyboard then
			if p112.KeyCode == Enum.KeyCode.ButtonA or p112.KeyCode == Enum.KeyCode.E and not p113 then
				p_u_111()
			end
		end
	end)
end
function rotateProperty(p_u_114) -- name: rotateProperty
	-- upvalues: (copy) v_u_1
	v_u_1.InputBegan:connect(function(p115, p116)
		-- upvalues: (copy) p_u_114
		if p116 then
			return
		elseif p115.UserInputType == Enum.UserInputType.Gamepad1 or p115.UserInputType == Enum.UserInputType.Keyboard then
			if p115.KeyCode == Enum.KeyCode.ButtonY or p115.KeyCode == Enum.KeyCode.R then
				p_u_114()
			end
		end
	end)
end
function interactSelectionMade(p_u_117) -- name: interactSelectionMade
	-- upvalues: (copy) v_u_1
	v_u_1.InputBegan:connect(function(p118, p119)
		-- upvalues: (copy) p_u_117
		if p119 then
			return
		elseif p118.UserInputType == Enum.UserInputType.Gamepad1 or p118.UserInputType == Enum.UserInputType.Keyboard then
			if p118.KeyCode == Enum.KeyCode.ButtonX or p118.KeyCode == Enum.KeyCode.E then
				p_u_117()
			end
		end
	end)
end
function interactAbort(p_u_120) -- name: interactAbort
	-- upvalues: (copy) v_u_1
	v_u_1.InputBegan:connect(function(p121, p122)
		-- upvalues: (copy) p_u_120
		if p122 then
			return
		elseif p121.UserInputType == Enum.UserInputType.Gamepad1 or p121.UserInputType == Enum.UserInputType.Keyboard then
			if p121.KeyCode == Enum.KeyCode.ButtonB or p121.KeyCode == Enum.KeyCode.B then
				p_u_120()
			end
		end
	end)
end
function interactSelectionScroll(p_u_123) -- name: interactSelectionScroll
	-- upvalues: (copy) v_u_1
	local v_u_124 = 0
	v_u_1.InputChanged:connect(function(p125, _)
		-- upvalues: (ref) v_u_124, (copy) p_u_123
		if p125.UserInputType == Enum.UserInputType.Gamepad1 then
			if p125.KeyCode == Enum.KeyCode.Thumbstick1 then
				local v126 = scaleDeadzone(p125.Position)
				if v126.Y > 0.4 and v_u_124 ~= -1 then
					v_u_124 = -1
					p_u_123(-1)
					return
				end
				if v126.Y < -0.4 and v_u_124 ~= 1 then
					v_u_124 = 1
					p_u_123(1)
					return
				end
				if v126.Y >= -0.4 and v126.Y <= 0.4 then
					v_u_124 = 0
				end
			end
		end
	end)
	v_u_1.InputBegan:connect(function(p127, p128)
		-- upvalues: (copy) p_u_123
		if p128 then
			return
		elseif p127.UserInputType == Enum.UserInputType.Keyboard then
			if p127.KeyCode == Enum.KeyCode.W or p127.KeyCode == Enum.KeyCode.Up then
				p_u_123(-1)
			elseif p127.KeyCode == Enum.KeyCode.S or p127.KeyCode == Enum.KeyCode.Down then
				p_u_123(1)
			end
		else
			return
		end
	end)
end
function interactSelectionSideScroll(p_u_129) -- name: interactSelectionSideScroll
	-- upvalues: (copy) v_u_1
	local v_u_130 = 0
	v_u_1.InputChanged:connect(function(p131, _)
		-- upvalues: (ref) v_u_130, (copy) p_u_129
		if p131.UserInputType == Enum.UserInputType.Gamepad1 then
			if p131.KeyCode == Enum.KeyCode.Thumbstick1 then
				local v132 = scaleDeadzone(p131.Position)
				if v132.X > 0.4 and v_u_130 ~= 1 then
					v_u_130 = 1
					p_u_129(1)
					return
				end
				if v132.X < -0.4 and v_u_130 ~= -1 then
					v_u_130 = -1
					p_u_129(-1)
					return
				end
				if v132.X >= -0.4 and v132.X <= 0.4 then
					v_u_130 = 0
				end
			end
		end
	end)
	v_u_1.InputBegan:connect(function(p133, p134)
		-- upvalues: (copy) p_u_129
		if p134 then
			return
		elseif p133.UserInputType == Enum.UserInputType.Keyboard then
			if p133.KeyCode == Enum.KeyCode.A or p133.KeyCode == Enum.KeyCode.Left then
				p_u_129(-1)
			elseif p133.KeyCode == Enum.KeyCode.D or p133.KeyCode == Enum.KeyCode.Right then
				p_u_129(1)
			end
		else
			return
		end
	end)
end
function dropTool(p_u_135) -- name: dropTool
	-- upvalues: (copy) v_u_1
	v_u_1.InputBegan:connect(function(p136, p137)
		-- upvalues: (copy) p_u_135
		if p137 then
			return
		elseif p136.UserInputType == Enum.UserInputType.Gamepad1 or p136.UserInputType == Enum.UserInputType.Keyboard then
			if p136.KeyCode == Enum.KeyCode.ButtonY or p136.KeyCode == Enum.KeyCode.Backspace then
				p_u_135()
			end
		end
	end)
end
function finalizeWireSelection(p_u_138) -- name: finalizeWireSelection
	-- upvalues: (copy) v_u_1
	v_u_1.InputBegan:connect(function(p139, p140)
		-- upvalues: (copy) p_u_138
		if p140 then
			return
		elseif p139.UserInputType == Enum.UserInputType.Gamepad1 or p139.UserInputType == Enum.UserInputType.Keyboard then
			if p139.KeyCode == Enum.KeyCode.ButtonY or p139.KeyCode == Enum.KeyCode.F then
				p_u_138()
			end
		end
	end)
end
local v_u_141 = false
function rotateTurnDraggerModel(p_u_142) -- name: rotateTurnDraggerModel
	-- upvalues: (copy) v_u_1, (ref) v_u_141
	v_u_1.InputBegan:connect(function(p143, p144)
		-- upvalues: (copy) p_u_142, (ref) v_u_141
		if p144 then
			return
		elseif p143.UserInputType == Enum.UserInputType.Gamepad1 or p143.UserInputType == Enum.UserInputType.Keyboard then
			if p143.KeyCode == Enum.KeyCode.T then
				p_u_142(0, 1)
			end
			if p143.KeyCode == Enum.KeyCode.R then
				p_u_142(1, 0)
			end
			if p143.KeyCode == Enum.KeyCode.ButtonY then
				p_u_142(0, 0, "Holding")
				v_u_141 = true
			end
		end
	end)
	v_u_1.InputEnded:connect(function(p145, p146)
		-- upvalues: (copy) p_u_142, (ref) v_u_141
		if p146 then
			return
		elseif p145.UserInputType == Enum.UserInputType.Gamepad1 then
			if p145.KeyCode == Enum.KeyCode.ButtonY then
				p_u_142(0, 0, "NotHolding")
				v_u_141 = false
			end
		end
	end)
	interactSelectionScroll(function(p147)
		-- upvalues: (ref) v_u_141, (copy) p_u_142
		if v_u_141 then
			p_u_142(0, p147)
		end
	end)
	interactSelectionSideScroll(function(p148)
		-- upvalues: (ref) v_u_141, (copy) p_u_142
		if v_u_141 then
			p_u_142(p148, 0)
		end
	end, true)
end
function controllerSelectButton(p_u_149) -- name: controllerSelectButton
	-- upvalues: (copy) v_u_1
	v_u_1.InputBegan:connect(function(p150, p151)
		-- upvalues: (copy) p_u_149
		if p151 then
			return
		elseif p150.UserInputType == Enum.UserInputType.Gamepad1 then
			if p150.KeyCode == Enum.KeyCode.ButtonSelect then
				p_u_149()
			end
		end
	end)
end
local v_u_152 = {}
local function v158(p153, p154) -- name: updateDevice
	-- upvalues: (copy) v_u_13, (copy) v_u_1, (copy) v_u_152
	local v155 = p153.UserInputType
	if v155 == Enum.UserInputType.Touch then
		v_u_13.Device = "Touch"
	elseif v155 == Enum.UserInputType.Gamepad1 then
		v_u_13.Device = "Gamepad"
	elseif v155 == Enum.UserInputType.Keyboard or (v155 == Enum.UserInputType.MouseMovement or (v155 == Enum.UserInputType.MouseButton1 or v155 == Enum.UserInputType.MouseButton2)) then
		v_u_13.Device = "PC"
	end
	if p153.KeyCode == Enum.KeyCode.Thumbstick1 or p153.KeyCode == Enum.KeyCode.Thumbstick2 then
		p154 = false
	end
	v_u_13.LastInputSoaked = p154
	local v156 = getButton()
	v_u_13.HoveredButton = v156
	if not v156 then
		v_u_13.MouseLocation = v_u_1:GetMouseLocation()
	end
	for _, v157 in pairs(v_u_152) do
		v157()
	end
end
v_u_1.InputBegan:Connect(v158)
v_u_1.InputChanged:Connect(v158)
function bindUpdate(p159) -- name: bindUpdate
	-- upvalues: (copy) v_u_152
	local v160 = v_u_152
	table.insert(v160, p159)
end
function setBackpackEnabled(p161) -- name: setBackpackEnabled
	-- upvalues: (copy) v_u_4
	v_u_4:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, p161)
end
v_u_13.GetMouseTarget = getMouseTarget
v_u_13.GetMouseHit = getMouseHit
v_u_13.GetMouseRay = getMouseRay
v_u_13.SteerChange = steerChange
v_u_13.ThrottleChange = throttleChange
v_u_13.VehicleToggleLights = vehicleToggleLights
v_u_13.CameraZoom = cameraZoom
v_u_13.ToggleFirstPerson = toggleFirstPerson
v_u_13.gamePadEnabledChange = gamePadEnabledChange
v_u_13.IsGamePadEnabled = isGamePadEnabled
v_u_13.CameraStick = cameraStick
v_u_13.ClickBegan = clickBegan
v_u_13.ClickEnded = clickEnded
v_u_13.Rotate = rotate
v_u_13.InteractSelectionMade = interactSelectionMade
v_u_13.InteractAbort = interactAbort
v_u_13.InteractSelectionScroll = interactSelectionScroll
v_u_13.InteractSelectionSideScroll = interactSelectionSideScroll
v_u_13.DropTool = dropTool
v_u_13.FinalizeWireSelection = finalizeWireSelection
v_u_13.RotatetTurnDraggerModel = rotateTurnDraggerModel
v_u_13.RotateProperty = rotateProperty
v_u_13.ButtonA = buttonA
v_u_13.ControllerSelectButton = controllerSelectButton
v_u_13.GamepadSelected = gamepadSelected
v_u_13.KeyboardSelected = keyboardSelected
v_u_13.BindDeviceUpdateCallback = bindUpdate
v_u_13.SetBackpackEnabled = setBackpackEnabled
return v_u_13