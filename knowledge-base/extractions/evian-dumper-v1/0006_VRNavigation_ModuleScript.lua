-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.ControlModule.VRNavigation
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("VRService")
local v_u_2 = game:GetService("UserInputService")
local v_u_3 = game:GetService("RunService")
local v4 = game:GetService("Players")
local v_u_5 = game:GetService("PathfindingService")
local v_u_6 = game:GetService("ContextActionService")
local v_u_7 = game:GetService("StarterGui")
local v_u_8 = nil
local v_u_9 = v4.LocalPlayer
local v_u_10 = Instance.new("BindableEvent")
v_u_10.Name = "MovementUpdate"
v_u_10.Parent = script
coroutine.wrap(function()
	-- upvalues: (ref) v_u_8
	local v11 = script.Parent:WaitForChild("PathDisplay")
	if v11 then
		v_u_8 = require(v11)
	end
end)()
local v_u_12 = require(script.Parent:WaitForChild("BaseCharacterController"))
local v_u_13 = setmetatable({}, v_u_12)
v_u_13.__index = v_u_13
function v_u_13.new(p14) -- name: new
	-- upvalues: (copy) v_u_12, (copy) v_u_13
	local v15 = v_u_12.new()
	local v16 = v_u_13
	local v17 = setmetatable(v15, v16)
	v17.CONTROL_ACTION_PRIORITY = p14
	v17.navigationRequestedConn = nil
	v17.heartbeatConn = nil
	v17.currentDestination = nil
	v17.currentPath = nil
	v17.currentPoints = nil
	v17.currentPointIdx = 0
	v17.expectedTimeToNextPoint = 0
	v17.timeReachedLastPoint = tick()
	v17.moving = false
	v17.isJumpBound = false
	v17.moveLatch = false
	v17.userCFrameEnabledConn = nil
	return v17
end
function v_u_13.SetLaserPointerMode(_, p_u_18) -- name: SetLaserPointerMode
	-- upvalues: (copy) v_u_7
	local function v19()
		-- upvalues: (ref) v_u_7, (copy) p_u_18
		v_u_7:SetCore("VRLaserPointerMode", p_u_18)
	end
	pcall(v19)
end
function v_u_13.GetLocalHumanoid(_) -- name: GetLocalHumanoid
	-- upvalues: (copy) v_u_9
	local v20 = v_u_9.Character
	if v20 then
		for _, v21 in pairs(v20:GetChildren()) do
			if not v21:IsA("Humanoid") then
				continue
			end
			return v21
		end
		return nil
	end
end
function v_u_13.HasBothHandControllers(_) -- name: HasBothHandControllers
	-- upvalues: (copy) v_u_1
	local v22 = v_u_1:GetUserCFrameEnabled(Enum.UserCFrame.RightHand)
	if v22 then
		v22 = v_u_1:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand)
	end
	return v22
end
function v_u_13.HasAnyHandControllers(_) -- name: HasAnyHandControllers
	-- upvalues: (copy) v_u_1
	return v_u_1:GetUserCFrameEnabled(Enum.UserCFrame.RightHand) or v_u_1:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand)
end
function v_u_13.IsMobileVR(_) -- name: IsMobileVR
	-- upvalues: (copy) v_u_2
	return v_u_2.TouchEnabled
end
function v_u_13.HasGamepad(_) -- name: HasGamepad
	-- upvalues: (copy) v_u_2
	return v_u_2.GamepadEnabled
end
function v_u_13.ShouldUseNavigationLaser(p23) -- name: ShouldUseNavigationLaser
	if p23:IsMobileVR() then
		return true
	elseif p23:HasBothHandControllers() then
		return false
	else
		return p23:HasAnyHandControllers() and true or not p23:HasGamepad()
	end
end
function v_u_13.StartFollowingPath(p24, p25) -- name: StartFollowingPath
	-- upvalues: (copy) v_u_10
	currentPath = p25
	currentPoints = currentPath:GetPointCoordinates()
	currentPointIdx = 1
	moving = true
	timeReachedLastPoint = tick()
	local v26 = p24:GetLocalHumanoid()
	if v26 and (v26.Torso and #currentPoints >= 1) then
		expectedTimeToNextPoint = (currentPoints[1] - v26.Torso.Position).magnitude / v26.WalkSpeed
	end
	v_u_10:Fire("targetPoint", p24.currentDestination)
end
function v_u_13.GoToPoint(p27, p28) -- name: GoToPoint
	-- upvalues: (copy) v_u_10
	currentPath = true
	currentPoints = { p28 }
	currentPointIdx = 1
	moving = true
	local v29 = p27:GetLocalHumanoid()
	local v30 = (v29.Torso.Position - p28).magnitude / v29.WalkSpeed
	timeReachedLastPoint = tick()
	expectedTimeToNextPoint = v30
	v_u_10:Fire("targetPoint", p28)
end
function v_u_13.StopFollowingPath(p31) -- name: StopFollowingPath
	currentPath = nil
	currentPoints = nil
	currentPointIdx = 0
	moving = false
	p31.moveVector = Vector3.new(0, 0, 0)
end
function v_u_13.TryComputePath(_, p32, p33) -- name: TryComputePath
	-- upvalues: (copy) v_u_5
	local v34 = nil
	local v35 = 0
	while not v34 and v35 < 5 do
		v34 = v_u_5:ComputeSmoothPathAsync(p32, p33, 200)
		v35 = v35 + 1
		if v34.Status == Enum.PathStatus.ClosestNoPath or v34.Status == Enum.PathStatus.ClosestOutOfRange then
			return nil
		end
		if v34 and v34.Status == Enum.PathStatus.FailStartNotEmpty then
			p32 = p32 + (p33 - p32).unit
			v34 = nil
		end
		if not v34 or v34.Status ~= Enum.PathStatus.FailFinishNotEmpty then
			continue
		end
		p33 = p33 + Vector3.new(0, 1, 0)
		v34 = nil
	end
	return v34
end
function v_u_13.OnNavigationRequest(p36, p37, _) -- name: OnNavigationRequest
	-- upvalues: (ref) v_u_8
	local v38 = p37.p
	local v39 = p36.currentDestination
	local v40 = v38.x
	local v41
	if v40 == v40 and v40 ~= (1 / 0) then
		v41 = v40 ~= (-1 / 0)
	else
		v41 = false
	end
	if v41 then
		local v42 = v38.y
		if v42 == v42 and v42 ~= (1 / 0) then
			v41 = v42 ~= (-1 / 0)
		else
			v41 = false
		end
		if v41 then
			local v43 = v38.z
			if v43 == v43 and v43 ~= (1 / 0) then
				v41 = v43 ~= (-1 / 0)
			else
				v41 = false
			end
		end
	end
	if v41 then
		p36.currentDestination = v38
		local v44 = p36:GetLocalHumanoid()
		if v44 and v44.Torso then
			local v45 = v44.Torso.Position
			if (p36.currentDestination - v45).magnitude < 12 then
				p36:GoToPoint(p36.currentDestination)
			elseif v39 and (p36.currentDestination - v39).magnitude <= 4 then
				if moving then
					p36.currentPoints[#currentPoints] = p36.currentDestination
					return
				end
				p36:GoToPoint(p36.currentDestination)
			else
				local v46 = p36:TryComputePath(v45, p36.currentDestination)
				if v46 then
					p36:StartFollowingPath(v46)
					if v_u_8 then
						v_u_8.setCurrentPoints(p36.currentPoints)
						v_u_8.renderPath()
						return
					end
				else
					p36:StopFollowingPath()
					if v_u_8 then
						v_u_8.clearRenderedPath()
						return
					end
				end
			end
		else
			return
		end
	else
		return
	end
end
function v_u_13.OnJumpAction(p47, _, p48, _) -- name: OnJumpAction
	if p48 == Enum.UserInputState.Begin then
		p47.isJumping = true
	end
	return Enum.ContextActionResult.Sink
end
function v_u_13.BindJumpAction(p_u_49, p50) -- name: BindJumpAction
	-- upvalues: (copy) v_u_6
	if p50 then
		if not p_u_49.isJumpBound then
			p_u_49.isJumpBound = true
			v_u_6:BindActionAtPriority("VRJumpAction", function()
				-- upvalues: (copy) p_u_49
				return p_u_49:OnJumpAction()
			end, false, p_u_49.CONTROL_ACTION_PRIORITY, Enum.KeyCode.ButtonA)
			return
		end
	elseif p_u_49.isJumpBound then
		p_u_49.isJumpBound = false
		v_u_6:UnbindAction("VRJumpAction")
	end
end
function v_u_13.ControlCharacterGamepad(p51, _, p52, p53) -- name: ControlCharacterGamepad
	-- upvalues: (ref) v_u_8, (copy) v_u_10
	if p53.KeyCode == Enum.KeyCode.Thumbstick1 then
		if p52 ~= Enum.UserInputState.Cancel then
			if p52 == Enum.UserInputState.End then
				p51.moveVector = Vector3.new(0, 0, 0)
				if p51:ShouldUseNavigationLaser() then
					p51:BindJumpAction(false)
					p51:SetLaserPointerMode("Navigation")
				end
				if p51.moveLatch then
					p51.moveLatch = false
					v_u_10:Fire("offtrack")
				end
			else
				p51:StopFollowingPath()
				if v_u_8 then
					v_u_8.clearRenderedPath()
				end
				if p51:ShouldUseNavigationLaser() then
					p51:BindJumpAction(true)
					p51:SetLaserPointerMode("Hidden")
				end
				if p53.Position.magnitude > 0.22 then
					local v54 = p53.Position.X
					local v55 = -p53.Position.Y
					p51.moveVector = Vector3.new(v54, 0, v55)
					if p51.moveVector.magnitude > 0 then
						local v56 = p51.moveVector.unit
						local v57 = p53.Position.magnitude
						p51.moveVector = v56 * math.min(1, v57)
					end
					p51.moveLatch = true
				end
			end
			return Enum.ContextActionResult.Sink
		end
		p51.moveVector = Vector3.new(0, 0, 0)
	end
end
function v_u_13.OnHeartbeat(p58, p59) -- name: OnHeartbeat
	-- upvalues: (ref) v_u_8, (copy) v_u_10
	local v60 = p58.moveVector
	local v61 = p58:GetLocalHumanoid()
	if v61 and v61.Torso then
		if p58.moving and p58.currentPoints then
			local v62 = v61.Torso.Position
			local v63 = (currentPoints[1] - v62) * Vector3.new(1, 0, 1)
			local v64 = v63.magnitude
			local v65 = v63 / v64
			if v64 < 1 then
				local v66 = currentPoints[1]
				local v67 = 0
				for v68, v69 in pairs(currentPoints) do
					if v68 == 1 then
						continue
					end
					v67 = v67 + (v69 - v66).magnitude / v61.WalkSpeed
					v66 = v69
				end
				table.remove(currentPoints, 1)
				currentPointIdx = currentPointIdx + 1
				if #currentPoints == 0 then
					p58:StopFollowingPath()
					if v_u_8 then
						v_u_8.clearRenderedPath()
					end
					return
				end
				if v_u_8 then
					v_u_8.setCurrentPoints(currentPoints)
					v_u_8.renderPath()
				end
				expectedTimeToNextPoint = (currentPoints[1] - v62).magnitude / v61.WalkSpeed
				timeReachedLastPoint = tick()
			else
				local v70 = { game.Players.LocalPlayer.Character, workspace.CurrentCamera }
				local v71 = Ray.new(v62 - Vector3.new(0, 1, 0), v65 * 3)
				local v72, v73, _ = workspace:FindPartOnRayWithIgnoreList(v71, v70)
				if v72 then
					local v74 = Ray.new(v73 + v65 * 0.5 + Vector3.new(0, 100, 0), Vector3.new(-0, -100, -0))
					local _, v75, _ = workspace:FindPartOnRayWithIgnoreList(v74, v70)
					local v76 = v75.Y - v62.Y
					if v76 < 6 and v76 > -2 then
						v61.Jump = true
					end
				end
				if tick() - timeReachedLastPoint > expectedTimeToNextPoint + 2 then
					p58:StopFollowingPath()
					if v_u_8 then
						v_u_8.clearRenderedPath()
					end
					v_u_10:Fire("offtrack")
				end
				v60 = p58.moveVector:Lerp(v65, p59 * 10)
			end
		end
		local v77 = v60.x
		local v78
		if v77 == v77 and v77 ~= (1 / 0) then
			v78 = v77 ~= (-1 / 0)
		else
			v78 = false
		end
		if v78 then
			local v79 = v60.y
			if v79 == v79 and v79 ~= (1 / 0) then
				v78 = v79 ~= (-1 / 0)
			else
				v78 = false
			end
			if v78 then
				local v80 = v60.z
				if v80 == v80 and v80 ~= (1 / 0) then
					v78 = v80 ~= (-1 / 0)
				else
					v78 = false
				end
			end
		end
		if v78 then
			p58.moveVector = v60
		end
	end
end
function v_u_13.OnUserCFrameEnabled(p81) -- name: OnUserCFrameEnabled
	if p81:ShouldUseNavigationLaser() then
		p81:BindJumpAction(false)
		p81:SetLaserPointerMode("Navigation")
	else
		p81:BindJumpAction(true)
		p81:SetLaserPointerMode("Hidden")
	end
end
function v_u_13.Enable(p_u_82, p83) -- name: Enable
	-- upvalues: (copy) v_u_1, (copy) v_u_3, (copy) v_u_6
	p_u_82.moveVector = Vector3.new(0, 0, 0)
	p_u_82.isJumping = false
	if p83 then
		p_u_82.navigationRequestedConn = v_u_1.NavigationRequested:Connect(function(p84, p85)
			-- upvalues: (copy) p_u_82
			p_u_82:OnNavigationRequest(p84, p85)
		end)
		p_u_82.heartbeatConn = v_u_3.Heartbeat:Connect(function(p86)
			-- upvalues: (copy) p_u_82
			p_u_82:OnHeartbeat(p86)
		end)
		v_u_6:BindAction("MoveThumbstick", function(p87, p88, p89)
			-- upvalues: (copy) p_u_82
			return p_u_82:ControlCharacterGamepad(p87, p88, p89)
		end, false, p_u_82.CONTROL_ACTION_PRIORITY, Enum.KeyCode.Thumbstick1)
		v_u_6:BindActivate(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonR2)
		p_u_82.userCFrameEnabledConn = v_u_1.UserCFrameEnabled:Connect(function()
			-- upvalues: (copy) p_u_82
			p_u_82:OnUserCFrameEnabled()
		end)
		p_u_82:OnUserCFrameEnabled()
		v_u_1:SetTouchpadMode(Enum.VRTouchpad.Left, Enum.VRTouchpadMode.VirtualThumbstick)
		v_u_1:SetTouchpadMode(Enum.VRTouchpad.Right, Enum.VRTouchpadMode.ABXY)
		p_u_82.enabled = true
	else
		p_u_82:StopFollowingPath()
		v_u_6:UnbindAction("MoveThumbstick")
		v_u_6:UnbindActivate(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonR2)
		p_u_82:BindJumpAction(false)
		p_u_82:SetLaserPointerMode("Disabled")
		if p_u_82.navigationRequestedConn then
			p_u_82.navigationRequestedConn:Disconnect()
			p_u_82.navigationRequestedConn = nil
		end
		if p_u_82.heartbeatConn then
			p_u_82.heartbeatConn:Disconnect()
			p_u_82.heartbeatConn = nil
		end
		if p_u_82.userCFrameEnabledConn then
			p_u_82.userCFrameEnabledConn:Disconnect()
			p_u_82.userCFrameEnabledConn = nil
		end
		p_u_82.enabled = false
	end
end
return v_u_13