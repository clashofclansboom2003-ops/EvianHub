-- Object: ReplicatedStorage.Util.Tween.types.Region3int16
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = Region3int16.new
local v_u_2 = Vector3int16.new
return function(p3, p4, p5)
	-- upvalues: (copy) v_u_2, (copy) v_u_1
	local v6 = (p4.Min - p3.Min) * p5 + p3.Min
	local v7 = (p4.Max - p3.Max) * p5 + p3.Max
	return v_u_1(v_u_2(v6.x < v7.x and v6.x or v7.x, v6.y < v7.y and v6.y or v7.y, v6.z < v7.z and v6.z or v7.z), (v_u_2(v6.x > v7.x and v6.x or v7.x, v6.y > v7.y and v6.y or v7.y, v6.z > v7.z and v6.z or v7.z)))
end