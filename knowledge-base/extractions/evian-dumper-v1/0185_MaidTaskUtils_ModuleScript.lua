-- Object: ReplicatedStorage.Util.MaidTaskUtils
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_10 = {
	["isValidTask"] = function(p1) -- name: isValidTask
		local v2
		if type(p1) == "function" or typeof(p1) == "RBXScriptConnection" then
			v2 = true
			return v2
		else
			if type(p1) == "table" then
				local v3 = p1.Destroy
				if type(v3) == "function" then
					v2 = true
					return v2
				end
				v2 = typeof(p1) == "Instance"
			else
				v2 = typeof(p1) == "Instance"
			end
			return v2
		end
	end,
	["doTask"] = function(p4) -- name: doTask
		if type(p4) == "function" then
			p4()
			return
		elseif typeof(p4) == "RBXScriptConnection" then
			p4:Disconnect()
			return
		else
			if type(p4) == "table" then
				local v5 = p4.Destroy
				if type(v5) == "function" then
					p4:Destroy()
					return
				end
			end
			if typeof(p4) == "Instance" then
				p4:Destroy()
			else
				error("Bad job")
			end
		end
	end,
	["delayed"] = function(p_u_6, p_u_7) -- name: delayed
		-- upvalues: (copy) v_u_10
		local v8 = type(p_u_6) == "number"
		assert(v8, "Bad time")
		local v9 = v_u_10.isValidTask(p_u_7)
		assert(v9, "Bad job")
		return function()
			-- upvalues: (copy) p_u_6, (ref) v_u_10, (copy) p_u_7
			task.delay(p_u_6, function()
				-- upvalues: (ref) v_u_10, (ref) p_u_7
				v_u_10.doTask(p_u_7)
			end)
		end
	end
}
return v_u_10