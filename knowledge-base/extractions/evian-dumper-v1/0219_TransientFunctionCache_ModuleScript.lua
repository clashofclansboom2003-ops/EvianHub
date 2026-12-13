-- Object: ReplicatedStorage.Util.TransientFunctionCache
-- Class: ModuleScript
-- Decompiled by executor if supported.

return {
	["New"] = function(_, p1, p2, p_u_3) -- name: New
		local v_u_4
		if p_u_3 then
			v_u_4 = p_u_3.DoNotCacheNilResult
		else
			v_u_4 = p_u_3
		end
		local v_u_5
		if p_u_3 then
			v_u_5 = p_u_3.ReturnOldResultInsteadOfYielding
		else
			v_u_5 = p_u_3
		end
		if p_u_3 then
			p_u_3 = p_u_3.IgnoreParameter
		end
		local v_u_6 = {
			["Lifetime"] = p2 or 1,
			["Callback"] = p1
		}
		local v_u_7 = {}
		local v_u_8 = {}
		function v_u_6.Get(_, ...) -- name: Get
			-- upvalues: (copy) p_u_3, (copy) v_u_8, (copy) v_u_7, (copy) v_u_6, (copy) v_u_4, (copy) v_u_5
			local v_u_9 = os.clock()
			local v_u_10 = { ... }
			local v_u_11
			if #v_u_10 == 0 or p_u_3 then
				v_u_11 = "_"
			else
				v_u_11 = ""
				for _, v12 in pairs(v_u_10) do
					if typeof(v12) == "table" then
						v_u_11 = v_u_11 .. table.concat(v12) .. "_"
					else
						v_u_11 = v_u_11 .. tostring(v12) .. "_"
					end
				end
			end
			if v_u_8[v_u_11] then
				while v_u_8[v_u_11] do
					task.wait()
				end
			elseif not v_u_7[v_u_11] or v_u_9 - v_u_7[v_u_11].Time >= v_u_6.Lifetime then
				v_u_8[v_u_11] = true
				local function v16() -- name: getResult
					-- upvalues: (copy) v_u_9, (ref) v_u_6, (copy) v_u_10, (ref) v_u_8, (ref) v_u_11, (ref) v_u_4, (ref) v_u_7
					local v13 = {
						["Time"] = v_u_9
					}
					local v14 = {}
					local v15 = v_u_10
					__set_list(v14, 1, {v_u_6.Callback(unpack(v15))})
					v13.Result = v14
					v_u_8[v_u_11] = false
					if v13.Result[1] or not v_u_4 then
						v_u_7[v_u_11] = v13
					else
						warn("Caching nil result")
					end
				end
				if v_u_5 and v_u_7[v_u_11] then
					task.spawn(v16)
				else
					v16()
				end
			end
			if v_u_7[v_u_11] then
				local v17 = v_u_7[v_u_11].Result
				return unpack(v17)
			end
		end
		return v_u_6
	end
}