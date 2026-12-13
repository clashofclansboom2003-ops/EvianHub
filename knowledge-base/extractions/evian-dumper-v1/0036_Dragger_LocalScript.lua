-- Object: Players.Rvlxzzzzz23.PlayerGui.ItemDraggingGUI.Dragger
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game.Players.LocalPlayer
local v_u_2 = v_u_1.Character or v_u_1.CharacterAdded:wait()
local v_u_3 = v_u_2:WaitForChild("Humanoid")
local v_u_4 = v_u_3.WalkSpeed
local v_u_5 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_6 = game:GetService("RunService")
local v_u_7 = require(game.ReplicatedStorage.Util.GetItem)
local v_u_8 = script.Parent:WaitForChild("CanDrag")
local v_u_9 = script.Parent:WaitForChild("CanRotate")
local v_u_10 = script.Parent:WaitForChild("TouchEndDrag")
local v_u_11 = script.Parent:WaitForChild("TouchRotate")
local v_u_12 = script.Dragger
v_u_1.CharacterAdded:connect(function()
	-- upvalues: (ref) v_u_2, (copy) v_u_1, (ref) v_u_3, (copy) v_u_12
	v_u_2 = v_u_1.Character
	v_u_3 = v_u_2:WaitForChild("Humanoid")
	v_u_3.Died:connect(function()
		-- upvalues: (ref) v_u_12
		v_u_12.Parent = nil
	end)
end)
task.wait(1)
local v_u_13 = workspace.CurrentCamera
local v_u_14 = v_u_1:GetMouse()
local v_u_15 = false
local v_u_16 = 11
local v_u_17 = false
local v_u_18 = Instance.new("BodyPosition", v_u_12)
v_u_18.maxForce = Vector3.new(17000, 17000, 17000)
v_u_18.D = 800
local v_u_19 = Instance.new("BodyGyro", v_u_12)
v_u_19.maxTorque = Vector3.new(200, 200, 200)
v_u_19.P = 1200
v_u_19.D = 140
local v_u_20 = CFrame.new()
local v_u_21 = Instance.new("Weld", v_u_12)
local v_u_22 = require(game.ReplicatedStorage.Interaction.InteractionPermission)
local v_u_23 = game.ReplicatedStorage.Interaction.ClientIsDragging
local v_u_24 = nil
local v_u_25 = false
function click() -- name: click
	-- upvalues: (ref) v_u_15, (ref) v_u_2, (ref) v_u_20, (ref) v_u_24, (copy) v_u_13, (ref) v_u_16, (copy) v_u_12, (copy) v_u_19, (copy) v_u_7, (ref) v_u_3, (copy) v_u_23, (copy) v_u_6
	v_u_15 = true
	local v26 = input.GetMouseTarget()
	if not canDrag(v26) then
		return
	end
	local v27 = input.GetMouseHit().p
	if (v27 - v_u_2.Head.Position).magnitude > 11 then
		return
	end
	initializeDrag(v26, v27)
	v_u_20 = CFrame.new()
	v_u_24:Play(0.1, 1, 1)
	local v28 = workspace.DistributedGameTime
	local v29 = 0.05
	local v30 = 0
	local v31 = 0
	while v_u_15 and canDrag(v26) do
		local v32
		if input.Device == "Touch" then
			v32 = v_u_2.Head.Position + v_u_13.CFrame.LookVector * v_u_16 * 0.75
		else
			v32 = v_u_2.Head.Position + (input.GetMouseHit().p - v_u_2.Head.Position).unit * v_u_16
		end
		local v33 = Ray.new(v_u_2.Head.Position, v32 - v_u_2.Head.Position)
		local v34, v35 = workspace:FindPartOnRayWithIgnoreList(v33, { v_u_2, v_u_12, v26.Parent })
		if not v34 then
			v35 = v32
		end
		if (v_u_13.CoordinateFrame.p - v_u_2.Head.Position).magnitude > 2 then
			v35 = v35 + Vector3.new(0, 1.8, 0)
		end
		moveDrag(v35)
		v_u_19.cframe = CFrame.new(v_u_12.Position, v_u_13.CoordinateFrame.p) * v_u_20
		local v36 = v_u_7(v26) or v26.Parent
		local v37 = false
		for _, v38 in pairs({
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(0.7, -1.8, 0)).p, Vector3.new(0, -2.8, 0))
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(0.35, -1.8, 0)).p, Vector3.new(0, -2.8, 0))
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(0, -1.8, 0)).p, Vector3.new(0, -2.8, 0))
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(0.35, -1.8, 0)).p, Vector3.new(0, -2.8, 0))
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(-0.7, -1.8, 0)).p, Vector3.new(0, -2.8, 0))
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(0.35, -1.8, 0.6)).p, Vector3.new(0, -2.8, 0))
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(0, -1.8, 0.6)).p, Vector3.new(0, -2.8, 0))
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(0.35, -1.8, 0.6)).p, Vector3.new(0, -2.8, 0))
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(0.35, -1.8, -0.6)).p, Vector3.new(0, -2.8, 0))
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(0, -1.8, -0.6)).p, Vector3.new(0, -2.8, 0))
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(0.35, -1.8, -0.6)).p, Vector3.new(0, -2.8, 0))
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(0.5, -0.8, 0)).p, v_u_2.HumanoidRootPart.CFrame.lookVector),
				["State"] = Enum.HumanoidStateType.Climbing
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(-0.5, -0.8, 0)).p, v_u_2.HumanoidRootPart.CFrame.lookVector),
				["State"] = Enum.HumanoidStateType.Climbing
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(0.5, -1.3, 0)).p, v_u_2.HumanoidRootPart.CFrame.lookVector),
				["State"] = Enum.HumanoidStateType.Climbing
			},
			{
				["Ray"] = Ray.new((v_u_2.HumanoidRootPart.CFrame * CFrame.new(-0.5, -1.3, 0)).p, v_u_2.HumanoidRootPart.CFrame.lookVector),
				["State"] = Enum.HumanoidStateType.Climbing
			}
		}) do
			local v39 = v38.Ray
			local v40 = { v_u_2 }
			local v41, _ = workspace:FindPartOnRayWithIgnoreList(v39, v40)
			local v42
			if v41 then
				v42 = v_u_7(v41)
			else
				v42 = v41
			end
			if not v42 or v38.State and v_u_3:GetState() ~= v38.State then
				continue
			end
			if v42 == v36 then
				v37 = true
			else
				for _, v43 in pairs(v41:GetConnectedParts(true)) do
					if v43 ~= v26 then
						continue
					end
					v37 = true
				end
			end
			if not v37 then
				continue
			end
		end
		local v44 = v_u_3:GetState() == Enum.HumanoidStateType.Freefall and true or v_u_3:GetState() == Enum.HumanoidStateType.FallingDown
		if v37 then
			v30 = v30 + v29 * 500
		elseif v44 then
			v30 = v30 + v29
		else
			v30 = (v_u_12.Position - v35).magnitude <= 5 and 0 or v30 + v29
		end
		if v30 > 1.2 then
			break
		end
		if v28 - v31 > 0.5 then
			v_u_23:FireServer(v36)
		else
			v28 = v31
		end
		local v45
		v45, v29 = v_u_6.Stepped:wait()
		v31 = v28
		v28 = v45
	end
	v_u_24:Stop()
	endDrag()
end
function clickEnded() -- name: clickEnded
	-- upvalues: (ref) v_u_15
	v_u_15 = false
end
function holdDistanceChanged(p46) -- name: holdDistanceChanged
	-- upvalues: (ref) v_u_16
	v_u_16 = 7 + (1 - p46) * 4
end
function canDrag(p47) -- name: canDrag
	-- upvalues: (ref) v_u_2, (ref) v_u_3, (copy) v_u_7, (copy) v_u_22, (copy) v_u_1, (copy) v_u_19, (copy) v_u_12
	if v_u_2 then
		for _, v48 in pairs(v_u_2:GetChildren()) do
			if not v48:IsA("Tool") then
				continue
			end
			return false
		end
		if not p47 or (p47.Anchored or (not p47.Parent or v_u_3.Health <= 0)) then
			return false
		end
		if p47.Name == "LeafPart" then
			return false
		end
		for _, v49 in pairs(p47:GetConnectedParts()) do
			if v49.Name ~= "HumanoidRootPart" and not ((v49:IsA("Seat") or v49:IsA("VehicleSeat")) and v49.Occupant) then
				continue
			end
			return false
		end
		local v50 = v_u_7(p47) or p47
		for _, v51 in pairs(v50:GetChildren()) do
			if not ((v51:IsA("Seat") or v51:IsA("VehicleSeat")) and v51.Occupant) then
				continue
			end
			return false
		end
		if game.Players:GetPlayerFromCharacter(v50) then
			return false
		end
		if not v50:FindFirstChild("Owner") then
			return otherDraggable(v50, p47)
		end
		if not v_u_22:UserCanInteract(v_u_1, v50, "Grab") then
			return false
		end
		if not v50 then
			return false
		end
		if v50:FindFirstChild("TreeClass") then
			v_u_19.Parent = v_u_12
			return true
		end
		if v50:FindFirstChild("BoxItemName") then
			v_u_19.Parent = v_u_12
			return true
		end
		if v50:FindFirstChild("PurchasedBoxItemName") then
			v_u_19.Parent = v_u_12
			return true
		end
		if not v50:FindFirstChild("Handle") then
			return otherDraggable(v50, p47)
		end
		v_u_19.Parent = v_u_12
		return true
	end
end
function otherDraggable(p52, p53) -- name: otherDraggable
	-- upvalues: (copy) v_u_19, (copy) v_u_12
	local v54 = not (p52 and p52:FindFirstChild("DraggableItem")) and (p53 and p53.Parent)
	if v54 then
		v54 = p53.Parent:FindFirstChild("DraggableItem")
	end
	if v54 then
		if v54:FindFirstChild("NoRotate") then
			v_u_19.Parent = nil
		else
			v_u_19.Parent = v_u_12
		end
		return true
	end
end
function initializeDrag(p55, p56) -- name: initializeDrag
	-- upvalues: (ref) v_u_25, (copy) v_u_14, (copy) v_u_7, (copy) v_u_12, (copy) v_u_13, (copy) v_u_21
	v_u_25 = true
	local v57 = v_u_14
	local v58
	if p55 then
		v58 = v_u_7(p55) or p55
	else
		v58 = p55
	end
	v57.TargetFilter = v58
	v_u_12.CFrame = CFrame.new(p56, v_u_13.CoordinateFrame.p)
	v_u_21.Part0 = v_u_12
	v_u_21.Part1 = p55
	v_u_21.C0 = CFrame.new(p56, v_u_13.CoordinateFrame.p):inverse() * p55.CFrame
	v_u_21.Parent = v_u_12
	v_u_12.Parent = workspace
end
function endDrag() -- name: endDrag
	-- upvalues: (copy) v_u_14, (copy) v_u_12, (ref) v_u_25, (ref) v_u_15
	v_u_14.TargetFilter = nil
	v_u_12.Parent = nil
	v_u_25 = false
	v_u_15 = false
end
function touchDragBegin() -- name: touchDragBegin
	-- upvalues: (ref) v_u_15
	click()
	v_u_15 = false
end
function touchDragEnd() -- name: touchDragEnd
	-- upvalues: (copy) v_u_5, (copy) v_u_10, (ref) v_u_15
	if v_u_5.Bump(v_u_10) then
		if v_u_15 then
			clickEnded()
		end
	end
end
function touchRotateBegin() -- name: touchRotateBegin
	-- upvalues: (copy) v_u_11, (ref) v_u_17
	v_u_11.BackgroundColor3 = Color3.new(0.5, 0.5, 0.5)
	v_u_17 = true
end
function touchRotateEnd() -- name: touchRotateEnd
	-- upvalues: (copy) v_u_11, (ref) v_u_17
	v_u_11.BackgroundColor3 = Color3.new(1, 1, 1)
	v_u_17 = false
end
local v_u_59 = ""
function interactLoop() -- name: interactLoop
	-- upvalues: (ref) v_u_25, (ref) v_u_15, (ref) v_u_2, (ref) v_u_59, (copy) v_u_8, (copy) v_u_9, (copy) v_u_10, (copy) v_u_11, (copy) v_u_19, (copy) v_u_1
	while true do
		while true do
			task.wait()
			local v60 = input.GetMouseHit().p
			local v61 = input.GetMouseTarget()
			v_u_59 = v_u_25 and "Dragging" or (canDrag(v61) and (not v_u_15 and (v60 - v_u_2.Head.Position).magnitude < 11) and "Mouseover" or "")
			setPlatformControls()
			if v_u_59 ~= "" then
				break
			end
			v_u_8.Visible = false
			v_u_9.Visible = false
			v_u_10.Visible = false
			v_u_11.Visible = false
		end
		if v_u_59 == "Mouseover" then
			v_u_8.Visible = true
			v_u_9.Visible = false
			v_u_10.Visible = false
			v_u_11.Visible = false
		else
			if v_u_59 ~= "Dragging" then
				continue
			end
			v_u_8.Visible = false
			local v62 = (v_u_19.Parent == nil or not v_u_1:FindFirstChild("IsChatting")) and true or false or v_u_1.IsChatting.Value < 1
			local v63 = v_u_9
			local v64
			if input.Device == "Touch" then
				v64 = false
			else
				v64 = v62
			end
			v63.Visible = v64
			v_u_10.Visible = input.Device == "Touch"
			local v65 = v_u_11
			if input.Device ~= "Touch" then
				v62 = false
			end
			v65.Visible = v62
		end
	end
end
function moveDrag(p66) -- name: moveDrag
	-- upvalues: (copy) v_u_18
	v_u_18.position = p66
end
local v_u_67 = nil
function rotate(p68, _) -- name: rotate
	-- upvalues: (ref) v_u_25, (copy) v_u_1, (ref) v_u_3, (ref) v_u_4, (ref) v_u_17, (ref) v_u_67, (ref) v_u_20
	if v_u_25 then
		if input.Device ~= "Touch" or v_u_17 then
			if v_u_3.WalkSpeed > 1 then
				v_u_4 = v_u_3.WalkSpeed
				v_u_3.WalkSpeed = 0
			end
			v_u_67 = tick()
			local v69 = v_u_67
			while v_u_25 and (p68.magnitude > 0 and v_u_67 == v69) do
				v_u_20 = CFrame.Angles(0, -p68.X * 0.036, 0) * CFrame.Angles(p68.Y * 0.036, 0, p68.Z * 0.036) * v_u_20
				task.wait()
			end
			if p68.magnitude == 0 and (not v_u_1:FindFirstChild("IsChatting") or v_u_1.IsChatting.Value < 2) then
				v_u_3.WalkSpeed = v_u_4
			end
		end
	else
		if not v_u_1:FindFirstChild("IsChatting") or v_u_1.IsChatting.Value < 2 then
			v_u_3.WalkSpeed = v_u_4
		end
		return
	end
end
task.wait(1)
v_u_24 = v_u_3:LoadAnimation(script:WaitForChild("CarryItem"))
input = require(script.Parent.Parent:WaitForChild("Scripts"):WaitForChild("UserInput"))
input.ClickBegan(click, holdDistanceChanged)
input.ClickEnded(clickEnded)
input.Rotate(rotate)
v_u_8.MouseButton1Click:Connect(touchDragBegin)
v_u_10.MouseButton1Click:Connect(touchDragEnd)
v_u_11.MouseButton1Down:Connect(touchRotateBegin)
v_u_11.MouseButton1Up:Connect(touchRotateEnd)
local v_u_70 = v_u_8.Position
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_8, (copy) v_u_9, (copy) v_u_10, (copy) v_u_70
	if input.Device == "Touch" then
		v_u_8.PlatformButton.Visible = false
		v_u_9.PlatformButton.Visible = false
		v_u_8.Position = v_u_10.Position
		return
	else
		v_u_8.Position = v_u_70
		v_u_8.PlatformButton.Visible = true
		v_u_9.PlatformButton.Visible = true
		if input.Device == "Gamepad" then
			v_u_8.PlatformButton.Image = v_u_8.PlatformButton.Gamepad.Value
			v_u_8.PlatformButton.KeyLabel.Text = ""
			v_u_9.PlatformButton.Image = v_u_9.PlatformButton.Gamepad.Value
			v_u_9.PlatformButton.KeyLabel.Text = ""
		elseif input.Device == "PC" then
			v_u_8.PlatformButton.Image = v_u_8.PlatformButton.PC.Value
			v_u_8.PlatformButton.KeyLabel.Text = "CLICK"
			v_u_9.PlatformButton.Image = v_u_9.PlatformButton.PC.Value
			v_u_9.PlatformButton.KeyLabel.Text = "SHIFT + WASD"
		end
	end
end
interactLoop()