-- Object: ReplicatedStorage.Util.Tween.styles.RevBack
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = math.sin
local v_u_2 = math.cos
return function(p3, p4)
	-- upvalues: (copy) v_u_1, (copy) v_u_2
	local v5 = 1 - p3
	return 1 - (v_u_1(v5 * 3.141592653589793 / 2) + v_u_1(v5 * 3.141592653589793) * (v_u_2(v5 * 3.141592653589793) + 1) / 2 * (p4 or 1))
end