-- Object: ReplicatedStorage.AxeClasses.AxeClass_AxeSwamp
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
	v3.Damage = 0.8
	v3.Range = 9
	v3.SwingCooldown = 0.55
	v3.SpecialTrees = {}
	v3.SpecialTrees.GoldSwampy = {}
	v3.SpecialTrees.GoldSwampy.Damage = 5.35
	v3.SpecialTrees.GoldSwampy.SwingCooldown = 0.35
	v3.SpecialTrees.GreenSwampy = {}
	v3.SpecialTrees.GreenSwampy.Damage = 7
	v3.SpecialTrees.GreenSwampy.SwingCooldown = 0.46
	return v3
end
return Axe