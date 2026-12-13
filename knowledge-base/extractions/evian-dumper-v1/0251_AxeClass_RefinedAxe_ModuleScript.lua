-- Object: ReplicatedStorage.AxeClasses.AxeClass_RefinedAxe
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
	v3.Damage = 0
	v3.Range = 13
	v3.SwingCooldown = 0.6
	v3.OnProcessedWood = {}
	v3.OnProcessedWood.Damage = 12
	v3.OnProcessedWood.SwingCooldown = 0.6
	return v3
end
return Axe