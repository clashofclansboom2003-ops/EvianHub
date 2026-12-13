-- Object: ReplicatedStorage.AxeClasses.AxeClass_Beesaxe
-- Class: ModuleScript
-- Decompiled by executor if supported.

SuperAxe = require(game.ReplicatedStorage.AxeClasses.AxeSuperClass)
Axe = {}
Axe.__index = Axe
local v1 = Axe
local v2 = SuperAxe
setmetatable(v1, v2)
function Axe.new(p3, ...) -- name: new
	local v4 = SuperAxe.new(p3, ...)
	local v5 = Axe
	setmetatable(v4, v5)
	v4.Damage = 1.4
	v4.Range = 13
	v4.SwingCooldown = 0.5
	return v4
end
return Axe