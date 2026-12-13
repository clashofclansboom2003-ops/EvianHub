-- Object: ReplicatedStorage.Util.promiseBoundClass
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = require(script.Parent:WaitForChild("Promise"))
local v_u_2 = require(script.Parent:WaitForChild("Maid"))
return function(p_u_3, p_u_4, p5)
	-- upvalues: (copy) v_u_1, (copy) v_u_2
	local v6 = type(p_u_3) == "table"
	assert(v6, "\'binder\' must be table")
	local v7 = typeof(p_u_4) == "Instance"
	assert(v7, "\'inst\' must be instance")
	local v8 = p_u_3:Get(p_u_4)
	if v8 then
		return v_u_1.resolved(v8)
	end
	local v_u_9 = v_u_2.new()
	local v_u_10 = v_u_1.new()
	if p5 then
		p5:ErrorIfCancelled()
		v_u_9:GivePromise(p5.PromiseCancelled):Then(function()
			-- upvalues: (copy) v_u_10
			v_u_10:Reject()
		end)
	end
	v_u_9:GiveTask(p_u_3:ObserveInstance(p_u_4, function(p11)
		-- upvalues: (copy) v_u_10
		if p11 then
			v_u_10:Resolve(p11)
		end
	end))
	task.delay(5, function()
		-- upvalues: (copy) v_u_10, (copy) p_u_4, (copy) p_u_3
		if v_u_10:IsPending() then
			warn(("[promiseBoundClass] - Infinite yield possible on %q for binder %q\n"):format(p_u_4:GetFullName(), p_u_3:GetTag()))
		end
	end)
	v_u_10:Finally(function()
		-- upvalues: (copy) v_u_9
		v_u_9:Destroy()
	end)
	return v_u_10
end