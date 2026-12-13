-- Object: Players.Rvlxzzzzz23.PlayerGui.ChangelogGUI.ChangelogClient
-- Class: LocalScript
-- Decompiled by executor if supported.

game:GetService("RunService")
local v_u_1 = game:GetService("TextService")
game:GetService("UserInputService")
local v_u_2 = game.Players.LocalPlayer
local v_u_3 = require(v_u_2:WaitForChild("PlayerGui"):WaitForChild("Scripts"):WaitForChild("SetSelectedButton"))
require(game.ReplicatedStorage:WaitForChild("LocalizationUtil"))
local v_u_4 = script.Parent.Parent:WaitForChild("MenuGUI"):WaitForChild("Menu")
local v_u_5 = v_u_4:WaitForChild("Main"):WaitForChild("MenuItems"):WaitForChild("Changelog")
local v_u_6 = script.Parent.Changelog
local v_u_7 = game.ReplicatedStorage.Notices.ClientNoticeIsOpen
local v_u_8 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_9 = require(game.ReplicatedStorage:WaitForChild("LocalizationUtil"))
local v_u_10 = script.Parent.IsOpen
local v_u_11 = require(game.ReplicatedStorage.Changelog)
local v_u_12 = v_u_6.Main.List
local v_u_13 = v_u_12.Item
v_u_13.Parent = nil
local v_u_14 = {}
local v_u_15 = 1
local v_u_16 = {}
local v_u_17 = 0
function populateChangelog() -- name: populateChangelog
	-- upvalues: (copy) v_u_11, (copy) v_u_14
	local v18 = {}
	for _, v19 in pairs(v_u_11) do
		local v20 = getDate(v19.date)
		if addPageItem(v20) then
			table.insert(v18, {
				["text"] = nil,
				["type"] = "Date",
				["text"] = v20
			})
		else
			local v21 = v_u_14
			table.insert(v21, v18)
			clearPage()
			addPageItem(v20)
			v18 = {
				{
					["text"] = nil,
					["type"] = "Date",
					["text"] = v20
				}
			}
		end
		for _, v22 in pairs(v19.logs) do
			local v23 = ">" .. v22
			if addPageItem(v23) then
				table.insert(v18, {
					["text"] = nil,
					["type"] = "Item",
					["text"] = v23
				})
			else
				local v24 = v_u_14
				table.insert(v24, v18)
				clearPage()
				addPageItem(v23)
				v18 = {
					{
						["text"] = nil,
						["type"] = "Item",
						["text"] = v23
					}
				}
			end
		end
	end
	if #v18 > 0 then
		local v25 = v_u_14
		table.insert(v25, v18)
	end
end
function getDate(p26) -- name: getDate
	-- upvalues: (copy) v_u_9
	local v27
	if p26.month == 1 then
		v27 = "January"
	elseif p26.month == 2 then
		v27 = "February"
	elseif p26.month == 3 then
		v27 = "March"
	elseif p26.month == 4 then
		v27 = "April"
	elseif p26.month == 5 then
		v27 = "May"
	elseif p26.month == 6 then
		v27 = "June"
	elseif p26.month == 7 then
		v27 = "July"
	elseif p26.month == 8 then
		v27 = "August"
	elseif p26.month == 9 then
		v27 = "September"
	elseif p26.month == 10 then
		v27 = "October"
	elseif p26.month == 11 then
		v27 = "November"
	elseif p26.month == 12 then
		v27 = "December"
	else
		local v28 = p26.month
		v27 = tostring(v28)
	end
	return p26.day .. " " .. v_u_9:Translate(v27) .. ", " .. p26.year
end
function clearPage() -- name: clearPage
	-- upvalues: (ref) v_u_16, (ref) v_u_17
	for _, v29 in pairs(v_u_16) do
		v29:Destroy()
	end
	v_u_16 = {}
	v_u_17 = 0
end
function fitText(p30, p31) -- name: fitText
	-- upvalues: (copy) v_u_1
	local v32 = p30.TextSize
	local v33 = p30.Font
	local v34 = p30.AbsoluteSize
	local v35 = Vector2.new(100000, 100000)
	p30.Text = ""
	local v36 = 1
	local v37 = true
	local v38 = 0
	local v39 = ""
	while true do
		if v36 >= string.len(p31) then
			p30.Text = v39
			local v40 = v_u_1:GetTextSize(v39, v32, v33, v35).Y / v32
			local v41 = math.ceil(v40) * v32
			p30.Size = p30.Size + UDim2.new(0, 0, 0, v41)
			return v41
		end
		local v42 = string.find
		local v43 = string.sub(p31, v36, v42(p31, " ", v36))
		if v37 then
			v38 = v38 + 1
			v37 = false
			for v44 = 1, string.len(v43) do
				local v45 = v39 .. string.sub(v43, v44, v44)
				v36 = v36 + 1
				if v_u_1:GetTextSize(v45, v32, v33, v35).X >= v34.X then
					v36 = v36 - 1
					v37 = true
					break
				end
				v39 = v45
			end
		else
			local v46 = v39 .. v43
			if v_u_1:GetTextSize(v46, v32, v33, v35).X >= v34.X then
				v37 = true
			else
				v36 = v36 + string.len(v43)
				v39 = v46
			end
		end
		if not v37 then
			continue
		end
		v39 = v39 .. "\n"
	end
end
function addPageItem(p47) -- name: addPageItem
	-- upvalues: (copy) v_u_9, (copy) v_u_13, (copy) v_u_12, (ref) v_u_17, (ref) v_u_16
	local v48 = v_u_9:Translate(p47)
	local v49 = v_u_13:Clone()
	v49.Parent = v_u_12
	v49.Text = v48
	v49.Position = UDim2.new(0, 0, 0, v_u_17)
	v_u_17 = v_u_17 + fitText(v49, v48)
	local v50 = v_u_16
	table.insert(v50, v49)
	return v_u_17 < v_u_12.AbsoluteSize.Y and true or #v_u_16 == 0, v49
end
function displayPage() -- name: displayPage
	-- upvalues: (copy) v_u_14, (ref) v_u_15, (copy) v_u_6
	clearPage()
	for _, v51 in pairs(v_u_14[v_u_15]) do
		local _, v52 = addPageItem(v51.text)
		if v51.type ~= "Date" then
			continue
		end
		v52.Font = Enum.Font.ArialBold
	end
	v_u_6.Main.PageCount.Text = v_u_15 .. " / " .. #v_u_14
end
v_u_6.Main.NextPage.MouseButton1Click:connect(function()
	-- upvalues: (ref) v_u_15, (copy) v_u_14
	local v53 = v_u_15 + 1
	local v54 = #v_u_14
	v_u_15 = math.min(v53, v54)
	displayPage()
end)
v_u_6.Main.PreviousPage.MouseButton1Click:connect(function()
	-- upvalues: (ref) v_u_15
	local v55 = v_u_15 - 1
	v_u_15 = math.max(v55, 1)
	displayPage()
end)
populateChangelog()
function exitAll() -- name: exitAll
	-- upvalues: (copy) v_u_7, (copy) v_u_6, (copy) v_u_3, (copy) v_u_10
	v_u_7.Value = false
	v_u_6.Visible = false
	v_u_3(nil)
	v_u_10.Value = false
end
function back() -- name: back
	-- upvalues: (copy) v_u_6, (copy) v_u_8
	if v_u_6.Visible then
		if v_u_8.Bump(v_u_6.Quit) then
			exitAll()
		end
	else
		return
	end
end
function openWindow() -- name: openWindow
	-- upvalues: (copy) v_u_8, (copy) v_u_5, (copy) v_u_4, (copy) v_u_6, (copy) v_u_3, (copy) v_u_10
	if v_u_8.Bump(v_u_5) then
		setPlatformControls()
		v_u_4.Visible = false
		v_u_6.Visible = true
		v_u_3(v_u_6.Main.NextPage)
		displayPage()
		v_u_10.Value = true
	end
end
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_2, (copy) v_u_6
	require(v_u_2.PlayerGui.Scripts.SetPlatformControls)({ v_u_6.Quit })
end
task.wait(1)
input = require(script.Parent.Parent:WaitForChild("Scripts"):WaitForChild("UserInput"))
input.InteractAbort(back)
v_u_5.MouseButton1Click:connect(function()
	openWindow()
end)
v_u_6.Quit.MouseButton1Click:connect(function()
	back()
end)