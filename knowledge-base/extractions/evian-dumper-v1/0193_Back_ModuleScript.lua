-- Object: ReplicatedStorage.Util.Tween.styles.Back
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = math.sin
local v_u_2 = math.cos
return function(p3, p4)
	-- upvalues: (copy) v_u_1, (copy) v_u_2
	return v_u_1(p3 * 3.141592653589793 / 2) + v_u_1(p3 * 3.141592653589793) * (v_u_2(p3 * 3.141592653589793) + 1) / 2 * (p4 or 1)
end