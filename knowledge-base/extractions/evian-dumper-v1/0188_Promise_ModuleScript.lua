-- Object: ReplicatedStorage.Util.Promise
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("RunService")
local v_u_2 = nil
local v_u_3 = nil
local v_u_4 = {
	["ClassName"] = "Promise"
}
v_u_4.__index = v_u_4
function v_u_4.isPromise(p5) -- name: isPromise
	local v6
	if type(p5) == "table" then
		v6 = p5.ClassName == "Promise"
	else
		v6 = false
	end
	return v6
end
function v_u_4.new(p7) -- name: new
	-- upvalues: (copy) v_u_4
	local v8 = v_u_4
	local v9 = setmetatable({
		["_pendingExecuteList"] = nil,
		["_unconsumedException"] = true,
		["_source"] = "",
		["_pendingExecuteList"] = {}
	}, v8)
	if type(p7) == "function" then
		p7(v9:_getResolveReject())
	end
	return v9
end
function v_u_4.spawn(p10) -- name: spawn
	-- upvalues: (copy) v_u_4
	local v11 = v_u_4.new()
	task.spawn(p10, v11:_getResolveReject())
	return v11
end
function v_u_4.defer(p12) -- name: defer
	-- upvalues: (copy) v_u_4
	local v13 = v_u_4.new()
	task.defer(p12, v13:_getResolveReject())
	return v13
end
function v_u_4.resolved(...) -- name: resolved
	-- upvalues: (ref) v_u_3, (copy) v_u_4
	local v14 = select("#", ...)
	if v14 == 0 then
		return v_u_3
	end
	if v14 == 1 and v_u_4.isPromise(...) then
		local v15 = ...
		if not v15._pendingExecuteList then
			return v15
		end
	end
	local v16 = v_u_4.new()
	v16:Resolve(...)
	return v16
end
function v_u_4.rejected(...) -- name: rejected
	-- upvalues: (ref) v_u_2, (copy) v_u_4
	local v17 = select("#", ...)
	if v17 == 0 then
		return v_u_2
	end
	local v18 = v_u_4.new()
	v18:_reject({ ... }, v17)
	return v18
end
function v_u_4.IsPending(p19) -- name: IsPending
	return p19._pendingExecuteList ~= nil
end
function v_u_4.IsFulfilled(p20) -- name: IsFulfilled
	return p20._fulfilled ~= nil
end
function v_u_4.IsRejected(p21) -- name: IsRejected
	return p21._rejected ~= nil
end
function v_u_4.Wait(p22) -- name: Wait
	if p22._fulfilled then
		local v23 = p22._fulfilled
		local v24 = p22._valuesLength
		return unpack(v23, 1, v24)
	elseif p22._rejected then
		local v25 = error
		local v26 = p22._rejected[1]
		return v25(tostring(v26), 2)
	else
		local v_u_27 = Instance.new("BindableEvent")
		p22:Then(function()
			-- upvalues: (copy) v_u_27
			v_u_27:Fire()
		end, function()
			-- upvalues: (copy) v_u_27
			v_u_27:Fire()
		end)
		v_u_27.Event:Wait()
		v_u_27:Destroy()
		if p22._rejected then
			local v28 = error
			local v29 = p22._rejected[1]
			return v28(tostring(v29), 2)
		else
			local v30 = p22._fulfilled
			local v31 = p22._valuesLength
			return unpack(v30, 1, v31)
		end
	end
end
function v_u_4.Yield(p32) -- name: Yield
	if p32._fulfilled then
		local v33 = p32._fulfilled
		local v34 = p32._valuesLength
		return true, unpack(v33, 1, v34)
	end
	if p32._rejected then
		local v35 = p32._rejected
		local v36 = p32._valuesLength
		return false, unpack(v35, 1, v36)
	end
	local v_u_37 = Instance.new("BindableEvent")
	p32:Then(function()
		-- upvalues: (copy) v_u_37
		v_u_37:Fire()
	end, function()
		-- upvalues: (copy) v_u_37
		v_u_37:Fire()
	end)
	v_u_37.Event:Wait()
	v_u_37:Destroy()
	if p32._fulfilled then
		local v38 = p32._fulfilled
		local v39 = p32._valuesLength
		return true, unpack(v38, 1, v39)
	end
	if p32._rejected then
		local v40 = p32._rejected
		local v41 = p32._valuesLength
		return false, unpack(v40, 1, v41)
	end
end
function v_u_4.Resolve(p_u_42, ...) -- name: Resolve
	-- upvalues: (copy) v_u_4
	if p_u_42._pendingExecuteList then
		local v43 = select("#", ...)
		if v43 == 0 then
			p_u_42:_fulfill({}, 0)
			return
		elseif p_u_42 == ... then
			p_u_42:Reject("TypeError: Resolved to self")
			return
		elseif v_u_4.isPromise(...) then
			if v43 > 1 then
				local v44 = ("When resolving a promise, extra arguments are discarded! See:\n\n%s"):format(p_u_42._source)
				warn(v44)
			end
			local v45 = ...
			if v45._pendingExecuteList then
				v45._unconsumedException = false
				v45._pendingExecuteList[#v45._pendingExecuteList + 1] = { function(...)
						-- upvalues: (copy) p_u_42
						p_u_42:Resolve(...)
					end, function(...)
						-- upvalues: (copy) p_u_42
						if p_u_42._pendingExecuteList then
							p_u_42:_reject({ ... }, select("#", ...))
						end
					end, nil }
				return
			elseif v45._rejected then
				v45._unconsumedException = false
				p_u_42:_reject(v45._rejected, v45._valuesLength)
				return
			elseif v45._fulfilled then
				p_u_42:_fulfill(v45._fulfilled, v45._valuesLength)
			else
				error("[Promise.Resolve] - Bad promise2 state")
			end
		elseif type(...) == "function" then
			if v43 > 1 then
				local v46 = ("When resolving a function, extra arguments are discarded! See:\n\n%s"):format(p_u_42._source)
				warn(v46)
			end
			({ ... })(p_u_42:_getResolveReject())
		else
			p_u_42:_fulfill({ ... }, v43)
		end
	else
		return
	end
end
function v_u_4._fulfill(p47, p48, p49) -- name: _fulfill
	if p47._pendingExecuteList then
		p47._fulfilled = p48
		p47._valuesLength = p49
		local v50 = p47._pendingExecuteList
		p47._pendingExecuteList = nil
		for _, v51 in pairs(v50) do
			p47:_executeThen(unpack(v51))
		end
	end
end
function v_u_4.Reject(p52, ...) -- name: Reject
	p52:_reject({ ... }, select("#", ...))
end
function v_u_4._reject(p_u_53, p54, p55) -- name: _reject
	-- upvalues: (copy) v_u_1
	if p_u_53._pendingExecuteList then
		p_u_53._rejected = p54
		p_u_53._valuesLength = p55
		local v56 = p_u_53._pendingExecuteList
		p_u_53._pendingExecuteList = nil
		for _, v57 in pairs(v56) do
			p_u_53:_executeThen(unpack(v57))
		end
		if p_u_53._unconsumedException and p_u_53._valuesLength > 0 then
			coroutine.resume(coroutine.create(function()
				-- upvalues: (ref) v_u_1, (copy) p_u_53
				v_u_1.Heartbeat:Wait()
				if p_u_53._unconsumedException then
					local v58 = warn
					local v59 = p_u_53._rejected[1]
					v58(("[Promise] - Uncaught exception in promise: %q"):format((tostring(v59))))
				end
			end))
		end
	end
end
function v_u_4.Then(p60, p61, p62) -- name: Then
	-- upvalues: (copy) v_u_4
	if type(p62) == "function" then
		p60._unconsumedException = false
	end
	if not p60._pendingExecuteList then
		return p60:_executeThen(p61, p62, nil)
	end
	local v63 = v_u_4.new()
	p60._pendingExecuteList[#p60._pendingExecuteList + 1] = { p61, p62, v63 }
	return v63
end
function v_u_4.Tap(p_u_64, p65, p66) -- name: Tap
	local v67 = p_u_64:Then(p65, p66)
	if v67 == p_u_64 then
		return v67
	end
	if v67._fulfilled then
		return p_u_64
	end
	if v67._rejected then
		return p_u_64
	end
	if v67._pendingExecuteList then
		local function v68() -- name: returnSelf
			-- upvalues: (copy) p_u_64
			return p_u_64
		end
		return v67:Then(v68, v68)
	end
	error("Bad result state")
end
function v_u_4.Finally(p69, p70) -- name: Finally
	return p69:Then(p70, p70)
end
function v_u_4.Catch(p71, p72) -- name: Catch
	return p71:Then(nil, p72)
end
function v_u_4.Destroy(p73) -- name: Destroy
	p73:_reject({}, 0)
end
function v_u_4.GetResults(p74) -- name: GetResults
	if p74._rejected then
		local v75 = p74._rejected
		local v76 = p74._valuesLength
		return false, unpack(v75, 1, v76)
	end
	if p74._fulfilled then
		local v77 = p74._fulfilled
		local v78 = p74._valuesLength
		return true, unpack(v77, 1, v78)
	end
	error("Still pending")
end
function v_u_4._getResolveReject(p_u_79) -- name: _getResolveReject
	return function(...)
		-- upvalues: (copy) p_u_79
		p_u_79:Resolve(...)
	end, function(...)
		-- upvalues: (copy) p_u_79
		p_u_79:_reject({ ... }, select("#", ...))
	end
end
function v_u_4._executeThen(p80, p81, p82, p83) -- name: _executeThen
	-- upvalues: (ref) v_u_3, (copy) v_u_4
	if p80._fulfilled then
		if type(p81) ~= "function" then
			if not p83 then
				return p80
			end
			p83:_fulfill(p80._fulfilled, p80._valuesLength)
			return p83
		end
		if p83 then
			local v84 = p80._fulfilled
			local v85 = p80._valuesLength
			p83:Resolve(p81(unpack(v84, 1, v85)))
			return p83
		end
		local v86 = table.pack
		local v87 = p80._fulfilled
		local v88 = p80._valuesLength
		local v89 = v86(p81(unpack(v87, 1, v88)))
		if v89.n == 0 then
			return v_u_3
		end
		if v89.n == 1 and v_u_4.isPromise(v89[1]) then
			return v89[1]
		end
		local v90 = v_u_4.new()
		local v91 = v89.n
		v90:Resolve(table.unpack(v89, 1, v91))
		return v90
	end
	if p80._rejected then
		if type(p82) ~= "function" then
			if not p83 then
				return p80
			end
			p83:_reject(p80._rejected, p80._valuesLength)
			return p83
		end
		if p83 then
			local v92 = p80._rejected
			local v93 = p80._valuesLength
			p83:Resolve(p82(unpack(v92, 1, v93)))
			return p83
		end
		local v94 = table.pack
		local v95 = p80._rejected
		local v96 = p80._valuesLength
		local v97 = v94(p82(unpack(v95, 1, v96)))
		if v97.n == 0 then
			return v_u_3
		end
		if v97.n == 1 and v_u_4.isPromise(v97[1]) then
			return v97[1]
		end
		local v98 = v_u_4.new()
		local v99 = v97.n
		v98:Resolve(table.unpack(v97, 1, v99))
		return v98
	end
	error("Internal error: still pending")
end
v_u_3 = v_u_4.new()
v_u_3:_fulfill({}, 0)
v_u_2 = v_u_4.new()
v_u_2:_reject({}, 0)
return v_u_4