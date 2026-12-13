-- Object: Players.Rvlxzzzzz23.PlayerGui.StructureDraggingGUI.StructureDragger
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("RunService")
local v2 = game:GetService("UserInputService")
local v_u_3 = game:GetService("CollectionService")
local v_u_4 = require(game.ReplicatedStorage:WaitForChild("Util"):WaitForChild("PlacementUtil"))
local v_u_5 = game.Players.LocalPlayer
local v_u_6 = v_u_5.Character or v_u_5.CharacterAdded:wait()
local v_u_7 = v_u_6:WaitForChild("Humanoid")
local v_u_8 = workspace.CurrentCamera
v_u_5.CharacterAdded:connect(function()
	-- upvalues: (ref) v_u_6, (copy) v_u_5, (ref) v_u_7, (ref) v_u_8
	v_u_6 = v_u_5.Character
	v_u_7 = v_u_6:WaitForChild("Humanoid")
	v_u_8 = workspace.CurrentCamera
end)
v_u_5:GetMouse()
local v_u_9 = script.Parent:WaitForChild("Confirm")
local v_u_10 = script.Parent:WaitForChild("Quit")
local v_u_11 = script.Parent:WaitForChild("Rotate")
local v_u_12 = script.Parent:WaitForChild("Turn")
local v_u_13 = v_u_11:Clone()
v_u_13.Name = "Swap"
v_u_13.Position = v_u_9.Position + UDim2.new(0, 0, 0, -v_u_9.Size.Y.Offset * 1.2)
v_u_13.Size = v_u_9.Size
v_u_13.TextLabel.Text = "Swap"
v_u_13.PlatformButton.Gamepad.Value = "ButtonRb"
v_u_13.Visible = false
v_u_13.Parent = script.Parent
local v_u_14 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v15 = script.Parent:WaitForChild("DragItem")
local v_u_16 = {}
require(game.ReplicatedStorage.Interaction.InteractionPermission)
local v_u_17 = require(game.ReplicatedStorage.Interaction.CanPlace)
local v_u_18 = game.Players.LocalPlayer.PlayerGui:WaitForChild("ClientSounds"):WaitForChild("PlaceStructure")
local v_u_19 = nil
local v_u_20 = CFrame.new()
local v_u_21 = false
local v_u_22 = false
local v_u_23 = Instance.new("Dragger")
local v_u_24 = nil
local v_u_25 = nil
local v_u_26 = {}
function setDraggerHideInstances(p27) -- name: setDraggerHideInstances
	-- upvalues: (ref) v_u_26, (copy) v_u_3
	if p27 then
		for v28, v29 in pairs(v_u_26) do
			v28.Parent = v29
		end
		v_u_26 = {}
	else
		for _, v30 in pairs(v_u_3:GetTagged("DraggerHide")) do
			v_u_26[v30] = v30.Parent
			v30.Parent = nil
		end
	end
end
function v15.OnInvoke(p_u_31, _, _, p32, p_u_33, p34) -- name: OnInvoke
	-- upvalues: (copy) v_u_5, (ref) v_u_19, (copy) v_u_4, (ref) v_u_22, (ref) v_u_25, (copy) v_u_10, (ref) v_u_24, (copy) v_u_23, (ref) v_u_21, (ref) v_u_20, (ref) v_u_16, (copy) v_u_17, (copy) v_u_1, (copy) v_u_18
	v_u_5.PlayerGui.IsPlacingStructure.Value = true
	if v_u_19 == "Placing" then
		exitPlacementMode()
		task.wait(0.1)
	end
	v_u_19 = "Placing"
	setDraggerHideInstances(false)
	p_u_33 = p_u_33
	if p_u_33 then
		local v_u_35 = #p_u_33 > 1 and (p_u_33[p34 or 1] and p34 or 1) or false
	end
	local v36
	if v_u_35 then
		p_u_31 = p_u_33[v_u_35]
		for _, v37 in pairs(p_u_33) do
			if not v37.PrimaryPart then
				v37.PrimaryPart = v37.Main
			end
			for _, v38 in pairs(v37:GetDescendants()) do
				if not v38:IsA("BasePart") then
					continue
				end
				v38.CanCollide = false
				v38.CanTouch = false
				v38.CanQuery = false
			end
		end
		v36 = function()
			-- upvalues: (ref) p_u_31, (ref) v_u_35, (copy) p_u_33, (ref) v_u_4, (ref) v_u_22
			local v39 = p_u_31.PrimaryPart.CFrame
			p_u_31.Parent = nil
			v_u_35 = v_u_35 % #p_u_33 + 1
			p_u_31 = p_u_33[v_u_35]
			p_u_31:SetPrimaryPartCFrame(v39)
			v_u_4.SetModelAppearance(p_u_31, v_u_22)
			p_u_31.Parent = workspace.Effects
		end
	else
		v36 = nil
	end
	v_u_25 = v36
	setPlatformControls()
	setGUIVisibility(true)
	if p32 then
		v_u_10.TextLabel.Text = "Done"
	else
		v_u_10.TextLabel.Text = "Quit"
	end
	if not p_u_31.PrimaryPart then
		p_u_31.PrimaryPart = p_u_31.Main
	end
	local v_u_40 = v_u_4.GetDraggerBoundingBox(p_u_31)
	v_u_4.SetModelAppearance(p_u_31, false)
	v_u_4.SetBoundingBoxAppearance(v_u_40, false)
	local v_u_41 = { v_u_40.Part }
	v_u_24 = v_u_40
	for _, v42 in pairs(p_u_31:GetDescendants()) do
		if not v42:IsA("BasePart") then
			continue
		end
		v42.CanCollide = false
		v42.CanTouch = false
		v42.CanQuery = false
	end
	p_u_31.Parent = workspace.Effects
	local v43 = v_u_23
	local v44 = v_u_40.Part
	local v45 = -v_u_40.Part.Size / 2
	v43:MouseDown(v44, Vector3.new(0, v45, 0), v_u_41)
	local v_u_46 = nil
	local v_u_47 = nil
	local v_u_48 = nil
	v_u_21 = true
	local function v_u_54() -- name: dragStep
		-- upvalues: (ref) v_u_21, (ref) v_u_23, (copy) v_u_40, (ref) v_u_20, (copy) v_u_41, (ref) p_u_31, (ref) v_u_47, (ref) v_u_16, (ref) v_u_17, (ref) v_u_5, (ref) v_u_22, (ref) v_u_48, (ref) v_u_46, (ref) v_u_4
		if v_u_21 then
			v_u_23:MouseUp()
			v_u_40.Part.CFrame = CFrame.new(v_u_40.Part.CFrame.p) * v_u_20
			v_u_40.Part.Position = v_u_40.Part.Position
			local v49 = v_u_23
			local v50 = v_u_40.Part
			local v51 = -v_u_40.Part.Size / 2
			v49:MouseDown(v50, Vector3.new(0, v51, 0), v_u_41)
			v_u_21 = false
		end
		v_u_23:MouseMove(input:GetMouseRay())
		p_u_31:SetPrimaryPartCFrame(roundCFrame(v_u_40.Part.CFrame, p_u_31, v_u_40.Part) * CFrame.new(0, -v_u_40.Part.Size.Y / 2 + p_u_31.PrimaryPart.Size.Y / 2, 0))
		v_u_47 = v_u_40.Part.Position
		v_u_16 = v_u_17:GetPlayerLand(v_u_5, { "PlaceStructure", "MoveStructure", "Destroy" })
		local v52, v53 = v_u_17:CanPlace(v_u_5, p_u_31, {
			["Land"] = v_u_16,
			["PermissionType"] = { "PlaceStructure", "MoveStructure", "Destroy" }
		})
		v_u_22 = v52
		v_u_48 = v53
		if v_u_46 == v_u_22 or not v_u_22 then
			if v_u_46 ~= v_u_22 and not v_u_22 then
				v_u_4.SetModelAppearance(p_u_31, false)
				v_u_4.SetBoundingBoxAppearance(v_u_40, false)
			end
		else
			v_u_4.SetModelAppearance(p_u_31, true)
			v_u_4.SetBoundingBoxAppearance(v_u_40, true)
		end
		v_u_46 = v_u_22
	end
	p_u_31.Parent = workspace.Effects
	local v55 = v_u_1.PreRender:Connect(function()
		-- upvalues: (ref) p_u_31, (copy) v_u_54
		p_u_31:SetPrimaryPartCFrame(CFrame.new(0, -50, 0))
		v_u_54()
	end)
	local v56 = v_u_1.PreSimulation:Connect(function() end)
	local v57 = v_u_48
	while v_u_19 == "Placing" do
		v_u_1.RenderStepped:wait()
	end
	v55:Disconnect()
	v56:Disconnect()
	v_u_23:MouseUp()
	setGUIVisibility(false)
	p_u_31:SetPrimaryPartCFrame(roundCFrame(v_u_40.Part.CFrame, p_u_31, v_u_40.Part) * CFrame.new(0, -v_u_40.Part.Size.Y / 2 + p_u_31.PrimaryPart.Size.Y / 2, 0))
	local v58 = p_u_31.PrimaryPart.CFrame
	v_u_5.PlayerGui.IsPlacingStructure.Value = false
	if v_u_25 == v36 then
		v_u_25 = nil
	end
	setGUIVisibility(false)
	setDraggerHideInstances(true)
	v_u_40:Destroy()
	p_u_31:Destroy()
	for _, v59 in pairs(p_u_33 or {}) do
		v59:Destroy()
	end
	if v_u_19 == "Confirm placement" then
		v_u_18:play()
		return v58, v57, v_u_35
	end
	if v_u_19 == "Abort placement" then
		return false
	end
end
function selectionMade() -- name: selectionMade
	-- upvalues: (copy) v_u_9, (copy) v_u_14, (ref) v_u_24, (ref) v_u_22, (copy) v_u_17, (copy) v_u_5, (ref) v_u_16, (ref) v_u_19
	if v_u_9.Visible then
		if v_u_14.Bump(v_u_9) then
			if v_u_24 then
				v_u_22 = v_u_17:CanPlace(v_u_5, v_u_24, {
					["Land"] = nil,
					["PermissionType"] = "PlaceStructure",
					["Land"] = v_u_16
				})
			end
			if v_u_22 then
				v_u_19 = "Confirm placement"
			elseif v_u_19 == "Placing" then
				if #v_u_16 == 0 then
					game.ReplicatedStorage.Notices.SendUserNotice:Fire("You must own land to place structures. Visit the land store to buy some.", 2.5)
				else
					game.ReplicatedStorage.Notices.SendUserNotice:Fire("You may only build structures on your land.", 1.5)
				end
				game.Players.LocalPlayer.PlayerGui.ClientSounds.Err:Play()
			end
		else
			return
		end
	else
		return
	end
end
function exitPlacementMode() -- name: exitPlacementMode
	-- upvalues: (copy) v_u_10, (copy) v_u_14, (ref) v_u_19
	if v_u_10.Visible then
		if v_u_14.Bump(v_u_10) then
			setDraggerHideInstances(true)
			v_u_19 = "Abort placement"
		end
	else
		return
	end
end
local v_u_60 = false
function rotateTurn(p61, p62, p63) -- name: rotateTurn
	-- upvalues: (ref) v_u_60, (ref) v_u_7, (copy) v_u_11, (copy) v_u_14, (copy) v_u_12, (ref) v_u_20, (ref) v_u_21
	if p63 == "NotHolding" and v_u_60 then
		v_u_7.WalkSpeed = 16
		v_u_60 = false
	end
	if v_u_11.Visible then
		if p63 == "Holding" and not v_u_60 then
			v_u_7.WalkSpeed = 0
			v_u_60 = true
		end
		if p61 == 0 or v_u_14.Bump(v_u_11, true) then
			if p62 == 0 or v_u_60 and v_u_14.Bump(v_u_11, true) or v_u_14.Bump(v_u_12, true) then
				local _ = (v_u_20 * CFrame.Angles(1.5707963267948966, 0, 0)).lookVector
				if p62 ~= 0 then
					v_u_20 = CFrame.Angles(0, 0, 1.5707963267948966 * p62) * v_u_20
				end
				if p61 ~= 0 then
					v_u_20 = CFrame.Angles(0, 1.5707963267948966 * p61, 0) * v_u_20
				end
				v_u_21 = true
			end
		else
			return
		end
	else
		return
	end
end
function swapType() -- name: swapType
	-- upvalues: (ref) v_u_25, (copy) v_u_13, (copy) v_u_14
	if v_u_25 and v_u_13.Visible then
		if v_u_14.Bump(v_u_13) then
			v_u_25()
		end
	else
		return
	end
end
function snapAngleToNearestOrthogonal(p64) -- name: snapAngleToNearestOrthogonal
	local v65 = {
		Vector3.new(1, 0, 0),
		Vector3.new(-1, 0, 0),
		Vector3.new(0, 1, 0),
		Vector3.new(0, -1, 0),
		Vector3.new(0, 0, 1),
		Vector3.new(0, 0, -1)
	}
	local v66 = nil
	local v67 = nil
	local v68 = nil
	for _, v69 in pairs(v65) do
		local v70 = p64.RightVector:Dot(v69)
		if v66 and v66 >= v70 then
			continue
		end
		v67 = v69
		v66 = v70
	end
	local v71 = nil
	for _, v72 in pairs(v65) do
		local v73 = p64.UpVector:Dot(v72)
		if v71 and v71 >= v73 then
			continue
		end
		v68 = v72
		v71 = v73
	end
	return CFrame.fromMatrix(Vector3.new(), v67, v68)
end
function roundCFrame(p74, _, p75) -- name: roundCFrame
	local v76 = p75.Size
	local v77 = snapAngleToNearestOrthogonal(p74)
	local v78 = v77.lookVector.X + 0.5
	local v79 = math.floor(v78)
	local v80 = v77.lookVector.Y + 0.5
	local v81 = math.floor(v80)
	local v82 = v77.lookVector.Z + 0.5
	local v83 = math.floor(v82)
	local v84 = Vector3.new(v79, v81, v83)
	local v85 = (v77 * CFrame.Angles(0, -1.5707963267948966, 0)).lookVector.X + 0.5
	local v86 = math.floor(v85)
	local v87 = (v77 * CFrame.Angles(0, -1.5707963267948966, 0)).lookVector.Y + 0.5
	local v88 = math.floor(v87)
	local v89 = (v77 * CFrame.Angles(0, -1.5707963267948966, 0)).lookVector.Z + 0.5
	local v90 = math.floor(v89)
	local v91 = Vector3.new(v86, v88, v90)
	local v92 = (v77 * CFrame.Angles(1.5707963267948966, 0, 0)).lookVector.X + 0.5
	local v93 = math.floor(v92)
	local v94 = (v77 * CFrame.Angles(1.5707963267948966, 0, 0)).lookVector.Y + 0.5
	local v95 = math.floor(v94)
	local v96 = (v77 * CFrame.Angles(1.5707963267948966, 0, 0)).lookVector.Z + 0.5
	local v97 = math.floor(v96)
	local v98 = Vector3.new(v93, v95, v97)
	local v99 = 0
	local v100 = 0
	if v84 == Vector3.new(1, 0, 0) or v84 == Vector3.new(-1, 0, 0) then
		v99 = v76.Z
	elseif v91 == Vector3.new(1, 0, 0) or v91 == Vector3.new(-1, 0, 0) then
		v99 = v76.X
	elseif v98 == Vector3.new(1, 0, 0) or v98 == Vector3.new(-1, 0, 0) then
		v99 = v76.Y
	end
	if v84 == Vector3.new(0, 0, 1) or v84 == Vector3.new(0, 0, -1) then
		v100 = v76.Z
	elseif v91 == Vector3.new(0, 0, 1) or v91 == Vector3.new(0, 0, -1) then
		v100 = v76.X
	elseif v98 == Vector3.new(0, 0, 1) or v98 == Vector3.new(0, 0, -1) then
		v100 = v76.Y
	end
	local v101 = p74.p
	local v102 = v99 % 2
	local v103
	if math.abs(v102) < 0.01 then
		local v104 = v101.X + 0.5
		v103 = math.floor(v104)
	else
		local v105 = v99 % 2 - 1
		if math.abs(v105) < 0.01 then
			local v106 = v101.X + 1
			v103 = math.floor(v106) - 0.5
		else
			v103 = v101.X
		end
	end
	local v107 = v100 % 2
	local v108
	if math.abs(v107) < 0.01 then
		local v109 = v101.Z + 0.5
		v108 = math.floor(v109)
	else
		local v110 = v100 % 2 - 1
		if math.abs(v110) < 0.01 then
			local v111 = v101.Z + 1
			v108 = math.floor(v111) - 0.5
		else
			v108 = v101.Z
		end
	end
	local v112 = v101.Y
	local v113 = Vector3.new(v103, v112, v108)
	return CFrame.new(v113) * v77
end
function intervalRound(p114, p115) -- name: intervalRound
	local v116 = math.fmod(p114, p115)
	if p115 / 2 <= v116 then
		v116 = p114 + p115 - v116
	elseif v116 < p115 / 2 then
		v116 = p114 - v116
	end
	return roundOff(v116, p115)
end
function roundOff(p117, p118) -- name: roundOff
	local v119 = p117 * 10 ^ p118 + 0.5
	return math.floor(v119) / 10 ^ p118
end
function setGUIVisibility(p120) -- name: setGUIVisibility
	-- upvalues: (copy) v_u_10, (copy) v_u_9, (copy) v_u_11, (copy) v_u_12, (copy) v_u_13, (ref) v_u_25
	v_u_10.Visible = p120
	v_u_9.Visible = p120
	v_u_11.Visible = p120
	local v121 = v_u_12
	local v122
	if p120 then
		v122 = not input.IsGamePadEnabled()
	else
		v122 = p120
	end
	v121.Visible = v122
	local v123 = v_u_13
	local v124
	if p120 then
		v124 = v_u_25 ~= nil
	else
		v124 = p120
	end
	v123.Visible = v124
	input.SetBackpackEnabled(not p120)
end
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_9, (copy) v_u_10, (copy) v_u_11, (copy) v_u_12, (copy) v_u_13
	if input.Device == "Touch" then
		v_u_9.PlatformButton.Visible = false
		v_u_10.PlatformButton.Visible = false
		v_u_11.PlatformButton.Visible = false
		v_u_12.PlatformButton.Visible = false
		v_u_13.PlatformButton.Visible = false
		v_u_9.PlatformButton.Visible = false
		v_u_10.Position = v_u_10.TouchPosition.Position
		return
	else
		v_u_9.PlatformButton.Visible = true
		v_u_10.PlatformButton.Visible = true
		v_u_11.PlatformButton.Visible = true
		v_u_12.PlatformButton.Visible = true
		v_u_13.PlatformButton.Visible = true
		v_u_9.PlatformButton.Visible = true
		if input.Device == "Gamepad" then
			v_u_9.PlatformButton.Image = v_u_9.PlatformButton.Gamepad.Value
			v_u_10.PlatformButton.Image = v_u_10.PlatformButton.Gamepad.Value
			v_u_11.PlatformButton.Image = v_u_11.PlatformButton.Gamepad.Value
			v_u_13.PlatformButton.Image = v_u_13.PlatformButton.Gamepad.Value
			v_u_9.PlatformButton.KeyLabel.Text = ""
			v_u_10.PlatformButton.KeyLabel.Text = ""
			v_u_11.PlatformButton.KeyLabel.Text = ""
			v_u_13.PlatformButton.KeyLabel.Text = ""
		elseif input.Device == "PC" then
			v_u_9.PlatformButton.Image = v_u_9.PlatformButton.PC.Value
			v_u_10.PlatformButton.Image = v_u_10.PlatformButton.PC.Value
			v_u_11.PlatformButton.Image = v_u_11.PlatformButton.PC.Value
			v_u_12.PlatformButton.Image = v_u_11.PlatformButton.PC.Value
			v_u_13.PlatformButton.Image = v_u_13.PlatformButton.PC.Value
			v_u_9.PlatformButton.KeyLabel.Text = "E"
			v_u_10.PlatformButton.KeyLabel.Text = "B"
			v_u_11.PlatformButton.KeyLabel.Text = "R"
			v_u_12.PlatformButton.KeyLabel.Text = "T"
			v_u_13.PlatformButton.KeyLabel.Text = "F"
		end
	end
end
task.wait(1)
input = require(script.Parent.Parent.Scripts.UserInput)
input.InteractSelectionMade(selectionMade)
input.InteractAbort(exitPlacementMode)
input.RotatetTurnDraggerModel(rotateTurn)
v_u_9.MouseButton1Click:connect(function()
	selectionMade()
end)
v_u_10.MouseButton1Click:connect(function()
	exitPlacementMode()
end)
v_u_11.MouseButton1Click:connect(function()
	rotateTurn(1, 0)
end)
v_u_12.MouseButton1Click:connect(function()
	rotateTurn(0, 1)
end)
v_u_13.MouseButton1Click:connect(function()
	swapType()
end)
v2.InputBegan:connect(function(p125, p126)
	if not p126 then
		if p125.KeyCode == Enum.KeyCode.F or p125.KeyCode == Enum.KeyCode.ButtonR1 then
			swapType()
		end
	end
end)