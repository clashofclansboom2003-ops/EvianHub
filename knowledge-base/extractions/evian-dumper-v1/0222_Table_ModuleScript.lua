-- Object: ReplicatedStorage.Util.Table
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_121 = {
	["getValueIndex"] = function(p1, p2) -- name: getValueIndex
		for v3, v4 in pairs(p1) do
			if v4 ~= p2 then
				continue
			end
			return v3
		end
	end,
	["getNumKeys"] = function(p5) -- name: getNumKeys
		local v6 = 0
		for _, _ in pairs(p5) do
			v6 = v6 + 1
		end
		return v6
	end,
	["deepCopy"] = function(p7) -- name: deepCopy
		-- upvalues: (copy) v_u_121
		if type(p7) ~= "table" then
			return p7
		end
		local v8 = {}
		for v9, v10 in next, p7 do
			v8[v_u_121.deepCopy(v9)] = v_u_121.deepCopy(v10)
		end
		local v11 = v_u_121.deepCopy
		local v12 = getmetatable(p7)
		setmetatable(v8, v11(v12))
		return v8
	end,
	["shallowCopy"] = function(p13) -- name: shallowCopy
		if type(p13) ~= "table" then
			return p13
		end
		local v14 = {}
		for v15, v16 in pairs(p13) do
			v14[v15] = v16
		end
		return v14
	end,
	["makeKeysStrings"] = function(p17) -- name: makeKeysStrings
		-- upvalues: (copy) v_u_121
		local v18 = {}
		for v19, v21 in pairs(p17) do
			if typeof(v21) == "table" then
				local v21 = v_u_121.makeKeysStrings(v21)
			end
			v18[tostring(v19)] = v21
		end
		return v18
	end,
	["makeKeysNumbers"] = function(p22) -- name: makeKeysNumbers
		-- upvalues: (copy) v_u_121
		local v23 = {}
		for v24, v26 in pairs(p22) do
			if typeof(v26) == "table" then
				local v26 = v_u_121.makeKeysNumbers(v26)
			end
			v23[tonumber(v24) or v24] = v26
		end
		return v23
	end,
	["printTable"] = function(p27) -- name: printTable
		-- upvalues: (copy) v_u_121
		print(v_u_121.getTablePrint(p27))
	end,
	["getTablePrint"] = function(p28, p29, p30) -- name: getTablePrint
		-- upvalues: (copy) v_u_121
		local v31 = p30 or ""
		if typeof(p28) ~= "table" then
			return tostring(p28)
		end
		local v32 = p29 or ""
		for v33, v34 in pairs(p28) do
			local v35 = v31 .. "\n" .. v32 .. tostring(v33) .. ": "
			if typeof(v34) == "table" then
				v31 = v_u_121.getTablePrint(v34, v32 .. "\t", v35)
			else
				v31 = v35 .. tostring(v34)
			end
		end
		return v31
	end,
	["combineLists"] = function(...) -- name: combineLists
		-- upvalues: (copy) v_u_121
		local v36 = {}
		for _, v37 in pairs({ ... }) do
			for v38, v39 in pairs(v37) do
				if typeof(v38) == "number" then
					table.insert(v36, v39)
				elseif v36[v38] then
					local v40 = v36[v38]
					if typeof(v40) == "table" and typeof(v39) == "table" then
						v36[v38] = v_u_121.combineLists(v36[v38], v39)
					else
						v36[v38] = v39
					end
				else
					v36[v38] = v39
				end
			end
		end
		return v36
	end,
	["mergeDictionaries"] = function(...) -- name: mergeDictionaries
		-- upvalues: (copy) v_u_121
		local v41 = {}
		for _, v42 in pairs({ ... }) do
			for v43, v44 in pairs(v42) do
				if v41[v43] then
					local v45 = v41[v43]
					if typeof(v45) == "table" and typeof(v44) == "table" then
						v41[v43] = v_u_121.mergeDictionaries(v41[v43], v44)
					else
						v41[v43] = v44
					end
				else
					v41[v43] = v44
				end
			end
		end
		return v41
	end,
	["omitKeys"] = function(p46, p47, p48) -- name: omitKeys
		-- upvalues: (copy) v_u_121
		for _, v49 in pairs(p47) do
			p46[v49] = nil
		end
		if p48 then
			for _, v50 in pairs(p46) do
				if typeof(v50) ~= "table" then
					continue
				end
				v_u_121.omitKeys(v50, p47, p48)
			end
		end
		return p46
	end,
	["deepCompare"] = function(p51, p52, p53, p54) -- name: deepCompare
		-- upvalues: (copy) v_u_121
		local v55 = typeof(p51)
		if v55 ~= typeof(p52) then
			return false
		end
		if v55 ~= "table" then
			return p51 == p52
		end
		local v56 = getmetatable(p51)
		if not p53 and (v56 and v56.__eq) then
			return p51 == p52
		end
		for v57, v58 in pairs(p51) do
			local v59 = p52[v57]
			if v59 ~= nil and v_u_121.deepCompare(v58, v59, p53, p54) then
				continue
			end
			if p54 then
				print("Key ", v57, " does not match:\n", v58, "\n", v59)
			end
			return false
		end
		for v60, v61 in pairs(p52) do
			local v62 = p51[v60]
			if v62 ~= nil and v_u_121.deepCompare(v62, v61, p53, p54) then
				continue
			end
			if p54 then
				print("Key ", v60, " does not match:\n", v62, "\n", v61)
			end
			return false
		end
		return true
	end,
	["compareOneWay"] = function(p63, p64, p65) -- name: compareOneWay
		-- upvalues: (copy) v_u_121
		local v66 = typeof(p63)
		if v66 ~= typeof(p64) then
			return false
		end
		if v66 ~= "table" then
			return p63 == p64
		end
		local v67 = getmetatable(p63)
		if not p65 and (v67 and v67.__eq) then
			return p63 == p64
		end
		for v68, v69 in pairs(p63) do
			local v70 = p64[v68]
			if v70 ~= nil and v_u_121.compareOneWay(v69, v70) then
				continue
			end
			return false
		end
		return true
	end,
	["roughCompare"] = function(p71, p72, p73, p74) -- name: roughCompare
		-- upvalues: (copy) v_u_121
		local v75 = typeof(p71)
		if v75 ~= typeof(p72) then
			return false
		end
		if v75 == "table" then
			local v76 = getmetatable(p71)
			if not p73 and (v76 and v76.__eq) then
				return p71 == p72
			end
			for v77, v78 in pairs(p71) do
				local v79 = p72[v77]
				if v79 ~= nil and v_u_121.roughCompare(v78, v79, p73, p74) then
					continue
				end
				if p74 then
					print("Key ", v77, " does not match:\n(", typeof(v78), ")", v78, "\n(", typeof(v79), ")", v79)
				end
				return false
			end
			for v80, v81 in pairs(p72) do
				local v82 = p71[v80]
				if v82 ~= nil and v_u_121.roughCompare(v82, v81, p73, p74) then
					continue
				end
				if p74 then
					print("Key ", v80, " does not match:\n(", typeof(v82), ")", v82, "\n(", typeof(v81), ")", v81)
				end
				return false
			end
			return true
		end
		if v75 == "number" then
			local v83 = p71 - p72
			return math.abs(v83) < 0.01
		end
		if v75 == "Vector3" then
			local v84 = p71.x - p72.x
			local v85
			if math.abs(v84) < 0.01 then
				local v86 = p71.y - p72.y
				if math.abs(v86) < 0.01 then
					local v87 = p71.z - p72.z
					v85 = math.abs(v87) < 0.01
				else
					v85 = false
				end
			else
				v85 = false
			end
			return v85
		end
		if v75 == "CFrame" then
			local v88 = p71.p.x - p72.p.x
			local v89
			if math.abs(v88) < 0.01 then
				local v90 = p71.p.y - p72.p.y
				if math.abs(v90) < 0.01 then
					local v91 = p71.p.z - p72.p.z
					v89 = math.abs(v91) < 0.01
				else
					v89 = false
				end
			else
				v89 = false
			end
			return v89
		end
		if v75 ~= "Color3" then
			return p71 == p72
		end
		local v92 = p71.r - p72.r
		local v93
		if math.abs(v92) < 0.004 then
			local v94 = p71.g - p72.g
			if math.abs(v94) < 0.004 then
				local v95 = p71.b - p72.b
				v93 = math.abs(v95) < 0.004
			else
				v93 = false
			end
		else
			v93 = false
		end
		return v93
	end,
	["shuffle"] = function(p96) -- name: shuffle
		local v97 = #p96
		for v98 = v97, 1, -1 do
			local v99 = math.random(v97)
			local v100 = p96[v99]
			local v101 = p96[v98]
			p96[v98] = v100
			p96[v99] = v101
		end
		return p96
	end,
	["isListMissingKeys"] = function(p102) -- name: isListMissingKeys
		local v103 = nil
		for v104, _ in pairs(p102) do
			if typeof(v104) ~= "number" then
				break
			end
			if not v103 and v104 ~= 1 then
				return true
			end
			if v103 and v104 ~= v103 + 1 then
				return true
			end
			v103 = v104
		end
		return false
	end,
	["doesMixedTableHaveListWithMissingKeys"] = function(p105) -- name: doesMixedTableHaveListWithMissingKeys
		-- upvalues: (copy) v_u_121
		if v_u_121.isListMissingKeys(p105) then
			return true
		end
		for _, v106 in pairs(p105) do
			if typeof(v106) ~= "table" or not v_u_121.doesMixedTableHaveListWithMissingKeys(v106) then
				continue
			end
			return true
		end
		return false
	end,
	["combinations"] = function(p107, p108) -- name: combinations
		-- upvalues: (copy) v_u_121
		if #p107 < p108 then
			return {}
		end
		if p108 == 0 then
			return {}
		end
		if p108 == 1 then
			local v109 = {}
			for v110 = 1, #p107 do
				local v111 = { p107[v110] }
				table.insert(v109, v111)
			end
			return v109
		end
		local v112 = {}
		local v113 = {}
		for v114 = 2, #p107 do
			local v115 = p107[v114]
			table.insert(v112, v115)
		end
		for _, v116 in pairs(v_u_121.combinations(v112, p108 - 1)) do
			local v117 = {}
			local v118 = p107[1]
			table.insert(v117, v118)
			for _, v119 in pairs(v116) do
				table.insert(v117, v119)
			end
			table.insert(v113, v117)
		end
		for _, v120 in pairs(v_u_121.combinations(v112, p108)) do
			table.insert(v113, v120)
		end
		return v113
	end
}
local v122 = {
	["__index"] = table
}
setmetatable(v_u_121, v122)
return v_u_121