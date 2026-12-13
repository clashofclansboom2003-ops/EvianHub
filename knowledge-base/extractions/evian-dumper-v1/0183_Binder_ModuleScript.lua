-- Object: ReplicatedStorage.Util.Binder
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("RunService")
local v_u_2 = game:GetService("CollectionService")
local v_u_3 = require(script.Parent:WaitForChild("Maid"))
local v_u_4 = require(script.Parent:WaitForChild("MaidTaskUtils"))
local v_u_5 = require(script.Parent:WaitForChild("Signal"))
local v_u_6 = require(script.Parent:WaitForChild("Promise"))
local v_u_7 = {}
v_u_7.__index = v_u_7
v_u_7.ClassName = "Binder"
function v_u_7.new(p8, p9, ...) -- name: new
	-- upvalues: (copy) v_u_7, (copy) v_u_3
	local v10 = v_u_7
	local v_u_11 = setmetatable({}, v10)
	v_u_11._maid = v_u_3.new()
	v_u_11._tagName = p8 or error("Bad argument \'tagName\', expected string")
	v_u_11._constructor = p9 or error("Bad argument \'constructor\', expected table or function")
	v_u_11._instToClass = {}
	v_u_11._allClassSet = {}
	v_u_11._pendingInstSet = {}
	v_u_11._listeners = {}
	v_u_11._args = { ... }
	task.delay(5, function()
		-- upvalues: (copy) v_u_11
		if not v_u_11._loaded then
			warn(("Binder %q is not loaded. Call :Start() on it!"):format(v_u_11._tagName))
		end
	end)
	return v_u_11
end
function v_u_7.isBinder(p12) -- name: isBinder
	local v13
	if type(p12) == "table" then
		local v14 = p12.Start
		if type(v14) == "function" then
			local v15 = p12.GetTag
			if type(v15) == "function" then
				local v16 = p12.GetConstructor
				if type(v16) == "function" then
					local v17 = p12.ObserveInstance
					if type(v17) == "function" then
						local v18 = p12.GetClassAddedSignal
						if type(v18) == "function" then
							local v19 = p12.GetClassRemovingSignal
							if type(v19) == "function" then
								local v20 = p12.GetClassRemovedSignal
								if type(v20) == "function" then
									local v21 = p12.GetAll
									if type(v21) == "function" then
										local v22 = p12.GetAllSet
										if type(v22) == "function" then
											local v23 = p12.Bind
											if type(v23) == "function" then
												local v24 = p12.Unbind
												if type(v24) == "function" then
													local v25 = p12.BindClient
													if type(v25) == "function" then
														local v26 = p12.UnbindClient
														if type(v26) == "function" then
															local v27 = p12.Get
															if type(v27) == "function" then
																local v28 = p12.Promise
																if type(v28) == "function" then
																	local v29 = p12.Destroy
																	v13 = type(v29) == "function"
																else
																	v13 = false
																end
															else
																v13 = false
															end
														else
															v13 = false
														end
													else
														v13 = false
													end
												else
													v13 = false
												end
											else
												v13 = false
											end
										else
											v13 = false
										end
									else
										v13 = false
									end
								else
									v13 = false
								end
							else
								v13 = false
							end
						else
							v13 = false
						end
					else
						v13 = false
					end
				else
					v13 = false
				end
			else
				v13 = false
			end
		else
			v13 = false
		end
	else
		v13 = false
	end
	return v13
end
function v_u_7.Start(p_u_30) -- name: Start
	-- upvalues: (copy) v_u_2
	if not p_u_30._loaded then
		p_u_30._loaded = true
		for _, v31 in pairs(v_u_2:GetTagged(p_u_30._tagName)) do
			task.spawn(p_u_30._add, p_u_30, v31)
		end
		p_u_30._maid:GiveTask(v_u_2:GetInstanceAddedSignal(p_u_30._tagName):Connect(function(p32)
			-- upvalues: (copy) p_u_30
			p_u_30:_add(p32)
		end))
		p_u_30._maid:GiveTask(v_u_2:GetInstanceRemovedSignal(p_u_30._tagName):Connect(function(p33)
			-- upvalues: (copy) p_u_30
			p_u_30:_remove(p33)
		end))
	end
end
function v_u_7.GetTag(p34) -- name: GetTag
	return p34._tagName
end
function v_u_7.GetConstructor(p35) -- name: GetConstructor
	return p35._constructor
end
function v_u_7.ObserveInstance(p_u_36, p_u_37, p_u_38) -- name: ObserveInstance
	p_u_36._listeners[p_u_37] = p_u_36._listeners[p_u_37] or {}
	p_u_36._listeners[p_u_37][p_u_38] = true
	return function()
		-- upvalues: (copy) p_u_36, (copy) p_u_37, (copy) p_u_38
		if p_u_36._listeners[p_u_37] then
			p_u_36._listeners[p_u_37][p_u_38] = nil
			if not next(p_u_36._listeners[p_u_37]) then
				p_u_36._listeners[p_u_37] = nil
			end
		end
	end
end
function v_u_7.GetClassAddedSignal(p39) -- name: GetClassAddedSignal
	-- upvalues: (copy) v_u_5
	if p39._classAddedSignal then
		return p39._classAddedSignal
	end
	p39._classAddedSignal = v_u_5.new()
	p39._maid:GiveTask(p39._classAddedSignal)
	return p39._classAddedSignal
end
function v_u_7.GetClassRemovingSignal(p40) -- name: GetClassRemovingSignal
	-- upvalues: (copy) v_u_5
	if p40._classRemovingSignal then
		return p40._classRemovingSignal
	end
	p40._classRemovingSignal = v_u_5.new()
	p40._maid:GiveTask(p40._classRemovingSignal)
	return p40._classRemovingSignal
end
function v_u_7.GetClassRemovedSignal(p41) -- name: GetClassRemovedSignal
	-- upvalues: (copy) v_u_5
	if p41._classRemovedSignal then
		return p41._classRemovedSignal
	end
	p41._classRemovedSignal = v_u_5.new()
	p41._maid:GiveTask(p41._classRemovedSignal)
	return p41._classRemovedSignal
end
function v_u_7.GetAll(p42) -- name: GetAll
	local v43 = {}
	for v44, _ in pairs(p42._allClassSet) do
		v43[#v43 + 1] = v44
	end
	return v43
end
function v_u_7.GetAllSet(p45) -- name: GetAllSet
	return p45._allClassSet
end
function v_u_7.Bind(p46, p47) -- name: Bind
	-- upvalues: (copy) v_u_1, (copy) v_u_2
	if v_u_1:IsClient() then
		warn(("[Binder.Bind] - Bindings \'%s\' done on the client! Will be disrupted upon server replication! %s"):format(p46._tagName, debug.traceback()))
	end
	v_u_2:AddTag(p47, p46._tagName)
	return p46:Get(p47)
end
function v_u_7.Unbind(p48, p49) -- name: Unbind
	-- upvalues: (copy) v_u_1, (copy) v_u_2
	local v50 = typeof(p49) == "Instance"
	assert(v50, "Bad inst\'")
	if v_u_1:IsClient() then
		warn(("[Binder.Bind] - Unbinding \'%s\' done on the client! Might be disrupted upon server replication! %s"):format(p48._tagName, debug.traceback()))
	end
	v_u_2:RemoveTag(p49, p48._tagName)
end
function v_u_7.BindClient(p51, p52) -- name: BindClient
	-- upvalues: (copy) v_u_1, (copy) v_u_2
	if not v_u_1:IsClient() then
		warn(("[Binder.BindClient] - Bindings \'%s\' done on the server! Will be replicated!"):format(p51._tagName))
	end
	v_u_2:AddTag(p52, p51._tagName)
	return p51:Get(p52)
end
function v_u_7.UnbindClient(p53, p54) -- name: UnbindClient
	-- upvalues: (copy) v_u_2
	local v55 = typeof(p54) == "Instance"
	assert(v55, "Bad inst")
	v_u_2:RemoveTag(p54, p53._tagName)
end
function v_u_7.Get(p56, p57) -- name: Get
	local v58 = typeof(p57) == "Instance"
	assert(v58, "Argument \'inst\' is not an Instance")
	return p56._instToClass[p57]
end
function v_u_7.Promise(p59, p60, p61) -- name: Promise
	-- upvalues: (copy) v_u_6
	local v62 = typeof(p60) == "Instance"
	assert(v62, "Argument \'inst\' is not an Instance")
	return v_u_6(p59, p60, p61)
end
function v_u_7._add(p63, p64) -- name: _add
	local v65 = typeof(p64) == "Instance"
	assert(v65, "Argument \'inst\' is not an Instance")
	if p63._instToClass[p64] then
		return
	elseif p63._pendingInstSet[p64] == true then
		warn("[Binder._add] - Reentered add. Still loading, probably caused by error in constructor.")
		return
	else
		p63._pendingInstSet[p64] = true
		local v66 = p63._constructor
		local v67
		if type(v66) == "function" then
			local v68 = p63._constructor
			local v69 = p63._args
			v67 = v68(p64, unpack(v69))
		elseif p63._constructor.Create then
			local v70 = p63._constructor
			local v71 = p63._args
			v67 = v70:Create(p64, unpack(v71))
		else
			local v72 = p63._constructor.new
			local v73 = p63._args
			v67 = v72(p64, unpack(v73))
		end
		if p63._pendingInstSet[p64] == true then
			p63._pendingInstSet[p64] = nil
			local v74 = p63._instToClass[p64] == nil
			assert(v74, "Overwrote")
			local v75 = v67 or {}
			p63._allClassSet[v75] = true
			p63._instToClass[p64] = v75
			local v76 = p63._listeners[p64]
			if v76 then
				for v77, _ in pairs(v76) do
					task.spawn(v77, v75)
				end
			end
			if p63._classAddedSignal then
				p63._classAddedSignal:Fire(v75, p64)
			end
		end
	end
end
function v_u_7._remove(p78, p79) -- name: _remove
	-- upvalues: (copy) v_u_4
	p78._pendingInstSet[p79] = nil
	local v80 = p78._instToClass[p79]
	if v80 ~= nil then
		if p78._classRemovingSignal then
			p78._classRemovingSignal:Fire(v80, p79)
		end
		p78._instToClass[p79] = nil
		p78._allClassSet[v80] = nil
		local v81 = p78._listeners[p79]
		if v81 then
			for v82, _ in pairs(v81) do
				task.spawn(v82, nil)
			end
		end
		if v_u_4.isValidTask(v80) then
			v_u_4.doTask(v80)
		end
		if p78._classRemovedSignal then
			p78._classRemovedSignal:Fire(v80, p79)
		end
	end
end
function v_u_7.Destroy(p83) -- name: Destroy
	local v84, v85 = next(p83._instToClass)
	while v85 ~= nil do
		p83:_remove(v84)
		local v86 = p83._instToClass[v84] == nil
		assert(v86, "Failed to remove")
		v84, v85 = next(p83._instToClass)
	end
	p83._maid:DoCleaning()
end
return v_u_7