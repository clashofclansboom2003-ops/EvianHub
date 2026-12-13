-- Object: ReplicatedStorage.AxeClasses.AxeClass_EndTimesAxe
-- Class: ModuleScript
-- Decompiled by executor if supported.

SuperAxe = require(game.ReplicatedStorage.AxeClasses.AxeSuperClass)
Axe = {}
Axe.__index = Axe
local v1 = Axe
local v2 = SuperAxe
setmetatable(v1, v2)
function Axe.new(...) -- name: new
	local v_u_3 = SuperAxe.new(...)
	local v4 = Axe
	setmetatable(v_u_3, v4)
	v_u_3.Damage = 1.58
	v_u_3.Range = 9
	v_u_3.SwingCooldown = 0.4
	v_u_3.SpecialTrees = {}
	v_u_3.SpecialTrees.LoneCave = {
		["SwingCooldown"] = 0.3
	}
	local v5 = v_u_3.SpecialTrees.LoneCave
	setmetatable(v5, {
		["__index"] = function(_, p6) -- name: __index
			-- upvalues: (copy) v_u_3
			local v7 = v_u_3.TargetWood
			if v7 then
				v7 = v_u_3.TargetWood.Parent == workspace.PlayerModels
			end
			local v8 = v_u_3.TargetWood
			if v8 then
				v8 = v_u_3.TargetWood.Parent == workspace.LogModels
			end
			if p6 == "Damage" then
				return (workspace.Bridge.DownTime.GoSpooky.Value or (v7 or v8)) and 10000000 or 0
			end
		end
	})
	return v_u_3
end
return Axe