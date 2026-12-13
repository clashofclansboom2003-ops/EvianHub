-- Object: ReplicatedStorage.Util.Tween.types.NumberSequence
-- Class: ModuleScript
-- Decompiled by executor if supported.

local function v_u_3(p1, p2)
	return p1.Time < p2.Time
end
return function(p4, p5, p6)
	-- upvalues: (copy) v_u_3
	local v7 = {}
	local v8 = {}
	for _, v9 in next, p4.Keypoints do
		local v10 = nil
		local v11 = nil
		for _, v12 in next, p5.Keypoints do
			if v12.Time == v9.Time then
				v10 = v12
				v11 = v10
				local v13 = v10
				v10 = v11
				v13 = v11
				break
			end
			if v12.Time < v9.Time and (v10 == nil or v12.Time > v10.Time) then
				v10 = v12
			else
				if v12.Time <= v9.Time or v11 ~= nil and v12.Time >= v11.Time then
					continue
				end
				v11 = v12
			end
		end
		local v14, v15
		if v11 == v10 then
			v14 = v11.Value
			v15 = v11.Envelope
		else
			local v16 = (v9.Time - v10.Time) / (v11.Time - v10.Time)
			v14 = (v11.Value - v10.Value) * v16 + v10.Value
			v15 = (v11.Envelope - v10.Envelope) * v16 + v10.Envelope
		end
		local v17 = (v14 - v9.Value) * p6 + v9.Value
		local v18 = (v15 - v9.Envelope) * p6 + v9.Envelope
		local v19 = NumberSequenceKeypoint.new(v9.Time, v17, v18)
		table.insert(v7, v19)
		v8[v9.Time] = true
	end
	for _, v20 in next, p5.Keypoints do
		if v8[v20.Time] then
			continue
		end
		local v21 = nil
		local v22 = nil
		for _, v23 in next, p4.Keypoints do
			if v23.Time == v20.Time then
				v21 = v23
				v22 = v21
				local v24 = v21
				v21 = v22
				v24 = v22
				break
			end
			if v23.Time < v20.Time and (v21 == nil or v23.Time > v21.Time) then
				v21 = v23
			else
				if v23.Time <= v20.Time or v22 ~= nil and v23.Time >= v22.Time then
					continue
				end
				v22 = v23
			end
		end
		local v25, v26
		if v22 == v21 then
			v25 = v22.Value
			v26 = v22.Envelope
		else
			local v27 = (v20.Time - v21.Time) / (v22.Time - v21.Time)
			v25 = (v22.Value - v21.Value) * v27 + v21.Value
			v26 = (v22.Envelope - v21.Envelope) * v27 + v21.Envelope
		end
		local v28 = (v20.Value - v25) * p6 + v25
		local v29 = (v20.Envelope - v26) * p6 + v26
		local v30 = NumberSequenceKeypoint.new(v20.Time, v28, v29)
		table.insert(v7, v30)
	end
	table.sort(v7, v_u_3)
	return NumberSequence.new(v7)
end