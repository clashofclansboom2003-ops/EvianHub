-- Object: Players.Rvlxzzzzz23.PlayerGui.Lighting.LocalLighting
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game.Lighting
local v_u_2 = script.Parent.Parent:WaitForChild("Scripts"):WaitForChild("CurrentRegion")
local _ = v_u_1.Spook
local v_u_3 = {
	["Outdoors"] = {
		["outdoorAmbientMax"] = Vector3.new(220, 220, 220),
		["outdoorAmbientMin"] = Vector3.new(90, 90, 180),
		["fogColorMax"] = Vector3.new(170, 170, 170),
		["fogColorMin"] = Vector3.new(90, 90, 180),
		["fogEndMax"] = 6400,
		["fogEndMin"] = 900,
		["ambient"] = Vector3.new(25, 25, 25)
	},
	["SpookOutdoors"] = {
		["outdoorAmbientMax"] = Vector3.new(220, 220, 220),
		["outdoorAmbientMin"] = Vector3.new(90, 90, 180),
		["fogColorMax"] = Vector3.new(185, 178, 149),
		["fogColorMin"] = Vector3.new(158, 139, 185),
		["fogEndMax"] = 900,
		["fogEndMin"] = 300,
		["ambient"] = Vector3.new(25, 25, 25)
	},
	["Underground"] = {
		["outdoorAmbientMax"] = Vector3.new(220, 220, 220),
		["outdoorAmbientMin"] = Vector3.new(90, 90, 180),
		["fogColorMax"] = Vector3.new(0, 0, 0),
		["fogColorMin"] = Vector3.new(0, 0, 0),
		["fogEndMax"] = 600,
		["fogEndMin"] = 600,
		["ambient"] = Vector3.new(25, 25, 25)
	},
	["UndergroundSuperDark"] = {
		["outdoorAmbientMax"] = Vector3.new(220, 220, 220),
		["outdoorAmbientMin"] = Vector3.new(90, 90, 180),
		["fogColorMax"] = Vector3.new(0, 0, 0),
		["fogColorMin"] = Vector3.new(0, 0, 0),
		["fogEndMax"] = 220,
		["fogEndMin"] = 220,
		["ambient"] = Vector3.new(0, 0, 0)
	},
	["SightShrine"] = {
		["outdoorAmbientMax"] = Vector3.new(220, 220, 220),
		["outdoorAmbientMin"] = Vector3.new(90, 90, 180),
		["fogColorMax"] = Vector3.new(30, 0, 0),
		["fogColorMin"] = Vector3.new(30, 0, 0),
		["fogEndMax"] = 1000,
		["fogEndMin"] = 1000,
		["ambient"] = Vector3.new(5, 0, 0)
	},
	["Volcano"] = {
		["outdoorAmbientMax"] = Vector3.new(220, 100, 220),
		["outdoorAmbientMin"] = Vector3.new(90, 10, 150),
		["fogColorMax"] = Vector3.new(170, 30, 30),
		["fogColorMin"] = Vector3.new(120, 10, 25),
		["fogEndMax"] = 500,
		["fogEndMin"] = 80
	}
}
local v_u_4 = v_u_3.Outdoors
local v_u_5 = nil
local v_u_6 = nil
local v_u_7 = nil
local v_u_8 = nil
local v_u_9 = {
	["Region_Underbridge"] = "UndergroundSuperDark",
	["Region_CaveMaze"] = "Underground",
	["Region_Sight"] = "SightShrine",
	["Region_Mage"] = "UndergroundSuperDark",
	["Region_Volcano"] = "Volcano"
}
for _, v10 in pairs(v_u_3) do
	v10.outdoorAmbientMax = v10.outdoorAmbientMax or v_u_3.Outdoors.outdoorAmbientMax
	v10.outdoorAmbientMin = v10.outdoorAmbientMin or v_u_3.Outdoors.outdoorAmbientMin
	v10.fogColorMax = v10.fogColorMax or v_u_3.Outdoors.fogColorMax
	v10.fogColorMin = v10.fogColorMin or v_u_3.Outdoors.fogColorMin
	v10.fogEndMax = v10.fogEndMax or v_u_3.Outdoors.fogEndMax
	v10.fogEndMin = v10.fogEndMin or v_u_3.Outdoors.fogEndMin
	v10.ambient = v10.ambient or v_u_3.Outdoors.ambient
end
function vectorToColor3(p11) -- name: vectorToColor3
	local v12 = p11 / 255
	return Color3.new(v12.X, v12.Y, v12.Z)
end
function scaleVector(p13, p14, p15) -- name: scaleVector
	return (p14 - p13) * p15 + p13
end
function advanceVector(p16, p17, p18, p19) -- name: advanceVector
	local v20 = scaleVector(p17, p18, p19)
	if p16 then
		v20 = scaleVector(p16, v20, 0.1) or v20
	end
	return v20
end
function sunChanged() -- name: sunChanged
	-- upvalues: (copy) v_u_1, (ref) v_u_5, (ref) v_u_4, (ref) v_u_6, (ref) v_u_7, (ref) v_u_8
	local v21 = (v_u_1.SunPos.Value - -0.5) / 1.05
	local v22 = math.max(v21, 0)
	local v23 = math.min(v22, 1)
	v_u_5 = advanceVector(v_u_5, v_u_4.outdoorAmbientMin, v_u_4.outdoorAmbientMax, v23)
	v_u_6 = advanceVector(v_u_6, v_u_4.fogColorMin, v_u_4.fogColorMax, v23)
	v_u_7 = advanceVector(v_u_7, v_u_4.fogEndMin, v_u_4.fogEndMax, v23)
	v_u_8 = advanceVector(v_u_8, v_u_4.ambient, v_u_4.ambient, v23)
	v_u_1.OutdoorAmbient = vectorToColor3(v_u_5)
	v_u_1.FogColor = vectorToColor3(v_u_6)
	v_u_1.FogEnd = v_u_7
	v_u_1.Ambient = vectorToColor3(v_u_8)
end
v_u_1.SunPos.Changed:connect(sunChanged)
function setLightingSettings() -- name: setLightingSettings
	-- upvalues: (copy) v_u_9, (copy) v_u_2, (ref) v_u_4, (copy) v_u_3, (copy) v_u_1
	if v_u_9[v_u_2.Value] then
		v_u_4 = v_u_3[v_u_9[v_u_2.Value]]
	elseif v_u_1.Spook.Value then
		v_u_4 = v_u_3.SpookOutdoors
	else
		v_u_4 = v_u_3.Outdoors
	end
	sunChanged()
end
v_u_1.Spook.Changed:connect(setLightingSettings)
v_u_2.Changed:connect(setLightingSettings)