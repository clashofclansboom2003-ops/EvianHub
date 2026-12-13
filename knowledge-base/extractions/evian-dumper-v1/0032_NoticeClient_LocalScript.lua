-- Object: Players.Rvlxzzzzz23.PlayerGui.NoticeGUI.NoticeClient
-- Class: LocalScript
-- Decompiled by executor if supported.

game:GetService("RunService")
local v_u_1 = game.Players.LocalPlayer
local v_u_2 = script.Parent:WaitForChild("Notice")
local v_u_3 = script.Parent:WaitForChild("OwnerMessage")
local v_u_4 = v_u_2:WaitForChild("Main"):WaitForChild("Quit")
local v_u_5 = v_u_2:WaitForChild("Main"):WaitForChild("Aux")
local v6 = game.ReplicatedStorage.Notices.SendUserNoticeRemote
local v7 = game.ReplicatedStorage.Notices.SendUserNotice
local v_u_8 = game.ReplicatedStorage.Notices.ClientNoticeIsOpen
local v_u_9 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_10 = require(game.ReplicatedStorage:WaitForChild("LocalizationUtil"))
local v_u_11 = game.Players.LocalPlayer:WaitForChild("IsChatting")
local v_u_12 = {}
local v_u_13 = nil
local v_u_14 = v_u_2.Main.Position
local v_u_15 = 0
function doNotice(p16, p17, p18, p19) -- name: doNotice
	-- upvalues: (copy) v_u_11, (copy) v_u_10, (ref) v_u_15, (copy) v_u_8, (copy) v_u_2, (copy) v_u_14, (ref) v_u_13, (ref) v_u_12, (copy) v_u_5, (copy) v_u_4
	while v_u_11.Value > 0 do
		task.wait(0.4)
	end
	local v20 = v_u_10:Translate((tostring(p16))) or p16
	v_u_15 = tick()
	local v21 = v_u_15
	v_u_8.Value = true
	v_u_2.Main.TextLabel.Text = v20
	local v22 = v_u_2.Main.TextLabel.TextSize
	for v23 = 1, 8 do
		v_u_2.Main.Size = UDim2.new(0, v_u_2.Main.Size.X.Offset, 0, v22 + 4 + v23 * v22)
		if not v_u_2.Main.TextLabel.TextFits then
			continue
		end
	end
	if p19 then
		v_u_2.AnchorPoint = Vector2.new(0.5, 0)
		v_u_2.Position = UDim2.new(0.5, 0, 0, 20)
	else
		v_u_2.Main.Position = v_u_14
	end
	if p18 then
		p18 = v_u_12[p18]
	end
	v_u_13 = p18
	if v_u_13 then
		v_u_5.Visible = true
		v_u_5.TextLabel.Text = v_u_13.Text
	else
		v_u_5.Visible = false
	end
	setPlatformControls()
	setVisibility(true)
	if p17 then
		v_u_4.Visible = false
		task.wait(p17)
		if v_u_15 == v21 then
			setVisibility(false)
			v_u_8.Value = false
		end
	else
		v_u_4.Visible = true
	end
	if v_u_13 and v_u_13.HideCloseOption then
		v_u_4.Visible = false
	end
end
function exitNotice(p24) -- name: exitNotice
	-- upvalues: (copy) v_u_2, (copy) v_u_9, (copy) v_u_4, (copy) v_u_8
	if v_u_2.Visible then
		if v_u_9.Bump(p24 or v_u_4) then
			setVisibility(false)
			v_u_8.Value = false
			return true
		end
	end
end
v6.OnClientEvent:connect(doNotice)
v7.Event:connect(doNotice)
local v_u_25 = require(script.Parent.Parent.OnboardingGUI.OnboardingClient.CameraFly)
local v26 = {
	["Open Money Menu"] = {
		["Text"] = "Menu",
		["Func"] = nil,
		["Func"] = function() -- name: Func
			script.Parent.Parent.BuyMoneyGUI.Open:Fire()
		end
	},
	["CameraNext"] = {
		["Text"] = "Next",
		["HideCloseOption"] = true,
		["Func"] = nil,
		["Func"] = function() -- name: Func
			-- upvalues: (copy) v_u_25
			v_u_25:Next()
		end
	},
	["RestartCamera"] = {
		["Text"] = "Show again",
		["Func"] = nil,
		["Func"] = function() -- name: Func
			-- upvalues: (copy) v_u_25
			v_u_25:Restart()
		end
	},
	["ClaimBeesmas"] = {
		["Text"] = "Claim",
		["Func"] = nil,
		["Func"] = function() -- name: Func
			game.ReplicatedStorage.Interaction.ClaimBeesmas:FireServer()
		end
	}
}
v_u_12 = v26
function setVisibility(p27) -- name: setVisibility
	-- upvalues: (copy) v_u_2
	v_u_2.Visible = p27
end
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_1, (copy) v_u_4, (copy) v_u_5
	local v28 = { v_u_4 }
	require(v_u_1.PlayerGui.Scripts.SetPlatformControls)(v28)
	local v29 = { v_u_5 }
	require(v_u_1.PlayerGui.Scripts.SetPlatformControls)(v29)
end
local v30 = { v_u_1.IsBuyingLand, v_u_1.PlayerGui.IsPlacingStructure, v_u_1.PlayerGui.ClientInfoIsOpen }
local v_u_31 = v_u_13
for _, v_u_32 in pairs(v30) do
	v_u_32.Changed:connect(function()
		-- upvalues: (copy) v_u_32
		if v_u_32.Value then
			exitNotice()
		end
	end)
end
function setOwnerMessage() -- name: setOwnerMessage
	-- upvalues: (copy) v_u_3
	local v33 = game.ReplicatedStorage.Notices.OwnerMessage.Value
	if v33 == "" or v33 == " " then
		v_u_3.Visible = false
	else
		v_u_3.TextLabel.Text = v33
		for v34 = 1, 20 do
			v_u_3.Size = UDim2.new(0, 200, 0, v34 * 18 + 10)
			if not v_u_3.TextLabel.TextFits then
				continue
			end
		end
		v_u_3.Position = UDim2.new(1, -210, 0.5, -v_u_3.Size.Y.Offset / 2)
		v_u_3.Visible = true
	end
end
game.ReplicatedStorage.Notices.OwnerMessage.Changed:connect(setOwnerMessage)
setOwnerMessage()
task.wait(1)
input = require(script.Parent.Parent.Scripts.UserInput)
input.InteractAbort(exitNotice)
v_u_4.MouseButton1Click:connect(function()
	exitNotice()
end)
function auxSelection() -- name: auxSelection
	-- upvalues: (copy) v_u_5, (ref) v_u_31
	if exitNotice(v_u_5) and v_u_31 then
		v_u_31.Func()
	end
end
input.InteractSelectionMade(auxSelection)
v_u_5.MouseButton1Click:connect(auxSelection)