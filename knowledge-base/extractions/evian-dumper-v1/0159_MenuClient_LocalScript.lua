-- Object: Players.Rvlxzzzzz23.PlayerGui.MenuGUI.MenuClient
-- Class: LocalScript
-- Decompiled by executor if supported.

game:GetService("RunService")
game:GetService("UserInputService")
local v_u_1 = game.Players.LocalPlayer
local v_u_2 = require(v_u_1:WaitForChild("PlayerGui"):WaitForChild("Scripts"):WaitForChild("SetSelectedButton"))
local v_u_3 = script.Parent:WaitForChild("Menu")
local v_u_4 = game.ReplicatedStorage.Notices.ClientNoticeIsOpen
local v_u_5 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local _ = game.ReplicatedStorage.LoadSaveRequests.ClientMayLoad
local _ = game.ReplicatedStorage.Notices.SendUserNotice
game.Players.LocalPlayer:WaitForChild("IsChatting")
function exitAll() -- name: exitAll
	-- upvalues: (copy) v_u_4, (copy) v_u_3, (copy) v_u_2
	if v_u_4.Value then
		script.Parent.Open.Visible = true
		if v_u_3.Visible then
			v_u_4.Value = false
			v_u_3.Visible = false
			v_u_2(nil)
		end
	else
		return
	end
end
function back() -- name: back
	-- upvalues: (copy) v_u_3, (copy) v_u_5
	if v_u_3.Visible then
		if not v_u_5.Bump(v_u_3.Quit) then
			return
		end
		exitAll()
	end
end
function toggleMenu() -- name: toggleMenu
	-- upvalues: (copy) v_u_3, (copy) v_u_5, (copy) v_u_2, (copy) v_u_4
	if script.Parent.Open.Visible then
		if v_u_3.Visible then
			exitAll()
			return
		elseif v_u_5.Bump(script.Parent.Open) then
			v_u_3.Visible = true
			v_u_2(v_u_3.Main.MenuItems.SaveLoad)
			setPlatformControls()
			script.Parent.Open.Visible = false
			v_u_4.Value = true
		end
	else
		return
	end
end
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_1, (copy) v_u_3
	require(v_u_1.PlayerGui.Scripts.SetPlatformControls)({ v_u_3.Quit, script.Parent.Open })
end
local v_u_6 = {
	v_u_1:WaitForChild("IsBuyingLand"),
	v_u_1.PlayerGui:WaitForChild("IsPlacingStructure"),
	v_u_1.PlayerGui:WaitForChild("ClientInfoIsOpen"),
	v_u_1.PlayerGui:WaitForChild("BuyMoneyGUI"):WaitForChild("IsOpen"),
	v_u_1.PlayerGui:WaitForChild("SettingsGUI"):WaitForChild("IsOpen"),
	v_u_1.PlayerGui:WaitForChild("DonateGUI"):WaitForChild("IsOpen"),
	v_u_1.PlayerGui:WaitForChild("LoadSaveGUI"):WaitForChild("IsOpen"),
	v_u_1.PlayerGui:WaitForChild("ChangelogGUI"):WaitForChild("IsOpen"),
	v_u_1.PlayerGui:WaitForChild("CreditsGUI"):WaitForChild("IsOpen"),
	v_u_1.PlayerGui:WaitForChild("ModerateGUI"):WaitForChild("IsOpen"),
	script.Parent.Parent:WaitForChild("ServerInitializing"):WaitForChild("Initializing")
}
for _, v7 in pairs(v_u_6) do
	v7.Changed:connect(function()
		-- upvalues: (copy) v_u_6
		local v8 = true
		for _, v9 in pairs(v_u_6) do
			if v8 then
				v8 = not v9.Value
			end
			if v8 then
				continue
			end
		end
		script.Parent.Open.Visible = v8
	end)
end
v_u_4.Changed:connect(function()
	-- upvalues: (copy) v_u_4
	if not v_u_4.Value then
		exitAll()
	end
end)
v_u_3.Main.AdminPanel.Visible = false
local v10 = game.ReplicatedStorage.Transactions.GetPermissions:InvokeServer() or {}
local v11 = v10["Moderation.View"] or v10["Moderation.Ban"] or (v10["Moderation.PermanentBan"] or v10["Moderation.Unban"])
if v10["Debug.OwnershipDebug"] or (v10.TestPlace or v11) then
	v_u_3.Main.AdminPanel.Visible = true
	if v10["Debug.OwnershipDebug"] then
		v_u_3.Main.AdminPanel.Enable.MouseButton1Click:Connect(function()
			game.ReplicatedStorage.OwnershipDebug.Toggle:FireServer()
		end)
		function setOwnershipDebugX() -- name: setOwnershipDebugX
			-- upvalues: (copy) v_u_3
			v_u_3.Main.AdminPanel.Enable.Text = game.ReplicatedStorage.OwnershipDebug.Value and "X" or ""
		end
		game.ReplicatedStorage.OwnershipDebug.Changed:Connect(setOwnershipDebugX)
		setOwnershipDebugX()
	else
		v_u_3.Main.AdminPanel.Label1:Destroy()
		v_u_3.Main.AdminPanel.Label2:Destroy()
		v_u_3.Main.AdminPanel.Enable:Destroy()
		v_u_3.Main.AdminPanel.DropShadow:Destroy()
		v_u_3.Main.AdminPanel.BackgroundTransparency = 1
	end
	if v10.TestPlace then
		v_u_3.Main.AdminPanel.TP.Teleport.MouseButton1Click:Connect(function()
			game.ReplicatedStorage.Interaction.TestPlaceTP:FireServer()
		end)
	else
		v_u_3.Main.AdminPanel.TP:Destroy()
	end
	if not v11 then
		v_u_3.Main.AdminPanel.Mod:Destroy()
	end
else
	v_u_3.Main.AdminPanel:Destroy()
end
task.wait(1)
input = require(script.Parent.Parent:WaitForChild("Scripts"):WaitForChild("UserInput"))
input.InteractAbort(back)
input.ControllerSelectButton(toggleMenu)
script.Parent.Open.MouseButton1Click:connect(toggleMenu)
v_u_3.Quit.MouseButton1Click:connect(function()
	back()
end)
input.gamePadEnabledChange(setPlatformControls)
setPlatformControls()