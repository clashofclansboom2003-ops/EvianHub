-- Object: ReplicatedStorage.AxeClasses.AxeClass_FireAxe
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
	v3.Damage = 0.6
	v3.Range = 9
	v3.SwingCooldown = 0.55
	v3.SpecialTrees = {}
	v3.SpecialTrees.Volcano = {}
	v3.SpecialTrees.Volcano.Damage = 6.35
	v3.SpecialTrees.Volcano.SwingCooldown = 0.35
	return v3
end
return Axe