-- Object: Players.Rvlxzzzzz23.PlayerGui.LoadSaveGUI.LoadSaveClient
-- Class: LocalScript
-- Decompiled by executor if supported.

game:GetService("RunService")
game:GetService("UserInputService")
local v_u_1 = game.Players.LocalPlayer
v_u_1:WaitForChild("CurrentlySavingOrLoading")
local v_u_2 = require(v_u_1:WaitForChild("PlayerGui"):WaitForChild("Scripts"):WaitForChild("SetSelectedButton"))
local v_u_3 = script.Parent.Parent:WaitForChild("MenuGUI"):WaitForChild("Menu")
local v_u_4 = v_u_3:WaitForChild("Main"):WaitForChild("MenuItems"):WaitForChild("SaveLoad")
local v_u_5 = script.Parent:WaitForChild("SlotList")
local v_u_6 = script.Parent:WaitForChild("SlotInfo")
local v_u_7 = script.Parent:WaitForChild("Progress")
local v_u_8 = script.Parent:WaitForChild("OverwriteConfirm")
local v_u_9 = script.Parent:WaitForChild("DeleteConfirm")
local v_u_10 = v_u_5:WaitForChild("Main"):WaitForChild("ModeratePlayer"):WaitForChild("WipeSaves")
local v_u_11 = game.ReplicatedStorage.Notices.ClientNoticeIsOpen
local v_u_12 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_13 = require(game.ReplicatedStorage:WaitForChild("LocalizationUtil"))
local v_u_14 = v_u_5:WaitForChild("Main"):WaitForChild("SlotItem")
v_u_14.Visible = false
local v_u_15 = game.ReplicatedStorage.LoadSaveRequests.RequestSave
local v_u_16 = game.ReplicatedStorage.LoadSaveRequests.RequestLoad
local v_u_17 = game.ReplicatedStorage.LoadSaveRequests.ClientMayLoad
local v_u_18 = game.ReplicatedStorage.LoadSaveRequests.GetMetaData
local v_u_19 = game.ReplicatedStorage.LoadSaveRequests.WipeMetaData
local v_u_20 = game.ReplicatedStorage.LoadSaveRequests.GetSaving
game.ReplicatedStorage.LoadSaveRequests.IsLocal:InvokeServer()
local v_u_21 = game.ReplicatedStorage.Notices.SendUserNotice
local v_u_22 = game.ReplicatedStorage.LoadSaveRequests.GetTickCut:InvokeServer()
local v23 = game.ReplicatedStorage:WaitForChild("Util")
local v_u_24 = require(v23:WaitForChild("DateTableModule"))
local v_u_25 = script.Parent.IsOpen
local v_u_26 = script:WaitForChild("LocalScript")
task.wait(1.5)
local v_u_27 = script.CurrentSaveSlot
v_u_27.Parent = v_u_1
math.randomseed(tick())
local v_u_28 = math.random()
pcall(function()
	-- upvalues: (copy) v_u_27, (copy) v_u_28
	v_u_27.Set:Invoke(v_u_28, "zebras")
end)
local v_u_29 = v_u_5.Main.LoadOtherId
local v_u_30 = v_u_5.Main.LoadVersion
local v31 = v_u_5.Main.Pass
local v_u_32 = v_u_5.Main.SlotHistory.MetaData
local v33 = {
	v_u_30,
	v_u_29,
	v_u_5.Main.Logs,
	v_u_5.Main.SlotHistory,
	v_u_5.Main.SetFunds,
	v_u_5.Main.ModeratePlayer
}
local v34 = { script.Parent.RevisionHistory, script.Parent.EditBanner }
local v_u_35 = v_u_1
local v_u_36 = "Closed"
for _, v37 in pairs(v33) do
	v37.Visible = false
end
local v_u_38 = false
local v_u_39 = false
local v40 = {
	[v_u_29] = {
		"LegacyLoad.OtherUser",
		"LegacyLoad.SaveOtherUser",
		"LegacyModeration.Kick",
		"LegacyModeration.Ban",
		"LegacyModeration.Unban",
		"Saves.Wipe"
	},
	[v_u_30] = { "LegacyLoad.PastVersion" },
	[v_u_5.Main.Logs] = { "Logs.View" },
	[v_u_5.Main.SlotHistory] = {
		"Revisions.View",
		"Revisions.Load",
		"Revisions.Save",
		"Revisions.Revert"
	},
	[v_u_5.Main.SetFunds] = { "Funds.Set" },
	[v_u_5.Main.ModeratePlayer] = {
		"LegacyModeration.Kick",
		"LegacyModeration.Ban",
		"LegacyModeration.Unban",
		"Saves.Wipe"
	}
}
local v41 = {
	[v_u_29] = {
		["EnableSave"] = "LegacyLoad.SaveOtherUser",
		["EnableSaveLabel"] = "LegacyLoad.SaveOtherUser"
	},
	[v_u_5.Main.ModeratePlayer] = {
		["KickPlayer"] = "LegacyModeration.Kick",
		["KickMessage"] = "LegacyModeration.Kick",
		["BanPlayer"] = "LegacyModeration.Ban",
		["BanMessage"] = "LegacyModeration.Ban",
		["UnbanPlayer"] = "LegacyModeration.Unban",
		["WipeSaves"] = "Saves.Wipe"
	}
}
local v42 = game.ReplicatedStorage.Transactions.GetPermissions:InvokeServer() or {}
v31:Destroy()
for _, v43 in pairs(v33) do
	local v44 = false
	for _, v45 in pairs(v40[v43]) do
		v44 = v44 or v42[v45] == true
	end
	if v44 then
		v_u_39 = true
		v43.Visible = true
		for v46, v47 in pairs(v41[v43] or {}) do
			if v42[v47] or not v43:FindFirstChild(v46) then
				continue
			end
			v43[v46]:Destroy()
		end
	else
		v43:Destroy()
	end
end
local v48 = v_u_5.Main:FindFirstChild("ModeratePlayer")
if v48 and (not v42["LegacyModeration.Kick"] and (not v42["LegacyModeration.Ban"] and (not v42["LegacyModeration.Unban"] and v48:FindFirstChild("SlotName")))) then
	v48.SlotName:Destroy()
end
if not (v42["Revisions.View"] or (v42["Revisions.Load"] or (v42["Revisions.Save"] or v42["Revisions.Revert"]))) then
	for _, v49 in pairs(v34) do
		v49:Destroy()
	end
end
if v_u_39 then
	v_u_27.Set:Invoke(0, v_u_28)
	v_u_27.Set:Invoke(-1, v_u_28)
end
function syncSlotFromServer() -- name: syncSlotFromServer
	-- upvalues: (copy) v_u_20, (copy) v_u_27, (copy) v_u_28
	local function v50()
		-- upvalues: (ref) v_u_20
		return v_u_20:InvokeServer()
	end
	local v51, _, _, v52 = pcall(v50)
	if v51 then
		v_u_27.Set:Invoke(v52 or -1, v_u_28)
	end
end
syncSlotFromServer()
local v_u_53 = nil
function thereIsASave() -- name: thereIsASave
	-- upvalues: (copy) v_u_18, (ref) v_u_1, (copy) v_u_21
	local v54, v55 = v_u_18:InvokeServer(v_u_1)
	if v55 then
		v_u_21:Fire(v55)
		return true
	end
	if not v54 then
		return false
	end
	for _, v56 in pairs(v54) do
		if v56.NumSaves <= 0 then
			continue
		end
		return true
	end
end
local v_u_57 = {}
local v_u_58 = nil
function openList() -- name: openList
	-- upvalues: (copy) v_u_6, (copy) v_u_5, (copy) v_u_7, (copy) v_u_8, (copy) v_u_9, (copy) v_u_25, (ref) v_u_36, (copy) v_u_18, (ref) v_u_1, (copy) v_u_21, (copy) v_u_11, (copy) v_u_14, (ref) v_u_57, (copy) v_u_13, (copy) v_u_27, (ref) v_u_53, (copy) v_u_22, (copy) v_u_17, (copy) v_u_32, (ref) v_u_58, (copy) v_u_30, (copy) v_u_2
	v_u_6.Visible = false
	v_u_5.Visible = false
	v_u_7.Visible = false
	v_u_8.Visible = false
	v_u_9.Visible = false
	v_u_25.Value = true
	v_u_36 = "List"
	local v59, v60 = v_u_18:InvokeServer(v_u_1)
	if v59 and not v60 then
		v_u_11.Value = true
		local v61 = v_u_14.Position.Y.Offset
		for _, v62 in pairs(v_u_57) do
			v62:Destroy()
		end
		v_u_57 = {}
		local v63 = nil
		for v_u_64, v_u_65 in pairs(v59) do
			local v66 = v_u_14:clone()
			v66.Visible = true
			v66.SlotName.Text = v_u_13:TranslateByKey("SlotNumber", { v_u_64 })
			local v67 = v_u_27.Value == v_u_64 and v_u_53 or v_u_65.NumSaves
			if v67 <= 0 or not v_u_65.SaveMeta[v67] then
				v66.SizeV.Text = ""
				v66.Time.Text = "no save"
			else
				v66.SizeV.Text = v_u_65.SaveMeta[v67].NumKeys
				local v68 = v66.Time
				local v69 = getDate
				local v70 = v_u_65.SaveMeta[v67].Timestamp + v_u_22
				v68.Text = tostring(v69(v70))
			end
			v66.Position = UDim2.new(0, 0, 0, v61)
			v61 = v61 + v66.Size.Y.Offset + 12
			v66.MouseButton1Click:connect(function()
				-- upvalues: (ref) v_u_17, (ref) v_u_1, (ref) v_u_21, (ref) v_u_13, (ref) v_u_32, (copy) v_u_65, (copy) v_u_64, (ref) v_u_58
				local v71, v72 = v_u_17:InvokeServer(v_u_1)
				if v71 then
					if v_u_32.Parent then
						v_u_32:Fire(v_u_65, v_u_64)
					end
					v_u_58 = v_u_64
					slotSelected()
				else
					exitAll()
					v_u_21:Fire(v_u_13:TranslateByKey("LoadError", v72) or v72)
				end
			end)
			v66.Parent = v_u_5.Main
			local v73 = v_u_57
			table.insert(v73, v66)
			v63 = v63 or v66
			if v_u_27.Value ~= v_u_64 then
				continue
			end
			v66.IsCurrentSlot.Visible = true
			v66.BackgroundColor3 = Color3.new(0.3137254901960784, 0.8235294117647058, 0.39215686274509803)
			if not (v_u_30 and v_u_30.Parent) then
				continue
			end
			local v74 = v_u_30.VersionsWrap
			local v75 = v_u_65.SaveMeta[200] ~= nil
			v74.Text = "Versions wrap: " .. tostring(v75)
			local v76 = v_u_30.CurrentVersion
			local v77 = v_u_65.NumSaves
			v76.Text = "Current version: " .. tostring(v77)
		end
		v_u_5.Main.Size = UDim2.new(0, v_u_5.Main.Size.X.Offset, 0, v61 + v_u_5.Main.Info.Size.Y.Offset)
		v_u_5.Main.Position = UDim2.new(0.5, v_u_5.Main.Position.X.Offset, 0.5, -v_u_5.Main.Size.Y.Offset / 2 - 30)
		v_u_5.Quit.Position = UDim2.new(0.5, v_u_5.Quit.Position.X.Offset, 0.5, v_u_5.Main.Position.Y.Offset + v_u_5.Main.Size.Y.Offset + 10)
		setPlatformControls()
		v_u_5.Visible = true
		v_u_2(v63)
	else
		v_u_21:Fire(v60)
		exitAll()
	end
end
function getDate(p78) -- name: getDate
	-- upvalues: (copy) v_u_13, (copy) v_u_24
	local v79 = p78 - (os.time() - tick())
	local v80 = tick() - v79
	local v81 = math.floor(v80)
	if v81 < 60 then
		return v_u_13:TranslateByKey("ElapsedTimeSeconds", { (math.floor(v81)) })
	elseif v81 < 3600 then
		local v82 = v81 / 60
		local v83 = math.floor(v82)
		if v83 == 1 then
			return v_u_13:TranslateByKey("ElapsedTime1Minute")
		else
			return v_u_13:TranslateByKey("ElapsedTimeMinutes", { v83 })
		end
	elseif v81 < 86400 then
		local v84 = v81 / 60 / 60
		local v85 = math.floor(v84)
		if v85 == 1 then
			return v_u_13:TranslateByKey("ElapsedTime1Hour")
		else
			return v_u_13:TranslateByKey("ElapsedTimeHours", { v85 })
		end
	elseif v81 < 259200 then
		local v86 = v81 / 60 / 60 / 24
		local v87 = math.floor(v86)
		if v87 == 1 then
			return v_u_13:TranslateByKey("ElapsedTime1Day")
		else
			return v_u_13:TranslateByKey("ElapsedTimeDays", { v87 })
		end
	else
		v_u_24(v79)
		return v_u_13:TranslateByKey("ShortDate", { v79 })
	end
end
function exitAll() -- name: exitAll
	-- upvalues: (copy) v_u_11, (copy) v_u_6, (copy) v_u_5, (copy) v_u_7, (ref) v_u_36, (copy) v_u_2, (copy) v_u_25
	v_u_11.Value = false
	restoreOverwriteConfirm()
	v_u_6.Visible = false
	v_u_5.Visible = false
	v_u_7.Visible = false
	v_u_36 = "Closed"
	v_u_2(nil)
	v_u_25.Value = false
end
function back() -- name: back
	-- upvalues: (ref) v_u_36, (copy) v_u_12, (copy) v_u_5, (copy) v_u_6, (copy) v_u_8, (copy) v_u_27, (copy) v_u_2, (copy) v_u_9
	if v_u_36 == "List" then
		if v_u_12.Bump(v_u_5.Quit) then
			exitAll()
		end
	elseif v_u_36 == "SaveSlot" then
		if v_u_12.Bump(v_u_6.Quit) then
			v_u_6.Visible = false
			openList()
		end
	elseif v_u_36 == "SaveConfirm" then
		if v_u_12.Bump(v_u_8.Main.Quit) then
			v_u_36 = "SaveSlot"
			restoreOverwriteConfirm()
			if v_u_27.Value == -1 then
				v_u_6.Main.Load.Visible = true
			end
			v_u_6.Visible = true
			v_u_8.Visible = false
			v_u_2(v_u_6.Main.Load)
		end
	else
		if v_u_36 == "DeleteConfirm" then
			if not v_u_12.Bump(v_u_9.Main.Quit) then
				return
			end
			v_u_36 = "SaveSlot"
			v_u_6.Visible = true
			v_u_9.Visible = false
			v_u_2(v_u_6.Main.Load)
		end
		return
	end
end
function slotSelected() -- name: slotSelected
	-- upvalues: (copy) v_u_12, (ref) v_u_57, (ref) v_u_58, (ref) v_u_36, (copy) v_u_6, (copy) v_u_27, (copy) v_u_5, (copy) v_u_2
	if v_u_12.Bump(v_u_57[v_u_58]) then
		v_u_36 = "SaveSlot"
		v_u_6.Main.SlotName.Text = v_u_57[v_u_58].SlotName.Text
		v_u_6.Main.SizeV.Text = v_u_57[v_u_58].SizeV.Text
		v_u_6.Main.Time.Text = v_u_57[v_u_58].Time.Text
		if v_u_27.Value == -1 then
			if v_u_6.Main.Time.Text == "no save" then
				v_u_6.Main.Save.Visible = true
				v_u_6.Main.Save.TextLabel.Text = "Save to this slot"
				v_u_6.Main.Save.Size = UDim2.new(1, 0, 0, v_u_6.Main.Save.Size.Y.Offset)
				v_u_6.Main.Save.Position = UDim2.new(0, 0, 1, v_u_6.Main.Save.Position.Y.Offset)
				v_u_6.Main.Load.Visible = false
			else
				v_u_6.Main.Save.Visible = true
				v_u_6.Main.Save.TextLabel.Text = "Overwrite slot"
				v_u_6.Main.Save.Size = UDim2.new(0.5, 0, 0, v_u_6.Main.Save.Size.Y.Offset)
				v_u_6.Main.Save.Position = UDim2.new(0.5, 0, 1, v_u_6.Main.Save.Position.Y.Offset)
				v_u_6.Main.Load.Visible = true
				v_u_6.Main.Load.TextLabel.Text = "Load slot"
				v_u_6.Main.Load.Size = UDim2.new(0.5, 0, 0, v_u_6.Main.Load.Size.Y.Offset)
			end
		elseif v_u_27.Value == v_u_58 then
			v_u_6.Main.Save.Visible = false
			v_u_6.Main.Load.Visible = true
			v_u_6.Main.Load.TextLabel.Text = "Reload slot"
			v_u_6.Main.Load.Size = UDim2.new(1, 0, 0, v_u_6.Main.Save.Size.Y.Offset)
		else
			v_u_6.Main.Save.Visible = false
			v_u_6.Main.Load.Visible = true
			v_u_6.Main.Load.TextLabel.Text = "Load slot"
			v_u_6.Main.Load.Size = UDim2.new(1, 0, 0, v_u_6.Main.Load.Size.Y.Offset)
		end
		v_u_5.Visible = false
		v_u_6.Visible = true
		if v_u_6.Main.Load.Visible then
			v_u_2(v_u_6.Main.Load)
		else
			v_u_2(v_u_6.Main.Save)
		end
		script.Parent.Parent.MenuGUI.Open.Visible = false
	end
end
local v_u_88 = nil
function restoreOverwriteConfirm() -- name: restoreOverwriteConfirm
	-- upvalues: (ref) v_u_88, (copy) v_u_8
	if v_u_88 then
		v_u_8.Main.Confirm.TextLabel.Text = v_u_88.Text
		v_u_8.Main.Confirm.BackgroundColor3 = v_u_88.Color
		v_u_88 = nil
	end
end
function overwriteConfirmClick() -- name: overwriteConfirmClick
	-- upvalues: (ref) v_u_88, (copy) v_u_8
	if v_u_88 then
		if tick() - v_u_88.Shown < 0.75 then
			return false
		end
		restoreOverwriteConfirm()
		return true
	end
	local v_u_89 = {
		["Text"] = v_u_8.Main.Confirm.TextLabel.Text,
		["Color"] = v_u_8.Main.Confirm.BackgroundColor3,
		["Shown"] = tick()
	}
	v_u_88 = v_u_89
	v_u_8.Main.Confirm.TextLabel.Text = "Sure?"
	v_u_8.Main.Confirm.BackgroundColor3 = Color3.new(0.933333, 0.635294, 0.560784)
	task.delay(4, function()
		-- upvalues: (ref) v_u_88, (copy) v_u_89
		if v_u_88 == v_u_89 then
			restoreOverwriteConfirm()
		end
	end)
	return false
end
function saveSlot() -- name: saveSlot
	-- upvalues: (ref) v_u_36, (copy) v_u_12, (copy) v_u_6, (copy) v_u_8, (copy) v_u_2, (copy) v_u_7, (ref) v_u_58, (copy) v_u_15, (ref) v_u_1, (copy) v_u_21, (copy) v_u_27, (copy) v_u_28, (copy) v_u_13
	if v_u_36 == "SaveSlot" or v_u_36 == "SaveConfirm" then
		if v_u_12.Bump(v_u_6.Main.Save) then
			if v_u_36 == "SaveSlot" then
				v_u_36 = "SaveConfirm"
				v_u_6.Visible = false
				v_u_8.Visible = true
				v_u_2(v_u_8.Main.Quit)
			elseif v_u_36 == "SaveConfirm" then
				if not overwriteConfirmClick() then
					return
				end
				v_u_36 = "Progress"
				v_u_8.Visible = false
				v_u_7.Visible = true
				local v90 = v_u_58
				local v91, v92 = v_u_15:InvokeServer(v90, v_u_1)
				exitAll()
				if v91 then
					v_u_21:Fire("Save success", 1.5)
					v_u_27.Set:Invoke(v90, v_u_28)
					return
				end
				v_u_21:Fire(v_u_13:TranslateByKey("SaveError", v92) or v92)
			end
		else
			return
		end
	else
		return
	end
end
function deleteSlot() -- name: deleteSlot
	-- upvalues: (ref) v_u_36, (copy) v_u_12, (copy) v_u_9, (copy) v_u_6, (copy) v_u_2, (copy) v_u_7, (copy) v_u_21
	if v_u_36 == "SaveSlot" or v_u_36 == "DeleteConfirm" then
		if v_u_12.Bump(v_u_9.Main.Confirm) then
			if v_u_36 == "SaveSlot" then
				v_u_36 = "DeleteConfirm"
				v_u_6.Visible = false
				v_u_9.Visible = true
				v_u_2(v_u_9.Main.Quit)
			elseif v_u_36 == "DeleteConfirm" then
				v_u_36 = "Progress"
				v_u_9.Visible = false
				v_u_7.Visible = true
				exitAll()
				v_u_21:Fire("Delete Error: Not yet implemented")
			end
		else
			return
		end
	else
		return
	end
end
function loadSlot() -- name: loadSlot
	-- upvalues: (ref) v_u_36, (copy) v_u_6, (copy) v_u_7, (copy) v_u_17, (ref) v_u_1, (copy) v_u_21, (copy) v_u_13, (ref) v_u_58, (copy) v_u_16, (ref) v_u_53, (copy) v_u_27, (copy) v_u_28
	if v_u_36 == "SaveSlot" then
		v_u_36 = "Progress"
		v_u_6.Visible = false
		v_u_7.Visible = true
		local v93, v94 = v_u_17:InvokeServer(v_u_1)
		if v93 then
			local v95 = v_u_58
			local v96, v97, _ = v_u_16:InvokeServer(v95, v_u_1, v_u_53)
			exitAll()
			if v96 then
				v_u_21:Fire("Load success", 0.8)
				v_u_27.Set:Invoke(v95, v_u_28)
			else
				if v97 ~= "No property found" then
					v_u_21:Fire(v_u_13:TranslateByKey("LoadError", v97) or v97)
				end
				syncSlotFromServer()
			end
		else
			exitAll()
			v_u_21:Fire(v_u_13:TranslateByKey("MayLoadError", v94) or v94)
			return
		end
	else
		return
	end
end
function toggleWindow() -- name: toggleWindow
	-- upvalues: (copy) v_u_12, (copy) v_u_4, (copy) v_u_3
	if v_u_12.Bump(v_u_4) then
		v_u_3.Visible = false
		openList()
	end
end
if v_u_29.Parent then
	function testPlayerChanged() -- name: testPlayerChanged
		-- upvalues: (copy) v_u_29, (ref) v_u_39, (ref) v_u_1, (copy) v_u_35, (ref) v_u_38, (copy) v_u_27, (copy) v_u_28
		if v_u_29.Visible and v_u_39 then
			local v_u_98 = nil
			local function v99()
				-- upvalues: (ref) v_u_98, (ref) v_u_29
				v_u_98 = game.Players:GetUserIdFromNameAsync(v_u_29.IdField.Text)
			end
			pcall(v99)
			if v_u_98 then
				v_u_1 = {
					["userId"] = v_u_98,
					["Name"] = game.Players:GetNameFromUserIdAsync(v_u_98),
					["Parent"] = v_u_38
				}
				v_u_29.PlayerName.Text = v_u_1.Name
				v_u_29.EnableSave.Text = v_u_38 and "X" or ""
			else
				v_u_29.IdField.Text = "Current Player"
				v_u_29.PlayerName.Text = ""
				v_u_1 = v_u_35
			end
			script.IdChanged:Fire(v_u_1.userId)
			v_u_27.Set:Invoke(-1, v_u_28)
			openList()
		end
	end
	v_u_29.IdField.FocusLost:connect(function(p100)
		-- upvalues: (ref) v_u_38, (ref) v_u_53, (copy) v_u_30
		if p100 then
			v_u_38 = false
			v_u_53 = nil
			v_u_30.VersionField.Text = "Current Version"
			testPlayerChanged()
		end
	end)
	script.SetP.Event:connect(function(p101, _)
		-- upvalues: (copy) v_u_29, (ref) v_u_38
		v_u_29.IdField.Text = p101
		v_u_38 = false
		testPlayerChanged()
	end)
	v_u_29.EnableSave.MouseButton1Click:connect(function()
		-- upvalues: (ref) v_u_39, (ref) v_u_38
		if v_u_39 then
			v_u_38 = not v_u_38
			testPlayerChanged()
		end
	end)
	function versionChanged() -- name: versionChanged
		-- upvalues: (copy) v_u_30, (ref) v_u_39, (ref) v_u_53
		if v_u_30.Visible and v_u_39 then
			local v102 = v_u_30.VersionField.Text
			local v103 = tonumber(v102)
			if v103 then
				v_u_53 = v103
				v_u_30.VersionField.Text = v_u_53
			else
				v_u_53 = nil
				v_u_30.VersionField.Text = "Current Version"
			end
			openList()
		end
	end
	v_u_30.VersionField.FocusLost:connect(function(p104)
		if p104 then
			versionChanged()
		end
	end)
end
function script.GetId.OnInvoke() -- name: OnInvoke
	-- upvalues: (ref) v_u_1
	return v_u_1.userId
end
local function v106(p105) -- name: OnInvoke
	-- upvalues: (ref) v_u_39, (copy) v_u_27, (copy) v_u_28
	if v_u_39 then
		v_u_27.Set:Invoke(p105, v_u_28)
	end
end
script.AdminSetSlot.OnInvoke = v106
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_35, (copy) v_u_6, (copy) v_u_5
	require(v_u_35.PlayerGui.Scripts.SetPlatformControls)({ v_u_6.Quit, v_u_5.Quit })
end
v_u_35.PlayerGui:WaitForChild("OnboardingGUI"):WaitForChild("DoOnboarding")
if thereIsASave() then
	v_u_35.PlayerGui.OnboardingGUI.DoOnboarding.Value = false
else
	v_u_27.Set:Invoke(1, v_u_28)
end
v_u_35.PlayerGui.OnboardingGUI.DoOnboarding:WaitForChild("Loaded").Value = true
task.wait(1)
input = require(script.Parent.Parent:WaitForChild("Scripts"):WaitForChild("UserInput"))
input.InteractAbort(back)
v_u_5.Quit.MouseButton1Click:connect(function()
	back()
end)
v_u_6.Quit.MouseButton1Click:connect(function()
	back()
end)
v_u_8.Main.Quit.MouseButton1Click:connect(function()
	back()
end)
v_u_9.Main.Quit.MouseButton1Click:connect(function()
	back()
end)
v_u_6.Main.Save.MouseButton1Click:connect(function()
	saveSlot()
end)
v_u_6.Main.Load.MouseButton1Click:connect(function()
	loadSlot()
end)
v_u_6.Main.DeleteSlot.MouseButton1Click:connect(function()
	deleteSlot()
end)
v_u_8.Main.Confirm.MouseButton1Click:connect(function()
	saveSlot()
end)
v_u_9.Main.Confirm.MouseButton1Click:connect(function()
	deleteSlot()
end)
v_u_4.MouseButton1Click:connect(function()
	toggleWindow()
end)
script.Parent.Open.Event:connect(function()
	toggleWindow()
end)
pcall(function()
	-- upvalues: (copy) v_u_10, (copy) v_u_19, (ref) v_u_1
	v_u_10.MouseButton1Click:connect(function()
		-- upvalues: (ref) v_u_19, (ref) v_u_1
		exitAll()
		v_u_19:InvokeServer(v_u_1)
		openList()
	end)
end)
v_u_26.Changed:connect(function()
	-- upvalues: (copy) v_u_35
	task.wait()
	game.ReplicatedStorage.Transactions.AddLog:InvokeServer("Exploit", v_u_35.Name .. " changed currentsaveslot security check")
	print("K4" .. debug.traceback())
	v_u_35:Kick()
end)
v_u_26.AncestryChanged:connect(function()
	-- upvalues: (copy) v_u_35, (copy) v_u_26
	if v_u_35.Parent and not v_u_26.Parent == script then
		game.ReplicatedStorage.Transactions.AddLog:InvokeServer("Exploit", v_u_35.Name .. " destroyed currentsaveslot security check")
		print("K5" .. debug.traceback())
		v_u_35:Kick()
	end
end)
if v_u_26.Parent ~= script then
	game.ReplicatedStorage.Transactions.AddLog:InvokeServer("Exploit", v_u_35.Name .. " quickly destroyed currentsaveslot security check")
	print("K6" .. debug.traceback())
	v_u_35:Kick()
end
function set() -- name: set
	script.Parent.Set.Text = "Set: " .. game.ReplicatedStorage.DataSet.Value
	script.Parent.Get.Text = "Get: " .. game.ReplicatedStorage.DataGet.Value
end
game.ReplicatedStorage.DataSet.Changed:connect(set)
game.ReplicatedStorage.DataGet.Changed:connect(set)