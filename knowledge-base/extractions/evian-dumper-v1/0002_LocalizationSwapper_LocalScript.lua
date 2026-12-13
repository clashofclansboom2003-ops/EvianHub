-- Object: StarterPlayer.StarterPlayerScripts.LocalizationSwapper
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("LocalizationService")
local v2 = game:GetService("CollectionService")
local v3 = require(game.ReplicatedStorage:WaitForChild("ChinaPolicyService"))
require(game.ReplicatedStorage.Ragdoll)
local v_u_4 = game.Players.LocalPlayer
local v5 = v_u_4.LocaleId ~= "en-us"
if v5 then
	task.wait(1)
	if not pcall(function()
		-- upvalues: (copy) v_u_1, (copy) v_u_4
		local v6 = v_u_1:GetTranslatorForPlayer(v_u_4):Translate(game, "Blueprints") == "Blueprints"
		assert(not v6, "Bad")
	end) then
		v5 = false
	end
end
local v7 = v3:WaitForReady() and true or v5
local v8 = v2:GetTagged("LocalizedAssetDefault")
local v9 = v2:GetTagged("LocalizedAssetSwap")
if v7 then
	for _, v10 in pairs(v8) do
		v10:Destroy()
	end
	v2:GetInstanceAddedSignal("LocalizedAssetDefault"):Connect(function(p11)
		p11:Destroy()
	end)
else
	for _, v12 in pairs(v9) do
		v12:Destroy()
	end
	v2:GetInstanceAddedSignal("LocalizedAssetSwap"):Connect(function(p13)
		p13:Destroy()
	end)
end
require(game.ReplicatedStorage.Ragdoll)