-- Object: Players.Rvlxzzzzz23.PlayerGui.ModerateGUI.ModerateClient
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game.Players.LocalPlayer
game:GetService("RunService")
game:GetService("UserInputService")
local v_u_2 = game:GetService("TextService")
local v_u_3 = require(v_u_1:WaitForChild("PlayerGui"):WaitForChild("Scripts"):WaitForChild("SetSelectedButton"))
local v_u_4 = require(script.Parent.Parent:WaitForChild("BumpButton"))
require(game.Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("ClientUserSettings"))
local v_u_5 = script.Parent.Parent:WaitForChild("MenuGUI"):WaitForChild("Menu")
local v_u_6 = v_u_5:WaitForChild("Main"):WaitForChild("AdminPanel"):WaitForChild("Mod"):WaitForChild("Moderate")
local v_u_7 = script.Parent:WaitForChild("Moderate")
local v8 = v_u_7:WaitForChild("Main")
local v_u_9 = v8:WaitForChild("UserField")
local v_u_10 = v8:WaitForChild("UserNoteField")
local v_u_11 = v8:WaitForChild("ModeratorNoteField")
local v_u_12 = v8:WaitForChild("TimeDuration")
local v_u_13 = v8:WaitForChild("InfoBox")
local v_u_14 = v_u_13:WaitForChild("ScrollingFrame"):WaitForChild("InfoText")
local v15 = v8:WaitForChild("BanButton")
local v16 = v8:WaitForChild("UnbanButton")
local v17 = v8:WaitForChild("GetModeration")
local v_u_18 = v8:WaitForChild("PermCheck")
local v_u_19 = v8:WaitForChild("UsersList"):WaitForChild("ScrollingFrame")
local v_u_20 = v_u_19:WaitForChild("UserButton")
v_u_20.Parent = nil
local v_u_21 = Vector2.new(v_u_14.AbsoluteSize.X, 5000)
v_u_14.Parent = nil
local v_u_22 = game.ReplicatedStorage.Notices.ClientNoticeIsOpen
local v_u_23 = script.Parent.IsOpen
local v_u_24 = game.ReplicatedStorage.Interaction.GetModerate
local v_u_25 = game.ReplicatedStorage.Interaction.SetModerate
local v26 = game.ReplicatedStorage.Transactions.GetPermissions:InvokeServer() or {}
v17.Visible = v26["Moderation.View"] == true
v15.Visible = v26["Moderation.Ban"] or (v26["Moderation.PermanentBan"] or false)
v_u_18.Visible = v26["Moderation.PermanentBan"] == true
v16.Visible = v26["Moderation.Unban"] == true
local function v_u_30(p27) -- name: addInfoLine
	-- upvalues: (copy) v_u_13, (copy) v_u_14, (copy) v_u_2, (copy) v_u_21
	v_u_13.Visible = true
	local v28 = v_u_14:Clone()
	v28.LayoutOrder = #v_u_13.ScrollingFrame:GetChildren()
	v28.Text = p27
	local v29 = v_u_2:GetTextSize(p27, v_u_14.TextSize, v_u_14.Font, v_u_21)
	v28.Size = UDim2.new(1, 0, 0, v29.Y)
	v28.Parent = v_u_13.ScrollingFrame
end
local function v_u_32() -- name: wipeInfoLines
	-- upvalues: (copy) v_u_13
	for _, v31 in pairs(v_u_13.ScrollingFrame:GetChildren()) do
		if not v31:IsA("GuiObject") then
			continue
		end
		v31:Destroy()
	end
	v_u_13.Visible = false
end
function isCurrentlyBanned(p33) -- name: isCurrentlyBanned
	local v_u_34 = p33.History[1]
	if not v_u_34 then
		return false
	end
	if v_u_34.Duration == -1 then
		return false
	end
	if v_u_34.Duration == 0 then
		return true, "Permanent"
	end
	if os.time() >= v_u_34.Timestamp + v_u_34.Duration * 60 * 60 * 24 then
		return false
	end
	local v_u_35 = "out of range"
	local function v36()
		-- upvalues: (copy) v_u_34, (ref) v_u_35
		v_u_35 = DateTime.fromUnixTimestamp(v_u_34.Timestamp + v_u_34.Duration * 60 * 60 * 24):FormatLocalTime("MMMM D, YYYY", "en-us")
	end
	pcall(v36)
	return true, "Expires " .. v_u_35
end
local v_u_37 = 180
v_u_12.Text = v_u_37
v_u_12.FocusLost:Connect(function()
	-- upvalues: (copy) v_u_12, (ref) v_u_37, (copy) v_u_18
	local v38 = v_u_12.Text
	local v39 = tonumber(v38)
	if v39 and v39 >= 1 then
		v_u_37 = v39
		v_u_18.Text = v39 == 0 and "X" or ""
	else
		v_u_12.Text = v_u_37
	end
end)
v_u_18.MouseButton1Click:connect(function()
	-- upvalues: (ref) v_u_37, (copy) v_u_12, (copy) v_u_18
	if v_u_37 == 0 then
		v_u_37 = 180
		v_u_12.Text = 180
		v_u_18.Text = ""
	else
		v_u_37 = 0
		v_u_12.Text = 0
		v_u_18.Text = "X"
	end
end)
local function v_u_45() -- name: getUserInfo
	-- upvalues: (copy) v_u_9, (copy) v_u_30
	if v_u_9.Text == "/sessions" then
		return "sessions"
	end
	if v_u_9.Text == "/sessionscount" then
		return "sessionscount"
	end
	local function v40()
		-- upvalues: (ref) v_u_9
		return game.Players:GetUserIdFromNameAsync(v_u_9.Text)
	end
	local v41, v42 = pcall(v40)
	if v41 then
		return v42, game.Players:GetNameFromUserIdAsync(v42)
	end
	local v43 = v_u_30
	local v44 = v_u_9.Text
	v43("Could not get userid for user: " .. tostring(v44) .. "; " .. tostring(v42))
end
v17.MouseButton1Click:connect(function()
	-- upvalues: (copy) v_u_32, (copy) v_u_45, (copy) v_u_30, (copy) v_u_24
	v_u_32()
	local v46, v47 = v_u_45()
	if v46 then
		if v46 == "sessions" or v46 == "sessionscount" then
			v_u_30("Session info: (all sessions < 30s)")
			local v48 = v_u_24:InvokeServer(v46)
			if v46 == "sessions" then
				v_u_30("sorted by recency")
			else
				v_u_30("sorted by session count")
				table.sort(v48, function(p49, p50)
					return p49.numRecentSessions > p50.numRecentSessions
				end)
			end
			for _, v51 in pairs(v48) do
				local v52 = game.Players:GetNameFromUserIdAsync(v51.user) or "user_" .. v51.user
				v_u_30(tostring(v52) .. " - " .. v51.user .. " (" .. v51.age .. " days): " .. v51.duration .. "s session; " .. os.time() - v51.exit .. "s ago; " .. (v51.numRecentSessions or "?") .. " sessions in last hour")
			end
			v_u_30("end of session report")
			return
		else
			local v53 = v_u_24:InvokeServer(v46)
			if v53 then
				if v53.LoadFailed then
					v_u_30("Get load failed")
					v_u_30(v53.ErrorMessage)
				else
					local v54, v55 = isCurrentlyBanned(v53)
					if v54 then
						v_u_30("User " .. v47 .. " currently BANNED: " .. v55)
					else
						v_u_30("User " .. v47 .. " currently NOT BANNED")
					end
					for _, v56 in pairs(v53.History) do
						local v57 = v56.ModeratorId == 0 and "AUTO" or game.Players:GetNameFromUserIdAsync(v56.ModeratorId)
						v_u_30((DateTime.fromUnixTimestamp(v56.Timestamp):FormatLocalTime("MMMM D, YYYY    HH:mm:ss", "en-us")))
						v_u_30("\tModerator: " .. v57)
						if v56.Duration == -1 then
							v_u_30("\tUNBAN")
						elseif v56.Duration == 0 then
							v_u_30("\tDuration: PERMANENT")
						else
							v_u_30("\tDuration: " .. v56.Duration)
						end
						v_u_30("\tNote: " .. v56.Note)
						v_u_30("\tUser note: " .. v56.UserMessage)
					end
				end
			else
				v_u_30("No get result")
				return
			end
		end
	else
		return
	end
end)
v15.MouseButton1Click:connect(function()
	-- upvalues: (copy) v_u_45, (copy) v_u_12, (copy) v_u_10, (copy) v_u_11, (copy) v_u_25
	local v58 = v_u_45()
	if v58 then
		local v59 = {
			["UserId"] = v58
		}
		local v60 = v_u_12.Text
		v59.Duration = tonumber(v60)
		v59.UserMessage = v_u_10.Text
		v59.Note = v_u_11.Text
		v_u_25:FireServer(v59)
	end
end)
v16.MouseButton1Click:connect(function()
	-- upvalues: (copy) v_u_45, (copy) v_u_10, (copy) v_u_11, (copy) v_u_25
	local v61 = v_u_45()
	if v61 then
		v_u_25:FireServer({
			["UserId"] = nil,
			["Duration"] = -1,
			["UserMessage"] = nil,
			["Note"] = nil,
			["UserId"] = v61,
			["UserMessage"] = v_u_10.Text,
			["Note"] = v_u_11.Text
		})
	end
end)
local v_u_62 = {}
local function v65(p_u_63) -- name: addUserToList
	-- upvalues: (copy) v_u_62, (copy) v_u_20, (copy) v_u_19, (copy) v_u_9
	if v_u_62[p_u_63.Name] then
		v_u_62[p_u_63.Name]:Destroy()
	end
	local v64 = v_u_20:Clone()
	v_u_62[p_u_63.Name] = v64
	v64.Text = p_u_63.Name
	v64.Parent = v_u_19
	v64.MouseButton1Click:Connect(function()
		-- upvalues: (ref) v_u_9, (copy) p_u_63
		v_u_9.Text = p_u_63.Name
	end)
end
game.Players.PlayerAdded:Connect(v65)
for _, v66 in pairs(game.Players:GetPlayers()) do
	v65(v66)
end
function exitAll() -- name: exitAll
	-- upvalues: (copy) v_u_22, (copy) v_u_7, (copy) v_u_3, (copy) v_u_23
	v_u_22.Value = false
	v_u_7.Visible = false
	v_u_3(nil)
	v_u_23.Value = false
end
function back() -- name: back
	-- upvalues: (copy) v_u_7, (copy) v_u_4
	if v_u_7.Visible then
		if v_u_4.Bump(v_u_7.Quit) then
			exitAll()
		end
	else
		return
	end
end
function openWindow() -- name: openWindow
	-- upvalues: (copy) v_u_4, (copy) v_u_6, (copy) v_u_32, (copy) v_u_5, (copy) v_u_7, (copy) v_u_23
	if v_u_4.Bump(v_u_6) then
		setPlatformControls()
		v_u_32()
		v_u_5.Visible = false
		v_u_7.Visible = true
		v_u_23.Value = true
	end
end
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_1, (copy) v_u_7
	require(v_u_1.PlayerGui.Scripts.SetPlatformControls)({ v_u_7.Quit })
end
task.wait(1)
input = require(script.Parent.Parent:WaitForChild("Scripts"):WaitForChild("UserInput"))
input.InteractAbort(back)
v_u_6.MouseButton1Click:connect(function()
	openWindow()
end)
v_u_7.Quit.MouseButton1Click:connect(function()
	back()
end)