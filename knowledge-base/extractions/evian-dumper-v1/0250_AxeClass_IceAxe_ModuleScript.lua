-- Object: ReplicatedStorage.AxeClasses.AxeClass_IceAxe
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
	v3.Damage = 0.36
	v3.Range = 9.2
	v3.SwingCooldown = 0.4
	v3.SpecialTrees = {}
	v3.SpecialTrees.Frost = {}
	v3.SpecialTrees.Frost.Damage = 6
	v3.SpecialTrees.Frost.SwingCooldown = 0.31
	return v3
end
return Axe