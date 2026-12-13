-- Object: StarterGui.LoadSaveGUI.SlotList.Main.ModeratePlayer.ModeratePlayer
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game.Players.LocalPlayer
local v2 = script.Parent.KickPlayer
local v_u_3 = script.Parent.KickMessage
local v_u_4 = script.Parent.BanPlayer
local v_u_5 = script.Parent.BanMessage
local v_u_6 = script.Parent.UnbanPlayer
local v_u_7 = 0
local v_u_8 = ""
local v_u_9 = nil
function updateId(p10) -- name: updateId
	-- upvalues: (ref) v_u_7, (copy) v_u_1, (copy) v_u_3, (copy) v_u_5, (ref) v_u_8, (ref) v_u_9, (copy) v_u_4, (copy) v_u_6
	v_u_7 = p10
	script.Parent.Visible = p10 ~= v_u_1.userId
	v_u_3.Text = ""
	v_u_5.Text = ""
	v_u_8 = game.Players:GetNameFromUserIdAsync(v_u_7)
	if v_u_9 == nil then
		local v11 = game.ReplicatedStorage.Transactions.GetPermissions:InvokeServer() or {}
		v_u_9 = (v11["LegacyModeration.Kick"] or (v11["LegacyModeration.Ban"] or v11["LegacyModeration.Unban"])) == true
	end
	if p10 ~= v_u_1.userId and v_u_9 then
		v_u_4.Visible = false
		v_u_5.Visible = false
		v_u_6.Visible = false
		local v12, v13 = game.ReplicatedStorage.Transactions.GetMod:InvokeServer(p10)
		v_u_6.Visible = v12
		v_u_4.Visible = not v12
		v_u_5.Text = v13
		v_u_5.Visible = true
	end
end
script.Parent.Parent.Parent.Parent.LoadSaveClient.IdChanged.Event:connect(updateId)
script.Parent.Visible = false
local v_u_14 = v_u_8
local v_u_15 = v_u_7
for _, v_u_16 in pairs({
	{
		["button"] = nil,
		["message"] = nil,
		["type"] = "Kick",
		["button"] = v2,
		["message"] = v_u_3
	},
	{
		["button"] = nil,
		["message"] = nil,
		["type"] = "Ban",
		["button"] = v_u_4,
		["message"] = v_u_5
	},
	{
		["button"] = nil,
		["type"] = "Unban",
		["button"] = v_u_6
	}
}) do
	local v_u_17 = v_u_16.button
	local v_u_18 = v_u_17.BackgroundColor3
	local v_u_19 = v_u_17.Text
	local v_u_20 = false
	v_u_17.MouseButton1Click:connect(function()
		-- upvalues: (ref) v_u_20, (copy) v_u_17, (ref) v_u_15, (ref) v_u_14, (copy) v_u_16, (copy) v_u_19, (copy) v_u_18
		if not v_u_20 then
			v_u_20 = true
			v_u_17.Text = "Submitting..."
			v_u_17.BackgroundColor3 = Color3.new(0.4, 0.4, 0.4)
			local v21 = game.ReplicatedStorage.Transactions.SetMod
			local v22 = v_u_15
			local v23 = v_u_14
			local v24 = v_u_16.type
			local v25 = v_u_16.message
			if v25 then
				v25 = v_u_16.message.Text
			end
			v21:InvokeServer(v22, v23, v24, v25)
			updateId(v_u_15)
			task.wait()
			v_u_17.Text = v_u_19
			v_u_17.BackgroundColor3 = v_u_18
			v_u_20 = false
		end
	end)
end