-- Object: ReplicatedStorage.AxeClasses.AxeClass_GingerbreadAxe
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
	v3.Damage = 1.2
	v3.Range = 32
	v3.SwingCooldown = 0.5
	v3.SpecialTrees = {}
	v3.SpecialTrees.Koa = {}
	v3.SpecialTrees.Koa.Damage = 11
	v3.SpecialTrees.Koa.SwingCooldown = 0.4
	v3.SpecialTrees.Walnut = {}
	v3.SpecialTrees.Walnut.Damage = 8.5
	v3.SpecialTrees.Walnut.SwingCooldown = 0.4
	return v3
end
return Axe