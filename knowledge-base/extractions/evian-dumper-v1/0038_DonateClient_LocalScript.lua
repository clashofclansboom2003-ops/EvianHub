-- Object: Players.Rvlxzzzzz23.PlayerGui.DonateGUI.DonateClient
-- Class: LocalScript
-- Decompiled by executor if supported.

game:GetService("RunService")
game:GetService("UserInputService")
local v_u_1 = game.Players.LocalPlayer
local v_u_2 = require(v_u_1:WaitForChild("PlayerGui"):WaitForChild("Scripts"):WaitForChild("SetSelectedButton"))
local v_u_3 = script.Parent.Parent:WaitForChild("MenuGUI"):WaitForChild("Menu")
local v_u_4 = v_u_3:WaitForChild("Main"):WaitForChild("MenuItems"):WaitForChild("Donate")
local v_u_5 = script.Parent.Donate
local v_u_6 = game.ReplicatedStorage.Notices.ClientNoticeIsOpen
local v_u_7 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_8 = script.PlayerItem
local v_u_9 = script.Parent.IsOpen
local v_u_10 = {}
local v_u_11 = nil
function populateList() -- name: populateList
	-- upvalues: (copy) v_u_5, (ref) v_u_10, (ref) v_u_11, (copy) v_u_1, (copy) v_u_8, (copy) v_u_7, (copy) v_u_2
	local v12 = v_u_5.Main.PlayerList
	for _, v13 in pairs(v_u_10) do
		v13:Destroy()
	end
	v_u_10 = {}
	v_u_11 = nil
	local v14 = nil
	for _, v_u_15 in pairs(game.Players:GetPlayers()) do
		if v_u_15 == v_u_1 then
			continue
		end
		local v_u_16 = v_u_8:clone()
		v_u_16.TextLabel.Text = v_u_15.DisplayName
		v_u_16.Parent = v12.List
		v_u_16.MouseButton1Click:connect(function()
			-- upvalues: (ref) v_u_7, (copy) v_u_16, (ref) v_u_11, (copy) v_u_15, (ref) v_u_10, (ref) v_u_8
			if v_u_7.Bump(v_u_16) then
				v_u_11 = v_u_15
				for _, v17 in pairs(v_u_10) do
					v17.BorderSizePixel = 0
					v17.BackgroundColor3 = v_u_8.BackgroundColor3
				end
				v_u_16.BorderSizePixel = 2
				v_u_16.BackgroundColor3 = Color3.new(0.39215686274509803, 1, 0.39215686274509803)
			end
		end)
		v14 = v14 or v_u_16
		if v14 == v_u_16 then
			v_u_16.BackgroundColor3 = Color3.new(0.39215686274509803, 1, 0.39215686274509803)
			v_u_16.BorderSizePixel = 2
			v_u_11 = v_u_15
		end
		local v18 = v_u_10
		table.insert(v18, v_u_16)
	end
	v12.CanvasSize = UDim2.new(0, 0, 0, v12.List.UIGridLayout.AbsoluteContentSize.Y + 10)
	v12.List.UIGridLayout.CellSize = UDim2.new(1, v12.CanvasSize.Y.Offset > v12.AbsoluteSize.Y and -20 or 0, 0, v12.List.UIGridLayout.CellSize.Y.Offset)
	v12.IsEmpty.Visible = #v_u_10 == 0
	v_u_2(v14 or v_u_5.Quit)
end
local v_u_19 = 50
function adjustDonationAmount(p20) -- name: adjustDonationAmount
	-- upvalues: (ref) v_u_19, (copy) v_u_5
	local v21 = v_u_19 + p20
	v_u_19 = math.max(0, v21)
	v_u_5.Main.AmountLabel.Text = v_u_19
end
v_u_5.Main.AmountLabel.Text = v_u_19
function donationAmountChanged() -- name: donationAmountChanged
	-- upvalues: (ref) v_u_19, (copy) v_u_5
	local v22 = v_u_5.Main.AmountLabel.Text
	v_u_19 = tonumber(v22) or (v_u_5.Main.AmountLabel.Text == "" and 0 or v_u_19)
	adjustDonationAmount(0)
end
v_u_5.Main.AmountLabel.Changed:connect(donationAmountChanged)
function sendDonation() -- name: sendDonation
	-- upvalues: (ref) v_u_11, (ref) v_u_19, (copy) v_u_1
	if v_u_11 then
		exitAll()
		local v23 = v_u_11.DisplayName
		game.ReplicatedStorage.Notices.SendUserNotice:Fire("Transfer pending", 1.25)
		local v24, v25 = game.ReplicatedStorage.Transactions.ClientToServer.Donate:InvokeServer(v_u_11, v_u_19, v_u_1.CurrentSaveSlot.Value)
		if v24 then
			game.ReplicatedStorage.Notices.SendUserNotice:Fire("Transfer to " .. v23 .. " successful")
			return
		end
		game.ReplicatedStorage.Notices.SendUserNotice:Fire("Transfer to " .. v23 .. " failed; " .. tostring(v25))
	end
end
function exitAll() -- name: exitAll
	-- upvalues: (copy) v_u_6, (copy) v_u_5, (copy) v_u_2, (copy) v_u_9
	v_u_6.Value = false
	v_u_5.Visible = false
	v_u_2(nil)
	v_u_9.Value = false
end
function back() -- name: back
	-- upvalues: (copy) v_u_5, (copy) v_u_7
	if v_u_5.Visible then
		if v_u_7.Bump(v_u_5.Quit) then
			exitAll()
		end
	else
		return
	end
end
function openWindow() -- name: openWindow
	-- upvalues: (copy) v_u_7, (copy) v_u_4, (copy) v_u_3, (copy) v_u_5, (copy) v_u_9
	if v_u_7.Bump(v_u_4) then
		setPlatformControls()
		v_u_3.Visible = false
		v_u_5.Visible = true
		populateList()
		v_u_9.Value = true
	end
end
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_1, (copy) v_u_5
	require(v_u_1.PlayerGui.Scripts.SetPlatformControls)({ v_u_5.Quit })
end
task.wait(1)
input = require(script.Parent.Parent:WaitForChild("Scripts"):WaitForChild("UserInput"))
input.InteractAbort(back)
v_u_4.MouseButton1Click:connect(function()
	openWindow()
end)
v_u_5.Quit.MouseButton1Click:connect(function()
	back()
end)
v_u_5.Main.IncreaseAmount.MouseButton1Click:connect(function()
	-- upvalues: (copy) v_u_7, (copy) v_u_5
	if v_u_7.Bump(v_u_5.Main.IncreaseAmount) then
		adjustDonationAmount(50)
	end
end)
v_u_5.Main.DecreaseAmount.MouseButton1Click:connect(function()
	-- upvalues: (copy) v_u_7, (copy) v_u_5
	if v_u_7.Bump(v_u_5.Main.DecreaseAmount) then
		adjustDonationAmount(-50)
	end
end)
v_u_5.Main.ConfirmDonation.MouseButton1Click:connect(function()
	-- upvalues: (copy) v_u_7, (copy) v_u_5
	if v_u_7.Bump(v_u_5.Main.ConfirmDonation) then
		sendDonation()
	end
end)