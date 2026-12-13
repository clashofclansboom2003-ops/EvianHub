-- Object: ReplicatedStorage.Util.Tween.types.Region3
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = Region3.new
local v_u_2 = Vector3.new
return function(p3, p4, p5)
	-- upvalues: (copy) v_u_2, (copy) v_u_1
	local v6 = p3.CFrame * (-p3.Size / 2)
	local v7 = p3.CFrame * (p3.Size / 2)
	local v8 = p4.CFrame * (-p4.Size / 2)
	local v9 = p4.CFrame * (p4.Size / 2)
	local v10 = (v8 - v6) * p5 + v6
	local v11 = (v9 - v7) * p5 + v7
	return v_u_1(v_u_2(v10.x < v11.x and v10.x or v11.x, v10.y < v11.y and v10.y or v11.y, v10.z < v11.z and v10.z or v11.z), (v_u_2(v10.x > v11.x and v10.x or v11.x, v10.y > v11.y and v10.y or v11.y, v10.z > v11.z and v10.z or v11.z)))
end