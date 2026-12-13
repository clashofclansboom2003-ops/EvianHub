-- Object: Players.Rvlxzzzzz23.PlayerGui.BuyMoneyGUI.MoneyPurchasingClient
-- Class: LocalScript
-- Decompiled by executor if supported.

game:GetService("RunService")
game:GetService("UserInputService")
local v_u_1 = game.Players.LocalPlayer
local v_u_2 = require(v_u_1:WaitForChild("PlayerGui"):WaitForChild("Scripts"):WaitForChild("SetSelectedButton"))
local v_u_3 = script.Parent.Parent:WaitForChild("MenuGUI"):WaitForChild("Menu")
local v_u_4 = v_u_3:WaitForChild("Main"):WaitForChild("MenuItems"):WaitForChild("BuyMoney")
local v_u_5 = script.Parent.BuyMoney
local v_u_6 = game.ReplicatedStorage.Notices.ClientNoticeIsOpen
local v_u_7 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_8 = v_u_1:WaitForChild("CurrentSaveSlot")
local v_u_9 = script.Parent.IsOpen
local v_u_10 = game:GetService("MarketplaceService")
for _, v_u_11 in pairs(v_u_5.Main:GetChildren()) do
	if not v_u_11:FindFirstChild("ProductID") then
		continue
	end
	local v_u_12 = v_u_11.ProductID.Value
	local v13 = v_u_10:GetProductInfo(v_u_12, Enum.InfoType.Product)
	local v14 = v13.PriceInRobux
	local v15 = v13.Name
	v_u_11.Robux.Text = "R$ " .. v14
	v_u_11.Money.Text = v15
	v_u_11.MouseButton1Click:connect(function()
		-- upvalues: (copy) v_u_7, (copy) v_u_11, (copy) v_u_1, (copy) v_u_8, (copy) v_u_10, (copy) v_u_12
		if v_u_7.Bump(v_u_11) then
			if v_u_1.userId <= 0 then
				game.ReplicatedStorage.Notices.SendUserNotice:Fire("Create a ROBLOX account for in-game purchases.")
				exitAll()
				return
			elseif v_u_8.Value == -1 then
				game.ReplicatedStorage.Notices.SendUserNotice:Fire("Load a slot first.")
			else
				v_u_10:PromptProductPurchase(v_u_1, v_u_12)
			end
		else
			return
		end
	end)
end
function exitAll() -- name: exitAll
	-- upvalues: (copy) v_u_6, (copy) v_u_5, (copy) v_u_9
	v_u_6.Value = false
	v_u_5.Visible = false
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
	-- upvalues: (copy) v_u_7, (copy) v_u_4, (copy) v_u_3, (copy) v_u_5, (copy) v_u_9, (copy) v_u_2
	if v_u_7.Bump(v_u_4) then
		setPlatformControls()
		v_u_3.Visible = false
		v_u_5.Visible = true
		v_u_9.Value = true
		v_u_2(v_u_5.Main.Item1)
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
script.Parent.Open.Event:connect(function()
	openWindow()
end)
v_u_5.Quit.MouseButton1Click:connect(function()
	back()
end)