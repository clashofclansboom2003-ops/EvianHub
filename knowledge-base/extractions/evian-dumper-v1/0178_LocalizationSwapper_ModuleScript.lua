-- Object: ReplicatedStorage.LocalizationSwapper
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v1 = {}
local v_u_2 = game:GetService("LocalizationService")
local v3 = game:GetService("ReplicatedStorage")
local v_u_4 = game:GetService("Players").LocalPlayer
local v_u_5 = "en-us"
if not game:GetService("RunService"):IsClient() then
	error("LocalizationSwapper should not be used on the server", 2)
end
local v_u_6 = v3:FindFirstChild("Localization Assets", true)
if not v_u_6 then
	error("Could not find descendant \'Localization Assets\' to use for asset swapping!", 2)
end
local v_u_7 = v_u_6:FindFirstChild("default")
if not v_u_7 then
	warn("Default directory not found, creating empty one and continuing")
	v_u_7 = Instance.new("Folder")
	v_u_7.Name = "default"
	v_u_7.Parent = v_u_6
end
function v1.SetLocale(_, p8) -- name: SetLocale
	-- upvalues: (ref) v_u_5
	if typeof(p8) ~= "string" then
		error("bad argument #1 to \'SetLocale\' (string expected, got " .. typeof(p8) .. ")", 2)
	end
	v_u_5 = p8
end
function v1.SwapForCurrentLocale(_, p9, p10) -- name: SwapForCurrentLocale
	-- upvalues: (copy) v_u_6, (ref) v_u_5, (ref) v_u_7
	if typeof(p9) == "Instance" then
		if typeof(p10) ~= "string" then
			error("bad argument #2 to \'SwapForCurrentLocale\' (string expected, got " .. typeof(p10) .. ")", 2)
		end
	else
		error("bad argument #1 to \'SwapForCurrentLocale\' (Instance expected, got " .. typeof(p9) .. ")", 2)
	end
	local v11 = (v_u_6:FindFirstChild(v_u_5) or v_u_7):FindFirstChild(p10)
	if not v11 then
		return p9
	end
	local v12 = v11:Clone()
	local v13 = nil
	if p9:IsA("Model") and p9.PrimaryPart then
		v13 = p9:GetPrimaryPartCFrame()
	elseif p9:IsA("BasePart") then
		v13 = p9.CFrame
	end
	if v13 then
		if v12:IsA("Model") and v12.PrimaryPart then
			v12:SetPrimaryPartCFrame(v13)
		elseif v12:IsA("BasePart") then
			v12.CFrame = v13
		end
	end
	v12.Name = p9.Name
	v12.Parent = p9.Parent
	p9:Destroy()
	return v12
end
function v1.GetForCurrentLocale(_, p14) -- name: GetForCurrentLocale
	-- upvalues: (copy) v_u_6, (ref) v_u_5, (ref) v_u_7
	if typeof(p14) ~= "string" then
		error("bad argument #1 to \'GetForCurrentLocale\' (string expected, got " .. typeof(p14) .. ")", 2)
	end
	local v15 = v_u_6:FindFirstChild(v_u_5)
	local v16 = v15 and v15:FindFirstChild(p14)
	if v16 then
		return v16:Clone()
	end
	local v17 = v_u_7:FindFirstChild(p14)
	if v17 then
		return v17:Clone()
	end
end
function v1.RemoveForLocales(_, p18, p19) -- name: RemoveForLocales
	-- upvalues: (ref) v_u_5
	if typeof(p18) == "table" then
		if typeof(p19) ~= "Instance" then
			error("bad argument #2 to \'RemoveForLocales\' (Instance expected, got " .. typeof(p19) .. ")", 2)
		end
	else
		error("bad argument #1 to \'RemoveForLocales\' (table expected, got " .. typeof(p18) .. ")", 2)
	end
	for _, v20 in pairs(p18) do
		if v_u_5 ~= v20 then
			continue
		end
		p19:Destroy()
		return true
	end
	return false
end
function v1.InsertForLocales(_, p21, p22, p23, p24) -- name: InsertForLocales
	-- upvalues: (ref) v_u_5, (copy) v_u_6, (ref) v_u_7
	if typeof(p21) == "table" then
		if typeof(p22) == "string" then
			if p23 == nil or typeof(p23) == "Instance" then
				if p24 ~= nil and typeof(p24) ~= "CFrame" then
					error("bad argument #4 to \'InsertForLocales\' (CFrame expected, got " .. typeof(p24) .. ")", 2)
				end
			else
				error("bad argument #3 to \'InsertForLocales\' (Instance expected, got " .. typeof(p23) .. ")", 2)
			end
		else
			error("bad argument #2 to \'InsertForLocales\' (string expected, got " .. typeof(p22) .. ")", 2)
		end
	else
		error("bad argument #1 to \'InsertForLocales\' (table expected, got " .. typeof(p21) .. ")", 2)
	end
	local v25 = false
	for _, v26 in pairs(p21) do
		if v_u_5 ~= v26 then
			continue
		end
		v25 = true
	end
	if v25 then
		local v27 = (v_u_6:FindFirstChild(v_u_5) or v_u_7):FindFirstChild(p22)
		if v27 then
			local v28 = v27:Clone()
			if p24 then
				if v28:IsA("Model") then
					if v28.PrimaryPart then
						v28:SetPrimaryPartCFrame(p24)
					else
						warn("[LocalizationSwapper] Cannot apply CFrame to inserted copy of \'" .. p22 .. "\' because it has no PrimaryPart set")
					end
				elseif v28:IsA("BasePart") then
					v28.CFrame = p24
				else
					warn("[LocalizationSwapper] Cannot apply CFrame to inserted copy of \'" .. p22 .. "\' because it is not a Model/Instance")
				end
			end
			v28.Parent = p23
			return v28
		end
		warn("[LocalizationSwapper] No asset with name \'" .. v27 .. "\' exists for locale \'" .. v_u_5 .. "\' to place down")
	end
end
local v29, v30 = pcall(function()
	-- upvalues: (copy) v_u_2, (copy) v_u_4
	return v_u_2:GetTranslatorForPlayer(v_u_4)
end)
if v29 then
	v1:SetLocale(v30.LocaleId)
else
	warn("[LocalizationSwapper] Initializing locale for local player failed!")
end
return v1