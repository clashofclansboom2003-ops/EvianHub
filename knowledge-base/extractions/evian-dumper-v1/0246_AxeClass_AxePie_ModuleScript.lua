-- Object: ReplicatedStorage.AxeClasses.AxeClass_AxePie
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
	v3.Damage = 0.95
	v3.Range = 15.5
	v3.SwingCooldown = 0.3
	v3.SpecialTrees = {}
	v3.SpecialTrees.Cherry = {}
	v3.SpecialTrees.Cherry.Damage = 1.9
	v3.SpecialTrees.Cherry.SwingCooldown = 0.25
	return v3
end
return Axe