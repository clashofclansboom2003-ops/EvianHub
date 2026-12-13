-- Object: Players.Rvlxzzzzz23.PlayerGui.PropertyPurchasingGUI.PropertyPurchasingClient
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("RunService")
local v_u_2 = game.Players.LocalPlayer
local v_u_3 = v_u_2.Character or v_u_2.CharacterAdded:wait()
local v_u_4 = v_u_3:WaitForChild("Humanoid")
local v_u_5 = workspace.CurrentCamera
local v_u_6 = v_u_4.WalkSpeed
local v_u_7 = script.Parent:WaitForChild("SelectPurchase")
local v_u_8 = script.Parent:WaitForChild("ConfirmPurchase")
local v9 = game.ReplicatedStorage.PropertyPurchasing.ClientEnterPropertyPurchaseMode
local v_u_10 = game.ReplicatedStorage.PropertyPurchasing.ClientPurchasedProperty
local v_u_11 = game.ReplicatedStorage.PropertyPurchasing.ClientExpandedProperty
local v_u_12 = game.ReplicatedStorage.PropertyPurchasing.SetPropertyPurchasingValue
local v13 = game.ReplicatedStorage.PropertyPurchasing.SelectLoadPlot
local v_u_14 = game.ReplicatedStorage.NPCDialog.PromptChat
local _ = game.ReplicatedStorage.Transactions.ClientToServer
local v_u_15 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_16 = require(game.ReplicatedStorage:WaitForChild("LocalizationUtil"))
local v_u_17 = ""
local v_u_18 = 1
local v_u_19 = 0
local v_u_20 = {}
local v_u_21 = false
local v_u_22 = 0
local v_u_23 = nil
local v_u_24 = nil
local v_u_25 = 0
local v_u_26 = false
local v_u_27 = script:WaitForChild("SelectionSquare")
local v_u_28 = nil
local v_u_29 = false
local v_u_30 = nil
local v_u_31 = 0
local v_u_32 = -1
local v_u_33 = nil
function enterPurchaseMode(p34, p35, p36) -- name: enterPurchaseMode
	-- upvalues: (ref) v_u_29, (ref) v_u_25, (copy) v_u_12, (ref) v_u_4, (ref) v_u_18, (ref) v_u_32, (ref) v_u_5, (ref) v_u_30, (ref) v_u_33, (ref) v_u_23, (ref) v_u_26, (ref) v_u_28, (copy) v_u_2, (ref) v_u_20, (ref) v_u_24, (ref) v_u_19, (copy) v_u_14
	v_u_29 = p35
	v_u_25 = p34
	v_u_12:InvokeServer(true)
	v_u_4.WalkSpeed = 0
	v_u_18 = 1
	v_u_32 = -1
	v_u_5.CameraType = Enum.CameraType.Scriptable
	v_u_30 = v_u_5.CoordinateFrame
	v_u_33 = p36
	v_u_23 = nil
	v_u_26 = false
	setPlatformControls()
	setSelectPurchaseVisibility(true)
	if v_u_29 then
		v_u_28 = nil
		for _, v37 in pairs(workspace.Properties:GetChildren()) do
			if v37.Owner.Value ~= v_u_2 then
				continue
			end
			v_u_28 = v37
			for _, v38 in pairs(v37:GetChildren()) do
				if not v38:IsA("BasePart") then
					continue
				end
				local v39 = v_u_20
				table.insert(v39, v38)
			end
		end
		local v40 = {}
		for _, v41 in pairs(v_u_20) do
			for v42 = -1, 1 do
				for v43 = -1, 1 do
					local v44 = v41.CFrame * CFrame.new(Vector3.new(v42, 0, v43) * v41.Size.X)
					local v45 = v42 ^ 2 + v43 ^ 2 ~= 2
					local v46 = v41.Parent.OriginSquare.CFrame:toObjectSpace(v44).p.X
					if math.abs(v46) > v41.Size.X * 2.5 then
						v45 = false
					else
						local v47 = v41.Parent.OriginSquare.CFrame:toObjectSpace(v44).p.Z
						if math.abs(v47) > v41.Size.Z * 2.5 then
							v45 = false
						end
					end
					for _, v48 in pairs(v_u_20) do
						if (v48.Position - v44.p).magnitude >= v41.Size.X / 2 then
							continue
						end
						v45 = false
					end
					for _, v49 in pairs(v40) do
						if (v49.p - v44.p).magnitude >= v41.Size.X / 2 then
							continue
						end
						v45 = false
					end
					if not v45 then
						break
					end
					table.insert(v40, v44)
				end
			end
		end
		v_u_20 = v40
	else
		for _, v50 in pairs(workspace.Properties:GetChildren()) do
			if v50.Name ~= "Property" or (v50.Owner.Value or not v_u_25) and v50.Owner.Value ~= v_u_2 then
				continue
			end
			local v51 = v_u_20
			table.insert(v51, v50)
		end
		if v_u_24 then
			v_u_18 = table.find(v_u_20, v_u_24) or 1
		end
	end
	v_u_19 = #v_u_20
	if v_u_19 <= 0 then
		v_u_14:FireServer(true, workspace.Stores.LandStore.Ruhven, workspace.Stores.LandStore.Ruhven.DialogNoMoreSpots)
		exitAll()
	else
		doRunLoop()
	end
end
v9.OnClientEvent:connect(enterPurchaseMode)
function v13.OnClientInvoke(p52) -- name: OnClientInvoke
	-- upvalues: (ref) v_u_23, (ref) v_u_22
	enterPurchaseMode(0, false, p52)
	return v_u_23, v_u_22
end
function exitAll() -- name: exitAll
	-- upvalues: (ref) v_u_17, (ref) v_u_20, (ref) v_u_32, (ref) v_u_26, (ref) v_u_5, (ref) v_u_30, (ref) v_u_4, (copy) v_u_6, (copy) v_u_12
	v_u_17 = ""
	v_u_20 = {}
	v_u_32 = -1
	setSelectPurchaseVisibility(false)
	setConfirmPurchaseVisibility(false)
	v_u_26 = false
	if v_u_32 >= 0 then
		v_u_5.CameraType = Enum.CameraType.Scriptable
		local v53 = v_u_30
		local v54 = (v53.p - v_u_5.CoordinateFrame.p).magnitude
		v_u_5:Interpolate(v53, v53 * CFrame.new(0, 0, -50), v54 / 800)
		task.wait(v54 / 800)
	end
	v_u_5.CameraType = Enum.CameraType.Custom
	v_u_4.WalkSpeed = v_u_6
	v_u_12:InvokeServer(false)
end
function doRunLoop() -- name: doRunLoop
	-- upvalues: (ref) v_u_17, (ref) v_u_29, (copy) v_u_27, (ref) v_u_33, (copy) v_u_7, (ref) v_u_20, (ref) v_u_4, (ref) v_u_5, (ref) v_u_18, (ref) v_u_32, (ref) v_u_22, (ref) v_u_31, (copy) v_u_1, (ref) v_u_26, (ref) v_u_21
	task.wait(0.2)
	v_u_17 = "Selecting"
	if v_u_29 then
		v_u_27.Parent = workspace.Effects
	end
	if v_u_33 then
		v_u_7.Rotate.Visible = true
		v_u_33.Parent = workspace.Effects
		script.Parent.Parent.LoadSaveGUI.Progress.Visible = false
	else
		v_u_7.Rotate.Visible = false
	end
	while #v_u_20 >= 1 and v_u_4.Health > 0 do
		if not v_u_5.Parent or v_u_5.CameraType ~= Enum.CameraType.Scriptable then
			exitAll()
			break
		end
		local v55 = v_u_20[v_u_18]
		if not v55 then
			exitAll()
			break
		end
		if v_u_32 == v_u_18 then
			if not v_u_26 then
				v_u_31 = v_u_31 + 0.005
				if v_u_29 then
					if v_u_29 then
						v_u_5.CoordinateFrame = v55 * CFrame.Angles(0, v_u_31, 0) * CFrame.Angles(-0.6283185307179586, 0, 0) * CFrame.new(0, 0, 200)
					end
				else
					v_u_5.CoordinateFrame = v55.OriginSquare.CFrame * CFrame.Angles(0, v_u_31, 0) * CFrame.Angles(-0.6283185307179586, 0, 0) * CFrame.new(0, 0, 200)
				end
			end
		else
			v_u_32 = v_u_18
			if v_u_33 then
				v_u_33:SetPrimaryPartCFrame(v55.OriginSquare.CFrame * CFrame.Angles(0, 1.5707963267948966 * v_u_22, 0))
			end
			local v56 = nil
			if v_u_29 then
				if v_u_29 then
					v56 = v55 * CFrame.Angles(0, v_u_31, 0) * CFrame.Angles(-0.6283185307179586, 0, 0) * CFrame.new(0, 0, 200)
					v_u_27.CFrame = v55
					v_u_5:Interpolate(v56, v55, (v56.p - v_u_5.CoordinateFrame.p).magnitude / 200)
				end
			else
				v56 = v55.OriginSquare.CFrame * CFrame.Angles(0, v_u_31, 0) * CFrame.Angles(-0.6283185307179586, 0, 0) * CFrame.new(0, 0, 200)
				local v57 = (v56.p - v_u_5.CoordinateFrame.p).magnitude
				v_u_5:Interpolate(v56, v55.OriginSquare.CFrame, v57 / 800)
			end
			if (v56.p - v_u_5.CoordinateFrame.p).magnitude > 1 then
				v_u_1.RenderStepped:wait()
				if v_u_32 == v_u_18 then
					continue
				end
			end
		end
		if v_u_21 then
			v_u_21 = false
			if v_u_33 then
				v_u_33:SetPrimaryPartCFrame(v55.OriginSquare.CFrame * CFrame.Angles(0, 1.5707963267948966 * v_u_22, 0))
			end
		end
		v_u_1.RenderStepped:wait()
	end
	for _, v58 in pairs(workspace.Effects:GetChildren()) do
		if v58.Name ~= "StructureModel" then
			continue
		end
		v58:Destroy()
	end
	v_u_27.Parent = nil
	if v_u_17 ~= "" then
		exitAll()
	end
end
function scrollSelection(p59) -- name: scrollSelection
	-- upvalues: (ref) v_u_17, (ref) v_u_18, (ref) v_u_19, (copy) v_u_15, (copy) v_u_7
	if v_u_17 == "Selecting" then
		v_u_18 = v_u_18 + p59
		if v_u_18 < 1 then
			v_u_18 = v_u_19
		elseif v_u_19 < v_u_18 then
			v_u_18 = 1
		end
		if p59 == -1 then
			v_u_15.Bump(v_u_7.Left)
		else
			v_u_15.Bump(v_u_7.Right)
		end
	else
		return
	end
end
function selectionMade() -- name: selectionMade
	-- upvalues: (ref) v_u_17, (ref) v_u_25, (copy) v_u_15, (copy) v_u_7, (copy) v_u_8, (ref) v_u_29, (ref) v_u_20, (ref) v_u_18, (ref) v_u_33, (copy) v_u_2, (copy) v_u_14, (ref) v_u_26, (ref) v_u_24, (ref) v_u_31, (ref) v_u_23, (copy) v_u_10, (ref) v_u_5, (copy) v_u_11, (ref) v_u_28, (copy) v_u_27
	if v_u_17 == "Selecting" and v_u_25 then
		if v_u_15.Bump(v_u_7.Purchase) then
			v_u_17 = "Confirming"
			setSelectPurchaseVisibility(false)
			setConfirmPurchaseVisibility(true)
		end
	else
		if v_u_17 == "Confirming" then
			if not v_u_15.Bump(v_u_8.Purchase) then
				return
			end
			v_u_17 = "JustPurchased"
			if v_u_29 or (not v_u_20[v_u_18].Owner.Value or v_u_33 and v_u_20[v_u_18].Owner.Value == v_u_2) then
				local _, v60 = game.ReplicatedStorage.LoadSaveRequests.GetSaving:InvokeServer()
				if v_u_25 <= game.Players.LocalPlayer.leaderstats.Money.Value and not v60 then
					v_u_17 = "PurchaseSuccess"
					if not v_u_33 then
						v_u_14:FireServer(true, workspace.Stores.LandStore.Ruhven, workspace.Stores.LandStore.Ruhven.DialogPurchaseComplete)
					end
					v_u_26 = true
					setSelectPurchaseVisibility(false)
					setConfirmPurchaseVisibility(false)
					if not v_u_29 then
						v_u_24 = v_u_20[v_u_18]
					end
					if v_u_33 then
						local _ = v_u_20[v_u_18].OriginSquare.CFrame * CFrame.Angles(0, v_u_31, 0) * CFrame.Angles(-0.3141592653589793, 0, 0) * CFrame.new(0, 0, 14)
						v_u_23 = v_u_20[v_u_18]
					elseif v_u_29 then
						v_u_11:FireServer(v_u_28, v_u_20[v_u_18])
						v_u_5:Interpolate(v_u_20[v_u_18] * CFrame.Angles(0, v_u_31, 0) * CFrame.Angles(-0.4487989505128276, 0, 0) * CFrame.new(0, 0, 40), v_u_20[v_u_18] * CFrame.new(0, 3, 0), 2)
						v_u_27.Parent = nil
						task.wait(3)
					else
						v_u_10:FireServer(v_u_20[v_u_18], v_u_5.CoordinateFrame.p)
						v_u_5:Interpolate(v_u_20[v_u_18].OriginSquare.CFrame * CFrame.Angles(0, v_u_31, 0) * CFrame.Angles(-0.3141592653589793, 0, 0) * CFrame.new(0, 0, 14), v_u_20[v_u_18].OriginSquare.CFrame * CFrame.new(0, 3, 0), 2)
						task.wait(3)
					end
					exitAll()
				else
					v_u_14:FireServer(true, workspace.Stores.LandStore.Ruhven, workspace.Stores.LandStore.Ruhven.DialogNotEnoughMoney)
					exitAll()
				end
			end
			if not v_u_33 then
				v_u_14:FireServer(true, workspace.Stores.LandStore.Ruhven, workspace.Stores.LandStore.Ruhven.DialogSomeoneElseBought)
			end
			exitAll()
		end
		return
	end
end
function exitPurchaseMode() -- name: exitPurchaseMode
	-- upvalues: (ref) v_u_17, (copy) v_u_15, (copy) v_u_7, (ref) v_u_25, (copy) v_u_14, (copy) v_u_8
	if v_u_17 == "Selecting" then
		if not v_u_15.Bump(v_u_7.Quit) then
			return
		end
		exitAll()
		if v_u_25 then
			v_u_14:FireServer(true, workspace.Stores.LandStore.Ruhven, workspace.Stores.LandStore.Ruhven.DialogAborted)
			return
		end
	elseif v_u_17 == "Confirming" then
		if not v_u_15.Bump(v_u_8.Quit) then
			return
		end
		v_u_17 = "Selecting"
		setSelectPurchaseVisibility(true)
		setConfirmPurchaseVisibility(false)
	end
end
function setSelectPurchaseVisibility(p61) -- name: setSelectPurchaseVisibility
	-- upvalues: (ref) v_u_25, (copy) v_u_7, (copy) v_u_8, (copy) v_u_16
	if v_u_25 and v_u_25 ~= 0 then
		v_u_7.Cost.TextLabel.Text = "$" .. v_u_25
		v_u_7.Purchase.Visible = true
		v_u_7.Left.Visible = true
		v_u_7.Right.Visible = true
		v_u_7.Purchase.TextLabel.Text = "Purchase"
		v_u_8.Purchase.TextLabel.Text = "Purchase"
	elseif v_u_25 and v_u_25 == 0 then
		v_u_7.Cost.TextLabel.Text = ""
		v_u_7.Purchase.Visible = true
		v_u_7.Left.Visible = true
		v_u_7.Right.Visible = true
		v_u_7.Purchase.TextLabel.Text = "Select"
		v_u_8.Purchase.TextLabel.Text = "Confirm"
	else
		v_u_7.Cost.TextLabel.Text = v_u_16:Translate("Here is your land.")
		v_u_7.Purchase.Visible = false
		v_u_7.Left.Visible = false
		v_u_7.Right.Visible = false
	end
	v_u_7.Visible = p61
	input.SetBackpackEnabled(not p61)
end
function setConfirmPurchaseVisibility(p62) -- name: setConfirmPurchaseVisibility
	-- upvalues: (ref) v_u_25, (copy) v_u_16, (copy) v_u_8
	if v_u_25 then
		local v63
		if v_u_25 == 0 then
			v63 = v_u_16:Translate("Load your save here?")
		else
			v63 = v_u_16:TranslateByKey("PropertyPurchaseCost", { v_u_25 })
		end
		v_u_8.Cost.TextLabel.Text = v63
	end
	v_u_8.Visible = p62
end
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_7, (copy) v_u_2, (copy) v_u_8
	if input.Device == "Touch" then
		v_u_7.Quit.Position = v_u_7.Quit.TouchPosition.Position
	end
	require(v_u_2.PlayerGui.Scripts.SetPlatformControls)({
		v_u_7.Purchase,
		v_u_7.Rotate,
		v_u_7.Quit,
		v_u_8.Purchase,
		v_u_8.Quit
	})
end
function rotate() -- name: rotate
	-- upvalues: (copy) v_u_7, (copy) v_u_15, (ref) v_u_22, (ref) v_u_21
	if v_u_7.Rotate.Visible and v_u_7.Visible then
		if v_u_15.Bump(v_u_7.Rotate) then
			v_u_22 = v_u_22 + 1
			if v_u_22 >= 4 then
				v_u_22 = 0
			end
			v_u_21 = true
		end
	else
		return
	end
end
v_u_2.CharacterAdded:connect(function()
	-- upvalues: (ref) v_u_3, (copy) v_u_2, (ref) v_u_4, (ref) v_u_5
	v_u_3 = v_u_2.Character
	v_u_4 = v_u_3:WaitForChild("Humanoid")
	v_u_5 = workspace.CurrentCamera
	v_u_4.Died:connect(exitAll)
end)
v_u_4.Died:connect(exitAll)
task.wait(1)
input = require(script.Parent.Parent.Scripts.UserInput)
input.ButtonA(selectionMade)
input.InteractSelectionSideScroll(scrollSelection)
input.InteractAbort(exitPurchaseMode)
input.RotateProperty(rotate)
v_u_7.Purchase.MouseButton1Click:connect(function()
	selectionMade()
end)
v_u_7.Quit.MouseButton1Click:connect(function()
	exitPurchaseMode()
end)
v_u_8.Purchase.MouseButton1Click:connect(function()
	selectionMade()
end)
v_u_8.Quit.MouseButton1Click:connect(function()
	exitPurchaseMode()
end)
v_u_7.Left.MouseButton1Click:connect(function()
	scrollSelection(-1)
end)
v_u_7.Right.MouseButton1Click:connect(function()
	scrollSelection(1)
end)
v_u_7.Rotate.MouseButton1Click:connect(function()
	rotate()
end)