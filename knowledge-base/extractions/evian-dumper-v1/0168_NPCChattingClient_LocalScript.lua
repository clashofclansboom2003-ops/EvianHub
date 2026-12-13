-- Object: Players.Rvlxzzzzz23.PlayerGui.ChatGUI.NPCChattingClient
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game.Players.LocalPlayer
local v_u_2 = v_u_1.Character or game.Players.LocalPlayer.CharacterAdded:wait()
local v_u_3 = v_u_2:WaitForChild("Humanoid").WalkSpeed
v_u_1.CharacterAdded:connect(function()
	-- upvalues: (ref) v_u_2, (copy) v_u_1
	v_u_2 = v_u_1.Character
end)
task.wait(1)
local v_u_4 = require(v_u_1:WaitForChild("PlayerGui"):WaitForChild("Scripts"):WaitForChild("SetSelectedButton"))
local v_u_5 = require(game.ReplicatedStorage:WaitForChild("LocalizationUtil"))
local v6 = game.ReplicatedStorage.NPCDialog.PromptChat
local v_u_7 = game.ReplicatedStorage.NPCDialog.PlayerChatted
local v_u_8 = game.ReplicatedStorage.NPCDialog.SetChattingValue
local v_u_9 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_10 = script.Parent:WaitForChild("NPCBillboard")
local v_u_11 = script.Parent:WaitForChild("Chat")
local v_u_12 = script.Parent:WaitForChild("PromptChat")
local v_u_13 = v_u_11:WaitForChild("Choices"):WaitForChild("ChatChoice")
v_u_13.Visible = false
local v_u_14 = v_u_13.Size.Y.Offset
local v_u_15 = {}
local v_u_16 = 1
local v_u_17 = game.Players.LocalPlayer:WaitForChild("IsChatting")
v_u_17.Value = 0
local v_u_18 = nil
local v_u_19 = nil
local v_u_20 = nil
local v_u_21 = false
function releaseCharacter() -- name: releaseCharacter
	-- upvalues: (ref) v_u_2, (copy) v_u_3
	if not game.Players.LocalPlayer.IsBuyingLand.Value then
		local v22 = v_u_2
		if v22 then
			v22 = v_u_2:FindFirstChild("Humanoid")
		end
		if v22 then
			v22.WalkSpeed = v_u_3
		end
		bindJump()
	end
end
function PromptChat(p23, p24, p25) -- name: PromptChat
	-- upvalues: (copy) v_u_1, (ref) v_u_19, (copy) v_u_10, (copy) v_u_12, (copy) v_u_5, (ref) v_u_20, (ref) v_u_16, (ref) v_u_18, (ref) v_u_21
	if p23 and not (v_u_1.PlayerGui.MouseoverInteractionEngaged.Value or (v_u_1.PlayerGui.IsPlacingStructure.Value or (v_u_1.PlayerGui.ClientInfoIsOpen.Value or game.ReplicatedStorage.Notices.ClientNoticeIsOpen.Value))) then
		setPlatformControls()
		v_u_19 = p25 or p24.Dialog
		v_u_10.Adornee = p24.Character.Head
		v_u_12.PromptText.Text = v_u_5:TranslateByKey("ChatWithNPC", { p24.Name })
		setPromptVisibility(p25 == nil)
		v_u_20 = p24
		v_u_16 = 1
		setChatting(1)
		if p25 then
			chatSelectionMade()
			return
		end
	elseif not p23 and (not p24 or (not v_u_20 or (not p24.Character or v_u_20.Character == p24.Character))) then
		v_u_18 = nil
		v_u_19 = nil
		setPromptVisibility(false)
		setBillboardVisibility(false)
		setChatOptionsVisibility(false)
		v_u_20 = nil
		setChatting(0)
		releaseCharacter()
		v_u_21 = false
	end
end
v6.OnClientEvent:connect(PromptChat)
local v_u_26 = v_u_19
local v_u_27 = v_u_18
local v_u_28 = v_u_2
local v_u_29 = v_u_21
local v_u_30 = v_u_16
local v_u_31 = v_u_20
for _, v_u_32 in pairs({
	v_u_1.PlayerGui.MouseoverInteractionEngaged,
	v_u_1.PlayerGui.IsPlacingStructure,
	v_u_1.PlayerGui.ClientInfoIsOpen,
	game.ReplicatedStorage.Notices.ClientNoticeIsOpen
}) do
	v_u_32.Changed:connect(function()
		-- upvalues: (copy) v_u_32, (ref) v_u_31
		if v_u_32.Value then
			PromptChat(false, v_u_31)
		end
	end)
end
v_u_1.PlayerGui.MouseoverInteractionEngaged.Changed:connect(function()
	-- upvalues: (ref) v_u_31, (copy) v_u_1
	if v_u_31 and v_u_1.PlayerGui.MouseoverInteractionEngaged.Value then
		setPromptVisibility(false)
	elseif v_u_31 and not v_u_1.PlayerGui.MouseoverInteractionEngaged.Value then
		setPromptVisibility(true)
	end
end)
local v_u_33 = 0
function setChatting(p_u_34) -- name: setChatting
	-- upvalues: (ref) v_u_33, (copy) v_u_17, (copy) v_u_8
	v_u_33 = v_u_33 + 1
	local v_u_35 = v_u_33
	v_u_17.Value = p_u_34
	task.spawn(function()
		-- upvalues: (ref) v_u_8, (copy) p_u_34
		local function v36()
			-- upvalues: (ref) v_u_8, (ref) p_u_34
			v_u_8:InvokeServer(p_u_34)
		end
		pcall(v36)
	end)
	task.delay(1, function()
		-- upvalues: (copy) v_u_35, (ref) v_u_33, (ref) v_u_8, (copy) p_u_34
		if v_u_35 == v_u_33 then
			local function v37()
				-- upvalues: (ref) v_u_8, (ref) p_u_34
				v_u_8:InvokeServer(p_u_34)
			end
			pcall(v37)
		end
	end)
end
v_u_17.Changed:connect(function()
	-- upvalues: (copy) v_u_17
	if v_u_17.Value == 0 then
		releaseCharacter()
	end
end)
v_u_1.CharacterAdded:connect(function()
	-- upvalues: (ref) v_u_29
	task.wait(0.5)
	v_u_29 = false
	setChatting(0)
end)
setChatting(0)
local v_u_38 = nil
function advanceChat() -- name: advanceChat
	-- upvalues: (ref) v_u_38, (ref) v_u_27, (ref) v_u_31, (ref) v_u_28, (copy) v_u_5, (copy) v_u_10, (copy) v_u_17, (ref) v_u_29, (ref) v_u_15, (ref) v_u_30, (copy) v_u_13, (copy) v_u_14, (copy) v_u_11, (ref) v_u_26, (copy) v_u_4
	v_u_38 = tick()
	local v39 = v_u_38
	setBillboardVisibility(false)
	setPromptVisibility(false)
	setChatOptionsVisibility(false)
	if v_u_27 then
		v_u_28.Humanoid.WalkSpeed = 0
		unbindjump()
		setChatting(2)
		task.wait(0.1)
		if v_u_27 then
			local v_u_40 = v_u_27.ResponseDialog
			local function v41()
				-- upvalues: (ref) v_u_40, (ref) v_u_5, (ref) v_u_27
				v_u_40 = v_u_5:Translate(v_u_27.ResponseDialog)
			end
			pcall(v41)
			v_u_10.Text.Text = v_u_40
			setBillboardVisibility(true)
			task.wait(0.8)
			if v_u_27 then
				if v_u_17.Value == 0 then
					v_u_29 = false
					chatSelectionMade()
				else
					v_u_15 = {}
					v_u_30 = 1
					local v42 = false
					for _, v43 in pairs(v_u_27:GetChildren()) do
						if v43:IsA("DialogChoice") then
							local v44 = {
								["DialogObject"] = v43,
								["Button"] = v_u_13:clone()
							}
							v44.Button.Visible = true
							v44.Button.Text = v43.UserDialog
							local v45 = v_u_15
							table.insert(v45, v44)
						else
							if v43.Name ~= "OmmitGoodbyeExit" then
								continue
							end
							v42 = true
						end
					end
					local v46 = nil
					if #v_u_15 >= 1 then
						if not v42 then
							local v47 = {
								["Button"] = v_u_13:clone()
							}
							v47.Button.Visible = true
							v47.Button.Text = "Goodbye!"
							local v48 = v_u_15
							table.insert(v48, v47)
						end
						for v_u_49, v_u_50 in pairs(v_u_15) do
							v_u_50.Button.Position = UDim2.new(0, 0, 0, (v_u_49 - 1) * v_u_14)
							v_u_50.Button.Parent = v_u_11.Choices
							v_u_50.Button.MouseButton1Click:connect(function()
								-- upvalues: (ref) v_u_30, (copy) v_u_49, (ref) v_u_26, (copy) v_u_50
								v_u_30 = v_u_49
								v_u_26 = v_u_50.DialogObject
								chatSelectionMade()
							end)
							v46 = v46 or v_u_50.Button
						end
						v_u_11.Size = UDim2.new(0, v_u_11.Size.X.Offset, 0, #v_u_15 * v_u_14)
						setChatOptionsVisibility(true)
						v_u_4(v46)
						chatSelectionScroll(0)
					else
						v_u_26 = nil
						v_u_29 = false
						chatSelectionMade()
					end
					v_u_29 = false
				end
			else
				if v_u_38 == v39 then
					PromptChat(false, v_u_31)
				end
				return
			end
		else
			if v_u_38 == v39 then
				PromptChat(false, v_u_31)
			end
			return
		end
	else
		PromptChat(false, v_u_31)
		return
	end
end
function chatSelectionMade() -- name: chatSelectionMade
	-- upvalues: (copy) v_u_17, (ref) v_u_26, (ref) v_u_29, (copy) v_u_1, (ref) v_u_27, (copy) v_u_7, (ref) v_u_31, (copy) v_u_9, (copy) v_u_12, (ref) v_u_15, (ref) v_u_30
	if v_u_17.Value > 0 and (v_u_26 and not (v_u_29 or (v_u_1.PlayerGui.MouseoverInteractionEngaged.Value or (v_u_1.PlayerGui.IsPlacingStructure.Value or v_u_1.PlayerGui.ClientInfoIsOpen.Value)))) then
		v_u_29 = true
		if v_u_27 then
			v_u_26 = v_u_7:InvokeServer(v_u_31, v_u_26.Name) or v_u_26
			if v_u_15[v_u_30] and not v_u_9.Bump(v_u_15[v_u_30].Button) then
				return
			end
		else
			v_u_26 = v_u_7:InvokeServer(v_u_31, "Initiate") or v_u_26
			if not v_u_9.Bump(v_u_12) then
				return
			end
		end
		v_u_27 = v_u_26
		advanceChat()
	elseif v_u_17.Value > 0 and not v_u_29 then
		if v_u_15[v_u_30] and not v_u_9.Bump(v_u_15[v_u_30].Button) then
			return
		end
		v_u_29 = true
		v_u_27 = nil
		v_u_26 = nil
		if v_u_31 then
			v_u_7:InvokeServer(v_u_31, "EndChat")
		end
		advanceChat()
	end
end
v_u_12.MouseButton1Click:connect(chatSelectionMade)
function chatSelectionScroll(p51) -- name: chatSelectionScroll
	-- upvalues: (copy) v_u_17, (ref) v_u_15, (ref) v_u_30, (ref) v_u_26
	if v_u_17.Value ~= 0 and #v_u_15 >= 1 then
		v_u_30 = v_u_30 + p51
		if v_u_30 < 1 then
			v_u_30 = #v_u_15
		elseif v_u_30 > #v_u_15 then
			v_u_30 = 1
		end
		v_u_26 = v_u_15[v_u_30].DialogObject
		for _, v52 in pairs(v_u_15) do
			v52.Button.Text = v52.Button.Text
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
local v_u_53 = script.Parent.Parent.Scripts.SetSelectedButton.SelectedButton
v_u_53.Changed:connect(function()
	-- upvalues: (copy) v_u_17, (copy) v_u_53, (ref) v_u_26
	if v_u_17.Value > 0 and not (v_u_53.Value and v_u_53.Value:IsDescendantOf(script.Parent)) then
		v_u_26 = nil
		chatSelectionMade()
	end
end)
function setPromptVisibility(p54) -- name: setPromptVisibility
	-- upvalues: (copy) v_u_12
	v_u_12.Visible = p54
end
function setBillboardVisibility(p55) -- name: setBillboardVisibility
	-- upvalues: (copy) v_u_10
	v_u_10.Enabled = p55
end
function setChatOptionsVisibility(p56) -- name: setChatOptionsVisibility
	-- upvalues: (copy) v_u_11
	v_u_11.Visible = p56
	if not p56 then
		for _, v57 in pairs(v_u_11.Choices:GetChildren()) do
			v57:Destroy()
		end
	end
end
game:GetService("ContextActionService")
function bindJump() -- name: bindJump end
function unbindjump() -- name: unbindjump end
task.wait(1)
input = require(script.Parent.Parent.Scripts.UserInput)
input.InteractSelectionMade(function()
	-- upvalues: (copy) v_u_17
	if v_u_17.Value == 1 then
		chatSelectionMade()
	end
end)