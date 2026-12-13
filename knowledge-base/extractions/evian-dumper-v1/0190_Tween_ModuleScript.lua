-- Object: ReplicatedStorage.Util.Tween
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = {}
local v_u_2 = game:GetService("RunService")
v_u_1.types = {}
v_u_1.styles = {}
v_u_1.activeTweens = {}
function v_u_1.loadTypes() -- name: loadTypes
	-- upvalues: (copy) v_u_1
	local v3 = next
	local v4, v5 = script.types:GetChildren()
	for _, v6 in v3, v4, v5 do
		v_u_1.types[v6.Name] = require(v6)
	end
end
function v_u_1.loadStyles() -- name: loadStyles
	-- upvalues: (copy) v_u_1
	local v7 = next
	local v8, v9 = script.styles:GetChildren()
	for _, v10 in v7, v8, v9 do
		v_u_1.styles[v10.Name] = require(v10)
	end
end
function v_u_1.stopTween(p11, p12, p13) -- name: stopTween
	-- upvalues: (copy) v_u_1
	local v14 = v_u_1.activeTweens[p11] ~= nil and (v_u_1.activeTweens[p11][p12] ~= nil and v_u_1.activeTweens[p11][p12])
	if v14 then
		v_u_1.activeTweens[p11][p12] = nil
		v14.finishedEvent:Fire(p13, type(p11) == "userdata" and p11 and p11 or nil, p12)
		v14.finishedEvent:Destroy()
		if next(v_u_1.activeTweens[p11]) == nil then
			v_u_1.activeTweens[p11] = nil
		end
	end
end
function v_u_1.tween(p15, p16, p17, p18, p19, p20, p21, ...) -- name: tween
	-- upvalues: (copy) v_u_1
	v_u_1.updateSpecificTween(p15, p16)
	v_u_1.stopTween(p15, p16, false)
	if p19 ~= nil then
		local v22 = {
			["object"] = p15,
			["property"] = p16,
			["type"] = p17,
			["start"] = p18,
			["finish"] = p19,
			["time"] = p20,
			["style"] = p21 or "Linear",
			["extra"] = ... and { ... } or nil,
			["hasExtra"] = #{ ... } > 0,
			["finishedEvent"] = Instance.new("BindableEvent"),
			["started"] = tick(),
			["objectType"] = type(p15) == "function" and "Function" or "Object"
		}
		if v22.start == nil then
			if v22.objectType == "Function" then
				v22.start = p15("Get", p16)
			elseif v22.objectType == "Object" then
				v22.start = p15[p16]
			end
		end
		if not v_u_1.activeTweens[p15] then
			v_u_1.activeTweens[p15] = {}
		end
		v_u_1.activeTweens[p15][p16] = v22
		return v22.finishedEvent.Event, p15.Changed
	end
end
function v_u_1.updateTween(p23) -- name: updateTween
	-- upvalues: (copy) v_u_1
	local v24 = (tick() - p23.started) / p23.time
	local v25 = math.min(1, v24)
	local v26
	if p23.style == "Linear" and v25 then
		v26 = v25
	else
		local v27 = v_u_1.styles[p23.style]
		local v28 = p23.hasExtra
		if v28 then
			local v29 = p23.extra
			v28 = unpack(v29)
		end
		v26 = v27(v25, v28)
	end
	local v30 = v_u_1.types[p23.type](p23.start, p23.finish, v26)
	local v31
	if p23.property == "Size" and p23.type == "Vector3" then
		v31 = p23.object.CFrame
	else
		v31 = nil
	end
	if p23.objectType == "Object" then
		p23.object[p23.property] = v30
	elseif p23.objectType == "Function" then
		p23.object(p23.property, v30)
	end
	if v31 then
		p23.object.CFrame = v31
	end
	return v25 >= 1
end
function v_u_1.updateSpecificTween(p32, p33) -- name: updateSpecificTween
	-- upvalues: (copy) v_u_1
	if v_u_1.activeTweens[p32] and v_u_1.activeTweens[p32][p33] then
		v_u_1.updateTween(v_u_1.activeTweens[p32][p33])
	end
end
function v_u_1.update() -- name: update
	-- upvalues: (copy) v_u_1
	for v34, v35 in next, v_u_1.activeTweens do
		for v36, v37 in next, v35 do
			if not v_u_1.updateTween(v37) then
				continue
			end
			v_u_1.activeTweens[v37] = nil
			v_u_1.stopTween(v34, v36, true)
		end
	end
end
function v_u_1.startLoop() -- name: startLoop
	-- upvalues: (copy) v_u_1, (copy) v_u_2
	if game:FindService("NetworkServer") ~= nil then
		spawn(function()
			-- upvalues: (ref) v_u_1
			while true do
				v_u_1.update()
				wait(0.05)
			end
		end)
	else
		v_u_2:BindToRenderStep("AutoTweenUpdate", 0, v_u_1.update)
	end
end
v_u_1.loadTypes()
v_u_1.loadStyles()
v_u_1.startLoop()
return v_u_1.tween