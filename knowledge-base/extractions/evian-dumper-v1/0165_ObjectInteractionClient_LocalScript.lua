-- Object: Players.Rvlxzzzzz23.PlayerGui.InteractionGUI.ObjectInteractionClient
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game.Players.LocalPlayer
local v_u_2 = v_u_1.Character or v_u_1.CharacterAdded:wait()
local v_u_3 = v_u_2:WaitForChild("Humanoid")
v_u_2:WaitForChild("Head")
local v_u_4 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_5 = require(game.ReplicatedStorage:WaitForChild("LocalizationUtil"))
local v_u_6 = require(game.ReplicatedStorage.Util.GetItem)
local v_u_7 = game:GetService("HttpService")
local v_u_8 = game:GetService("StarterGui")
local v_u_9 = game:GetService("TextService")
local v_u_10 = game:GetService("RunService")
local v_u_11 = game.ReplicatedStorage.Notices.ClientNoticeIsOpen
v_u_1:WaitForChild("CurrentlySavingOrLoading")
local v_u_12 = script.Parent:WaitForChild("Prompt")
local v_u_13 = script.Parent:WaitForChild("TouchDropTool")
local v_u_14 = script.Parent:WaitForChild("OwnerShow")
local v_u_15 = game.Players.LocalPlayer.PlayerGui:WaitForChild("TargetGui")
v_u_1.CharacterAdded:connect(function()
	-- upvalues: (ref) v_u_2, (copy) v_u_1, (ref) v_u_3
	v_u_2 = v_u_1.Character
	v_u_3 = v_u_2:WaitForChild("Humanoid")
	v_u_2:WaitForChild("Head")
	interactLoop()
end)
v_u_1:GetMouse()
local v_u_16 = game.ReplicatedStorage.Interaction.ClientInteracted
local v_u_17 = script.Parent.Parent.ItemInfoGUI.ShowItemInfo
local v_u_18 = v_u_1.PlayerGui.StructureDraggingGUI.DragItem
local v_u_19 = v_u_1.PlayerGui.WireDraggingGUI.DragWire
local v_u_20 = game.ReplicatedStorage.PlaceStructure.ClientPlacedStructure
local v_u_21 = game.ReplicatedStorage.PlaceStructure.ClientPlacedWire
local v_u_22 = game.ReplicatedStorage.PlaceStructure.BoxIsParented
local v_u_23 = require(game.ReplicatedStorage.Interaction.InteractionPermission)
local _ = script
local v_u_24 = false
local v_u_25 = nil
local v_u_26 = nil
local v_u_27 = nil
local v_u_28 = ""
function interactLoop() -- name: interactLoop
	-- upvalues: (ref) v_u_2, (ref) v_u_26, (copy) v_u_10, (ref) v_u_24, (copy) v_u_1, (ref) v_u_27, (copy) v_u_14, (ref) v_u_25
	v_u_2.ChildAdded:connect(function(p29)
		-- upvalues: (ref) v_u_26
		if p29:IsA("Tool") then
			v_u_26 = p29
			setDropToolVisible(p29.Name ~= "BlueprintTool")
		end
	end)
	v_u_2.ChildRemoved:connect(function(p30)
		-- upvalues: (ref) v_u_26
		if p30:IsA("Tool") then
			task.wait()
			if p30 == v_u_26 or not v_u_26 then
				v_u_26 = nil
				setDropToolVisible(false)
			end
		end
	end)
	while true do
		v_u_10.Stepped:Wait()
		if not v_u_2:FindFirstChild("Head") then
			break
		end
		v_u_24 = false
		if (not (v_u_26 and v_u_26:FindFirstChild("Range")) and 9 or v_u_26.Range.Value) > (v_u_2.Head.Position - input.GetMouseHit().p).magnitude and (v_u_1.IsChatting.Value <= 1 and not (v_u_1.PlayerGui.IsPlacingStructure.Value or v_u_1.PlayerGui.ClientInfoIsOpen.Value)) then
			local v31 = input.GetMouseTarget()
			v_u_27 = getInteractObject(v31)
			if v_u_27 then
				v_u_1.PlayerGui.MouseoverInteractionEngaged.Value = true
				showPrompt()
			else
				setPromptVisibility(false)
				if v_u_1.PlayerGui.MouseoverInteractionEngaged.Value then
					task.wait(0.3)
					v_u_1.PlayerGui.MouseoverInteractionEngaged.Value = false
				end
			end
		else
			v_u_27 = nil
			setPromptVisibility(false)
			if v_u_1.PlayerGui.MouseoverInteractionEngaged.Value then
				task.wait(0.3)
				v_u_1.PlayerGui.MouseoverInteractionEngaged.Value = false
			end
		end
		local v32 = v_u_14
		local v33 = v_u_24
		if v33 then
			v33 = v_u_25
		end
		v32.Visible = v33
		if v_u_25 then
			v_u_14.Text.Text = v_u_25.DisplayName
		end
		setReticleActive(v_u_27 and true or false)
	end
end
function getInteractObject(p34) -- name: getInteractObject
	-- upvalues: (copy) v_u_6, (ref) v_u_3, (copy) v_u_1, (copy) v_u_23, (ref) v_u_25, (ref) v_u_24, (ref) v_u_2, (ref) v_u_28
	local _ = script.Parent.Parent:WaitForChild("ServerInitializing"):WaitForChild("Initializing").Value
	local v35 = v_u_6(p34)
	if not v35 or (v_u_3.Health <= 0 or v_u_1.PlayerGui.IsPlacingStructure.Value) then
		return nil
	end
	if input.Device == "Touch" and (input.LastInputSoaked and not input.HoveredButton) then
		return nil
	end
	if v35 and p34.Parent then
		local v36, v37 = v_u_23:UserCanInteract(v_u_1, v35, "Interact")
		local v38, v39 = v_u_23:UserCanInteract(v_u_1, v35, "MoveStructure")
		local v40, v41 = v_u_23:UserCanInteract(v_u_1, v35, "Destroy")
		local v42, _ = v_u_23:UserCanInteract(v_u_1, v35, "Grab")
		v_u_25 = v37 or (v39 or v41)
		if v35 and not (v36 or (v38 or (v40 or v42))) then
			v_u_24 = true
			return nil
		end
		if not v35 then
			return nil
		end
		for _, v43 in pairs(v_u_2:GetChildren()) do
			if not v43:IsA("Tool") then
				continue
			end
			if not (v43:FindFirstChild("CuttingTool") and (v35:IsA("Model") and v35:FindFirstChild("TreeClass"))) then
				return nil
			end
			v_u_28 = ""
			return v35
		end
		if v35 and p34.Parent then
			if v35:IsA("Model") and v35:FindFirstChild("PurchasedBoxItemName") then
				if v36 then
					v_u_28 = "Open box"
					return v35
				end
				v_u_24 = true
			elseif v35:IsA("Model") and v35:FindFirstChild("ButtonRemote_" .. p34.Name) or p34.Parent:FindFirstChild("ButtonRemote_" .. p34.Name) then
				if v36 then
					v_u_28 = "Button interaction"
					return v35:FindFirstChild("ButtonRemote_" .. p34.Name) or p34.Parent:FindFirstChild("ButtonRemote_" .. p34.Name)
				end
				v_u_24 = true
			elseif v35:IsA("Model") and v35:FindFirstChild("ToolName") then
				if v36 then
					v_u_28 = "Pick up tool"
					return v35
				end
				v_u_24 = true
			elseif v35:IsA("Model") and (v35:FindFirstChild("BoxItemName") and game.ReplicatedStorage.ClientItemInfo:FindFirstChild(v35.BoxItemName.Value, true):FindFirstChild("ItemName")) then
				if v36 then
					v_u_28 = "Shop get info"
					return v35
				end
				v_u_24 = true
			elseif v35:IsA("Model") and (v35:FindFirstChild("Settings") and v35.Settings:FindFirstChild("PropertySoldSign")) then
				if v36 then
					v_u_28 = "Take down sold sign"
					return v35
				end
				v_u_24 = true
			elseif v35:IsA("Model") and (v35:FindFirstChild("Type") and (v35:FindFirstChild("ItemName") and (game.ReplicatedStorage.ClientItemInfo:FindFirstChild(v35.ItemName.Value) and game.ReplicatedStorage.ClientItemInfo:FindFirstChild(v35.ItemName.Value):FindFirstChild("ItemName")))) then
				if v36 or (v38 or v40) then
					v_u_28 = "Structure get info"
					return v35
				end
				v_u_24 = true
			elseif v35:IsA("Model") and (v35:FindFirstChild("TreeClass") and not p34.Anchored or (v35:FindFirstChild("Handle") or v35:FindFirstChild("DraggableItem"))) then
				v_u_24 = true
				if v42 then
					v_u_28 = ""
					return v35
				end
			end
		end
		return nil
	end
end
function setReticleActive(p44) -- name: setReticleActive
	-- upvalues: (copy) v_u_15
	v_u_15.Active.Value = p44
end
local v_u_45 = false
function interactWithObject() -- name: interactWithObject
	-- upvalues: (ref) v_u_24, (ref) v_u_27, (copy) v_u_4, (copy) v_u_12, (ref) v_u_28, (copy) v_u_18, (copy) v_u_20, (ref) v_u_45, (copy) v_u_22, (copy) v_u_19, (copy) v_u_21, (copy) v_u_17, (copy) v_u_16
	if not v_u_24 then
		if v_u_27 then
			if not v_u_4.Bump(v_u_12) then
				return
			end
			if v_u_27 and (v_u_28 == "Open box" and (v_u_27:FindFirstChild("Type") and (v_u_27.Type.Value == "Structure" or (v_u_27.Type.Value == "Furniture" or (v_u_27.Type.Value == "Vehicle" or (v_u_27.Type.Value == "Vehicle Spot" or (v_u_27.Type.Value == "Vehicle Spot" or v_u_27.Type.Value == "Wire"))))))) then
				local v46 = game.ReplicatedStorage.ClientItemInfo:FindFirstChild(v_u_27.PurchasedBoxItemName.Value)
				if v_u_27.Type.Value == "Structure" or (v_u_27.Type.Value == "Furniture" or (v_u_27.Type.Value == "Vehicle" or v_u_27.Type.Value == "Vehicle Spot")) then
					local v47 = v46 and v46:FindFirstChild("PlacingModel") and v46.PlacingModel:clone() or v46.Model:clone()
					if v47 then
						local v48 = v_u_27
						local v49 = v48.Parent
						v48.Parent = nil
						local v50 = v_u_27.PurchasedBoxItemName.Value
						local v51, v52 = v_u_18:Invoke(v47)
						if not v51 then
							v48.Parent = v49
							if v_u_22:InvokeServer(v48, v49) then
								game.ReplicatedStorage.Notices.SendUserNotice:Fire("Structure packed back into box.")
							else
								game.ReplicatedStorage.Notices.SendUserNotice:Fire("Someone else already opened this box.")
								v48:Destroy()
							end
						end
						v_u_20:FireServer(v50, v51, v52, nil, v48, false, true)
						if v50 == "Sawmill" and not v_u_45 then
							v_u_45 = true
							task.wait(1)
							game.ReplicatedStorage.Notices.ShowUserInstruction:Fire("BoughtSawmill")
							return
						end
					end
				elseif v_u_27.Type.Value == "Wire" then
					local v53 = v_u_27
					local v54 = v53.Parent
					v53.Parent = nil
					local v55, v56 = v_u_19:Invoke(v46)
					if v55 then
						v_u_21:FireServer(v46, v55, v56, v53, true)
						return
					else
						v53.Parent = v54
						if v_u_22:InvokeServer(v53, v54) then
							game.ReplicatedStorage.Notices.SendUserNotice:Fire("Wire packed back into box.")
						else
							game.ReplicatedStorage.Notices.SendUserNotice:Fire("Someone else already opened this box.")
							v53:Destroy()
						end
					end
				end
			else
				if v_u_27 and v_u_28 == "Button interaction" then
					game.ReplicatedStorage.Interaction.RemoteProxy:FireServer(v_u_27)
					return
				end
				if v_u_27 and (v_u_28 == "Shop get info" or v_u_28 == "Structure get info") then
					v_u_17:Fire(v_u_27, v_u_28)
					return
				end
				v_u_16:FireServer(v_u_27, v_u_28)
			end
		end
	end
end
function dropTool() -- name: dropTool
	-- upvalues: (copy) v_u_11, (ref) v_u_2, (ref) v_u_26, (copy) v_u_1, (copy) v_u_16
	if v_u_11.Value then
		return
	elseif v_u_2.Parent and v_u_2:FindFirstChild("Head") then
		local v57 = v_u_26
		if v_u_1:FindFirstChild("CurrentlySavingOrLoading") and not v_u_1.CurrentlySavingOrLoading.HardReload.Value then
			if v57 and (v_u_26 and (v57:FindFirstChild("Handle") and (v57.Handle.CFrame.p - v_u_2.Head.CFrame.p).magnitude < 20)) then
				v_u_26 = nil
				v_u_2.Humanoid:UnequipTools()
				v_u_16:FireServer(v57, "Drop tool", v57.Handle.CFrame)
			end
		end
	else
		return
	end
end
local v_u_58 = ""
function showPrompt() -- name: showPrompt
	-- upvalues: (copy) v_u_12, (ref) v_u_58, (ref) v_u_28, (copy) v_u_5, (ref) v_u_27, (copy) v_u_7, (copy) v_u_9
	if v_u_12.Visible and (v_u_58 == v_u_28 and v_u_28 ~= "Button interaction") then
		return
	end
	v_u_58 = v_u_28
	local v59
	if v_u_28 == "Open box" then
		v_u_12.PromptText.Text = v_u_5:Translate("Open box") or "Open box"
		v59 = v_u_9:GetTextSize(v_u_12.PromptText.Text, v_u_12.PromptText.TextSize, v_u_12.PromptText.Font, Vector2.new(500, v_u_12.PromptText.AbsoluteSize.Y))
		v_u_12.Size = UDim2.new(0, v59.X + v_u_12.PromptText.Position.X.Offset + 20, 0, v_u_12.Size.Y.Offset)
		setPlatformControls()
		setPromptVisibility(true)
		return
	end
	if v_u_28 == "Pick up tool" then
		v_u_12.PromptText.Text = v_u_5:TranslateByKey("PickUpObject", { game.ReplicatedStorage.ClientItemInfo:FindFirstChild(v_u_27.ToolName.Value).ItemName.Value }) or "Interact"
		v59 = v_u_9:GetTextSize(v_u_12.PromptText.Text, v_u_12.PromptText.TextSize, v_u_12.PromptText.Font, Vector2.new(500, v_u_12.PromptText.AbsoluteSize.Y))
		v_u_12.Size = UDim2.new(0, v59.X + v_u_12.PromptText.Position.X.Offset + 20, 0, v_u_12.Size.Y.Offset)
		setPlatformControls()
		setPromptVisibility(true)
		return
	end
	if v_u_28 == "Shop get info" then
		v_u_12.PromptText.Text = v_u_5:Translate("Check") or "Check"
		v59 = v_u_9:GetTextSize(v_u_12.PromptText.Text, v_u_12.PromptText.TextSize, v_u_12.PromptText.Font, Vector2.new(500, v_u_12.PromptText.AbsoluteSize.Y))
		v_u_12.Size = UDim2.new(0, v59.X + v_u_12.PromptText.Position.X.Offset + 20, 0, v_u_12.Size.Y.Offset)
		setPlatformControls()
		setPromptVisibility(true)
		return
	end
	if v_u_28 == "Structure get info" then
		v_u_12.PromptText.Text = v_u_5:Translate("Check") or "Check"
		v59 = v_u_9:GetTextSize(v_u_12.PromptText.Text, v_u_12.PromptText.TextSize, v_u_12.PromptText.Font, Vector2.new(500, v_u_12.PromptText.AbsoluteSize.Y))
		v_u_12.Size = UDim2.new(0, v59.X + v_u_12.PromptText.Position.X.Offset + 20, 0, v_u_12.Size.Y.Offset)
		setPlatformControls()
		setPromptVisibility(true)
		return
	end
	if v_u_28 == "Take down sold sign" then
		v_u_12.PromptText.Text = v_u_5:Translate("Remove sign") or "Remove sign"
		v59 = v_u_9:GetTextSize(v_u_12.PromptText.Text, v_u_12.PromptText.TextSize, v_u_12.PromptText.Font, Vector2.new(500, v_u_12.PromptText.AbsoluteSize.Y))
		v_u_12.Size = UDim2.new(0, v59.X + v_u_12.PromptText.Position.X.Offset + 20, 0, v_u_12.Size.Y.Offset)
		setPlatformControls()
		setPromptVisibility(true)
		return
	end
	if v_u_28 ~= "Button interaction" then
		setPromptVisibility(false)
		return
	end
	if not v_u_27:FindFirstChild("ButtonPrompt") then
		v_u_12.PromptText.Text = "Interact"
		v59 = v_u_9:GetTextSize(v_u_12.PromptText.Text, v_u_12.PromptText.TextSize, v_u_12.PromptText.Font, Vector2.new(500, v_u_12.PromptText.AbsoluteSize.Y))
		v_u_12.Size = UDim2.new(0, v59.X + v_u_12.PromptText.Position.X.Offset + 20, 0, v_u_12.Size.Y.Offset)
		setPlatformControls()
		setPromptVisibility(true)
		return
	end
	if not v_u_27.ButtonPrompt:FindFirstChild("TranslateFormat") then
		v_u_12.PromptText.Text = v_u_5:Translate(v_u_27.ButtonPrompt.Value)
		v59 = v_u_9:GetTextSize(v_u_12.PromptText.Text, v_u_12.PromptText.TextSize, v_u_12.PromptText.Font, Vector2.new(500, v_u_12.PromptText.AbsoluteSize.Y))
		v_u_12.Size = UDim2.new(0, v59.X + v_u_12.PromptText.Position.X.Offset + 20, 0, v_u_12.Size.Y.Offset)
		setPlatformControls()
		setPromptVisibility(true)
		return
	end
	local v60 = v_u_7:JSONDecode(v_u_27.ButtonPrompt.TranslateFormat.Value)
	local v61 = v60.Key
	local v62
	if typeof(v61) == "string" then
		local v63 = v60.Format
		if typeof(v63) == "string" then
			v_u_12.PromptText.Text = v_u_5:TranslateByKey(v60.Key, v60.Format) or "Interact"
			v59 = v_u_9:GetTextSize(v_u_12.PromptText.Text, v_u_12.PromptText.TextSize, v_u_12.PromptText.Font, Vector2.new(500, v_u_12.PromptText.AbsoluteSize.Y))
			v_u_12.Size = UDim2.new(0, v59.X + v_u_12.PromptText.Position.X.Offset + 20, 0, v_u_12.Size.Y.Offset)
			setPlatformControls()
			setPromptVisibility(true)
			return
		else
			v62 = v60.Format
			if typeof(v62) == "table" then
				v_u_12.PromptText.Text = v_u_5:TranslateByKey(v60.Key, v60.Format) or "Interact"
				v59 = v_u_9:GetTextSize(v_u_12.PromptText.Text, v_u_12.PromptText.TextSize, v_u_12.PromptText.Font, Vector2.new(500, v_u_12.PromptText.AbsoluteSize.Y))
				v_u_12.Size = UDim2.new(0, v59.X + v_u_12.PromptText.Position.X.Offset + 20, 0, v_u_12.Size.Y.Offset)
				setPlatformControls()
				setPromptVisibility(true)
			else
				warn("Bad format type: ", interactWithObject, v60.Key, v60.Format)
				v_u_12.PromptText.Text = "Interact"
				v59 = v_u_9:GetTextSize(v_u_12.PromptText.Text, v_u_12.PromptText.TextSize, v_u_12.PromptText.Font, Vector2.new(500, v_u_12.PromptText.AbsoluteSize.Y))
				v_u_12.Size = UDim2.new(0, v59.X + v_u_12.PromptText.Position.X.Offset + 20, 0, v_u_12.Size.Y.Offset)
				setPlatformControls()
				setPromptVisibility(true)
			end
		end
	else
		v62 = v60.Format
		if typeof(v62) == "table" then
			v_u_12.PromptText.Text = v_u_5:TranslateByKey(v60.Key, v60.Format) or "Interact"
			v59 = v_u_9:GetTextSize(v_u_12.PromptText.Text, v_u_12.PromptText.TextSize, v_u_12.PromptText.Font, Vector2.new(500, v_u_12.PromptText.AbsoluteSize.Y))
			v_u_12.Size = UDim2.new(0, v59.X + v_u_12.PromptText.Position.X.Offset + 20, 0, v_u_12.Size.Y.Offset)
			setPlatformControls()
			setPromptVisibility(true)
		else
			warn("Bad format type: ", interactWithObject, v60.Key, v60.Format)
			v_u_12.PromptText.Text = "Interact"
			v59 = v_u_9:GetTextSize(v_u_12.PromptText.Text, v_u_12.PromptText.TextSize, v_u_12.PromptText.Font, Vector2.new(500, v_u_12.PromptText.AbsoluteSize.Y))
			v_u_12.Size = UDim2.new(0, v59.X + v_u_12.PromptText.Position.X.Offset + 20, 0, v_u_12.Size.Y.Offset)
			setPlatformControls()
			setPromptVisibility(true)
		end
	end
end
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_12
	if input.Device == "Touch" then
		v_u_12.PlatformButton.Visible = false
		return
	else
		v_u_12.PlatformButton.Visible = true
		if input.Device == "Gamepad" then
			v_u_12.PlatformButton.Image = v_u_12.PlatformButton.Gamepad.Value
			v_u_12.PlatformButton.KeyLabel.Text = ""
		elseif input.Device == "PC" then
			v_u_12.PlatformButton.Image = v_u_12.PlatformButton.PC.Value
			v_u_12.PlatformButton.KeyLabel.Text = "E"
		end
	end
end
function setPromptVisibility(p64) -- name: setPromptVisibility
	-- upvalues: (ref) v_u_27, (copy) v_u_12
	if not (p64 or v_u_27) then
		setReticleActive(p64)
	end
	v_u_12.Visible = p64
end
function setDropToolVisible(p65) -- name: setDropToolVisible
	-- upvalues: (copy) v_u_8, (copy) v_u_13
	if input.Device == "Touch" and (p65 and v_u_8:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack)) then
		v_u_13.Visible = true
		v_u_13.Position = UDim2.new(0.5, 0, 1, -72)
	else
		v_u_13.Visible = false
	end
end
function touchDropToolClicked() -- name: touchDropToolClicked
	-- upvalues: (copy) v_u_4, (copy) v_u_13
	if v_u_4.Bump(v_u_13) then
		dropTool()
	end
end
input = require(script.Parent.Parent:WaitForChild("Scripts"):WaitForChild("UserInput"))
input.InteractSelectionMade(interactWithObject)
v_u_12.MouseButton1Click:connect(interactWithObject)
input.DropTool(dropTool)
v_u_13.MouseButton1Click:Connect(touchDropToolClicked)
interactLoop()