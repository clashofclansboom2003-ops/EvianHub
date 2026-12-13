-- Object: Players.Rvlxzzzzz23.PlayerGui.ItemInfoGUI.ItemInfoClient
-- Class: LocalScript
-- Decompiled by executor if supported.

task.wait(1)
game:GetService("RunService")
local v_u_1 = game.Players.LocalPlayer
local v_u_2 = require(v_u_1:WaitForChild("PlayerGui"):WaitForChild("Scripts"):WaitForChild("SetSelectedButton"))
local v_u_3 = script.Parent.Info
local v4 = script.Parent.ShowItemInfo
local v_u_5 = script.Parent.Parent:WaitForChild("ClientInfoIsOpen")
local v_u_6 = v_u_1.PlayerGui:WaitForChild("StructureDraggingGUI"):WaitForChild("DragItem")
local v_u_7 = v_u_1.PlayerGui:WaitForChild("WireDraggingGUI"):WaitForChild("DragWire")
local v_u_8 = game.ReplicatedStorage.PlaceStructure.ClientPlacedStructure
local v_u_9 = game.ReplicatedStorage.PlaceStructure.ClientPlacedBlueprint
local v_u_10 = game.ReplicatedStorage.PlaceStructure.ClientPlacedWire
local v_u_11 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_12 = require(game.ReplicatedStorage.Interaction.InteractionPermission)
local v_u_13 = nil
function doInfo(p14, _) -- name: doInfo
	-- upvalues: (ref) v_u_13, (copy) v_u_3, (copy) v_u_12, (copy) v_u_1, (copy) v_u_5, (copy) v_u_2
	local v15 = nil
	local v16
	if p14:FindFirstChild("BoxItemName") then
		v_u_13 = nil
		v_u_3.Main.Delete.Visible = false
		v16 = game.ReplicatedStorage.ClientItemInfo:FindFirstChild(p14.BoxItemName.Value)
		if not p14:FindFirstChild("Type") then
			error("Could not find type for " .. p14:GetFullName())
		end
		v_u_3.Main.InfoLine1Name.Text = "Cost:"
		v_u_3.Main.InfoLine1Value.Text = v16.Price.Value
		if p14.Type.Value == "Blueprint" then
			v_u_3.Main.InfoLine2Name.Text = "Wood required:"
			v_u_3.Main.InfoLine2Value.Text = v16.WoodCost.Value
		else
			v_u_3.Main.InfoLine2Name.Text = ""
			v_u_3.Main.InfoLine2Value.Text = ""
		end
		v_u_3.Main.Move.Visible = false
	else
		v_u_13 = p14
		v_u_3.Main.Delete.Visible = v_u_12:UserCanInteract(v_u_1, p14, "Destroy")
		v16 = game.ReplicatedStorage.ClientItemInfo:FindFirstChild(p14.ItemName.Value)
		if p14.Type.Value == "Blueprint" then
			v_u_3.Main.InfoLine1Name.Text = "Wood required:"
			v_u_3.Main.InfoLine1Value.Text = v16.WoodCost.Value
		else
			v_u_3.Main.InfoLine1Name.Text = ""
			v_u_3.Main.InfoLine1Value.Text = ""
		end
		v_u_3.Main.InfoLine2Name.Text = ""
		v_u_3.Main.InfoLine2Value.Text = ""
		if p14.Type.Value == "Blueprint" or (p14.Type.Value == "Structure" or (p14.Type.Value == "Furniture" or (p14.Type.Value == "Vehicle Spot" or p14.Type.Value == "Wire"))) then
			v_u_3.Main.Move.Visible = v_u_12:UserCanInteract(v_u_1, p14, "MoveStructure")
			v15 = v_u_3.Main.Move
		else
			v_u_3.Main.Move.Visible = false
			v15 = v_u_3.Main.Delete
		end
	end
	v_u_3.Main.ItemName.Text = v16.ItemName.Value
	v_u_3.Main.Type.Text = p14.Type.Value
	v_u_3.Main.ItemImage.Image = v16.ItemImage.Value
	v_u_3.Main.Description.Text = v16.Description.Value
	v_u_5.Value = true
	setPlatformControls()
	setVisibility(true)
	if v15 then
		v_u_2(v15)
	end
end
function destroyStructure() -- name: destroyStructure
	-- upvalues: (copy) v_u_11, (copy) v_u_3, (ref) v_u_13
	if v_u_11.Bump(v_u_3.Main.Delete) then
		if v_u_3.Main.Delete.Visible and v_u_3.Visible then
			game.ReplicatedStorage.Interaction.DestroyStructure:FireServer(v_u_13)
			exitInfo(true)
		end
	end
end
function moveStructure() -- name: moveStructure
	-- upvalues: (copy) v_u_3, (copy) v_u_11, (ref) v_u_13, (copy) v_u_12, (copy) v_u_1, (copy) v_u_6, (copy) v_u_9, (copy) v_u_8, (copy) v_u_7, (copy) v_u_10
	if v_u_3.Main.Move.Visible and v_u_3.Visible then
		if v_u_11.Bump(v_u_3.Main.Move) then
			if v_u_3.Main.Move.Visible and v_u_3.Visible then
				local v17 = v_u_13
				if not v_u_12:UserCanInteract(v_u_1, v17, "MoveStructure") then
					return
				end
				local v18 = v17.Type.Value
				local v19 = v17.ItemName.Value
				local v20 = v17:FindFirstChild("BlueprintWoodClass")
				local v21 = v17.PrimaryPart and v17.PrimaryPart.CFrame or v17.MainCFrame.Value
				local v22 = v17.Owner.Value
				exitInfo(true)
				v17.Parent = nil
				local v23 = game.ReplicatedStorage.ClientItemInfo:FindFirstChild(v19)
				if not v23 then
					warn("No model found for moving " .. v19)
					return
				end
				local v24 = v23.Type.Value == "Wire"
				if not v24 then
					local v25, v26 = v_u_6:Invoke((v23:FindFirstChild("PlacingModel") or v23.Model):clone())
					if v_u_12:UserCanInteract(v_u_1, v17, "MoveStructure") then
						v21 = v25 or v21
					end
					if v_u_12:UserCanInteract(v_u_1, v17, "MoveStructure") then
						v22 = v26 or v22
					end
					if v18 == "Blueprint" then
						v_u_9:FireServer(v19, v21, v22, v17, true)
						return
					elseif v20 then
						v_u_8:FireServer(v19, v21, v22, v20.Value, v17, true)
					else
						v_u_8:FireServer(v19, v21, v22, nil, v17, true)
					end
				end
				if v24 then
					local v27 = 0
					local v28 = {}
					v27 = v27 + 1
					local v29
					if v27 == 1 then
						v29 = v17:FindFirstChild("End1")
					else
						v29 = v17:FindFirstChild("Point" .. v27)
					end
					local v30 = v29 or v17:FindFirstChild("End2")
					local v31 = v30.Position
					table.insert(v28, v31)
					if v30.Name ~= "End2" then
						continue
					end
					local v32, v33 = v_u_7:Invoke(v23)
					if v_u_12:UserCanInteract(v_u_1, v17, "MoveStructure") then
						v28 = v32 or v28
					end
					if v_u_12:UserCanInteract(v_u_1, v17, "MoveStructure") then
						v22 = v33 or v22
					end
					v_u_10:FireServer(v23, v28, v22, v17, true)
				end
			end
		end
	else
		return
	end
end
function exitInfo(p34) -- name: exitInfo
	-- upvalues: (copy) v_u_3, (copy) v_u_11, (ref) v_u_13, (copy) v_u_5, (copy) v_u_2
	if v_u_3.Visible then
		if p34 or v_u_11.Bump(v_u_3.Quit) then
			v_u_13 = nil
			setVisibility(false)
			v_u_5.Value = false
			v_u_2(nil)
		end
	else
		return
	end
end
v4.Event:connect(doInfo)
function setVisibility(p35) -- name: setVisibility
	-- upvalues: (copy) v_u_3
	v_u_3.Visible = p35
end
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_1, (copy) v_u_3
	require(v_u_1.PlayerGui.Scripts.SetPlatformControls)({ v_u_3.Quit })
end
task.wait(1)
input = require(script.Parent.Parent:WaitForChild("Scripts"):WaitForChild("UserInput"))
input.InteractAbort(exitInfo)
v_u_3.Quit.MouseButton1Click:connect(function()
	exitInfo()
end)
v_u_3.Main.Delete.MouseButton1Click:connect(function()
	destroyStructure()
end)
v_u_3.Main.Move.MouseButton1Click:connect(function()
	moveStructure()
end)