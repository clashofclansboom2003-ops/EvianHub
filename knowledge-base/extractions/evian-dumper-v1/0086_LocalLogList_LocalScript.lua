-- Object: StarterGui.LoadSaveGUI.SlotList.Main.Logs.LocalLogList
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game.ReplicatedStorage.Transactions
local v_u_2 = {}
local v_u_3 = nil
local v_u_4 = nil
local v_u_5 = nil
local v_u_6 = script.Parent.LogKey
local v_u_7 = script.Parent.Player
local v_u_8 = script.Parent.LogNum
v_u_1.LogUpdated.OnClientEvent:connect(function(p9, p10)
	-- upvalues: (copy) v_u_2, (ref) v_u_3
	v_u_2[p9] = p10
	if v_u_3 == p9 then
		logChange(v_u_3)
	end
end)
function logChange(p11) -- name: logChange
	-- upvalues: (copy) v_u_6, (copy) v_u_7, (copy) v_u_8, (ref) v_u_3, (ref) v_u_4, (ref) v_u_5, (copy) v_u_2
	v_u_6.Text = p11
	v_u_7.Text = ""
	v_u_8.Text = ""
	v_u_3 = p11
	v_u_4 = nil
	v_u_5 = nil
	populateList(v_u_2[v_u_3], function(p12, p13)
		return p12, #p13
	end, function(p14, _)
		playerChange(p14)
	end)
	idChange()
end
function playerChange(p15) -- name: playerChange
	-- upvalues: (copy) v_u_7, (copy) v_u_8, (ref) v_u_4, (ref) v_u_5, (copy) v_u_2, (ref) v_u_3
	v_u_7.Text = p15
	v_u_8.Text = ""
	v_u_4 = p15
	v_u_5 = nil
	populateList(v_u_2[v_u_3][v_u_4], function(p16, p17)
		return p16, p17.Date
	end, function(p18, _)
		idChange(p18)
	end)
	idChange()
end
local v_u_19 = script.Parent.LogInfo
function idChange(p20) -- name: idChange
	-- upvalues: (copy) v_u_8, (ref) v_u_5, (copy) v_u_2, (ref) v_u_3, (ref) v_u_4, (copy) v_u_19
	v_u_8.Text = p20 or ""
	v_u_5 = p20
	if p20 then
		p20 = v_u_2[v_u_3][v_u_4][p20]
	end
	if p20 then
		v_u_19.Visible = true
		v_u_19.Player.Text = v_u_4
		v_u_19.Date.Text = p20.Date
		v_u_19.Message.Text = p20.Message
	else
		v_u_19.Visible = false
	end
end
v_u_19.Visible = false
v_u_19.ViewChatLog.MouseButton1Click:connect(function()
	-- upvalues: (ref) v_u_3, (ref) v_u_4, (ref) v_u_5, (copy) v_u_2
	local v21 = v_u_3 and (v_u_4 and v_u_5)
	if v21 then
		v21 = v_u_2[v_u_3][v_u_4][v_u_5]
	end
	populateAuxList(v21.ChatLog, "Chatlog")
end)
v_u_19.ViewPlayerList.MouseButton1Click:connect(function()
	-- upvalues: (ref) v_u_3, (ref) v_u_4, (ref) v_u_5, (copy) v_u_2
	local v22 = v_u_3 and (v_u_4 and v_u_5)
	if v22 then
		v22 = v_u_2[v_u_3][v_u_4][v_u_5]
	end
	local v23 = {}
	for v24, v25 in pairs(v22.PlayerList) do
		local v26 = v24 .. " - $" .. v25.Money .. " - Joined " .. v25.JoinTime
		table.insert(v23, v26)
	end
	populateAuxList(v23, "Playerlist")
end)
v_u_19.Load.MouseButton1Click:connect(function()
	-- upvalues: (ref) v_u_3, (ref) v_u_4, (ref) v_u_5, (copy) v_u_2
	if v_u_3 and (v_u_4 and v_u_5) then
		local _ = v_u_2[v_u_3][v_u_4][v_u_5]
	end
	script.Parent.Parent.Parent.Parent.LoadSaveClient.SetP:Fire(v_u_4)
end)
local v_u_27 = false
local v_u_28 = v_u_19.Archive.BackgroundColor3
v_u_19.Archive.MouseButton1Click:connect(function()
	-- upvalues: (ref) v_u_27, (copy) v_u_19, (ref) v_u_3, (ref) v_u_4, (ref) v_u_5, (copy) v_u_2, (copy) v_u_1, (copy) v_u_28
	if not v_u_27 then
		v_u_27 = true
		v_u_19.Archive.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
		local v29 = v_u_3 and (v_u_4 and v_u_5)
		if v29 then
			v29 = v_u_2[v_u_3][v_u_4][v_u_5]
		end
		if v29 then
			v_u_1.ArchiveLog:InvokeServer(v_u_3, v_u_4, v_u_5)
		end
		task.wait(0.2)
		v_u_27 = false
		v_u_19.Archive.BackgroundColor3 = v_u_28
	end
end)
local v_u_30 = script.Parent.LogList
local v_u_31 = v_u_30.Item
v_u_31.Parent = nil
function populateList(p32, p33, p_u_34) -- name: populateList
	-- upvalues: (copy) v_u_30, (copy) v_u_31
	for _, v35 in pairs(v_u_30:GetChildren()) do
		v35:Destroy()
	end
	local v36 = 0
	for v_u_37, v_u_38 in pairs(p32) do
		local v39 = v_u_31:Clone()
		local v40, v41 = p33(v_u_37, v_u_38)
		v39.Field1.Text = v40
		v39.Field2.Text = v41
		v39.Position = UDim2.new(0, 0, 0, v36)
		v39.Parent = v_u_30
		v36 = v36 + v39.AbsoluteSize.Y + 2
		v39.MouseButton1Click:connect(function()
			-- upvalues: (copy) p_u_34, (copy) v_u_37, (copy) v_u_38
			p_u_34(v_u_37, v_u_38)
		end)
	end
	v_u_30.CanvasSize = UDim2.new(0, 0, 0, v36 - 2)
end
local v_u_42 = script.Parent.AuxList
local v_u_43 = v_u_42.List.Item
v_u_43.Parent = nil
function populateAuxList(p44, p45) -- name: populateAuxList
	-- upvalues: (copy) v_u_42, (copy) v_u_43
	if v_u_42.Visible and v_u_42.Heading.Text == tostring(p45) then
		v_u_42.Visible = false
	else
		for _, v46 in pairs(v_u_42.List:GetChildren()) do
			v46:Destroy()
		end
		v_u_42.Heading.Text = tostring(p45)
		local v47 = 0
		for _, v48 in pairs(p44) do
			local v49 = v_u_43:Clone()
			v49.ItemText.Text = v48
			v49.Position = UDim2.new(0, 0, 0, v47)
			v49.Parent = v_u_42.List
			v47 = v47 + v49.AbsoluteSize.Y + 2
		end
		v_u_42.List.CanvasSize = UDim2.new(0, 0, 0, v47 - 2)
		v_u_42.Visible = true
	end
end
v_u_42.Close.MouseButton1Click:connect(function()
	-- upvalues: (copy) v_u_42
	v_u_42.Visible = false
end)
v_u_42.Visible = false
v_u_6.Focused:connect(function()
	-- upvalues: (copy) v_u_6, (copy) v_u_2
	v_u_6.Font = Enum.Font.Arial
	local v50 = v_u_6.Text
	v_u_6.Text = ""
	if v_u_6.FocusLost:wait() and v_u_2[v_u_6.Text] then
		logChange(v_u_6.Text)
	else
		v_u_6.Text = v50
	end
	v_u_6.Font = Enum.Font.ArialBold
end)
v_u_7.Focused:connect(function()
	-- upvalues: (copy) v_u_7, (ref) v_u_3, (copy) v_u_2
	v_u_7.Font = Enum.Font.Arial
	local _ = v_u_7.Text
	v_u_7.Text = ""
	if v_u_7.FocusLost:wait() and (v_u_3 and v_u_2[v_u_3][v_u_7.Text]) then
		playerChange(v_u_7.Text)
	elseif v_u_3 then
		logChange(v_u_3)
	end
	v_u_7.Font = Enum.Font.ArialBold
end)
v_u_8.Focused:connect(function()
	-- upvalues: (copy) v_u_8, (ref) v_u_3, (ref) v_u_4, (copy) v_u_2
	v_u_8.Font = Enum.Font.Arial
	local _ = v_u_8.Text
	v_u_8.Text = ""
	if v_u_8.FocusLost:wait() and (v_u_3 and v_u_4) then
		local v51 = v_u_2[v_u_3][v_u_4]
		local v52 = v_u_8.Text
		if v51[tonumber(v52)] then
			local v53 = idChange
			local v54 = v_u_8.Text
			v53((tonumber(v54)))
			v_u_8.Font = Enum.Font.ArialBold
		else
			playerChange(v_u_4)
			v_u_8.Font = Enum.Font.ArialBold
		end
	else
		playerChange(v_u_4)
		v_u_8.Font = Enum.Font.ArialBold
		return
	end
end)