-- Object: StarterPlayer.StarterPlayerScripts.ClientUserSettings
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = game.ReplicatedStorage:WaitForChild("Interaction"):WaitForChild("UpdateUserSettings")
local v_u_2 = Instance.new("BindableEvent")
local v_u_3 = Instance.new("BindableEvent")
local v4 = {}
local v_u_5 = {}
local v_u_6 = {}
v4.SettingsUpdated = v_u_2.Event
v4.PermissionsUpdated = v_u_3.Event
function v4.GetSettings() -- name: GetSettings
	-- upvalues: (ref) v_u_5
	return v_u_5
end
function v4.GetPermissions() -- name: GetPermissions
	-- upvalues: (ref) v_u_6
	return v_u_6
end
function v4.SendUpdate(p7, ...) -- name: SendUpdate
	-- upvalues: (copy) v_u_1
	v_u_1:FireServer(p7, ...)
end
local function v10(p8, p9) -- name: updateFired
	-- upvalues: (ref) v_u_5, (copy) v_u_2, (ref) v_u_6, (copy) v_u_3
	if p8 == "LocalUserSettings" then
		v_u_5 = p9
		v_u_2:Fire(p9)
	elseif p8 == "Permissions" then
		v_u_6 = p9
		v_u_3:Fire(p9)
	end
end
v_u_1.OnClientEvent:Connect(v10)
return v4