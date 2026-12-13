-- Object: Players.Rvlxzzzzz23.PlayerGui.SettingsGUI.SettingsClient
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game.Players.LocalPlayer
game:GetService("RunService")
game:GetService("UserInputService")
local v_u_2 = require(v_u_1:WaitForChild("PlayerGui"):WaitForChild("Scripts"):WaitForChild("SetSelectedButton"))
local v_u_3 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_4 = require(game.Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("ClientUserSettings"))
local v_u_5 = require(game.ReplicatedStorage.Interaction.InteractionPermission)
local v_u_6 = script.Parent.Parent:WaitForChild("MenuGUI"):WaitForChild("Menu")
local v_u_7 = v_u_6:WaitForChild("Main"):WaitForChild("MenuItems"):WaitForChild("Settings")
local v_u_8 = script.Parent:WaitForChild("Settings")
local v_u_9 = v_u_8:WaitForChild("Main"):WaitForChild("PlayerList")
local v_u_10 = v_u_8:WaitForChild("Main"):WaitForChild("SettingsList")
local v11 = v_u_8:WaitForChild("Main"):WaitForChild("GlobalSettings")
local v_u_12 = game.ReplicatedStorage.Notices.ClientNoticeIsOpen
local v_u_13 = script:WaitForChild("PlayerItem")
local v_u_14 = script:WaitForChild("SettingItem")
local v_u_15 = script.Parent.IsOpen
local v_u_16 = {}
local v_u_17 = {}
local v_u_18 = nil
local v_u_19 = {
	["DisplayName"] = "Global Permissions",
	["UserId"] = 0
}
local v_u_20 = {}
local function v_u_24(p21, p22, p23) -- name: setTicked
	p21.Button.Tick.Text = p22 and "\226\156\148" or ""
	p21.Button.Tick.BackgroundColor3 = p23 and Color3.new(0.54, 0.54, 0.54) or Color3.new(0.86, 0.86, 0.86)
	p21.Button.TextLabel.BackgroundColor3 = p23 and Color3.new(0.54, 0.54, 0.54) or Color3.new(0.86, 0.86, 0.86)
end
for v25, v_u_26 in pairs({
	{
		["Id"] = "MusicEnabled",
		["Display"] = "Music"
	}
}) do
	local v_u_27 = v_u_14:Clone()
	v_u_27.Button.TextLabel.Text = v_u_26.Display
	v_u_27.LayoutOrder = v25
	v_u_27.Parent = v11
	v_u_27.Button.MouseButton1Click:connect(function()
		-- upvalues: (copy) v_u_3, (copy) v_u_27, (copy) v_u_26, (copy) v_u_4
		if v_u_3.Bump(v_u_27) then
			local v28 = not playerSettings[v_u_26.Id]
			playerSettings[v_u_26.Id] = v28
			v_u_4.SendUpdate("Global", v_u_26.Id, v28)
			local v29 = v_u_27
			v29.Button.Tick.Text = v28 and "\226\156\148" or ""
			v29.Button.Tick.BackgroundColor3 = Color3.new(0.86, 0.86, 0.86)
			v29.Button.TextLabel.BackgroundColor3 = Color3.new(0.86, 0.86, 0.86)
		end
	end)
	v_u_16[v_u_26.Id] = v_u_27
end
function populateSettings() -- name: populateSettings
	-- upvalues: (copy) v_u_4, (copy) v_u_16, (ref) v_u_17, (ref) v_u_20, (ref) v_u_18, (copy) v_u_19, (copy) v_u_24, (copy) v_u_14, (copy) v_u_5, (copy) v_u_8, (copy) v_u_3, (copy) v_u_10, (copy) v_u_13, (copy) v_u_9, (copy) v_u_1, (copy) v_u_2
	playerSettings = v_u_4.GetSettings()
	local v_u_30 = playerSettings.PlayerPermissionsData
	local v_u_31 = playerSettings.GlobalPermissionsData
	local v32 = v_u_16.MusicEnabled
	local v33 = playerSettings.MusicEnabled
	v32.Button.Tick.Text = v33 and "\226\156\148" or ""
	v32.Button.Tick.BackgroundColor3 = Color3.new(0.86, 0.86, 0.86)
	v32.Button.TextLabel.BackgroundColor3 = Color3.new(0.86, 0.86, 0.86)
	for _, v34 in pairs(v_u_17) do
		v34:Destroy()
	end
	for _, v35 in pairs(v_u_20 or {}) do
		v35:Destroy()
	end
	v_u_17 = {}
	v_u_20 = nil
	v_u_18 = nil
	local v_u_36 = true
	local v_u_37 = nil
	local v_u_38 = nil
	local v_u_39 = false
	local v_u_40 = nil
	local v_u_41 = nil
	local v_u_42 = 0
	local function v_u_100(p43) -- name: setPlayerPermissionsSettingsWindow
		-- upvalues: (ref) v_u_37, (ref) v_u_40, (ref) v_u_4, (ref) v_u_39, (ref) v_u_19, (ref) v_u_41, (copy) v_u_31, (copy) v_u_30, (ref) v_u_38, (ref) v_u_20, (ref) v_u_36, (ref) v_u_24, (ref) v_u_14, (ref) v_u_5, (ref) v_u_8, (ref) v_u_3, (ref) v_u_17, (ref) v_u_10, (ref) v_u_18
		v_u_37 = p43
		local v44 = p43.UserId
		v_u_40 = tostring(v44)
		playerSettings = v_u_4.GetSettings()
		v_u_39 = p43 == v_u_19
		v_u_41 = v_u_39 and v_u_31 or v_u_30
		if v_u_39 then
			v_u_38 = playerSettings.GlobalPermissionList
		else
			v_u_38 = playerSettings.UserPermissionList[v_u_40]
			if not v_u_38 then
				v_u_38 = {}
				playerSettings.UserPermissionList[v_u_40] = v_u_38
			end
		end
		local function v_u_48(p45) -- name: getTheirs
			-- upvalues: (ref) v_u_4, (ref) v_u_40
			local v46 = v_u_4.GetPermissions()[v_u_40] or {}
			local v47 = v46.GlobalPermissions or {}
			return v46[p45] or v47[p45]
		end
		local function v55() -- name: updateTheirTicks
			-- upvalues: (ref) v_u_39, (ref) v_u_20, (ref) v_u_30, (copy) v_u_48
			local v49 = v_u_39 and UDim.new(0.8, -8) or UDim.new(0.7000000000000001, -12)
			for v50, v51 in pairs(v_u_20) do
				v51.Button.Tick.Position = v_u_39 and UDim2.new(1, 0, 0, 0) or UDim2.new(0.9, -4, 0, 0)
				v51.Button.TheirTick.Visible = not v_u_39
				if v50 == "Heading" then
					local v52 = v_u_39 and UDim.new(1, 0) or UDim.new(0.5, -2)
					v51.Button.TextLabel.Size = UDim2.new(v49, v52)
					v51.Button.MutualMark.Size = UDim2.new(UDim.new(0, 4), v52)
					v51.Button.TheyAllowLegend.Size = UDim2.new(v49, v52)
					v51.Button.TheyAllowLegend.Visible = not v_u_39
					v51.Button.TheyAllowSwatch.Visible = not v_u_39
				else
					v51.Button.TextLabel.Size = UDim2.new(v49, UDim.new(1, 0))
				end
				if v50 == "All" then
					local v53 = true
					for _, v54 in pairs(v_u_30) do
						if not v53 then
							continue
						end
						v53 = v_u_48(v54.Id)
					end
					v51.Button.TheirTick.Box.Text = v53 and "\226\156\148" or ""
				else
					if v50 == "Heading" then
						continue
					end
					v51.Button.TheirTick.Box.Text = v_u_48(v50) and "\226\156\148" or ""
				end
			end
		end
		local function v_u_69(p56, p57) -- name: setPlayerPermissionButton
			-- upvalues: (ref) v_u_36, (ref) v_u_41, (ref) v_u_38, (ref) v_u_24, (ref) v_u_20, (ref) v_u_39
			v_u_36 = true
			if p56 == "All" then
				v_u_36 = p57
				for _, v58 in pairs(v_u_41) do
					v_u_38[v58.Id] = p57
					local v59 = v_u_24
					local v60 = v_u_20[v58.Id]
					local v61 = v58.Id
					local v62
					if v_u_39 then
						v62 = false
					else
						v62 = playerSettings.GlobalPermissionList[v61]
					end
					v59(v60, p57, v62)
				end
			else
				for _, v63 in pairs(v_u_41) do
					if v_u_38[v63.Id] then
						continue
					end
					v_u_36 = false
				end
			end
			local v64 = v_u_24
			local v65 = v_u_20[p56]
			local v66
			if v_u_39 then
				v66 = false
			else
				v66 = playerSettings.GlobalPermissionList[p56]
			end
			v64(v65, p57, v66)
			local v67 = v_u_20.All
			local v68 = v_u_36
			v67.Button.Tick.Text = v68 and "\226\156\148" or ""
			v67.Button.Tick.BackgroundColor3 = Color3.new(0.86, 0.86, 0.86)
			v67.Button.TextLabel.BackgroundColor3 = Color3.new(0.86, 0.86, 0.86)
		end
		if not v_u_20 then
			v_u_20 = {}
			local function v_u_73(p70) -- name: addTheirTick
				local v71 = Instance.new("Frame")
				v71.Name = "TheirTick"
				v71.BackgroundTransparency = 1
				v71.AnchorPoint = Vector2.new(1, 0)
				v71.Size = UDim2.new(0.1, 0, 1, 0)
				v71.Position = UDim2.new(1, 0, 0, 0)
				v71.Parent = p70.Button
				local v72 = p70.Button.Tick:Clone()
				v72.Name = "Box"
				v72.Text = ""
				v72.AnchorPoint = Vector2.new(0.5, 0.5)
				v72.SizeConstraint = Enum.SizeConstraint.RelativeYY
				v72.Size = UDim2.new(0.6666666666666666, 0, 0.6666666666666666, 0)
				v72.Position = UDim2.new(0.5, 0, 0.5, 0)
				v72.BackgroundColor3 = Color3.new(0.78, 0.86, 0.94)
				v72.Parent = v71
			end
			local function v_u_76(p74) -- name: addMutualMark
				local v75 = Instance.new("Frame")
				v75.Name = "MutualMark"
				v75.BorderSizePixel = 0
				v75.BackgroundColor3 = Color3.new(0.35, 0.55, 0.85)
				v75.Size = UDim2.new(0, 4, 1, 0)
				v75.Position = UDim2.new(0, -6, 0, 0)
				v75.ZIndex = p74.Button.TextLabel.ZIndex + 1
				v75.Parent = p74.Button
			end
			local function v81(p_u_77, p78) -- name: newSetting
				-- upvalues: (ref) v_u_14, (copy) v_u_73, (ref) v_u_5, (copy) v_u_76, (ref) v_u_8, (ref) v_u_3, (ref) v_u_36, (ref) v_u_38, (ref) v_u_4, (ref) v_u_40, (copy) v_u_69, (ref) v_u_20
				local v_u_79 = v_u_14:Clone()
				v_u_79.Button.TextLabel.Text = p_u_77.Display
				v_u_79.LayoutOrder = p78
				v_u_73(v_u_79)
				if v_u_5.MutualPermissions[p_u_77.Id] then
					v_u_76(v_u_79)
				end
				v_u_79.Parent = v_u_8.Main.SettingsList.List
				if p_u_77.Display == "All" then
					v_u_79.Button.TextLabel.RichText = true
					v_u_79.Button.TextLabel.Text = "<b><i>" .. v_u_79.Button.TextLabel.Text .. "</i></b>"
				end
				v_u_79.Button.MouseButton1Click:connect(function()
					-- upvalues: (ref) v_u_3, (copy) v_u_79, (copy) p_u_77, (ref) v_u_36, (ref) v_u_38, (ref) v_u_4, (ref) v_u_40, (ref) v_u_69
					if v_u_3.Bump(v_u_79) then
						local v80
						if p_u_77.Id == "All" then
							v80 = not v_u_36
						else
							v80 = not v_u_38[p_u_77.Id]
							v_u_38[p_u_77.Id] = v80
						end
						v_u_4.SendUpdate("UserPermission", v_u_40, p_u_77.Id, v80)
						v_u_69(p_u_77.Id, v80)
					end
				end)
				v_u_20[p_u_77.Id] = v_u_79
			end
			local v82 = v_u_14:Clone()
			v82.LayoutOrder = -1
			v_u_73(v82)
			v82.Button.AutoButtonColor = false
			v82.Button.Selectable = false
			v82.Button.BackgroundTransparency = 1
			v82.Button.TextLabel.Text = "Needs both players"
			v82.Button.TextLabel.TextXAlignment = Enum.TextXAlignment.Left
			v82.Button.TextLabel.TextScaled = false
			v82.Button.TextLabel.TextSize = 14
			v82.Button.TextLabel.BackgroundTransparency = 1
			v82.Button.TextLabel.UIPadding.PaddingLeft = UDim.new(0, 22)
			v_u_76(v82)
			v82.Button.MutualMark.Position = UDim2.new(0, 6, 0, 0)
			local v83 = v82.Button.TextLabel:Clone()
			v83.Name = "TheyAllowLegend"
			v83.Text = "They allow you"
			v83.Position = UDim2.new(0, 0, 0.5, 2)
			v83.Parent = v82.Button
			local v84 = v82.Button.TheirTick.Box:Clone()
			v84.Name = "TheyAllowSwatch"
			v84.Text = "\226\156\148"
			v84.Size = UDim2.new(0.5, 0, 0.5, 0)
			v84.Position = UDim2.new(0, 8, 0.75, 1)
			v84.Parent = v82.Button
			v82.Button.Tick.Visible = false
			v82.Button.TheirTick.Box.Visible = false
			v82.Parent = v_u_8.Main.SettingsList.List
			v_u_20.Heading = v82
			v81({
				["Id"] = "All",
				["Display"] = "All"
			}, 0)
			for v85, v86 in pairs(v_u_30) do
				v81(v86, v85)
			end
		end
		for v87, v88 in pairs(v_u_20) do
			local v89 = false
			for _, v90 in pairs(v_u_41) do
				if v90.Id ~= v87 then
					continue
				end
				v89 = true
			end
			v88.Visible = v89 or (v87 == "All" and true or v87 == "Heading")
			v88.Button.NextSelectionLeft = v_u_17[p43]
		end
		v_u_10.CanvasSize = UDim2.new(0, 0, 0, v_u_10.List.UIGridLayout.AbsoluteContentSize.Y + 10)
		v_u_10.List.UIGridLayout.CellSize = UDim2.new(1, v_u_10.CanvasSize.Y.Offset > v_u_10.AbsoluteSize.Y and -10 or 0, 0, v_u_10.List.UIGridLayout.CellSize.Y.Offset)
		v_u_36 = true
		for _, v91 in pairs(v_u_41) do
			local v92 = v_u_36
			if v92 then
				v92 = v_u_38[v91.Id]
			end
			v_u_36 = v92
			local v93 = v_u_24
			local v94 = v_u_20[v91.Id]
			local v95 = v_u_38[v91.Id]
			local v96 = v91.Id
			local v97
			if v_u_39 then
				v97 = false
			else
				v97 = playerSettings.GlobalPermissionList[v96]
			end
			v93(v94, v95, v97)
		end
		local v98 = v_u_20.All
		local v99 = v_u_36
		v98.Button.Tick.Text = v99 and "\226\156\148" or ""
		v98.Button.Tick.BackgroundColor3 = Color3.new(0.86, 0.86, 0.86)
		v98.Button.TextLabel.BackgroundColor3 = Color3.new(0.86, 0.86, 0.86)
		v55()
		v_u_18 = v55
	end
	local function v104(p_u_101) -- name: addPlayerButton
		-- upvalues: (ref) v_u_19, (ref) v_u_13, (ref) v_u_9, (ref) v_u_3, (ref) v_u_37, (ref) v_u_17, (copy) v_u_100, (ref) v_u_42
		local v102 = p_u_101 == v_u_19
		local v_u_103 = v_u_13:Clone()
		v_u_103.TextLabel.Text = p_u_101.DisplayName
		v_u_103.Parent = v_u_9.List
		if v102 then
			v_u_103.TextLabel.RichText = true
			v_u_103.TextLabel.Text = "<b><i>" .. v_u_103.TextLabel.Text .. "</i></b>"
		end
		v_u_103.MouseButton1Click:connect(function()
			-- upvalues: (ref) v_u_3, (copy) v_u_103, (ref) v_u_37, (ref) v_u_17, (ref) v_u_100, (copy) p_u_101
			if v_u_3.Bump(v_u_103) then
				if v_u_37 and v_u_17[v_u_37] then
					v_u_17[v_u_37].BorderSizePixel = 0
				end
				v_u_103.BorderSizePixel = 2
				v_u_100(p_u_101)
			end
		end)
		v_u_17[p_u_101] = v_u_103
		v_u_42 = v_u_42 + 1
	end
	v104(v_u_19)
	local v105 = v_u_42
	for _, v106 in pairs(game.Players:GetPlayers()) do
		if v106 == v_u_1 then
			continue
		end
		v104(v106)
	end
	v_u_9.CanvasSize = UDim2.new(0, 0, 0, v_u_9.List.UIGridLayout.AbsoluteContentSize.Y + 10)
	v_u_9.List.UIGridLayout.CellSize = UDim2.new(1, v_u_9.CanvasSize.Y.Offset > v_u_9.AbsoluteSize.Y and -20 or 0, 0, v_u_9.List.UIGridLayout.CellSize.Y.Offset)
	v_u_9.IsEmpty.Visible = v105 == 0
	v_u_2(v_u_16.MusicEnabled)
end
function newPlayerItem(_) -- name: newPlayerItem end
function exitAll() -- name: exitAll
	-- upvalues: (copy) v_u_12, (copy) v_u_8, (copy) v_u_2, (copy) v_u_15
	v_u_12.Value = false
	v_u_8.Visible = false
	v_u_2(nil)
	v_u_15.Value = false
end
function back() -- name: back
	-- upvalues: (copy) v_u_8, (copy) v_u_3
	if v_u_8.Visible then
		if v_u_3.Bump(v_u_8.Quit) then
			exitAll()
		end
	else
		return
	end
end
function openWindow() -- name: openWindow
	-- upvalues: (copy) v_u_3, (copy) v_u_7, (copy) v_u_6, (copy) v_u_8, (copy) v_u_15
	if v_u_3.Bump(v_u_7) then
		setPlatformControls()
		v_u_6.Visible = false
		v_u_8.Visible = true
		populateSettings()
		v_u_15.Value = true
	end
end
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_1, (copy) v_u_8
	require(v_u_1.PlayerGui.Scripts.SetPlatformControls)({ v_u_8.Quit })
end
task.wait(1)
input = require(script.Parent.Parent:WaitForChild("Scripts"):WaitForChild("UserInput"))
input.InteractAbort(back)
v_u_7.MouseButton1Click:connect(function()
	openWindow()
end)
v_u_4.PermissionsUpdated:Connect(function()
	-- upvalues: (ref) v_u_18, (copy) v_u_8
	if v_u_18 and v_u_8.Visible then
		v_u_18()
	end
end)
v_u_8.Quit.MouseButton1Click:connect(function()
	back()
end)