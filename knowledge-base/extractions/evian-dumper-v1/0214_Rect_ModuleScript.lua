-- Object: ReplicatedStorage.Util.Tween.types.Rect
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = Rect.new
return function(p2, p3, p4)
	-- upvalues: (copy) v_u_1
	local v5 = (p3.Min - p2.Min) * p4 + p2.Min
	local v6 = (p3.Max - p2.Max) * p4 + p2.Max
	return v_u_1(v5.x, v5.y, v6.x, v6.y)
end