-- Object: StarterGui.LoadSaveGUI.RevisionHistory.RevisionHistoryClient
-- Class: LocalScript
-- Decompiled by executor if supported.

local v1 = game:GetService("RunService")
local v_u_2 = game:GetService("UserInputService")
local v_u_3 = game.Players.LocalPlayer
local v_u_4 = script.Parent
local v5 = v_u_4:WaitForChild("Main")
local v_u_6 = v_u_4.Parent
local v_u_7 = v_u_6:WaitForChild("LoadSaveClient")
local v_u_8 = v_u_6:WaitForChild("SlotList")
local v_u_9 = v_u_6:WaitForChild("Progress")
local v_u_10 = v_u_6:WaitForChild("EditBanner")
local v_u_11 = v5.Controls
local v_u_12 = v_u_11.SlotPicker
local v_u_13 = v5.GraphFrame
local v_u_14 = v_u_13.Plot
local v_u_15 = v_u_13.Legend
local v_u_16 = v5.Stats
local v_u_17 = v5.RevisionList
local v_u_18 = v5.Actions
local v_u_19 = v_u_18.Buttons
local v_u_20 = v_u_4.Preview
local v_u_21 = v_u_20.Viewport
local v_u_22 = game.ReplicatedStorage:WaitForChild("LoadSaveRequests"):WaitForChild("AdminRevisions")
local v_u_23 = game.ReplicatedStorage.Notices.SendUserNotice
local v_u_24 = game.ReplicatedStorage.Transactions:WaitForChild("GetPermissions")
local v_u_25 = true
function refreshPermissions() -- name: refreshPermissions
	-- upvalues: (copy) v_u_24, (ref) v_u_25, (copy) v_u_11, (copy) v_u_16, (copy) v_u_19, (copy) v_u_10
	local v26 = v_u_24:InvokeServer() or {}
	v_u_25 = v26["Revisions.View"] == true
	v_u_11.StepLabel.Visible = v_u_25
	v_u_11.StepField.Visible = v_u_25
	v_u_11.LoadStats.Visible = v_u_25
	v_u_16.Visible = v_u_25
	v_u_19.Revert.Visible = v26["Revisions.Revert"] == true
	v_u_19.LoadPlot.Visible = v26["Revisions.Load"] == true
	v_u_19.SavePlot.Visible = v26["Revisions.Save"] == true
	v_u_10.Save.Visible = v26["Revisions.Save"] == true
end
refreshPermissions()
local v_u_27 = Color3.new(0.933333, 0.882353, 0.847059)
local v_u_28 = Color3.new(0.8627450980392157, 0.796078431372549, 0.7450980392156863)
local v_u_29 = Color3.new(0.105882, 0.164706, 0.207843)
local v_u_30 = Color3.new(0.3137254901960784, 0.8235294117647058, 0.39215686274509803)
local v_u_31 = Color3.new(0.933333, 0.635294, 0.560784)
local v_u_32 = Color3.new(0.11764705882352941, 0.5490196078431373, 0.19607843137254902)
local v_u_33 = Color3.new(0.7450980392156863, 0.19607843137254902, 0.1568627450980392)
local v_u_34 = Color3.new(1, 0.803921568627451, 0.35294117647058826)
local v_u_35 = v_u_15.MoneyKey.Swatch.BackgroundColor3
local v_u_36 = v_u_15.WorthKey.Swatch.BackgroundColor3
local v_u_37 = v_u_12.SlotButton
v_u_37.Parent = nil
local v_u_38 = v_u_17.Row
v_u_38.Parent = nil
local v_u_39 = nil
local v_u_40 = nil
local v_u_41 = {}
local v_u_42 = nil
local v_u_43 = nil
local v_u_44 = nil
local v_u_45 = false
local v_u_46 = {}
local v_u_47 = {}
local v_u_48 = {}
local v_u_49 = nil
local v_u_50 = true
local v_u_51 = true
local v_u_52 = "Revisions"
local v_u_53 = 0
local v_u_54 = 1
local v_u_55 = false
function commas(p56) -- name: commas
	local v57 = math.abs(p56) + 0.5
	local v58 = math.floor(v57)
	local v59 = tostring(v58):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return (p56 < 0 and "-$" or "$") .. v59
end
function short(p60) -- name: short
	local v61 = math.abs(p60)
	local v62
	if v61 >= 1000000000 then
		v62 = string.format("%.2fB", v61 / 1000000000)
	elseif v61 >= 1000000 then
		v62 = string.format("%.2fM", v61 / 1000000)
	elseif v61 >= 10000 then
		v62 = string.format("%.1fK", v61 / 1000)
	else
		local v63 = v61 + 0.5
		local v64 = math.floor(v63)
		v62 = tostring(v64)
	end
	return (p60 < 0 and "-$" or "$") .. v62
end
function formatDate(p65, p66) -- name: formatDate
	return DateTime.fromUnixTimestamp(p65):FormatLocalTime(p66 and "MMM D, YYYY h:mm A" or "M/D/YY h:mm A", "en-us")
end
function timeAgo(p67) -- name: timeAgo
	local v68 = os.time() - p67
	if v68 < 3600 then
		local v69 = v68 / 60
		local v70 = math.floor(v69)
		return math.max(1, v70) .. " min ago"
	elseif v68 < 86400 then
		local v71 = v68 / 3600
		return math.floor(v71) .. " hr ago"
	else
		local v72 = v68 / 86400
		return math.floor(v72) .. " days ago"
	end
end
function statsKey(p73, p74, p75) -- name: statsKey
	return p73 .. "_" .. p74 .. "_" .. p75.Version .. "_" .. p75.Timestamp
end
function describeStats(p76) -- name: describeStats
	-- upvalues: (ref) v_u_25
	if not v_u_25 then
		return ""
	end
	local v77 = p76.Stats
	return not v77 and (p76.StatsFailed and "Stats failed to load." or (p76.StatsPending and "Loading stats..." or "Stats not loaded. Hover it, or lower Step and press Load Stats.")) or commas(v77.Money) .. " - Net worth " .. commas(v77.NetWorth) .. " - " .. v77.Items .. " items, " .. v77.Land .. " land"
end
local v_u_78 = {}
function restoreButton(p79) -- name: restoreButton
	-- upvalues: (copy) v_u_78
	local v80 = v_u_78[p79]
	if v80 then
		p79.Text = v80.Text
		p79.BackgroundColor3 = v80.Color
		v_u_78[p79] = nil
	end
end
function confirmClick(p_u_81) -- name: confirmClick
	-- upvalues: (copy) v_u_78, (copy) v_u_31
	if v_u_78[p_u_81] then
		restoreButton(p_u_81)
		return true
	end
	local v_u_82 = {
		["Text"] = p_u_81.Text,
		["Color"] = p_u_81.BackgroundColor3
	}
	v_u_78[p_u_81] = v_u_82
	p_u_81.Text = "Click to confirm"
	p_u_81.BackgroundColor3 = v_u_31
	task.delay(4, function()
		-- upvalues: (ref) v_u_78, (copy) p_u_81, (copy) v_u_82
		if v_u_78[p_u_81] == v_u_82 then
			restoreButton(p_u_81)
		end
	end)
	return false
end
function setStat(p83, p84) -- name: setStat
	-- upvalues: (copy) v_u_16
	v_u_16[p83].Value.Text = p84
end
function updateSummary() -- name: updateSummary
	-- upvalues: (ref) v_u_41
	local v85 = v_u_41[#v_u_41]
	local v86 = 0
	local v87 = nil
	local v88 = 0
	for _, v89 in ipairs(v_u_41) do
		if v89.Stats then
			v86 = v86 + 1
			if v87 and v89.Stats.NetWorth <= v87.Stats.NetWorth then
				continue
			end
			v87 = v89
		else
			if not v89.StatsPending then
				continue
			end
			v88 = v88 + 1
		end
	end
	setStat("MoneyStat", v85 and v85.Stats and (commas(v85.Stats.Money) or "-") or "-")
	setStat("WorthStat", v85 and (v85.Stats and commas(v85.Stats.NetWorth)) or "-")
	setStat("PeakStat", v87 and short(v87.Stats.NetWorth) .. " (#" .. v87.Version .. ")" or "-")
	setStat("LoadedStat", v86 .. " / " .. #v_u_41 .. (v88 > 0 and "  ..." or ""))
end
function colorRow(p90) -- name: colorRow
	-- upvalues: (ref) v_u_42, (copy) v_u_30, (ref) v_u_43, (copy) v_u_28, (copy) v_u_27
	local v91 = p90.Row
	if v91 then
		v91.Worth.TextColor3 = p90 == v_u_42 and Color3.new(0, 0, 0) or (p90.WorthColor or Color3.new(0, 0, 0))
		if p90 == v_u_42 then
			v91.BackgroundColor3 = v_u_30
			return
		elseif p90 == v_u_43 then
			v91.BackgroundColor3 = v_u_28
		else
			v91.BackgroundColor3 = v_u_27
		end
	else
		return
	end
end
function updateRow(p92) -- name: updateRow
	-- upvalues: (ref) v_u_41, (copy) v_u_32, (copy) v_u_33
	local v93 = p92.Row
	if v93 then
		local v94 = p92.Stats
		if v94 then
			v93.Money.Text = short(v94.Money)
			v93.Worth.Text = short(v94.NetWorth)
			local v95 = nil
			for v96 = p92.Index - 1, 1, -1 do
				if not v_u_41[v96].Stats then
					continue
				end
				v95 = v_u_41[v96]
			end
			local v97 = v95 and v94.NetWorth - v95.Stats.NetWorth or 0
			p92.WorthColor = v97 > 0 and v_u_32 or (v97 < 0 and v_u_33 or nil)
		else
			v93.Money.Text = p92.StatsFailed and "error" or (p92.StatsPending and "..." or "-")
			v93.Worth.Text = v93.Money.Text
			p92.WorthColor = nil
		end
		colorRow(p92)
	end
end
function updateSelectedPanel() -- name: updateSelectedPanel
	-- upvalues: (copy) v_u_18, (ref) v_u_42, (copy) v_u_19, (copy) v_u_78, (ref) v_u_45
	local v98 = v_u_18.Selected
	local v99 = v_u_42
	if v99 then
		v98.Title.Text = "Revision #" .. v99.Version .. (v99.IsCurrent and "  (newest)" or "")
		v98.Detail.Text = formatDate(v99.Timestamp, true) .. "  (" .. timeAgo(v99.Timestamp) .. ")\n" .. describeStats(v99)
	else
		v98.Title.Text = "None"
		v98.Detail.Text = "Click a revision in the list or on the graph."
	end
	local v100 = v_u_19.LoadPlot
	if not v_u_78[v100] then
		v100.TextTransparency = v99 and not v_u_45 and 0 or 0.5
	end
	local v101 = v_u_19.Revert
	if not v_u_78[v101] then
		v101.TextTransparency = v99 and not (v99.IsCurrent or v_u_45) and 0 or 0.5
	end
end
function markGraphDirty() -- name: markGraphDirty
	-- upvalues: (ref) v_u_55
	v_u_55 = true
end
function scrollToRow(p102) -- name: scrollToRow
	-- upvalues: (copy) v_u_17
	local v103 = p102.Row
	if v103 then
		local v104 = v103.AbsolutePosition.Y - v_u_17.AbsolutePosition.Y
		if v104 < 0 or v104 + v103.AbsoluteSize.Y > v_u_17.AbsoluteSize.Y then
			local v105 = v_u_17
			local v106 = Vector2.new
			local v107 = v_u_17.CanvasPosition.Y + v104 - v_u_17.AbsoluteSize.Y / 2
			v105.CanvasPosition = v106(0, (math.max(0, v107)))
		end
	end
end
function selectRevision(p108, p109) -- name: selectRevision
	-- upvalues: (ref) v_u_42
	local v110 = v_u_42
	v_u_42 = p108
	if v110 then
		colorRow(v110)
	end
	if p108 then
		colorRow(p108)
		if p109 then
			scrollToRow(p108)
		end
	end
	updateSelectedPanel()
	markGraphDirty()
end
function applyStats(p111, p112, p113, p114) -- name: applyStats
	-- upvalues: (copy) v_u_46, (ref) v_u_39, (ref) v_u_40, (ref) v_u_41, (ref) v_u_42, (ref) v_u_43, (copy) v_u_20
	p113.StatsPending = nil
	if p114 then
		p113.Stats = p114
		p113.StatsFailed = nil
		v_u_46[statsKey(p111, p112, p113)] = p114
	elseif not p113.Stats then
		p113.StatsFailed = true
	end
	if v_u_39 and (v_u_39.UserId == p111 and (v_u_40 == p112 and v_u_41[p113.Index] == p113)) then
		updateRow(p113)
		for v115 = p113.Index + 1, #v_u_41 do
			if not v_u_41[v115].Stats then
				continue
			end
			updateRow(v_u_41[v115])
		end
		if p113 == v_u_42 then
			updateSelectedPanel()
		end
		if p113 == v_u_43 then
			v_u_20.Detail.Text = describeStats(p113)
		end
		updateSummary()
		markGraphDirty()
	end
end
function handleStatsUpdate(p116, p117, p118) -- name: handleStatsUpdate
	-- upvalues: (copy) v_u_47, (ref) v_u_48
	local v119 = v_u_47[p116]
	if v119 then
		if p117 == nil then
			v_u_47[p116] = nil
			for _, v120 in ipairs(v119.Revisions) do
				if not v120.StatsPending then
					continue
				end
				v120.StatsPending = nil
				updateRow(v120)
			end
			updateSummary()
		else
			local v121 = v119.ByVersion[p117]
			if v121 then
				applyStats(v119.UserId, v119.Slot, v121, p118)
			end
		end
	else
		v_u_48[p116] = v_u_48[p116] or {}
		local v122 = v_u_48[p116]
		table.insert(v122, { p117, p118 })
		return
	end
end
v_u_22.StatsUpdate.OnClientEvent:Connect(handleStatsUpdate)
function loadStats() -- name: loadStats
	-- upvalues: (ref) v_u_25, (ref) v_u_39, (ref) v_u_40, (ref) v_u_41, (copy) v_u_11, (copy) v_u_22, (copy) v_u_23, (ref) v_u_49, (copy) v_u_47, (ref) v_u_48
	if not v_u_25 or (not v_u_39 or (not v_u_40 or #v_u_41 == 0)) then
		return
	end
	local v123 = v_u_11.StepField.Text
	local v124 = tonumber(v123)
	local v125, v126, v127, v128, v129, v130, v131, v132, v133, v134, v135, v136, v137, v138, v139
	if v124 then
		local v140 = math.floor(v124)
		v125 = math.max(1, v140)
		if v125 then
			v_u_11.StepField.Text = tostring(v125)
			v126 = {}
			v127 = {}
			v128 = {}
			for v155 = #v_u_41, 1, -v125 do
				v129 = v_u_41[v155]
				if v129.Stats or v126[v129.Version] then
					continue
				end
				v129.StatsPending = true
				v129.StatsFailed = nil
				v130 = v129.Version
				table.insert(v127, v130)
				table.insert(v128, v129)
				v126[v129.Version] = v129
				updateRow(v129)
			end
			v131 = v_u_41[1]
			if not (v131.Stats or v126[v131.Version]) then
				v131.StatsPending = true
				v131.StatsFailed = nil
				v132 = v131.Version
				table.insert(v127, v132)
				table.insert(v128, v131)
				v126[v131.Version] = v131
				updateRow(v131)
			end
			updateSummary()
			if #v127 == 0 then
				return
			else
				v133 = v_u_39.UserId
				v134 = v_u_40
				v135, v136 = v_u_22.GetStats:InvokeServer(v133, v134, v127)
				if v135 then
					if v_u_49 and v_u_47[v_u_49] then
						for v156, v157 in ipairs(v_u_47[v_u_49].Revisions) do
							if not v157.StatsPending or v126[v157.Version] then
								continue
							end
							v157.StatsPending = nil
							updateRow(v157)
						end
						v_u_47[v_u_49] = nil
					end
					v_u_49 = v135
					v_u_47[v135] = {
						["UserId"] = v133,
						["Slot"] = v134,
						["Revisions"] = v128,
						["ByVersion"] = v126
					}
					v137 = v_u_48[v135]
					v_u_48 = {}
					for v158, v159 in ipairs(v137 or {}) do
						handleStatsUpdate(v135, v159[1], v159[2])
					end
				else
					for v160, v161 in ipairs(v128) do
						v161.StatsPending = nil
						updateRow(v161)
					end
					updateSummary()
					v_u_23:Fire("Revision stats error: " .. tostring(v136))
				end
			end
		else
			v138 = #v_u_41 / 100
			v139 = math.ceil(v138)
			v125 = math.max(1, v139)
			v_u_11.StepField.Text = tostring(v125)
			v126 = {}
			v127 = {}
			v128 = {}
			for v155 = #v_u_41, 1, -v125 do
				v129 = v_u_41[v155]
				if v129.Stats or v126[v129.Version] then
					continue
				end
				v129.StatsPending = true
				v129.StatsFailed = nil
				v130 = v129.Version
				table.insert(v127, v130)
				table.insert(v128, v129)
				v126[v129.Version] = v129
				updateRow(v129)
			end
			v131 = v_u_41[1]
			if not (v131.Stats or v126[v131.Version]) then
				v131.StatsPending = true
				v131.StatsFailed = nil
				v132 = v131.Version
				table.insert(v127, v132)
				table.insert(v128, v131)
				v126[v131.Version] = v131
				updateRow(v131)
			end
			updateSummary()
			if #v127 == 0 then
				return
			else
				v133 = v_u_39.UserId
				v134 = v_u_40
				v135, v136 = v_u_22.GetStats:InvokeServer(v133, v134, v127)
				if v135 then
					if v_u_49 and v_u_47[v_u_49] then
						for v156, v157 in ipairs(v_u_47[v_u_49].Revisions) do
							if not v157.StatsPending or v126[v157.Version] then
								continue
							end
							v157.StatsPending = nil
							updateRow(v157)
						end
						v_u_47[v_u_49] = nil
					end
					v_u_49 = v135
					v_u_47[v135] = {
						["UserId"] = v133,
						["Slot"] = v134,
						["Revisions"] = v128,
						["ByVersion"] = v126
					}
					v137 = v_u_48[v135]
					v_u_48 = {}
					for v158, v159 in ipairs(v137 or {}) do
						handleStatsUpdate(v135, v159[1], v159[2])
					end
				else
					for v160, v161 in ipairs(v128) do
						v161.StatsPending = nil
						updateRow(v161)
					end
					updateSummary()
					v_u_23:Fire("Revision stats error: " .. tostring(v136))
				end
			end
		end
	else
		v138 = #v_u_41 / 100
		v139 = math.ceil(v138)
		v125 = math.max(1, v139)
		v_u_11.StepField.Text = tostring(v125)
		v126 = {}
		v127 = {}
		v128 = {}
		for v155 = #v_u_41, 1, -v125 do
			v129 = v_u_41[v155]
			if v129.Stats or v126[v129.Version] then
				continue
			end
			v129.StatsPending = true
			v129.StatsFailed = nil
			v130 = v129.Version
			table.insert(v127, v130)
			table.insert(v128, v129)
			v126[v129.Version] = v129
			updateRow(v129)
		end
		v131 = v_u_41[1]
		if not (v131.Stats or v126[v131.Version]) then
			v131.StatsPending = true
			v131.StatsFailed = nil
			v132 = v131.Version
			table.insert(v127, v132)
			table.insert(v128, v131)
			v126[v131.Version] = v131
			updateRow(v131)
		end
		updateSummary()
		if #v127 == 0 then
			return
		else
			v133 = v_u_39.UserId
			v134 = v_u_40
			v135, v136 = v_u_22.GetStats:InvokeServer(v133, v134, v127)
			if v135 then
				if v_u_49 and v_u_47[v_u_49] then
					for v156, v157 in ipairs(v_u_47[v_u_49].Revisions) do
						if not v157.StatsPending or v126[v157.Version] then
							continue
						end
						v157.StatsPending = nil
						updateRow(v157)
					end
					v_u_47[v_u_49] = nil
				end
				v_u_49 = v135
				v_u_47[v135] = {
					["UserId"] = v133,
					["Slot"] = v134,
					["Revisions"] = v128,
					["ByVersion"] = v126
				}
				v137 = v_u_48[v135]
				v_u_48 = {}
				for v158, v159 in ipairs(v137 or {}) do
					handleStatsUpdate(v135, v159[1], v159[2])
				end
			else
				for v160, v161 in ipairs(v128) do
					v161.StatsPending = nil
					updateRow(v161)
				end
				updateSummary()
				v_u_23:Fire("Revision stats error: " .. tostring(v136))
			end
		end
	end
end
local v_u_162 = { "Part", "WedgePart", "CornerWedgePart" }
local v_u_163 = {}
local v_u_164 = {}
local v_u_165 = nil
local v_u_166 = {}
local v_u_167 = {}
local v_u_168 = 0
local v_u_169 = 0
local v_u_170 = Vector3.new()
local v_u_171 = 100
local v_u_172 = game:GetService("HttpService"):GenerateGUID(false)
local v_u_173 = {}
local v_u_174 = {}
local v_u_175 = {}
local v_u_176 = Instance.new("Model")
v_u_176.Parent = v_u_21
local v_u_177 = {}
local v_u_178 = {}
local v_u_179 = {}
local v_u_180 = 0
local v_u_181 = nil
local v_u_182 = 0
local v_u_183 = Instance.new("TextLabel")
v_u_183.Name = "Note"
v_u_183.Position = UDim2.new(0, 6, 0, 6)
v_u_183.Size = UDim2.new(1, -12, 0, 0)
v_u_183.AutomaticSize = Enum.AutomaticSize.Y
v_u_183.BackgroundColor3 = v_u_34
v_u_183.BorderSizePixel = 0
v_u_183.Font = Enum.Font.Arial
v_u_183.TextSize = 13
v_u_183.TextColor3 = Color3.new(0, 0, 0)
v_u_183.TextWrapped = true
v_u_183.TextXAlignment = Enum.TextXAlignment.Left
v_u_183.ZIndex = 23
v_u_183.Visible = false
local v184 = Instance.new("UIPadding")
v184.PaddingTop = UDim.new(0, 4)
v184.PaddingBottom = UDim.new(0, 4)
v184.PaddingLeft = UDim.new(0, 6)
v184.PaddingRight = UDim.new(0, 6)
v184.Parent = v_u_183
v_u_183.Parent = v_u_20
local v_u_185 = Instance.new("Camera")
v_u_185.FieldOfView = 40
v_u_185.Parent = v_u_21
v_u_21.CurrentCamera = v_u_185
function previewKey(p186) -- name: previewKey
	-- upvalues: (ref) v_u_39, (ref) v_u_40
	return statsKey(v_u_39.UserId, v_u_40, p186)
end
function touchPreview(p187) -- name: touchPreview
	-- upvalues: (copy) v_u_164
	local v188 = table.find(v_u_164, p187)
	if v188 then
		table.remove(v_u_164, v188)
	end
	local v189 = v_u_164
	table.insert(v189, p187)
end
function cachePreview(p190, p191) -- name: cachePreview
	-- upvalues: (copy) v_u_163, (copy) v_u_164
	v_u_163[p190] = p191
	touchPreview(p190)
	while #v_u_164 > 200 do
		v_u_163[table.remove(v_u_164, 1)] = nil
	end
end
function storePreview(p192) -- name: storePreview
	-- upvalues: (copy) v_u_173, (copy) v_u_174, (copy) v_u_175
	for v193, v194 in ipairs(p192.TemplateIds or {}) do
		v_u_173[v194] = p192.Templates[v193]
	end
	for v195, v196 in ipairs(p192.RecordIds or {}) do
		v_u_174[v196] = p192.Records[v195]
	end
	if p192.Ids then
		v_u_175[p192.ContentId] = {
			["Ids"] = p192.Ids,
			["BoxCFrame"] = p192.BoxCFrame,
			["BoxSize"] = p192.BoxSize,
			["TotalParts"] = p192.TotalParts
		}
	end
end
function newPreviewPart(p197, p198, p199, p200, p201, p202, p203) -- name: newPreviewPart
	local v204 = Instance.new(p197)
	if v204:IsA("Part") then
		v204.Shape = p198
	end
	v204.Size = p200
	v204.CFrame = p199
	v204.Color = p201
	v204.Material = p202
	v204.Transparency = p203
	v204.Anchored = true
	v204.CanCollide = false
	v204.CanQuery = false
	v204.CanTouch = false
	v204.CastShadow = false
	v204.TopSurface = Enum.SurfaceType.Smooth
	v204.BottomSurface = Enum.SurfaceType.Smooth
	return v204
end
function buildRecord(p205) -- name: buildRecord
	-- upvalues: (copy) v_u_173, (copy) v_u_162
	local v206 = {}
	if p205[1] == 1 then
		for _, v207 in ipairs(v_u_173[p205[2]] or {}) do
			local v208 = v207[8]
			local v209 = newPreviewPart
			local v210 = v_u_162[v207[6]] or "Part"
			local v211 = v207[7]
			local v212 = p205[3] * v207[1]
			local v213 = v207[2]
			local v214 = v208 > 0 and p205[4] or v207[3]
			local v215 = v208 == 2 and p205[5] or v207[4]
			local v216 = v207[5]
			table.insert(v206, v209(v210, v211, v212, v213, v214, v215, v216))
		end
		return v206
	end
	local v217 = newPreviewPart
	local v218 = Enum.PartType.Block
	local v219 = p205[2]
	local v220 = p205[3]
	local v221 = p205[4]
	local v222 = p205[5]
	table.insert(v206, v217("Part", v218, v219, v220, v221, v222, 0))
	return v206
end
function showContent(p223) -- name: showContent
	-- upvalues: (copy) v_u_175, (ref) v_u_182, (ref) v_u_181, (ref) v_u_170, (ref) v_u_171, (copy) v_u_185, (copy) v_u_177, (copy) v_u_178, (copy) v_u_179, (ref) v_u_180, (copy) v_u_174, (copy) v_u_176
	local v224 = v_u_175[p223]
	v_u_182 = v_u_182 + 1
	local v225 = v_u_182
	v_u_181 = p223
	v_u_170 = v224.BoxCFrame.Position
	local v226 = v224.BoxSize.Magnitude / 2
	local v227 = v_u_185.FieldOfView / 2
	local v228 = math.rad(v227)
	v_u_171 = v226 / math.tan(v228) * 1.1
	local v229 = {}
	for _, v230 in ipairs(v224.Ids) do
		v229[v230] = true
	end
	for v231, v232 in pairs(v_u_177) do
		if v229[v231] then
			continue
		end
		for _, v233 in ipairs(v232) do
			v233.Parent = nil
		end
		v_u_177[v231] = nil
		v_u_178[v231] = v232
		local v234 = v_u_179
		table.insert(v234, v231)
		v_u_180 = v_u_180 + #v232
	end
	while v_u_180 > 40000 and #v_u_179 > 0 do
		local v235 = table.remove(v_u_179, 1)
		local v236 = v_u_178[v235]
		if not v236 then
			continue
		end
		v_u_178[v235] = nil
		v_u_180 = v_u_180 - #v236
		for _, v237 in ipairs(v236) do
			v237:Destroy()
		end
	end
	local v238 = 0
	for _, v239 in ipairs(v224.Ids) do
		if v225 ~= v_u_182 then
			return
		end
		if v_u_177[v239] then
			continue
		end
		local v240 = v_u_178[v239]
		if v240 then
			v_u_178[v239] = nil
			v_u_180 = v_u_180 - #v240
		else
			local v241 = v_u_174[v239]
			v240 = v241 and buildRecord(v241) or {}
			v238 = v238 + #v240
		end
		for _, v242 in ipairs(v240) do
			v242.Parent = v_u_176
		end
		v_u_177[v239] = v240
		if v238 < 1500 then
			break
		end
		task.wait()
		v238 = 0
	end
end
function displayPreview(p243) -- name: displayPreview
	-- upvalues: (copy) v_u_163, (copy) v_u_20, (copy) v_u_176, (copy) v_u_175, (copy) v_u_21, (ref) v_u_181
	local v244 = previewKey(p243)
	local v245 = v_u_163[v244]
	if v245 then
		touchPreview(v244)
		if v245.ContentId and v_u_175[v245.ContentId] then
			v_u_20.Status.Text = ""
			v_u_176.Parent = v_u_21
			if v_u_181 ~= v245.ContentId then
				task.spawn(showContent, v245.ContentId)
			end
		else
			v_u_20.Status.Text = v245.Error or "No preview"
			v_u_176.Parent = nil
		end
	else
		v_u_20.Status.Text = "Loading preview..."
		v_u_176.Parent = nil
		return
	end
end
function queuePreload(p246, p247) -- name: queuePreload
	-- upvalues: (ref) v_u_25, (ref) v_u_39, (copy) v_u_163, (ref) v_u_167, (ref) v_u_40, (ref) v_u_166
	if v_u_25 and (v_u_39 and p246) then
		local v248 = previewKey(p246)
		if not (v_u_163[v248] or v_u_167[v248]) then
			v_u_167[v248] = true
			local v249 = {
				["UserId"] = v_u_39.UserId,
				["Slot"] = v_u_40,
				["Revision"] = p246,
				["Key"] = v248
			}
			if p247 then
				local v250 = v_u_166
				table.insert(v250, 1, v249)
			else
				local v251 = v_u_166
				table.insert(v251, v249)
			end
			while #v_u_166 > 20 do
				v_u_167[table.remove(v_u_166).Key] = nil
			end
		end
	else
		return
	end
end
function clearPreloads() -- name: clearPreloads
	-- upvalues: (ref) v_u_166, (ref) v_u_167
	v_u_166 = {}
	v_u_167 = {}
end
function nextPreviewJob() -- name: nextPreviewJob
	-- upvalues: (ref) v_u_165, (ref) v_u_39, (ref) v_u_41, (ref) v_u_40, (copy) v_u_4, (ref) v_u_166, (ref) v_u_167, (copy) v_u_163
	if v_u_165 then
		local v252 = v_u_165
		v_u_165 = nil
		if v_u_39 and v_u_41[v252.Index] == v252 then
			return {
				["UserId"] = v_u_39.UserId,
				["Slot"] = v_u_40,
				["Revision"] = v252,
				["Key"] = previewKey(v252)
			}
		end
	end
	if v_u_4.Visible and #v_u_166 > 0 then
		local v253 = table.remove(v_u_166, 1)
		v_u_167[v253.Key] = nil
		if not v_u_39 or (v_u_39.UserId ~= v253.UserId or (v_u_40 ~= v253.Slot or v_u_163[v253.Key])) then
			continue
		end
		return v253
	end
end
function requestPreview(p254) -- name: requestPreview
	-- upvalues: (copy) v_u_22, (copy) v_u_172, (ref) v_u_168, (ref) v_u_43
	local v255 = p254.Revision
	local v256, v257, v258 = v_u_22.GetPreview:InvokeServer(p254.UserId, p254.Slot, v255.Version, v_u_172)
	if v256 then
		storePreview(v256)
	end
	if v258 and not v255.Stats then
		applyStats(p254.UserId, p254.Slot, v255, v258)
	end
	if v257 == "Busy" then
		task.wait(0.5)
		queuePreload(v255, true)
	else
		local v259 = cachePreview
		local v260 = p254.Key
		local v261 = {}
		if v256 then
			v256 = v256.ContentId
		end
		v261.ContentId = v256
		v261.Error = v257
		v259(v260, v261)
	end
	v_u_168 = v_u_168 - 1
	if v255 == v_u_43 then
		displayPreview(v255)
	end
	pumpPreviews()
end
function pumpPreviews() -- name: pumpPreviews
	-- upvalues: (ref) v_u_168, (ref) v_u_165, (copy) v_u_163
	while v_u_168 < (v_u_165 and 4 or 3) do
		local v262 = nextPreviewJob()
		if not v262 then
			return
		end
		if v_u_163[v262.Key] then
			continue
		end
		v_u_168 = v_u_168 + 1
		task.spawn(requestPreview, v262)
	end
end
function setHover(p_u_263) -- name: setHover
	-- upvalues: (ref) v_u_43, (copy) v_u_20, (ref) v_u_25, (copy) v_u_183, (ref) v_u_169, (ref) v_u_41, (copy) v_u_163, (ref) v_u_165
	if p_u_263 == v_u_43 then
		return
	else
		local v264 = v_u_43
		v_u_43 = p_u_263
		if v264 then
			colorRow(v264)
		end
		if p_u_263 then
			colorRow(p_u_263)
			if v_u_25 then
				v_u_183.Text = p_u_263.Note or ""
				v_u_183.Visible = p_u_263.Note and true or false
				v_u_20.Title.Text = "Revision #" .. p_u_263.Version .. " - " .. formatDate(p_u_263.Timestamp, false)
				v_u_20.Detail.Text = describeStats(p_u_263)
				v_u_20.Visible = true
				v_u_169 = 0
				displayPreview(p_u_263)
				for _, v265 in ipairs({
					2,
					-2,
					1,
					-1
				}) do
					queuePreload(v_u_41[p_u_263.Index + v265], true)
				end
				if v_u_163[previewKey(p_u_263)] then
					pumpPreviews()
				else
					task.delay(0.25, function()
						-- upvalues: (ref) v_u_43, (copy) p_u_263, (ref) v_u_165
						if v_u_43 == p_u_263 then
							v_u_165 = p_u_263
							pumpPreviews()
						end
					end)
				end
			else
				return
			end
		else
			v_u_20.Visible = false
			return
		end
	end
end
local v_u_266 = v_u_40
local v_u_267 = v_u_43
local v_u_268 = v_u_181
local v_u_269 = v_u_45
local v_u_270 = v_u_42
local v_u_271 = v_u_41
local v_u_272 = v_u_170
local v_u_273 = v_u_171
local v_u_274 = v_u_169
local v_u_275 = v_u_55
local v_u_276 = v_u_39
local v_u_277 = v_u_25
local v_u_278 = {}
for _, v279 in ipairs({ "Money", "Worth" }) do
	local v280 = Instance.new("Frame")
	v280.Name = "Hover" .. v279
	v280.AnchorPoint = Vector2.new(0.5, 0.5)
	v280.Size = UDim2.new(0, 9, 0, 9)
	v280.BackgroundColor3 = v279 == "Money" and v_u_35 and v_u_35 or v_u_36
	v280.BorderSizePixel = 2
	v280.BorderColor3 = Color3.new(1, 1, 1)
	v280.ZIndex = 16
	v280.Visible = false
	v280.Parent = v_u_14
	v_u_278[v279] = v280
end
function graphX(p281) -- name: graphX
	-- upvalues: (ref) v_u_52, (ref) v_u_271, (ref) v_u_53, (ref) v_u_54
	local v282
	if v_u_52 == "Time" then
		local v283 = v_u_271[1].Timestamp
		local v284 = v_u_271[#v_u_271].Timestamp
		v282 = v284 == v283 and 0.5 or (p281.Timestamp - v283) / (v284 - v283)
	else
		v282 = #v_u_271 == 1 and 0.5 or (p281.Index - 1) / (#v_u_271 - 1)
	end
	return (v282 - v_u_53) / (v_u_54 - v_u_53)
end
function niceMax(p285) -- name: niceMax
	if p285 <= 0 then
		return 1
	end
	local v286 = math.log10(p285)
	local v287 = 10 ^ math.floor(v286)
	for _, v288 in ipairs({
		1,
		1.5,
		2,
		2.5,
		3,
		4,
		5,
		6,
		8,
		10
	}) do
		if p285 > v288 * v287 then
			continue
		end
		return v288 * v287
	end
	return v287 * 10
end
function makeAxisLabel(p289, p290, p291, p292, p293) -- name: makeAxisLabel
	local v294 = Instance.new("TextLabel")
	v294.BackgroundTransparency = 1
	v294.Text = p290
	v294.Position = p291
	v294.Size = p292
	v294.Font = Enum.Font.Arial
	v294.TextSize = 11
	v294.TextColor3 = Color3.new(0, 0, 0)
	v294.TextXAlignment = p293
	v294.ZIndex = 13
	v294.Parent = p289
end
function drawSegment(p295, p296, p297) -- name: drawSegment
	-- upvalues: (copy) v_u_14
	local v298 = p296 - p295
	local v299 = Instance.new("Frame")
	v299.AnchorPoint = Vector2.new(0.5, 0.5)
	v299.Position = UDim2.new(0, (p295.X + p296.X) / 2, 0, (p295.Y + p296.Y) / 2)
	v299.Size = UDim2.new(0, v298.Magnitude + 1, 0, 2)
	local v300 = v298.Y
	local v301 = v298.X
	local v302 = math.atan2(v300, v301)
	v299.Rotation = math.deg(v302)
	v299.BackgroundColor3 = p297
	v299.BorderSizePixel = 0
	v299.ZIndex = 14
	v299.Parent = v_u_14.Lines
end
function drawGraph() -- name: drawGraph
	-- upvalues: (ref) v_u_275, (copy) v_u_14, (copy) v_u_13, (copy) v_u_15, (ref) v_u_54, (ref) v_u_53, (ref) v_u_277, (ref) v_u_276, (ref) v_u_271, (ref) v_u_50, (ref) v_u_51, (copy) v_u_29, (copy) v_u_35, (copy) v_u_36, (ref) v_u_270
	v_u_275 = false
	for _, v303 in ipairs({
		v_u_14.Grid,
		v_u_14.Lines,
		v_u_14.Points,
		v_u_13.YAxis,
		v_u_13.XAxis
	}) do
		v303:ClearAllChildren()
	end
	v_u_14.Selection.Visible = false
	v_u_15.ResetZoom.Visible = v_u_54 - v_u_53 < 0.999
	local v304 = v_u_13.Empty
	if v_u_277 then
		if v_u_276 then
			if #v_u_271 == 0 then
				v304.Text = "This slot has no saves."
				v304.Visible = true
				return
			else
				local v305 = nil
				local v306 = {}
				local v307 = nil
				for _, v308 in ipairs(v_u_271) do
					if not v308.Stats then
						continue
					end
					local v309 = graphX(v308)
					if v309 < 0 then
						v307 = v308
					elseif v309 > 1 then
						v305 = v305 or v308
					else
						table.insert(v306, v308)
					end
				end
				if #v306 == 0 then
					local v310 = false
					for _, v311 in ipairs(v_u_271) do
						v310 = v310 or v311.StatsPending
					end
					v304.Text = v310 and "Loading stats..." or "No stats loaded here. Press Load Stats."
					v304.Visible = true
				else
					v304.Visible = false
					local v312 = 0
					for _, v313 in ipairs(v306) do
						if v_u_50 then
							local v314 = v313.Stats.Money
							v312 = math.max(v312, v314)
						end
						if not v_u_51 then
							continue
						end
						local v315 = v313.Stats.NetWorth
						v312 = math.max(v312, v315)
					end
					local v316 = niceMax(v312)
					local v317 = v_u_14.AbsoluteSize
					local v318 = v316
					for v319 = 0, 4 do
						local v320 = v319 / 4
						local v321 = Instance.new("Frame")
						v321.Position = UDim2.new(0, 0, 1 - v320, 0)
						v321.Size = UDim2.new(1, 0, 0, 1)
						v321.BackgroundColor3 = v_u_29
						v321.BackgroundTransparency = 0.85
						v321.BorderSizePixel = 0
						v321.ZIndex = 13
						v321.Parent = v_u_14.Grid
						makeAxisLabel(v_u_13.YAxis, short(v318 * v320), UDim2.new(0, 0, 1 - v320, -7), UDim2.new(1, -4, 0, 14), Enum.TextXAlignment.Right)
					end
					local v322 = {}
					for v323 = 0, 4 do
						local v324 = v323 / 4
						local v325 = nil
						local v326 = nil
						for _, v327 in ipairs(v_u_271) do
							local v328 = graphX(v327) - v324
							local v329 = math.abs(v328)
							if v325 and v329 >= v326 then
								continue
							end
							v326 = v329
							v325 = v327
						end
						v322[v323] = v325
					end
					local v330 = v322[4].Timestamp - v322[0].Timestamp
					local v331 = v330 < 172800 and "h:mm A" or (v330 < 25920000 and "MMM D" or "MMM D, YYYY")
					for v332 = 0, 4 do
						local v333 = v332 / 4
						local v334 = v332 == 0 and Enum.TextXAlignment.Left or (v332 == 4 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center)
						local v335 = v332 == 0 and 0 or (v332 == 4 and -90 or -45)
						makeAxisLabel(v_u_13.XAxis, DateTime.fromUnixTimestamp(v322[v332].Timestamp):FormatLocalTime(v331, "en-us"), UDim2.new(v333, v335, 0, 4), UDim2.new(0, 90, 0, 14), v334)
					end
					local v336 = {}
					if v_u_50 then
						local v337 = { "Money", v_u_35 }
						table.insert(v336, v337)
					end
					if v_u_51 then
						local v338 = { "NetWorth", v_u_36 }
						table.insert(v336, v338)
					end
					local v339
					if #v306 > 300 then
						local v340 = #v306 / 300
						v339 = {}
						for v341 = 1, 300 do
							local v342 = (v341 - 1) * v340
							local v343 = v306[math.floor(v342) + 1]
							table.insert(v339, v343)
						end
						local v344 = v306[#v306]
						table.insert(v339, v344)
					else
						v339 = v306
					end
					local v345 = {}
					if v307 then
						table.insert(v345, v307)
					end
					for _, v346 in ipairs(v339) do
						table.insert(v345, v346)
					end
					if v305 then
						table.insert(v345, v305)
					end
					for _, v347 in ipairs(v336) do
						for v348 = 2, #v345 do
							local v349 = drawSegment
							local v350 = v345[v348 - 1]
							local v351 = v345[v348 - 1].Stats[v347[1]]
							local v352 = Vector2.new(graphX(v350) * v317.X, (1 - math.max(0, v351) / v318) * v317.Y)
							local v353 = v345[v348]
							local v354 = v345[v348].Stats[v347[1]]
							v349(v352, Vector2.new(graphX(v353) * v317.X, (1 - math.max(0, v354) / v318) * v317.Y), v347[2])
						end
						if #v339 > 120 then
							break
						end
						for _, v355 in ipairs(v339) do
							local v356 = v355.Stats[v347[1]]
							local v357 = Vector2.new(graphX(v355) * v317.X, (1 - math.max(0, v356) / v318) * v317.Y)
							local v358 = Instance.new("Frame")
							v358.AnchorPoint = Vector2.new(0.5, 0.5)
							v358.Position = UDim2.new(0, v357.X, 0, v357.Y)
							v358.Size = UDim2.new(0, 5, 0, 5)
							v358.BackgroundColor3 = v347[2]
							v358.BorderSizePixel = 0
							v358.ZIndex = 15
							v358.Parent = v_u_14.Points
						end
					end
					if v_u_270 and v_u_271[v_u_270.Index] == v_u_270 then
						local v359 = graphX(v_u_270)
						if v359 >= 0 and v359 <= 1 then
							v_u_14.Selection.Position = UDim2.new(v359, -1, 0, 0)
							v_u_14.Selection.Visible = true
						end
					end
					v_u_14:SetAttribute("MaxValue", v318)
				end
			end
		else
			v304.Text = "Enter a user and pick a slot to see its history."
			v304.Visible = true
			return
		end
	else
		v304.Text = "The graph, stats and previews need the Revisions.View permission."
		v304.Visible = true
		return
	end
end
function revisionAtX(p360) -- name: revisionAtX
	-- upvalues: (copy) v_u_14, (ref) v_u_271
	local v361 = v_u_14.AbsoluteSize.X
	local v362 = nil
	local v363 = nil
	for _, v364 in ipairs(v_u_271) do
		if not v364.Stats then
			continue
		end
		local v365 = graphX(v364)
		if v365 < 0 or v365 > 1 then
			continue
		end
		local v366 = v365 * v361 - p360
		local v367 = math.abs(v366)
		if v362 and v367 >= v363 then
			continue
		end
		v363 = v367
		v362 = v364
	end
	return v362
end
function mouseInPlot() -- name: mouseInPlot
	-- upvalues: (copy) v_u_2, (copy) v_u_14, (copy) v_u_4
	local v368 = v_u_2:GetMouseLocation()
	local v369 = v_u_14.AbsolutePosition
	local v370 = v_u_14.AbsoluteSize
	local v371 = v_u_4.Visible
	if v371 then
		if v368.X >= v369.X and (v368.X <= v369.X + v370.X and v368.Y >= v369.Y) then
			v371 = v368.Y <= v369.Y + v370.Y
		else
			v371 = false
		end
	end
	return v371, v368 - v369
end
local v_u_372 = nil
function updateGraphHover() -- name: updateGraphHover
	-- upvalues: (copy) v_u_14, (copy) v_u_278, (ref) v_u_50, (ref) v_u_51, (ref) v_u_372, (ref) v_u_267
	local v373, v374 = mouseInPlot()
	if v373 then
		v373 = revisionAtX(v374.X)
	end
	v_u_14.Crosshair.Visible = v373 and true or false
	local v375 = v_u_278.Money
	local v376 = v373 and true or false
	if v376 then
		v376 = v_u_50
	end
	v375.Visible = v376
	local v377 = v_u_278.Worth
	local v378 = v373 and true or false
	if v378 then
		v378 = v_u_51
	end
	v377.Visible = v378
	if v373 then
		local v379 = v_u_14:GetAttribute("MaxValue") or 1
		local v380 = graphX(v373)
		v_u_14.Crosshair.Position = UDim2.new(v380, 0, 0, 0)
		local v381 = v_u_278.Money
		local v382 = UDim2.new
		local v383 = v373.Stats.Money
		v381.Position = v382(v380, 0, 1 - math.max(0, v383) / v379, 0)
		local v384 = v_u_278.Worth
		local v385 = UDim2.new
		local v386 = v373.Stats.NetWorth
		v384.Position = v385(v380, 0, 1 - math.max(0, v386) / v379, 0)
	end
	if v373 ~= v_u_372 then
		local v387 = v_u_372
		if v387 then
			v387 = v_u_267 == v_u_372
		end
		v_u_372 = v373
		if v373 then
			setHover(v373)
			return
		end
		if v387 then
			setHover(nil)
		end
	end
end
local v_u_388 = {}
function refreshSlotButtons() -- name: refreshSlotButtons
	-- upvalues: (ref) v_u_276, (copy) v_u_388, (copy) v_u_37, (copy) v_u_12, (ref) v_u_266, (copy) v_u_30, (copy) v_u_27
	local v389 = v_u_276 and #v_u_276.Slots or #v_u_388
	for v_u_390 = 1, math.max(v389, 6) do
		local v391 = v_u_388[v_u_390]
		if not v391 then
			v391 = v_u_37:Clone()
			v391.Name = "Slot" .. v_u_390
			v391.LayoutOrder = v_u_390
			v391.Num.Text = tostring(v_u_390)
			v391.Parent = v_u_12
			v391.MouseButton1Click:Connect(function()
				-- upvalues: (ref) v_u_276, (copy) v_u_390
				if v_u_276 and v_u_276.Slots[v_u_390] then
					selectSlot(v_u_390)
				end
			end)
			v_u_388[v_u_390] = v391
		end
		local v392 = v_u_276
		if v392 then
			v392 = v_u_276.Slots[v_u_390]
		end
		v391.Visible = v_u_390 <= v389
		v391.Count.Text = not v392 and "" or (#v392 == 0 and "empty" or #v392 .. " revs")
		v391.BackgroundColor3 = v_u_390 == v_u_266 and v_u_30 or v_u_27
		local v393 = not v392 or #v392 == 0
		v391.Num.TextTransparency = v393 and 0.5 or 0
		v391.Count.TextTransparency = v393 and 0.5 or 0
	end
end
function clearRows() -- name: clearRows
	-- upvalues: (ref) v_u_271
	for _, v394 in ipairs(v_u_271) do
		if not v394.Row then
			continue
		end
		v394.Row:Destroy()
		v394.Row = nil
	end
end
function buildRows() -- name: buildRows
	-- upvalues: (ref) v_u_271, (copy) v_u_38, (copy) v_u_34, (ref) v_u_267, (copy) v_u_17
	for _, v_u_395 in ipairs(v_u_271) do
		local v396 = v_u_38:Clone()
		v396.Name = "Revision" .. v_u_395.Version
		v396.LayoutOrder = -v_u_395.Index
		v396.Version.Text = "#" .. v_u_395.Version
		v396.Date.Text = formatDate(v_u_395.Timestamp, false)
		v396.CurrentTag.Visible = v_u_395.IsCurrent
		if v_u_395.Note then
			local v397 = Instance.new("Frame")
			v397.Name = "NoteTag"
			v397.AnchorPoint = Vector2.new(1, 0)
			v397.Position = UDim2.new(1, 0, 0, 0)
			v397.Size = UDim2.new(0, 6, 1, 0)
			v397.BackgroundColor3 = v_u_34
			v397.BorderSizePixel = 0
			v397.ZIndex = 13
			v397.Parent = v396
		end
		v_u_395.Row = v396
		updateRow(v_u_395)
		v396.MouseEnter:Connect(function()
			-- upvalues: (copy) v_u_395
			setHover(v_u_395)
		end)
		v396.MouseLeave:Connect(function()
			-- upvalues: (ref) v_u_267, (copy) v_u_395
			if v_u_267 == v_u_395 then
				setHover(nil)
			end
		end)
		v396.MouseButton1Click:Connect(function()
			-- upvalues: (copy) v_u_395
			selectRevision(v_u_395)
		end)
		v396.Parent = v_u_17
	end
	v_u_17.CanvasPosition = Vector2.new()
end
function preloadVisibleRows() -- name: preloadVisibleRows
	-- upvalues: (ref) v_u_276, (copy) v_u_17, (ref) v_u_271
	if v_u_276 then
		clearPreloads()
		local v398 = v_u_17.AbsolutePosition.Y
		local v399 = v398 + v_u_17.AbsoluteSize.Y
		for v400 = #v_u_271, 1, -1 do
			local v401 = v_u_271[v400].Row
			if not v401 or (v398 > v401.AbsolutePosition.Y + v401.AbsoluteSize.Y or v401.AbsolutePosition.Y > v399) then
				continue
			end
			queuePreload(v_u_271[v400])
		end
		pumpPreviews()
	end
end
local v_u_402 = 0
v_u_17:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
	-- upvalues: (ref) v_u_402, (copy) v_u_4
	v_u_402 = v_u_402 + 1
	local v_u_403 = v_u_402
	task.delay(0.3, function()
		-- upvalues: (copy) v_u_403, (ref) v_u_402, (ref) v_u_4
		if v_u_403 == v_u_402 and v_u_4.Visible then
			preloadVisibleRows()
		end
	end)
end)
function selectSlot(p404) -- name: selectSlot
	-- upvalues: (ref) v_u_266, (ref) v_u_270, (ref) v_u_53, (ref) v_u_54, (ref) v_u_271, (ref) v_u_276, (copy) v_u_46
	setHover(nil)
	clearRows()
	clearPreloads()
	v_u_266 = p404
	v_u_270 = nil
	v_u_53 = 0
	v_u_54 = 1
	refreshSlotButtons()
	v_u_271 = {}
	for v405, v406 in ipairs(v_u_276.Slots[p404] or {}) do
		v406.Index = v405
		v406.Stats = v_u_46[statsKey(v_u_276.UserId, p404, v406)]
		v406.StatsPending = nil
		v406.StatsFailed = nil
		v_u_271[v405] = v406
	end
	buildRows()
	updateSelectedPanel()
	updateSummary()
	markGraphDirty()
	local v407 = #v_u_271
	local v408 = #v_u_271 - 20 + 1
	for v409 = v407, math.max(1, v408), -1 do
		queuePreload(v_u_271[v409])
	end
	pumpPreviews()
	loadStats()
end
local v_u_410 = 0
function setTarget(p411, p412) -- name: setTarget
	-- upvalues: (ref) v_u_410, (copy) v_u_11, (copy) v_u_22, (ref) v_u_276, (copy) v_u_3
	v_u_410 = v_u_410 + 1
	local v413 = v_u_410
	v_u_11.PlayerName.Text = "Loading..."
	local v414, v415 = v_u_22.GetSlots:InvokeServer(p411)
	if v413 == v_u_410 then
		if v414 then
			setHover(nil)
			clearRows()
			v_u_276 = v414
			v_u_11.UserField.Text = v414.Name
			v_u_11.PlayerName.Text = "ID " .. v414.UserId .. (v414.UserId == v_u_3.UserId and " (you)" or "")
			if not p412 or (not v_u_276.Slots[p412] or #v_u_276.Slots[p412] <= 0) then
				local v416 = 0
				p412 = 1
				for v417, v418 in ipairs(v_u_276.Slots) do
					local v419 = v418[#v418]
					if not v419 or v416 >= v419.Timestamp then
						continue
					end
					v416 = v419.Timestamp
					p412 = v417
				end
			end
			selectSlot(p412)
		else
			v_u_11.PlayerName.Text = tostring(v415 or "Failed to load slots")
		end
	else
		return
	end
end
function describeSession(p420) -- name: describeSession
	if p420 then
		if p420.IsSelf then
			if p420.Live then
				return "Your Slot " .. p420.Slot .. " is on your plot (autosave on). Save Slot saves your edits now as a new revision."
			else
				return "Your Slot " .. p420.Slot .. " at old revision #" .. p420.Version .. " is on your plot. Autosave is off until you save."
			end
		elseif p420.Saved then
			return "Editing " .. p420.Name .. "\'s Slot " .. p420.Slot .. ". Saved as revision #" .. p420.Version .. "; keep editing and save again any time."
		else
			return "Editing " .. p420.Name .. "\'s Slot " .. p420.Slot .. " from revision #" .. p420.Version .. ". Nothing is written to their slot until you save."
		end
	else
		return "No slot is loaded onto your plot."
	end
end
function setEditSession(p421) -- name: setEditSession
	-- upvalues: (ref) v_u_44, (copy) v_u_18, (copy) v_u_10, (copy) v_u_19, (copy) v_u_78, (copy) v_u_30, (copy) v_u_27
	v_u_44 = p421
	v_u_18.EditStatus.Text = describeSession(p421)
	v_u_10.Text.Text = describeSession(p421)
	local v422 = v_u_10
	local v423 = p421 and true or false
	if v423 then
		v423 = not p421.Implicit
	end
	v422.Visible = v423
	local v424 = v_u_19.SavePlot
	if not v_u_78[v424] then
		v424.BackgroundColor3 = p421 and v_u_30 or v_u_27
		v424.TextTransparency = p421 and 0 or 0.5
	end
end
v_u_22.EditSessionChanged.OnClientEvent:Connect(setEditSession)
function closePanel() -- name: closePanel
	-- upvalues: (copy) v_u_4, (copy) v_u_8, (copy) v_u_6
	setHover(nil)
	v_u_4.Visible = false
	v_u_8.Visible = v_u_6.IsOpen.Value
end
function closeLoadSaveMenu() -- name: closeLoadSaveMenu
	-- upvalues: (copy) v_u_4, (copy) v_u_8, (copy) v_u_6
	v_u_4.Visible = false
	setHover(nil)
	v_u_8.Visible = false
	v_u_6.IsOpen.Value = false
	game.ReplicatedStorage.Notices.ClientNoticeIsOpen.Value = false
end
function loadOntoPlot() -- name: loadOntoPlot
	-- upvalues: (ref) v_u_270, (ref) v_u_269, (ref) v_u_276, (copy) v_u_19, (ref) v_u_266, (copy) v_u_9, (copy) v_u_22, (copy) v_u_23, (copy) v_u_7, (copy) v_u_3
	local v425 = v_u_270
	if v_u_269 or not (v425 and v_u_276) then
		return
	elseif confirmClick(v_u_19.LoadPlot) then
		v_u_269 = true
		local v426 = v_u_276.UserId
		local v427 = v_u_266
		closeLoadSaveMenu()
		v_u_9.Visible = true
		local v428, v429, v430 = v_u_22.LoadRevision:InvokeServer(v426, v427, v425.Version)
		v_u_9.Visible = false
		v_u_269 = false
		updateSelectedPanel()
		if v428 then
			v_u_23:Fire("Load success", 0.8)
			v_u_7.AdminSetSlot:Invoke(v426 == v_u_3.UserId and v427 and v427 or -1)
		else
			if v429 ~= "No property found" then
				v_u_23:Fire("Load Error: " .. tostring(v429))
			end
			v_u_7.AdminSetSlot:Invoke(-1)
		end
		setEditSession(v430)
	end
end
function saveEditedSlot(p431) -- name: saveEditedSlot
	-- upvalues: (ref) v_u_44, (ref) v_u_269, (copy) v_u_22, (copy) v_u_23, (copy) v_u_7, (copy) v_u_4, (ref) v_u_276, (ref) v_u_266
	local v432 = v_u_44
	if v_u_269 or not v432 then
		return
	elseif confirmClick(p431) then
		v_u_269 = true
		local v433 = p431.Text
		p431.Text = "Saving..."
		local v434, v435, v436 = v_u_22.SaveRevision:InvokeServer()
		p431.Text = v433
		v_u_269 = false
		updateSelectedPanel()
		if v434 then
			v_u_23:Fire("Saved " .. (v432.IsSelf and "your" or v432.Name .. "\'s") .. " Slot " .. v432.Slot .. " as revision #" .. tostring(v436), 2)
			if v432.IsSelf then
				v_u_7.AdminSetSlot:Invoke(v432.Slot)
			end
			setEditSession(v_u_22.GetEditSession:InvokeServer())
			if v_u_4.Visible and (v_u_276 and v_u_276.UserId == v432.UserId) then
				setTarget(v432.UserId, v_u_266)
				return
			end
		else
			v_u_23:Fire("Save Error: " .. tostring(v435))
		end
	end
end
function revertToSelected() -- name: revertToSelected
	-- upvalues: (ref) v_u_270, (copy) v_u_19, (ref) v_u_269, (ref) v_u_276, (ref) v_u_266, (copy) v_u_22, (copy) v_u_3, (copy) v_u_23
	local v437 = v_u_270
	local v438 = v_u_19.Revert
	if v_u_269 or (not v437 or (v437.IsCurrent or not v_u_276)) then
		return
	elseif confirmClick(v438) then
		v_u_269 = true
		local v439 = v438.Text
		v438.Text = "Reverting..."
		local v440 = v_u_276.UserId
		local v441 = v_u_266
		local v442 = v_u_276.Name
		local v443, v444, v445 = v_u_22.RevertRevision:InvokeServer(v440, v441, v437.Version)
		v438.Text = v439
		v_u_269 = false
		updateSelectedPanel()
		if v443 then
			v_u_23:Fire("Reverted " .. (v440 == v_u_3.UserId and "your" or v442 .. "\'s") .. " Slot " .. v441 .. " to revision #" .. v437.Version .. " (saved as #" .. tostring(v445) .. ")", 2.5)
			if v_u_276 and v_u_276.UserId == v440 then
				setTarget(v440, v441)
				return
			end
		else
			v_u_23:Fire("Revert Error: " .. tostring(v444))
		end
	end
end
function openPanel(p446, p447) -- name: openPanel
	-- upvalues: (copy) v_u_11, (copy) v_u_4, (copy) v_u_8, (copy) v_u_22, (copy) v_u_3, (copy) v_u_7, (ref) v_u_276, (ref) v_u_266
	if p447 then
		v_u_11.StepField.Text = tostring(p447)
	end
	v_u_4.Visible = true
	v_u_8.Visible = false
	task.spawn(function()
		-- upvalues: (ref) v_u_22
		refreshPermissions()
		setEditSession(v_u_22.GetEditSession:InvokeServer())
	end)
	task.defer(preloadVisibleRows)
	local function v448()
		-- upvalues: (ref) v_u_3, (ref) v_u_4
		require(v_u_3.PlayerGui.Scripts.SetPlatformControls)({ v_u_4.Close })
	end
	pcall(v448)
	local v449 = v_u_7.GetId:Invoke() or v_u_3.UserId
	if v_u_276 and v_u_276.UserId == v449 then
		if p446 and (v_u_276.Slots[p446] and p446 ~= v_u_266) then
			selectSlot(p446)
		else
			markGraphDirty()
		end
	else
		setTarget(v449, p446)
		return
	end
end
v_u_4.Open.Event:Connect(openPanel)
v_u_4.Close.MouseButton1Click:Connect(closePanel)
v_u_11.UserField.FocusLost:Connect(function(p450)
	-- upvalues: (copy) v_u_11, (copy) v_u_3, (ref) v_u_266
	if p450 then
		local v_u_451 = v_u_11.UserField.Text:gsub("^%s+", ""):gsub("%s+$", "")
		local v_u_452 = tonumber(v_u_451)
		if v_u_451 == "" then
			v_u_452 = v_u_3.UserId
		elseif not v_u_452 then
			pcall(function()
				-- upvalues: (ref) v_u_452, (copy) v_u_451
				v_u_452 = game.Players:GetUserIdFromNameAsync(v_u_451)
			end)
		end
		if v_u_452 and v_u_452 > 0 then
			setTarget(math.floor(v_u_452), v_u_266)
		else
			v_u_11.PlayerName.Text = "No user named \"" .. v_u_451 .. "\""
		end
	end
end)
v_u_11.StepField.FocusLost:Connect(function(p453)
	if p453 then
		loadStats()
	end
end)
v_u_11.LoadStats.MouseButton1Click:Connect(loadStats)
v_u_15.MoneyKey.MouseButton1Click:Connect(function()
	-- upvalues: (ref) v_u_50, (copy) v_u_15
	v_u_50 = not v_u_50
	v_u_15.MoneyKey.Swatch.BackgroundTransparency = v_u_50 and 0 or 0.8
	v_u_15.MoneyKey.Label.TextTransparency = v_u_50 and 0 or 0.5
	markGraphDirty()
end)
v_u_15.WorthKey.MouseButton1Click:Connect(function()
	-- upvalues: (ref) v_u_51, (copy) v_u_15
	v_u_51 = not v_u_51
	v_u_15.WorthKey.Swatch.BackgroundTransparency = v_u_51 and 0 or 0.8
	v_u_15.WorthKey.Label.TextTransparency = v_u_51 and 0 or 0.5
	markGraphDirty()
end)
v_u_15.AxisMode.MouseButton1Click:Connect(function()
	-- upvalues: (ref) v_u_52, (copy) v_u_15, (ref) v_u_53, (ref) v_u_54
	v_u_52 = v_u_52 == "Revisions" and "Time" or "Revisions"
	v_u_15.AxisMode.Text = "X: " .. v_u_52
	v_u_53 = 0
	v_u_54 = 1
	markGraphDirty()
end)
v_u_15.ResetZoom.MouseButton1Click:Connect(function()
	-- upvalues: (ref) v_u_53, (ref) v_u_54
	v_u_53 = 0
	v_u_54 = 1
	markGraphDirty()
end)
v_u_14.InputBegan:Connect(function(p454)
	-- upvalues: (ref) v_u_372
	if p454.UserInputType == Enum.UserInputType.MouseButton1 and v_u_372 then
		selectRevision(v_u_372, true)
	end
end)
v_u_2.InputChanged:Connect(function(p455)
	-- upvalues: (ref) v_u_271, (copy) v_u_14, (ref) v_u_53, (ref) v_u_54
	if p455.UserInputType == Enum.UserInputType.MouseWheel and #v_u_271 >= 2 then
		local v456, v457 = mouseInPlot()
		if v456 then
			local v458 = v457.X / v_u_14.AbsoluteSize.X
			local v459 = v_u_53 + v458 * (v_u_54 - v_u_53)
			local v460 = (v_u_54 - v_u_53) * (p455.Position.Z > 0 and 0.8 or 1.25)
			local v461 = 4 / #v_u_271
			local v462 = math.min(1, v461)
			local v463 = math.clamp(v460, v462, 1)
			local v464 = v459 - v458 * v463
			local v465 = 1 - v463
			v_u_53 = math.clamp(v464, 0, v465)
			v_u_54 = v_u_53 + v463
			markGraphDirty()
		end
	else
		return
	end
end)
v_u_19.LoadPlot.MouseButton1Click:Connect(loadOntoPlot)
v_u_19.Revert.MouseButton1Click:Connect(revertToSelected)
v_u_19.SavePlot.MouseButton1Click:Connect(function()
	-- upvalues: (copy) v_u_19
	saveEditedSlot(v_u_19.SavePlot)
end)
v_u_10.Save.MouseButton1Click:Connect(function()
	-- upvalues: (copy) v_u_10
	saveEditedSlot(v_u_10.Save)
end)
v_u_10.History.MouseButton1Click:Connect(function()
	-- upvalues: (ref) v_u_44, (copy) v_u_6, (ref) v_u_276
	if v_u_44 then
		v_u_6.IsOpen.Value = true
		openPanel(v_u_44.Slot)
		if not v_u_276 or v_u_276.UserId ~= v_u_44.UserId then
			setTarget(v_u_44.UserId, v_u_44.Slot)
		end
	end
end)
v_u_14:GetPropertyChangedSignal("AbsoluteSize"):Connect(markGraphDirty)
local v_u_466 = 0
v1.RenderStepped:Connect(function(p467)
	-- upvalues: (copy) v_u_4, (ref) v_u_275, (ref) v_u_466, (copy) v_u_20, (copy) v_u_2, (ref) v_u_268, (copy) v_u_176, (ref) v_u_274, (ref) v_u_273, (copy) v_u_185, (ref) v_u_272
	if v_u_4.Visible then
		if v_u_275 and os.clock() - v_u_466 > 0.35 then
			v_u_466 = os.clock()
			drawGraph()
		end
		updateGraphHover()
		if v_u_20.Visible then
			local v468 = v_u_2:GetMouseLocation()
			local v469 = v_u_4.AbsoluteSize
			local v470 = v_u_20.AbsoluteSize
			local v471 = v468.X + 24
			local v472 = v468.Y + 24
			if v471 + v470.X > v469.X then
				v471 = v468.X - v470.X - 24
			end
			if v472 + v470.Y > v469.Y then
				local v473 = v469.Y - v470.Y - 8
				v472 = math.max(0, v473)
			end
			v_u_20.Position = UDim2.new(0, v471, 0, v472)
			if v_u_268 and v_u_176.Parent then
				v_u_274 = v_u_274 + p467 * 0.35
				local v474 = v_u_274
				local v475 = math.cos(v474) * 0.8191520442889918
				local v476 = v_u_274
				local v477 = math.sin(v476) * 0.8191520442889918
				local v478 = Vector3.new(v475, 0.573576436351046, v477) * v_u_273
				v_u_185.CFrame = CFrame.lookAt(v_u_272 + v478, v_u_272)
			end
		end
	end
end)
setEditSession(v_u_22.GetEditSession:InvokeServer())
refreshSlotButtons()
updateSummary()