-- Object: Players.Rvlxzzzzz23.PlayerGui.OnboardingGUI.OnboardingClient.CameraFly
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = game.ReplicatedStorage.Notices.SendUserNotice
local v_u_2 = script.Parent.Parent.Parent:WaitForChild("MenuGUI"):WaitForChild("Open")
local v_u_3 = workspace.CurrentCamera
local v_u_4 = {
	["Active"] = false
}
local v_u_5 = false
local v_u_6 = false
local v_u_7 = nil
local v_u_8 = 0
local v_u_9 = {
	{
		["Text"] = "To find glowing fir, come this way.",
		["CFrame"] = nil,
		["CFrame"] = script.Passage.CFrame
	},
	{
		["Text"] = "Drop off the glowing fir at the cabin, here.",
		["CFrame"] = nil,
		["CFrame"] = script.Cabin.CFrame
	}
}
local v_u_10 = nil
function flyCameraTo(p11, p12) -- name: flyCameraTo
	-- upvalues: (ref) v_u_6, (ref) v_u_10, (copy) v_u_3
	v_u_6 = true
	local v13 = tick()
	if not p12 then
		v_u_10 = v13
	end
	local v14 = (p11.p - v_u_3.CoordinateFrame.p).magnitude
	if v14 > 500 and not p12 then
		flyCameraTo(CFrame.new(0, 100, 0) * CFrame.new(v_u_3.CFrame.p, p11.p), true)
		local v15 = CFrame.new(v_u_3.CFrame.p, p11.p) * CFrame.new(0, 0, -v14 + 350)
		if v_u_10 == v13 then
			flyCameraTo(v15, true)
		end
		if v_u_10 == v13 then
			flyCameraTo(p11, true)
		end
	else
		local v16 = v14 / 200
		print(v16)
		if v16 > 1.8 then
			v16 = v16 / 2
		end
		v_u_3.CameraType = Enum.CameraType.Scriptable
		v_u_3.CameraSubject = nil
		v_u_3:Interpolate(p11, p11 * CFrame.new(0, 0, -50), v16)
		task.wait(v16)
	end
	v_u_6 = false
end
function v_u_4.Initiate(_) -- name: Initiate
	-- upvalues: (ref) v_u_7, (copy) v_u_3, (copy) v_u_2, (copy) v_u_4
	local v17 = game.Players.LocalPlayer.Character or game.Players.LocalPlayer.CharacterAdded:wait()
	local v18 = v17.Humanoid.WalkSpeed
	v17.Humanoid.WalkSpeed = 0
	v_u_7 = v_u_3.CFrame
	v_u_3.CameraType = Enum.CameraType.Scriptable
	v_u_3.CameraSubject = nil
	v_u_2.Visible = false
	v_u_4.Active = true
	v_u_4:Next()
	flyCameraTo(v_u_7)
	v_u_3.CameraType = Enum.CameraType.Custom
	v_u_3.CameraSubject = game.Players.LocalPlayer.Character.Humanoid
	v_u_2.Visible = true
	v_u_4.Active = false
	v17.Humanoid.WalkSpeed = v17.Humanoid.WalkSpeed + v18
end
function v_u_4.Next(_) -- name: Next
	-- upvalues: (ref) v_u_5, (ref) v_u_8, (copy) v_u_9, (copy) v_u_1, (ref) v_u_6
	v_u_5 = false
	v_u_8 = v_u_8 + 1
	if v_u_8 == #v_u_9 then
		v_u_1:Fire(v_u_9[v_u_8].Text, nil, "RestartCamera", true)
	else
		v_u_1:Fire(v_u_9[v_u_8].Text, nil, "CameraNext", true)
	end
	flyCameraTo(v_u_9[v_u_8].CFrame)
	task.wait()
	while script.Parent.Parent.Parent.NoticeGUI.Notice.Visible or (v_u_5 or v_u_6) do
		task.wait()
	end
end
function v_u_4.Restart(_) -- name: Restart
	-- upvalues: (ref) v_u_10, (ref) v_u_5, (ref) v_u_8, (copy) v_u_4
	v_u_10 = tick()
	v_u_5 = true
	v_u_8 = 0
	v_u_4:Next()
end
return v_u_4