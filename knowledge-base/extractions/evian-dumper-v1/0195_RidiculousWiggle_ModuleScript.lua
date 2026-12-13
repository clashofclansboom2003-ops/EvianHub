-- Object: ReplicatedStorage.Util.Tween.styles.RidiculousWiggle
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = math.sin
return function(p2, p3, p4)
	-- upvalues: (copy) v_u_1
	return v_u_1(p2 * 3.141592653589793 * (p3 or 1)) ^ (p4 or 1)
end