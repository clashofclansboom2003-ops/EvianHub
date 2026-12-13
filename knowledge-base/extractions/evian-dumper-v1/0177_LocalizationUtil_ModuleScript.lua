-- Object: ReplicatedStorage.LocalizationUtil
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v1 = {}
local v_u_2 = game:GetService("LocalizationService")
local v_u_3 = game:GetService("RunService"):IsStudio()
local v_u_4 = game:GetService("Players").LocalPlayer
local v_u_5 = "en"
local v_u_6 = nil
local v_u_7 = nil
local v_u_8 = nil
local v_u_9 = nil
local v_u_10 = false
local function v13() -- name: getTranslators
	-- upvalues: (ref) v_u_6, (ref) v_u_7, (ref) v_u_8, (copy) v_u_2, (copy) v_u_4, (ref) v_u_9, (ref) v_u_5, (ref) v_u_10
	wait()
	if not (v_u_6 or v_u_7) then
		print("Get translators")
		local function v11()
			-- upvalues: (ref) v_u_6, (ref) v_u_2, (ref) v_u_4
			v_u_6 = v_u_2:GetTranslatorForPlayerAsync(v_u_4)
		end
		v_u_8 = pcall(v11)
		print("Got translator")
		local function v12()
			-- upvalues: (ref) v_u_7, (ref) v_u_2, (ref) v_u_5
			v_u_7 = v_u_2:GetTranslatorForLocaleAsync(v_u_5)
		end
		v_u_9 = pcall(v12)
		print("Got fallback translator")
	end
	v_u_10 = true
end
coroutine.wrap(v13)()
function v1.setSourceLanguage(p_u_14)
	-- upvalues: (ref) v_u_5, (ref) v_u_9, (ref) v_u_7, (copy) v_u_2
	if v_u_5 ~= p_u_14 then
		local function v15()
			-- upvalues: (ref) v_u_7, (ref) v_u_2, (ref) v_u_5, (copy) p_u_14
			v_u_7 = v_u_2:GetTranslatorForLocaleAsync(v_u_5)
			v_u_5 = p_u_14
			return true
		end
		v_u_9 = pcall(v15)
	end
	return false
end
function v1.Translate(_, ...) -- name: Translate
	-- upvalues: (copy) v_u_3, (ref) v_u_10, (ref) v_u_6, (copy) v_u_4, (copy) v_u_2, (ref) v_u_9, (ref) v_u_7
	local v_u_16 = { ... }
	if not v_u_10 then
		repeat
			wait()
		until v_u_10
	end
	local v_u_17 = v_u_6
	if not v_u_4 then
		local v_u_18 = table.remove(v_u_16, 1)
		local function v19()
			-- upvalues: (ref) v_u_17, (ref) v_u_2, (copy) v_u_18
			v_u_17 = v_u_2:GetTranslatorForPlayerAsync(v_u_18)
		end
		pcall(v19)
	end
	local v_u_20 = game
	local v21 = v_u_16[1]
	if typeof(v21) == "Instance" then
		v_u_20 = table.remove(v_u_16, 1)
	end
	local function v24()
		-- upvalues: (ref) v_u_17, (ref) v_u_20, (copy) v_u_16, (ref) v_u_9, (ref) v_u_7
		if v_u_17 then
			local v22 = v_u_16
			return v_u_17:Translate(v_u_20, unpack(v22))
		end
		if v_u_9 then
			local v23 = v_u_16
			return v_u_7:Translate(v_u_20, unpack(v23))
		end
	end
	local v25, v26 = pcall(v24)
	if v25 then
		if v26 then
			return v26
		end
	else
		error("Could not translate: " .. table.concat(v_u_16, ", ") .. ": " .. tostring(v26))
	end
	return false
end
function v1.TranslateByKey(_, ...) -- name: TranslateByKey
	-- upvalues: (copy) v_u_3, (ref) v_u_10, (ref) v_u_6, (copy) v_u_4, (copy) v_u_2, (ref) v_u_9, (ref) v_u_7
	local v_u_27 = { ... }
	if not v_u_10 then
		repeat
			wait()
		until v_u_10
	end
	local v_u_28 = v_u_6
	if not v_u_4 then
		local v_u_29 = table.remove(v_u_27, 1)
		local function v30()
			-- upvalues: (ref) v_u_28, (ref) v_u_2, (copy) v_u_29
			v_u_28 = v_u_2:GetTranslatorForPlayerAsync(v_u_29)
		end
		pcall(v30)
	end
	local v_u_31 = ""
	local v32, v33
	if v_u_28 then
		v32, v33 = pcall(function()
			-- upvalues: (ref) v_u_31, (ref) v_u_28, (copy) v_u_27
			local v34 = v_u_27
			v_u_31 = v_u_28:FormatByKey(unpack(v34))
		end)
	else
		v32 = false
		v33 = nil
	end
	if v_u_9 and not v32 then
		local function v36()
			-- upvalues: (ref) v_u_31, (ref) v_u_7, (copy) v_u_27
			local v35 = v_u_27
			v_u_31 = v_u_7:FormatByKey(unpack(v35))
		end
		v32, v33 = pcall(v36)
	end
	if v32 then
		return v_u_31
	end
	warn("Translation failed: ", ..., v33)
	return false
end
return v1