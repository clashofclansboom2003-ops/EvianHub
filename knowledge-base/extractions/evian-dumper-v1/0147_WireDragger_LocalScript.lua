-- Object: Players.Rvlxzzzzz23.PlayerGui.WireDraggingGUI.WireDragger
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("RunService")
local v_u_2 = require(game.ReplicatedStorage:WaitForChild("Util"):WaitForChild("PlacementUtil"))
local v_u_3 = game.Players.LocalPlayer
local v_u_4 = v_u_3.Character or v_u_3.CharacterAdded:wait()
local v_u_5 = v_u_4:WaitForChild("Humanoid")
local v_u_6 = workspace.CurrentCamera
v_u_3.CharacterAdded:connect(function()
	-- upvalues: (ref) v_u_4, (copy) v_u_3, (ref) v_u_5, (ref) v_u_6
	v_u_4 = v_u_3.Character
	v_u_5 = v_u_4:WaitForChild("Humanoid")
	v_u_6 = workspace.CurrentCamera
end)
v_u_3:GetMouse()
local v_u_7 = script.Parent:WaitForChild("Confirm")
local v_u_8 = script.Parent:WaitForChild("Back")
local v_u_9 = script.Parent:WaitForChild("Finalize")
local v_u_10 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v11 = script.Parent:WaitForChild("DragWire")
local v_u_12 = {}
require(game.ReplicatedStorage.Interaction.InteractionPermission)
local v_u_13 = require(game.ReplicatedStorage.Interaction.CanPlace)
local v_u_14 = game.Players.LocalPlayer.PlayerGui:WaitForChild("ClientSounds"):WaitForChild("PlaceStructure")
local v_u_15 = nil
local v_u_16 = false
local v_u_17 = nil
local v_u_18 = ""
function v11.OnInvoke(p_u_19) -- name: OnInvoke
	-- upvalues: (copy) v_u_3, (ref) v_u_15, (copy) v_u_9, (ref) v_u_4, (ref) v_u_18, (ref) v_u_16, (ref) v_u_12, (copy) v_u_13, (ref) v_u_17, (copy) v_u_2, (copy) v_u_1, (copy) v_u_14
	v_u_3.PlayerGui.IsPlacingStructure.Value = true
	if v_u_15 == "Placing" then
		exitPlacementMode()
		task.wait(0.1)
	end
	v_u_15 = "Placing"
	setPlatformControls()
	setGUIVisibility(true)
	local v_u_20 = Instance.new("Model", workspace.CurrentCamera)
	local v21 = {}
	local v22 = nil
	while v_u_15 == "Placing" or (v_u_15 == "Add Point" or v_u_15 == "Remove Point") do
		v_u_9.Visible = #v21 >= 2
		v_u_20:ClearAllChildren()
		local v23 = true
		local v_u_24 = 0
		local function v34(p25, p26) -- name: drawLine
			-- upvalues: (ref) v_u_24, (copy) p_u_19, (copy) v_u_20, (ref) v_u_4, (ref) v_u_18
			local v27 = (p25 - p26).magnitude
			v_u_24 = v_u_24 + v27
			local v28 = Instance.new("Part")
			v28.Shape = Enum.PartType.Cylinder
			v28.Anchored = true
			v28.CanCollide = false
			v28.CFrame = CFrame.new(p25, p26) * CFrame.new(0, 0, -v27 / 2) * CFrame.Angles(0, 1.5707963267948966, 0)
			local v29 = p_u_19.OtherInfo.Thickness.Value
			local v30 = p_u_19.OtherInfo.Thickness.Value
			v28.Size = Vector3.new(v27, v29, v30)
			v28.TopSurface = Enum.SurfaceType.Smooth
			v28.BottomSurface = Enum.SurfaceType.Smooth
			v28.BrickColor = BrickColor.new("Light grey")
			v28.Parent = v_u_20
			if v27 < 0.5 then
				v28.BrickColor = BrickColor.new("Bright red")
				return false, "Wire section too short"
			end
			if v_u_24 > p_u_19.OtherInfo.MaxLength.Value then
				v28.BrickColor = BrickColor.new("Bright red")
				return false, "Wire too long"
			end
			local v31 = Ray.new(p25, p26 - p25)
			local v32 = { v_u_4, v_u_20 }
			local v33, _ = workspace:FindPartOnRayWithIgnoreList(v31, v32)
			if not v33 then
				return true, v_u_18
			end
			v28.BrickColor = BrickColor.new("Bright red")
			return false, "Something is interrupting the wire path"
		end
		local function v37(p35) -- name: drawBall
			-- upvalues: (copy) p_u_19, (copy) v_u_20
			local v36 = Instance.new("Part")
			v36.Anchored = true
			v36.CanCollide = false
			v36.Shape = Enum.PartType.Ball
			v36.Size = Vector3.new(1, 1, 1) * p_u_19.OtherInfo.Thickness.Value
			v36.CFrame = CFrame.new(p35)
			v36.TopSurface = Enum.SurfaceType.Smooth
			v36.BottomSurface = Enum.SurfaceType.Smooth
			v36.Parent = v_u_20
			return v36
		end
		for v38, v39 in pairs(v21) do
			local v40 = v37(v39)
			if v38 < #v21 then
				local v41, v42 = v34(v39, v21[v38 + 1])
				v_u_18 = v42
				v40.BrickColor = v41 and BrickColor.new("Light grey") or BrickColor.new("Bright red")
				v23 = v23 and v41
			else
				v40.BrickColor = BrickColor.new("Light grey")
			end
		end
		v_u_16 = v23
		local v43, v44 = getMousePoint(p_u_19.OtherInfo.Thickness.Value)
		local v45
		if #v21 > 0 and v44 then
			v43, v45 = v34(v21[#v21], v44)
		else
			v45 = not (v43 and v44) and "Can\'t place here" or nil
		end
		v_u_12 = v_u_13:GetPlayerLand(v_u_3, { "PlaceStructure", "MoveStructure", "Destroy" })
		local v46, v47 = v_u_13:CanPlace(v_u_3, v44, {
			["Land"] = v_u_12,
			["PermissionType"] = { "PlaceStructure", "MoveStructure", "Destroy" }
		})
		v_u_16 = v46
		v_u_17 = v47
		if v_u_16 then
			if v_u_16 then
				if #v21 == 0 then
					v22 = v_u_17
				elseif #v21 > 0 and v22 ~= v_u_17 then
					v43 = false
					v45 = "You cannot build accross different plots"
				end
			end
		else
			v43 = false
			v45 = "You can only place wires on your land"
		end
		if v44 then
			v37(v44).BrickColor = v43 and BrickColor.new("Light grey") or BrickColor.new("Bright red")
		end
		if v_u_15 == "Add Point" then
			if v43 then
				table.insert(v21, v44)
			else
				game.ReplicatedStorage.Notices.SendUserNotice:Fire(v45, 1.5)
			end
			v_u_15 = "Placing"
		elseif v_u_15 == "Remove Point" then
			if #v21 > 0 then
				table.remove(v21)
				v_u_15 = "Placing"
			else
				v_u_15 = "Abort placement"
			end
		end
		v_u_2.SetModelAppearance(v_u_20, v43)
		v_u_1.RenderStepped:Wait()
	end
	setGUIVisibility(false)
	v_u_3.PlayerGui.IsPlacingStructure.Value = false
	v_u_20:Destroy()
	if v_u_15 == "Confirm placement" then
		v_u_14:play()
		return v21, v22
	end
	if v_u_15 == "Abort placement" then
		return false
	end
end
function getMousePoint(p48) -- name: getMousePoint
	-- upvalues: (ref) v_u_6, (ref) v_u_4
	local v49 = input.GetMouseHit().p
	local v50 = input.GetMouseTarget()
	if v50 then
		local v51 = (v49 - v_u_6.CFrame.p).unit
		local v52 = v49 - v51 / 2
		local v53 = Ray.new(v52, v51)
		local v54 = { v_u_4 }
		for _ = 1, 100 do
			local v55, _, v56 = workspace:FindPartOnRayWithIgnoreList(v53, v54)
			if not v55 then
				return false, v49
			end
			if v55 == v50 then
				return true, v49 + v56 * p48 / 2
			end
			table.insert(v54, v55)
		end
	end
end
function addPoint() -- name: addPoint
	-- upvalues: (copy) v_u_7, (copy) v_u_10, (ref) v_u_15
	if v_u_7.Visible then
		if v_u_10.Bump(v_u_7) then
			v_u_15 = "Add Point"
		end
	else
		return
	end
end
function finalizeSelected() -- name: finalizeSelected
	-- upvalues: (copy) v_u_9, (copy) v_u_10, (ref) v_u_16, (ref) v_u_15, (ref) v_u_12, (ref) v_u_18
	if v_u_9.Visible then
		if v_u_10.Bump(v_u_9) then
			if v_u_16 then
				v_u_15 = "Confirm placement"
			elseif v_u_15 == "Placing" then
				if #v_u_12 == 0 then
					game.ReplicatedStorage.Notices.SendUserNotice:Fire("You must own land to place structures. Visit the land store to buy some.", 2.5)
				else
					game.ReplicatedStorage.Notices.SendUserNotice:Fire(v_u_18, 1.5)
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
function back() -- name: back
	-- upvalues: (copy) v_u_8, (copy) v_u_10, (ref) v_u_15
	if v_u_8.Visible then
		if v_u_10.Bump(v_u_8) then
			v_u_15 = "Remove Point"
		end
	else
		return
	end
end
function exitPlacementMode() -- name: exitPlacementMode
	-- upvalues: (copy) v_u_8, (ref) v_u_15
	if v_u_8.Visible then
		v_u_15 = "Abort placement"
	end
end
function roundVector(p57) -- name: roundVector
	local v58 = intervalRound(p57.X, 0.1)
	local v59 = intervalRound(p57.Y, 0.1)
	local v60 = intervalRound
	local v61 = p57.Z
	return Vector3.new(v58, v59, v60(v61, 0.1))
end
function intervalRound(p62, p63) -- name: intervalRound
	local v64 = math.fmod(p62, p63)
	if p63 / 2 <= v64 then
		v64 = p62 + p63 - v64
	elseif v64 < p63 / 2 then
		v64 = p62 - v64
	end
	return roundOff(v64, p63)
end
function roundOff(p65, p66) -- name: roundOff
	local v67 = p65 * 10 ^ p66 + 0.5
	return math.floor(v67) / 10 ^ p66
end
function setGUIVisibility(p68) -- name: setGUIVisibility
	-- upvalues: (copy) v_u_9, (copy) v_u_7, (copy) v_u_8
	v_u_9.Visible = p68
	v_u_7.Visible = p68
	v_u_8.Visible = p68
	input.SetBackpackEnabled(not p68)
end
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_7, (copy) v_u_8, (copy) v_u_9
	if input.Device == "Touch" then
		v_u_7.PlatformButton.Visible = false
		v_u_8.PlatformButton.Visible = false
		v_u_9.PlatformButton.Visible = false
		v_u_8.Position = v_u_8.TouchPosition.Position
		return
	else
		v_u_7.PlatformButton.Visible = true
		v_u_8.PlatformButton.Visible = true
		v_u_9.PlatformButton.Visible = true
		if input.Device == "Gamepad" then
			v_u_7.PlatformButton.Image = v_u_7.PlatformButton.Gamepad.Value
			v_u_9.PlatformButton.Image = v_u_9.PlatformButton.Gamepad.Value
			v_u_8.PlatformButton.Image = v_u_8.PlatformButton.Gamepad.Value
			v_u_7.PlatformButton.KeyLabel.Text = ""
			v_u_9.PlatformButton.KeyLabel.Text = ""
			v_u_8.PlatformButton.KeyLabel.Text = ""
		elseif input.Device == "PC" then
			v_u_7.PlatformButton.Image = v_u_7.PlatformButton.PC.Value
			v_u_8.PlatformButton.Image = v_u_8.PlatformButton.PC.Value
			v_u_9.PlatformButton.Image = v_u_9.PlatformButton.PC.Value
			v_u_7.PlatformButton.KeyLabel.Text = "E"
			v_u_8.PlatformButton.KeyLabel.Text = "B"
			v_u_9.PlatformButton.KeyLabel.Text = "F"
		end
	end
end
task.wait(1)
input = require(script.Parent.Parent.Scripts.UserInput)
input.InteractSelectionMade(addPoint)
input.InteractAbort(back)
input.FinalizeWireSelection(finalizeSelected)
v_u_9.MouseButton1Click:connect(function()
	finalizeSelected()
end)
v_u_8.MouseButton1Click:connect(function()
	back()
end)
v_u_7.MouseButton1Click:connect(function()
	addPoint()
end)