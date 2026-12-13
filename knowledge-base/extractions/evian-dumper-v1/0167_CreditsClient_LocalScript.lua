-- Object: Players.Rvlxzzzzz23.PlayerGui.CreditsGUI.CreditsClient
-- Class: LocalScript
-- Decompiled by executor if supported.

game:GetService("RunService")
game:GetService("UserInputService")
local v_u_1 = game:GetService("TextService")
local v_u_2 = game.Players.LocalPlayer
local v_u_3 = require(v_u_2:WaitForChild("PlayerGui"):WaitForChild("Scripts"):WaitForChild("SetSelectedButton"))
local v_u_4 = require(game.ReplicatedStorage:WaitForChild("LocalizationUtil"))
local v_u_5 = script.Parent.Parent:WaitForChild("MenuGUI"):WaitForChild("Menu")
local v_u_6 = v_u_5:WaitForChild("Main"):WaitForChild("MenuItems"):WaitForChild("Credits")
local v_u_7 = script.Parent.Credits
local v_u_8 = game.ReplicatedStorage.Notices.ClientNoticeIsOpen
local v_u_9 = require(script.Parent.Parent:WaitForChild("BumpButton"))
local v_u_10 = script.Parent.IsOpen
local v_u_11 = require(game.ReplicatedStorage.Credits)
local v_u_12 = v_u_7.Main.List
local v_u_13 = v_u_12.Item
v_u_13.Parent = nil
local v_u_14 = {}
local v_u_15 = 1
local v_u_16 = {}
local v_u_17 = 0
function populateCredits() -- name: populateCredits
	-- upvalues: (copy) v_u_11, (copy) v_u_14
	local v18 = {}
	for _, v19 in pairs(v_u_11) do
		local v20 = v19.heading
		if addPageItem(v20) then
			table.insert(v18, {
				["text"] = nil,
				["type"] = "Heading",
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
					["type"] = "Heading",
					["text"] = v20
				}
			}
		end
		for _, v22 in pairs(v19.credits) do
			local v23 = " " .. v22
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
function clearPage() -- name: clearPage
	-- upvalues: (ref) v_u_16, (ref) v_u_17
	for _, v26 in pairs(v_u_16) do
		v26:Destroy()
	end
	v_u_16 = {}
	v_u_17 = 0
end
function fitText(p27, p28) -- name: fitText
	-- upvalues: (copy) v_u_1
	local v29 = p27.TextSize
	local v30 = p27.Font
	local v31 = p27.AbsoluteSize
	local v32 = Vector2.new(100000, 100000)
	p27.Text = ""
	local v33 = 1
	local v34 = true
	local v35 = 0
	local v36 = ""
	while true do
		if v33 >= string.len(p28) then
			p27.Text = v36
			local v37 = v_u_1:GetTextSize(v36, v29, v30, v32).Y / v29
			local v38 = math.ceil(v37) * v29
			p27.Size = p27.Size + UDim2.new(0, 0, 0, v38)
			return v38
		end
		local v39 = string.find
		local v40 = string.sub(p28, v33, v39(p28, " ", v33))
		if v34 then
			v35 = v35 + 1
			v34 = false
			for v41 = 1, string.len(v40) do
				local v42 = v36 .. string.sub(v40, v41, v41)
				v33 = v33 + 1
				if v_u_1:GetTextSize(v42, v29, v30, v32).X >= v31.X then
					v33 = v33 - 1
					v34 = true
					break
				end
				v36 = v42
			end
		else
			local v43 = v36 .. v40
			if v_u_1:GetTextSize(v43, v29, v30, v32).X >= v31.X then
				v34 = true
			else
				v33 = v33 + string.len(v40)
				v36 = v43
			end
		end
		if not v34 then
			continue
		end
		v36 = v36 .. "\n"
	end
end
function addPageItem(p44) -- name: addPageItem
	-- upvalues: (copy) v_u_4, (copy) v_u_13, (copy) v_u_12, (ref) v_u_17, (ref) v_u_16
	local v45 = v_u_4:Translate(p44)
	local v46 = v_u_13:Clone()
	v46.Parent = v_u_12
	v46.Text = v45
	v46.Position = UDim2.new(0, 0, 0, v_u_17)
	v_u_17 = v_u_17 + fitText(v46, v45)
	local v47 = v_u_16
	table.insert(v47, v46)
	return v_u_17 < v_u_12.AbsoluteSize.Y and true or #v_u_16 == 0, v46
end
function displayPage() -- name: displayPage
	-- upvalues: (copy) v_u_14, (ref) v_u_15, (copy) v_u_7
	clearPage()
	for _, v48 in pairs(v_u_14[v_u_15]) do
		local _, v49 = addPageItem(v48.text)
		if v48.type ~= "Heading" then
			continue
		end
		v49.Font = Enum.Font.ArialBold
	end
	v_u_7.Main.PageCount.Text = v_u_15 .. " / " .. #v_u_14
end
v_u_7.Main.NextPage.MouseButton1Click:connect(function()
	-- upvalues: (ref) v_u_15, (copy) v_u_14
	local v50 = v_u_15 + 1
	local v51 = #v_u_14
	v_u_15 = math.min(v50, v51)
	displayPage()
end)
v_u_7.Main.PreviousPage.MouseButton1Click:connect(function()
	-- upvalues: (ref) v_u_15
	local v52 = v_u_15 - 1
	v_u_15 = math.max(v52, 1)
	displayPage()
end)
populateCredits()
function exitAll() -- name: exitAll
	-- upvalues: (copy) v_u_8, (copy) v_u_7, (copy) v_u_3, (copy) v_u_10
	v_u_8.Value = false
	v_u_7.Visible = false
	v_u_3(nil)
	v_u_10.Value = false
end
function back() -- name: back
	-- upvalues: (copy) v_u_7, (copy) v_u_9
	if v_u_7.Visible then
		if v_u_9.Bump(v_u_7.Quit) then
			exitAll()
		end
	else
		return
	end
end
function openWindow() -- name: openWindow
	-- upvalues: (copy) v_u_9, (copy) v_u_6, (copy) v_u_5, (copy) v_u_7, (copy) v_u_3, (copy) v_u_10
	if v_u_9.Bump(v_u_6) then
		setPlatformControls()
		v_u_5.Visible = false
		v_u_7.Visible = true
		v_u_3(v_u_7.Main.NextPage)
		displayPage()
		v_u_10.Value = true
	end
end
function setPlatformControls() -- name: setPlatformControls
	-- upvalues: (copy) v_u_2, (copy) v_u_7
	require(v_u_2.PlayerGui.Scripts.SetPlatformControls)({ v_u_7.Quit })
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