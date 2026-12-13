-- Object: Players.Rvlxzzzzz23.PlayerGui.Blueprints.LocalBlueprints
-- Class: LocalScript
-- Decompiled by executor if supported.

task.wait(1)
local v_u_1 = game.Players.LocalPlayer
if not v_u_1.Character then
	v_u_1.CharacterAdded:wait()
end
local v_u_2 = require(v_u_1:WaitForChild("PlayerGui"):WaitForChild("Scripts"):WaitForChild("SetSelectedButton"))
local v_u_3 = v_u_1:WaitForChild("PlayerGui"):WaitForChild("Blueprints"):WaitForChild("Main")
local v_u_4 = v_u_1:WaitForChild("PlayerBlueprints")
local v_u_5 = v_u_1.PlayerGui:WaitForChild("StructureDraggingGUI"):WaitForChild("DragItem")
local v_u_6 = game.ReplicatedStorage.PlaceStructure.ClientPlacedBlueprint
local v_u_7 = v_u_4:WaitForChild("BlueprintTool"):clone()
v_u_7.Parent = nil
if v_u_1:WaitForChild("SuperBlueprint").Value then
	v_u_7.TextureId = "http://www.roblox.com/asset/?id=4578601546"
end
local v_u_8 = false
local v_u_9 = v_u_3:WaitForChild("CategoryScroll"):WaitForChild("Items"):WaitForChild("Sample")
local v_u_10 = v_u_3:WaitForChild("BlueprintScroll"):WaitForChild("Items"):WaitForChild("Sample")
v_u_9.Visible = false
v_u_10.Visible = false
local v_u_11 = {}
local v_u_12 = {}
local v_u_13 = -1
local v_u_14 = game.Players.LocalPlayer.PlayerGui:WaitForChild("ClientSounds"):WaitForChild("Bump")
local v_u_15 = game.Players.LocalPlayer.PlayerGui:WaitForChild("ClientSounds"):WaitForChild("LowBump")
local v_u_16 = game.ReplicatedStorage.Notices.ClientNoticeIsOpen
local v_u_17 = v_u_1.PlayerGui.IsPlacingStructure
local v_u_18 = v_u_1.PlayerGui.ClientInfoIsOpen
local v_u_19 = {
	"Walls",
	"Floors",
	"Doors",
	"Wedges",
	"Furniture",
	"Other"
}
local v_u_20 = {
	["Doors"] = { "Door1" },
	["Floors"] = {
		"Floor1Large",
		"Floor1",
		"Floor1Small",
		"Floor1Tiny",
		"Floor2Large",
		"Floor2",
		"Floor2Small",
		"Floor2Tiny"
	},
	["Furniture"] = {
		"Chair1",
		"Table1",
		"Table2",
		"Cabinet1Thin",
		"Cabinet1",
		"Cabinet1CornerTight",
		"Cabinet1CornerWide",
		"CounterTop1Thin",
		"CounterTop1",
		"CounterTop1Sink"
	},
	["Walls"] = {
		"Wall2Short",
		"Wall2ShortThin",
		"Wall2",
		"Wall2Thin",
		"Wall2Tall",
		"Wall2TallThin",
		"Wall2ShortCorner",
		"Wall2Corner",
		"Wall2TallCorner",
		"Wall1Short",
		"Wall1ShortThin",
		"Wall1",
		"Wall1Thin",
		"Wall1Tall",
		"Wall1TallThin",
		"Wall1ShortCorner",
		"Wall1Corner",
		"Wall1TallCorner",
		"Wall3",
		"Wall3Thin",
		"Wall3Tall",
		"Wall3TallThin",
		"Wall3Corner",
		"Wall3TallCorner"
	},
	["Wedges"] = {
		"Wedge1",
		"Wedge1_Thin",
		"Wedge1Corner",
		"Wedge2",
		"Wedge2_Thin",
		"Wedge2Corner",
		"Wedge3",
		"Wedge3_Thin",
		"Wedge3Corner",
		"Wedge4",
		"Wedge4_Thin",
		"Wedge4Corner",
		"Wedge5",
		"Wedge5_Thin",
		"Wedge5Corner",
		"Wedge6",
		"Wedge6_Thin",
		"Wedge6Corner",
		"Wedge7",
		"Wedge7_Thin",
		"Wedge7Corner",
		"Wedge8",
		"Wedge8_Thin",
		"Wedge8Corner",
		"Wedge9",
		"Wedge9_Thin",
		"Wedge9Corner",
		"Wedge10",
		"Wedge10_Thin",
		"Wedge10Corner"
	},
	["Other"] = {
		"Post",
		"Ladder1",
		"Stair1",
		"Stair2"
	}
}
function getOrderedList(p21) -- name: getOrderedList
	-- upvalues: (copy) v_u_4, (copy) v_u_20
	local v22 = {}
	local v23 = {}
	for _, v24 in pairs(v_u_4.Blueprints:GetChildren()) do
		local v25 = v24.Name
		if v24.ItemCategory.Value ~= p21 then
			continue
		end
		table.insert(v22, {
			["blueprint"] = v24,
			["name"] = v25
		})
	end
	for _, v26 in pairs(v_u_20[p21]) do
		for v27, v28 in pairs(v22) do
			if v28.name ~= v26 then
				continue
			end
			local v29 = v28.blueprint
			table.insert(v23, v29)
			table.remove(v22, v27)
		end
	end
	for _, v30 in pairs(v22) do
		local v31 = v30.blueprint
		table.insert(v23, v31)
	end
	return v23
end
function populateCategoryList() -- name: populateCategoryList
	-- upvalues: (copy) v_u_4, (ref) v_u_11, (copy) v_u_19, (copy) v_u_9, (copy) v_u_3, (copy) v_u_14, (copy) v_u_2, (ref) v_u_13
	local v32 = {}
	local v33 = nil
	for _, v34 in pairs(v_u_4.Blueprints:GetChildren()) do
		v32[v34.ItemCategory.Value] = true
	end
	for _, v35 in pairs(v_u_11) do
		v35:Destroy()
	end
	v_u_11 = {}
	for _, v36 in pairs(v_u_19) do
		if not v32[v36] then
			continue
		end
		local v37 = v_u_4.Categories[v36]
		local v38 = v_u_9:clone()
		v38.Visible = true
		v38.ItemName.Text = v37.ItemName.Value
		v38.ItemImage.Image = v37.ItemImage.Value
		v38.Position = UDim2.new(0, 0, 0, v38.Size.Y.Offset * 1.138 * #v_u_11)
		v38.Parent = v_u_3.CategoryScroll.Items
		local v39 = v_u_11
		table.insert(v39, v38)
		local v_u_40 = #v_u_11
		v38.MouseButton1Click:connect(function()
			-- upvalues: (ref) v_u_14, (ref) v_u_2, (copy) v_u_40
			v_u_14:play()
			v_u_2(populateBlueprintList(v_u_40))
		end)
		if v_u_40 == v_u_13 or v_u_13 == -1 and v_u_40 == 1 then
			populateBlueprintList(v_u_40)
		end
		v33 = v33 or v38
	end
	local v41 = v_u_3.CategoryScroll
	local v42 = UDim2.new
	local v43 = v_u_3.CategoryScroll.AbsoluteSize.Y + 1
	local v44 = v_u_9.Size.Y.Offset * 1.138 * #v_u_11
	v41.CanvasSize = v42(0, 0, 0, (math.max(v43, v44)))
	return v33
end
local v_u_45 = {}
function populateBlueprintList(p46) -- name: populateBlueprintList
	-- upvalues: (ref) v_u_13, (ref) v_u_11, (ref) v_u_12, (copy) v_u_10, (copy) v_u_3, (copy) v_u_2, (copy) v_u_7, (copy) v_u_1, (copy) v_u_45, (copy) v_u_5, (ref) v_u_8, (copy) v_u_6
	local v47 = nil
	v_u_13 = p46
	for _, v48 in pairs(v_u_11) do
		toggleButtonSelected(v48, false)
	end
	toggleButtonSelected(v_u_11[p46], true)
	for _, v49 in pairs(v_u_12) do
		v49:Destroy()
	end
	v_u_12 = {}
	local v50 = {}
	local v51 = 0
	for _, v52 in pairs(game.ReplicatedStorage.ClientItemInfo:GetChildren()) do
		local v53 = v52:FindFirstChild("OtherInfo")
		if v53 then
			v53 = v52.OtherInfo:FindFirstChild("SwapVariants")
		end
		if not v53 then
			continue
		end
		for v54 in string.gmatch(v53.Value, "[^,]+") do
			if v54 == v52.Name then
				continue
			end
			v50[v54] = true
		end
	end
	for v55, v56 in pairs(getOrderedList(v_u_11[p46].ItemName.Text)) do
		local v_u_57 = v56.Name
		local v_u_58 = game.ReplicatedStorage.ClientItemInfo:FindFirstChild(v_u_57)
		if not v_u_58 or v50[v_u_57] then
			continue
		end
		v51 = v51 + 1
		local v59 = v_u_10:clone()
		v59.Visible = true
		v59.ItemName.Text = v_u_58.ItemName.Value
		v59.ItemImage.Image = v_u_58.ItemImage.Value
		local v60 = (v51 - 1) % 5 + 1
		local v61 = v51 / 5
		local v62 = math.ceil(v61)
		v59.Position = UDim2.new(0, 1.17 * v59.Size.X.Offset * (v60 - 1), 0, v59.Size.Y.Offset * 1.138 * (v62 - 1))
		v59.Parent = v_u_3.BlueprintScroll.Items
		v_u_12[v55] = v59
		local function v_u_73() -- name: placeBlueprint
			-- upvalues: (ref) v_u_2, (ref) v_u_7, (ref) v_u_1, (copy) v_u_58, (ref) v_u_45, (copy) v_u_57, (ref) v_u_5, (ref) v_u_8, (ref) v_u_6, (copy) v_u_73
			v_u_2(nil)
			v_u_7.Parent = v_u_1.Backpack
			local v63 = nil
			local v64 = nil
			local v65 = v_u_58:FindFirstChild("OtherInfo")
			if v65 then
				v65 = v_u_58.OtherInfo:FindFirstChild("SwapVariants")
			end
			if v65 then
				v63 = {}
				v64 = {}
				for v66 in string.gmatch(v65.Value, "[^,]+") do
					local v67 = game.ReplicatedStorage.ClientItemInfo:FindFirstChild(v66)
					if not v67 then
						continue
					end
					table.insert(v63, v66)
					local v68 = v67.Model
					table.insert(v64, v68:clone())
				end
			end
			local v69 = v64 and v64[v_u_45[v_u_57] or 1] and (v_u_45[v_u_57] or 1) or 1
			local v70, v71, v72 = v_u_5:Invoke(v64 and v64[v69] or (v_u_58:FindFirstChild("PlacingModel") and v_u_58.PlacingModel:clone() or v_u_58.Model:clone()), _, function()
				-- upvalues: (ref) v_u_8
				return not v_u_8
			end, true, v64, v69)
			if v70 then
				if v72 then
					v_u_45[v_u_57] = v72
				end
				v_u_6:FireServer(v72 and v63[v72] or v_u_57, v70, v71)
				v_u_73()
			end
		end
		v59.MouseButton1Click:connect(v_u_73)
		v47 = v47 or v59
	end
	local v74 = v_u_3.BlueprintScroll
	local v75 = UDim2.new
	local v76 = v_u_3.BlueprintScroll.AbsoluteSize.Y + 1
	local v77 = v_u_10.Size.Y.Offset * 1.138
	local v78 = v51 / 5
	local v79 = v77 * math.ceil(v78)
	v74.CanvasSize = v75(0, 0, 0, (math.max(v76, v79)))
	return v47
end
function toggleButtonSelected(p80, p81) -- name: toggleButtonSelected
	-- upvalues: (copy) v_u_1, (copy) v_u_9
	if p81 then
		if v_u_1.SuperBlueprint.Value then
			p80.BackgroundColor3 = Color3.new(0.6666666666666666, 0.6274509803921569, 0.19607843137254902)
		else
			p80.BackgroundColor3 = Color3.new(0.5490196078431373, 0.5647058823529412, 0.615686274509804)
		end
	else
		p80.BackgroundColor3 = v_u_9.BackgroundColor3
		return
	end
end
local v_u_82 = false
game:GetService("UserInputService")
v_u_7.Equipped:connect(function()
	-- upvalues: (copy) v_u_16, (copy) v_u_17, (copy) v_u_18, (copy) v_u_15, (copy) v_u_3, (ref) v_u_8, (copy) v_u_1, (copy) v_u_7, (copy) v_u_10, (copy) v_u_9, (copy) v_u_2, (ref) v_u_82
	if v_u_16.Value or (v_u_17.Value or v_u_18.Value) then
		task.wait()
		forceUnequip()
	else
		v_u_15:play()
		v_u_3.Visible = true
		v_u_8 = true
		if v_u_1.SuperBlueprint.Value then
			v_u_7.TextureId = "http://www.roblox.com/asset/?id=4578601546"
			v_u_7.Handle.Mesh.TextureId = "http://www.roblox.com/asset/?id=4578601441"
			v_u_3.TextLabel.TextColor3 = Color3.fromRGB(255, 250, 99)
			local v83 = { v_u_3, v_u_3.BlueprintScroll, v_u_3.CategoryScroll }
			local v84 = Color3.fromRGB(188, 168, 66)
			for _, v85 in pairs(v83) do
				v85.BackgroundColor3 = v84
			end
			local v86 = { v_u_10, v_u_9 }
			local v87 = Color3.fromRGB(201, 204, 170)
			for _, v88 in pairs(v86) do
				v88.BackgroundColor3 = v87
			end
		else
			v_u_7.TextureId = "http://www.roblox.com/asset/?id=18715856"
			v_u_7.Handle.Mesh.TextureId = "http://www.roblox.com/asset/?id=18715636"
			v_u_3.TextLabel.TextColor3 = Color3.fromRGB(221, 222, 255)
			local v89 = { v_u_3, v_u_3.BlueprintScroll, v_u_3.CategoryScroll }
			local v90 = Color3.fromRGB(45, 65, 109)
			for _, v91 in pairs(v89) do
				v91.BackgroundColor3 = v90
			end
			local v92 = { v_u_10, v_u_9 }
			local v93 = Color3.fromRGB(181, 186, 204)
			for _, v94 in pairs(v92) do
				v94.BackgroundColor3 = v93
			end
		end
		v_u_2(populateCategoryList())
		if not v_u_82 then
			task.wait(0.6)
			game.ReplicatedStorage.Notices.ShowUserInstruction:Fire("OpenedBlueprints")
			v_u_82 = true
		end
	end
end)
function unequipped() -- name: unequipped
	-- upvalues: (copy) v_u_15, (copy) v_u_3, (ref) v_u_8, (copy) v_u_2
	v_u_15:play()
	v_u_3.Visible = false
	v_u_8 = false
	v_u_2(nil)
end
v_u_7.Unequipped:connect(unequipped)
function forceUnequip() -- name: forceUnequip
	-- upvalues: (copy) v_u_7, (copy) v_u_1
	v_u_7.Parent = v_u_1.Backpack
	unequipped()
end
local function v95() -- name: giveTool
	-- upvalues: (copy) v_u_4, (copy) v_u_7, (copy) v_u_1
	if #v_u_4.Blueprints:GetChildren() >= 1 then
		v_u_7.Parent = v_u_1.Backpack
		task.wait(1)
		if v_u_1.SuperBlueprint.Value then
			v_u_7.TextureId = "http://www.roblox.com/asset/?id=4578601546"
			return
		end
		v_u_7.TextureId = "http://www.roblox.com/asset/?id=18715856"
	end
end
if #v_u_4.Blueprints:GetChildren() >= 1 then
	v_u_7.Parent = v_u_1.Backpack
	task.wait(1)
	if v_u_1.SuperBlueprint.Value then
		v_u_7.TextureId = "http://www.roblox.com/asset/?id=4578601546"
	else
		v_u_7.TextureId = "http://www.roblox.com/asset/?id=18715856"
	end
end
v_u_1.CharacterAdded:connect(v95)
v_u_1.SuperBlueprint.Changed:connect(function()
	-- upvalues: (copy) v_u_1, (copy) v_u_7
	if v_u_1.SuperBlueprint.Value then
		v_u_7.TextureId = "http://www.roblox.com/asset/?id=4578601546"
	else
		v_u_7.TextureId = "http://www.roblox.com/asset/?id=18715856"
	end
end)
v_u_4.Blueprints.ChildAdded:connect(function()
	-- upvalues: (copy) v_u_7, (copy) v_u_1
	if v_u_7.Parent then
		game.ReplicatedStorage.Notices.SendUserNotice:Fire("Blueprint added to blueprint collection.")
	else
		v_u_7.Parent = v_u_1.Backpack
		task.wait(0.6)
		game.ReplicatedStorage.Notices.ShowUserInstruction:Fire("FirstBlueprint")
	end
end)
v_u_4.Blueprints.ChildRemoved:connect(function()
	-- upvalues: (copy) v_u_4, (copy) v_u_7
	if #v_u_4.Blueprints:GetChildren() <= 0 and v_u_7.Parent then
		v_u_7.Parent = nil
	end
end)
v_u_16.Changed:connect(function()
	-- upvalues: (copy) v_u_16, (ref) v_u_8
	if v_u_16.Value and v_u_8 then
		forceUnequip()
	end
end)
v_u_17.Changed:connect(function()
	-- upvalues: (copy) v_u_17, (ref) v_u_8
	if v_u_17.Value and v_u_8 then
		forceUnequip()
	end
end)
v_u_18.Changed:connect(function()
	-- upvalues: (copy) v_u_18, (ref) v_u_8
	if v_u_18.Value and v_u_8 then
		forceUnequip()
	end
end)
input = require(script.Parent.Parent:WaitForChild("Scripts"):WaitForChild("UserInput"))