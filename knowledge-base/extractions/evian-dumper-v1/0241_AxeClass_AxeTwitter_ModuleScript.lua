-- Object: ReplicatedStorage.AxeClasses.AxeClass_AxeTwitter
-- Class: ModuleScript
-- Decompiled by executor if supported.

SuperAxe = require(game.ReplicatedStorage.AxeClasses.AxeSuperClass)
Axe = {}
Axe.__index = Axe
local v1 = Axe
local v2 = SuperAxe
setmetatable(v1, v2)
function Axe.new(...) -- name: new
	local v3 = SuperAxe.new(...)
	local v4 = Axe
	setmetatable(v3, v4)
	v3.Damage = 1.65
	v3.Range = 16
	v3.SwingCooldown = 0.4
	v3.SpecialTrees = {}
	v3.SpecialTrees.Volcano = {
		["Damage"] = 2.5,
		["SwingCooldown"] = 0.4
	}
	v3.SpecialTrees.CaveCrawler = {
		["Damage"] = 3.9,
		["SwingCooldown"] = 0.4
	}
	return v3
end
return Axe