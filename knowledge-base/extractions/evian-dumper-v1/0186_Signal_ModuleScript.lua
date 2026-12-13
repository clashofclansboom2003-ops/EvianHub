-- Object: ReplicatedStorage.Util.Signal
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("HttpService")
local v_u_2 = {}
v_u_2.__index = v_u_2
v_u_2.ClassName = "Signal"
function v_u_2.isSignal(p3) -- name: isSignal
	-- upvalues: (copy) v_u_2
	local v4
	if type(p3) == "table" then
		v4 = getmetatable(p3) == v_u_2
	else
		v4 = false
	end
	return v4
end
function v_u_2.new() -- name: new
	-- upvalues: (copy) v_u_2
	local v5 = v_u_2
	local v_u_6 = setmetatable({}, v5)
	v_u_6._bindableEvent = Instance.new("BindableEvent")
	v_u_6._argMap = {}
	v_u_6._source = ""
	v_u_6._bindableEvent.Event:Connect(function(p7)
		-- upvalues: (copy) v_u_6
		v_u_6._argMap[p7] = nil
		if not (v_u_6._bindableEvent or next(v_u_6._argMap)) then
			v_u_6._argMap = nil
		end
	end)
	return v_u_6
end
function v_u_2.Fire(p8, ...) -- name: Fire
	-- upvalues: (copy) v_u_1
	if p8._bindableEvent then
		local v9 = table.pack(...)
		local v10 = v_u_1:GenerateGUID(false)
		p8._argMap[v10] = v9
		p8._bindableEvent:Fire(v10)
	else
		warn(("Signal is already destroyed. %s"):format(p8._source))
	end
end
function v_u_2.Connect(p_u_11, p_u_12) -- name: Connect
	if type(p_u_12) ~= "function" then
		error(("connect(%s)"):format((typeof(p_u_12))), 2)
	end
	return p_u_11._bindableEvent.Event:Connect(function(p13)
		-- upvalues: (copy) p_u_11, (copy) p_u_12
		local v14 = p_u_11._argMap[p13]
		if v14 then
			local v15 = p_u_12
			local v16 = v14.n
			v15(table.unpack(v14, 1, v16))
		else
			error("Missing arg data, probably due to reentrance.")
		end
	end)
end
function v_u_2.Wait(p17) -- name: Wait
	local v18 = p17._bindableEvent.Event:Wait()
	local v19 = p17._argMap[v18]
	if v19 then
		local v20 = v19.n
		return table.unpack(v19, 1, v20)
	else
		error("Missing arg data, probably due to reentrance.")
		return nil
	end
end
function v_u_2.Destroy(p21) -- name: Destroy
	if p21._bindableEvent then
		p21._bindableEvent:Destroy()
		p21._bindableEvent = nil
	end
	setmetatable(p21, nil)
end
return v_u_2