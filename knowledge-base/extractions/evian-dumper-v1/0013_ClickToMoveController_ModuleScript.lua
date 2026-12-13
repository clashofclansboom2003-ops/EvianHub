-- Object: StarterPlayer.StarterPlayerScripts.PlayerModule.ControlModule.ClickToMoveController
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("UserInputService")
local v_u_2 = game:GetService("PathfindingService")
local v_u_3 = game:GetService("Players")
game:GetService("Debris")
local v_u_4 = game:GetService("StarterGui")
local v_u_5 = game:GetService("Workspace")
local v_u_6 = game:GetService("CollectionService")
local v_u_7 = game:GetService("GuiService")
local v_u_8 = true
local v_u_9 = true
local v_u_10 = false
local v_u_11 = 1
local v_u_12 = 8
local v_u_13 = {
	[Enum.KeyCode.W] = true,
	[Enum.KeyCode.A] = true,
	[Enum.KeyCode.S] = true,
	[Enum.KeyCode.D] = true,
	[Enum.KeyCode.Up] = true,
	[Enum.KeyCode.Down] = true
}
local v14, v15 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserNavigationClickToMoveSkipPassedWaypoints")
end)
local v_u_16 = v14 and v15
local v_u_17 = v_u_3.LocalPlayer
local v_u_18 = require(script.Parent:WaitForChild("ClickToMoveDisplay"))
local v_u_19 = {}
local function v_u_22(p20) -- name: FindCharacterAncestor
	-- upvalues: (copy) v_u_22
	if p20 then
		local v21 = p20:FindFirstChildOfClass("Humanoid")
		if v21 then
			return p20, v21
		else
			return v_u_22(p20.Parent)
		end
	else
		return
	end
end
v_u_19.FindCharacterAncestor = v_u_22
local function v_u_33(p23, p24, p25) -- name: Raycast
	-- upvalues: (copy) v_u_5, (copy) v_u_22, (copy) v_u_33
	local v26 = p25 or {}
	local v27, v28, v29, v30 = v_u_5:FindPartOnRayWithIgnoreList(p23, v26)
	if not v27 then
		return nil, nil
	end
	if p24 and v27.CanCollide == false then
		local v31 = not v27 or v27:FindFirstChildOfClass("Humanoid")
		if not v31 then
			local v32
			v32, v31 = v_u_22(v27.Parent)
		end
		if v31 == nil then
			table.insert(v26, v27)
			return v_u_33(p23, p24, v26)
		end
	end
	return v27, v28, v29, v30
end
v_u_19.Raycast = v_u_33
local v_u_34 = {}
local v_u_35 = nil
local v_u_36 = nil
local v_u_37 = nil
local v_u_38 = nil
local function v_u_49(p39) -- name: UpdateIgnoreTag
	-- upvalues: (ref) v_u_36, (ref) v_u_37, (ref) v_u_38, (ref) v_u_35, (copy) v_u_17, (copy) v_u_6
	if p39 ~= v_u_36 then
		if v_u_37 then
			v_u_37:Disconnect()
			v_u_37 = nil
		end
		if v_u_38 then
			v_u_38:Disconnect()
			v_u_38 = nil
		end
		v_u_36 = p39
		local v40 = {}
		local v41 = v_u_17
		if v41 then
			v41 = v_u_17.Character
		end
		__set_list(v40, 1, {v41})
		v_u_35 = v40
		if v_u_36 ~= nil then
			local v42 = v_u_6:GetTagged(v_u_36)
			for _, v43 in ipairs(v42) do
				local v44 = v_u_35
				table.insert(v44, v43)
			end
			v_u_37 = v_u_6:GetInstanceAddedSignal(v_u_36):Connect(function(p45)
				-- upvalues: (ref) v_u_35
				local v46 = v_u_35
				table.insert(v46, p45)
			end)
			v_u_38 = v_u_6:GetInstanceRemovedSignal(v_u_36):Connect(function(p47)
				-- upvalues: (ref) v_u_35
				for v48 = 1, #v_u_35 do
					if v_u_35[v48] ~= p47 then
						continue
					end
					v_u_35[v48] = v_u_35[#v_u_35]
					table.remove(v_u_35)
					return
				end
			end)
		end
	end
end
local function v_u_114(p50, p51, p52) -- name: Pather
	-- upvalues: (ref) v_u_10, (copy) v_u_17, (copy) v_u_34, (ref) v_u_11, (copy) v_u_2, (ref) v_u_8, (copy) v_u_18, (ref) v_u_12, (copy) v_u_16, (copy) v_u_5, (ref) v_u_35
	local v_u_53 = {}
	local v54
	if p52 == nil then
		v54 = v_u_10
		p52 = true
	else
		v54 = p52
	end
	v_u_53.Cancelled = false
	v_u_53.Started = false
	v_u_53.Finished = Instance.new("BindableEvent")
	v_u_53.PathFailed = Instance.new("BindableEvent")
	v_u_53.PathComputing = false
	v_u_53.PathComputed = false
	v_u_53.OriginalTargetPoint = p50
	v_u_53.TargetPoint = p50
	v_u_53.TargetSurfaceNormal = p51
	v_u_53.DiedConn = nil
	v_u_53.SeatedConn = nil
	v_u_53.BlockedConn = nil
	v_u_53.TeleportedConn = nil
	v_u_53.CurrentPoint = 0
	v_u_53.HumanoidOffsetFromPath = Vector3.new(0, 0, 0)
	v_u_53.CurrentWaypointPosition = nil
	v_u_53.CurrentWaypointPlaneNormal = Vector3.new(0, 0, 0)
	v_u_53.CurrentWaypointPlaneDistance = 0
	v_u_53.CurrentWaypointNeedsJump = false
	v_u_53.CurrentHumanoidPosition = Vector3.new(0, 0, 0)
	v_u_53.CurrentHumanoidVelocity = 0
	v_u_53.NextActionMoveDirection = Vector3.new(0, 0, 0)
	v_u_53.NextActionJump = false
	v_u_53.Timeout = 0
	local v55 = v_u_17
	local v56
	if v55 then
		v56 = v55.Character
	else
		v56 = v55
	end
	local v57
	if v56 then
		v57 = v_u_34[v55]
		if not v57 or v57.Parent ~= v56 then
			v_u_34[v55] = nil
			v57 = v56:FindFirstChildOfClass("Humanoid")
			if v57 then
				v_u_34[v55] = v57
			end
		end
	else
		v57 = nil
	end
	v_u_53.Humanoid = v57
	v_u_53.OriginPoint = nil
	v_u_53.AgentCanFollowPath = false
	v_u_53.DirectPath = false
	v_u_53.DirectPathRiseFirst = false
	local v58 = v_u_53.Humanoid
	if v58 then
		v58 = v_u_53.Humanoid.RootPart
	end
	if v58 then
		v_u_53.OriginPoint = v58.CFrame.p
		local v59 = 2
		local v60 = 5
		local v61 = true
		local v62 = v_u_53.Humanoid.SeatPart
		if v62 and v62:IsA("VehicleSeat") then
			local v63 = v62:FindFirstAncestorOfClass("Model")
			if v63 then
				local v64 = v63.PrimaryPart
				v63.PrimaryPart = v62
				if p52 then
					local v65 = v63:GetExtentsSize()
					local v66 = v_u_11 * 0.5
					local v67 = v65.X * v65.X + v65.Z * v65.Z
					v59 = v66 * math.sqrt(v67)
					v60 = v_u_11 * v65.Y
					v_u_53.AgentCanFollowPath = true
					v_u_53.DirectPath = p52
					v61 = false
				end
				v63.PrimaryPart = v64
			end
		else
			local v68 = v_u_17
			if v68 then
				v68 = v_u_17.Character
			end
			local v69 = v68:GetExtentsSize()
			local v70 = v_u_11 * 0.5
			local v71 = v69.X * v69.X + v69.Z * v69.Z
			v59 = v70 * math.sqrt(v71)
			v60 = v_u_11 * v69.Y
			v61 = v_u_53.Humanoid.JumpPower > 0
			v_u_53.AgentCanFollowPath = true
			v_u_53.DirectPath = v54
			v_u_53.DirectPathRiseFirst = v_u_53.Humanoid.Sit
		end
		v_u_53.pathResult = v_u_2:CreatePath({
			["AgentRadius"] = v59,
			["AgentHeight"] = v60,
			["AgentCanJump"] = v61
		})
	end
	function v_u_53.Cleanup(_) -- name: Cleanup
		-- upvalues: (copy) v_u_53
		if v_u_53.stopTraverseFunc then
			v_u_53.stopTraverseFunc()
			v_u_53.stopTraverseFunc = nil
		end
		if v_u_53.MoveToConn then
			v_u_53.MoveToConn:Disconnect()
			v_u_53.MoveToConn = nil
		end
		if v_u_53.BlockedConn then
			v_u_53.BlockedConn:Disconnect()
			v_u_53.BlockedConn = nil
		end
		if v_u_53.DiedConn then
			v_u_53.DiedConn:Disconnect()
			v_u_53.DiedConn = nil
		end
		if v_u_53.SeatedConn then
			v_u_53.SeatedConn:Disconnect()
			v_u_53.SeatedConn = nil
		end
		if v_u_53.TeleportedConn then
			v_u_53.TeleportedConn:Disconnect()
			v_u_53.TeleportedConn = nil
		end
		v_u_53.Started = false
	end
	function v_u_53.Cancel(_) -- name: Cancel
		-- upvalues: (copy) v_u_53
		v_u_53.Cancelled = true
		v_u_53:Cleanup()
	end
	function v_u_53.IsActive(_) -- name: IsActive
		-- upvalues: (copy) v_u_53
		local v72 = v_u_53.AgentCanFollowPath and v_u_53.Started
		if v72 then
			v72 = not v_u_53.Cancelled
		end
		return v72
	end
	function v_u_53.OnPathInterrupted(_) -- name: OnPathInterrupted
		-- upvalues: (copy) v_u_53
		v_u_53.Cancelled = true
		v_u_53:OnPointReached(false)
	end
	function v_u_53.ComputePath(_) -- name: ComputePath
		-- upvalues: (copy) v_u_53
		if v_u_53.OriginPoint then
			if v_u_53.PathComputed or v_u_53.PathComputing then
				return
			end
			v_u_53.PathComputing = true
			if v_u_53.AgentCanFollowPath then
				if v_u_53.DirectPath then
					v_u_53.pointList = { PathWaypoint.new(v_u_53.OriginPoint, Enum.PathWaypointAction.Walk), PathWaypoint.new(v_u_53.TargetPoint, v_u_53.DirectPathRiseFirst and Enum.PathWaypointAction.Jump or Enum.PathWaypointAction.Walk) }
					v_u_53.PathComputed = true
				else
					v_u_53.pathResult:ComputeAsync(v_u_53.OriginPoint, v_u_53.TargetPoint)
					v_u_53.pointList = v_u_53.pathResult:GetWaypoints()
					v_u_53.BlockedConn = v_u_53.pathResult.Blocked:Connect(function(p73)
						-- upvalues: (ref) v_u_53
						v_u_53:OnPathBlocked(p73)
					end)
					v_u_53.PathComputed = v_u_53.pathResult.Status == Enum.PathStatus.Success
				end
			end
			v_u_53.PathComputing = false
		end
	end
	function v_u_53.IsValidPath(_) -- name: IsValidPath
		-- upvalues: (copy) v_u_53
		v_u_53:ComputePath()
		local v74 = v_u_53.PathComputed
		if v74 then
			v74 = v_u_53.AgentCanFollowPath
		end
		return v74
	end
	v_u_53.Recomputing = false
	function v_u_53.OnPathBlocked(_, p75) -- name: OnPathBlocked
		-- upvalues: (copy) v_u_53, (ref) v_u_8, (ref) v_u_18
		if v_u_53.CurrentPoint <= p75 and not v_u_53.Recomputing then
			v_u_53.Recomputing = true
			if v_u_53.stopTraverseFunc then
				v_u_53.stopTraverseFunc()
				v_u_53.stopTraverseFunc = nil
			end
			v_u_53.OriginPoint = v_u_53.Humanoid.RootPart.CFrame.p
			v_u_53.pathResult:ComputeAsync(v_u_53.OriginPoint, v_u_53.TargetPoint)
			v_u_53.pointList = v_u_53.pathResult:GetWaypoints()
			if #v_u_53.pointList > 0 then
				v_u_53.HumanoidOffsetFromPath = v_u_53.pointList[1].Position - v_u_53.OriginPoint
			end
			v_u_53.PathComputed = v_u_53.pathResult.Status == Enum.PathStatus.Success
			if v_u_8 then
				local v76 = v_u_53
				local v77 = v_u_53
				local v78, v79 = v_u_18.CreatePathDisplay(v_u_53.pointList)
				v76.stopTraverseFunc = v78
				v77.setPointFunc = v79
			end
			if v_u_53.PathComputed then
				v_u_53.CurrentPoint = 1
				v_u_53:OnPointReached(true)
			else
				v_u_53.PathFailed:Fire()
				v_u_53:Cleanup()
			end
			v_u_53.Recomputing = false
		end
	end
	function v_u_53.OnRenderStepped(_, p80) -- name: OnRenderStepped
		-- upvalues: (copy) v_u_53, (ref) v_u_12
		if v_u_53.Started and not v_u_53.Cancelled then
			v_u_53.Timeout = v_u_53.Timeout + p80
			if v_u_12 < v_u_53.Timeout then
				v_u_53:OnPointReached(false)
				return
			end
			v_u_53.CurrentHumanoidPosition = v_u_53.Humanoid.RootPart.Position + v_u_53.HumanoidOffsetFromPath
			v_u_53.CurrentHumanoidVelocity = v_u_53.Humanoid.RootPart.Velocity
			while v_u_53.Started and v_u_53:IsCurrentWaypointReached() do
				v_u_53:OnPointReached(true)
			end
			if v_u_53.Started then
				v_u_53.NextActionMoveDirection = v_u_53.CurrentWaypointPosition - v_u_53.CurrentHumanoidPosition
				if v_u_53.NextActionMoveDirection.Magnitude > 1e-6 then
					v_u_53.NextActionMoveDirection = v_u_53.NextActionMoveDirection.Unit
				else
					v_u_53.NextActionMoveDirection = Vector3.new(0, 0, 0)
				end
				if v_u_53.CurrentWaypointNeedsJump then
					v_u_53.NextActionJump = true
					v_u_53.CurrentWaypointNeedsJump = false
					return
				end
				v_u_53.NextActionJump = false
			end
		end
	end
	function v_u_53.IsCurrentWaypointReached(_) -- name: IsCurrentWaypointReached
		-- upvalues: (copy) v_u_53
		local v81
		if v_u_53.CurrentWaypointPlaneNormal == Vector3.new(0, 0, 0) then
			v81 = true
		else
			local v82 = v_u_53.CurrentWaypointPlaneNormal:Dot(v_u_53.CurrentHumanoidPosition) - v_u_53.CurrentWaypointPlaneDistance
			local v83 = 0.0625 * -v_u_53.CurrentWaypointPlaneNormal:Dot(v_u_53.CurrentHumanoidVelocity)
			v81 = v82 < math.max(1, v83)
		end
		if v81 then
			v_u_53.CurrentWaypointPosition = nil
			v_u_53.CurrentWaypointPlaneNormal = Vector3.new(0, 0, 0)
			v_u_53.CurrentWaypointPlaneDistance = 0
		end
		return v81
	end
	function v_u_53.OnPointReached(_, p84) -- name: OnPointReached
		-- upvalues: (copy) v_u_53, (ref) v_u_16
		if p84 and not v_u_53.Cancelled then
			if v_u_53.setPointFunc then
				v_u_53.setPointFunc(v_u_53.CurrentPoint)
			end
			local v85 = v_u_53.CurrentPoint + 1
			if #v_u_53.pointList < v85 then
				if v_u_53.stopTraverseFunc then
					v_u_53.stopTraverseFunc()
				end
				v_u_53.Finished:Fire()
				v_u_53:Cleanup()
				return
			else
				local v86 = v_u_53.pointList[v_u_53.CurrentPoint]
				local v87 = v_u_53.pointList[v85]
				local v88 = v_u_53.Humanoid:GetState()
				if (v88 == Enum.HumanoidStateType.FallingDown or v88 == Enum.HumanoidStateType.Freefall) and true or v88 == Enum.HumanoidStateType.Jumping then
					local v89 = v87.Action == Enum.PathWaypointAction.Jump
					if not v89 and v_u_53.CurrentPoint > 1 then
						local v90 = v_u_53.pointList[v_u_53.CurrentPoint - 1]
						local v91 = v86.Position - v90.Position
						local v92 = v87.Position - v86.Position
						v89 = Vector2.new(v91.x, v91.z).Unit:Dot(Vector2.new(v92.x, v92.z).Unit) < 0.996
					end
					if v89 then
						v_u_53.Humanoid.FreeFalling:Wait()
						task.wait(0.1)
					end
				end
				if v_u_16 then
					v_u_53:MoveToNextWayPoint(v86, v87, v85)
				else
					if v_u_53.setPointFunc then
						v_u_53.setPointFunc(v85)
					end
					if v87.Action == Enum.PathWaypointAction.Jump then
						v_u_53.Humanoid.Jump = true
					end
					v_u_53.Humanoid:MoveTo(v87.Position)
					v_u_53.CurrentPoint = v85
				end
			end
		else
			v_u_53.PathFailed:Fire()
			v_u_53:Cleanup()
			return
		end
	end
	function v_u_53.MoveToNextWayPoint(_, p93, p94, p95) -- name: MoveToNextWayPoint
		-- upvalues: (copy) v_u_53
		v_u_53.CurrentWaypointPlaneNormal = p93.Position - p94.Position
		local v96 = v_u_53
		local v97 = v_u_53.CurrentWaypointPlaneNormal.X
		local v98 = v_u_53.CurrentWaypointPlaneNormal.Z
		v96.CurrentWaypointPlaneNormal = Vector3.new(v97, 0, v98)
		if v_u_53.CurrentWaypointPlaneNormal.Magnitude > 1e-6 then
			v_u_53.CurrentWaypointPlaneNormal = v_u_53.CurrentWaypointPlaneNormal.Unit
			v_u_53.CurrentWaypointPlaneDistance = v_u_53.CurrentWaypointPlaneNormal:Dot(p94.Position)
		else
			v_u_53.CurrentWaypointPlaneNormal = Vector3.new(0, 0, 0)
			v_u_53.CurrentWaypointPlaneDistance = 0
		end
		v_u_53.CurrentWaypointNeedsJump = p94.Action == Enum.PathWaypointAction.Jump
		v_u_53.CurrentWaypointPosition = p94.Position
		v_u_53.CurrentPoint = p95
		v_u_53.Timeout = 0
	end
	function v_u_53.Start(_, p99) -- name: Start
		-- upvalues: (copy) v_u_53, (ref) v_u_18, (ref) v_u_8
		if v_u_53.AgentCanFollowPath then
			if v_u_53.Started then
				return
			else
				v_u_53.Started = true
				v_u_18.CancelFailureAnimation()
				if v_u_8 and (p99 == nil or p99) then
					local v100 = v_u_53
					local v101 = v_u_53
					local v102, v103 = v_u_18.CreatePathDisplay(v_u_53.pointList, v_u_53.OriginalTargetPoint)
					v100.stopTraverseFunc = v102
					v101.setPointFunc = v103
				end
				if #v_u_53.pointList > 0 then
					local v104 = v_u_53
					local v105 = v_u_53.pointList[1].Position.Y - v_u_53.OriginPoint.Y
					v104.HumanoidOffsetFromPath = Vector3.new(0, v105, 0)
					v_u_53.CurrentHumanoidPosition = v_u_53.Humanoid.RootPart.Position + v_u_53.HumanoidOffsetFromPath
					v_u_53.CurrentHumanoidVelocity = v_u_53.Humanoid.RootPart.Velocity
					v_u_53.SeatedConn = v_u_53.Humanoid.Seated:Connect(function(_, _)
						-- upvalues: (ref) v_u_53
						v_u_53:OnPathInterrupted()
					end)
					v_u_53.DiedConn = v_u_53.Humanoid.Died:Connect(function()
						-- upvalues: (ref) v_u_53
						v_u_53:OnPathInterrupted()
					end)
					v_u_53.TeleportedConn = v_u_53.Humanoid.RootPart:GetPropertyChangedSignal("CFrame"):Connect(function()
						-- upvalues: (ref) v_u_53
						v_u_53:OnPathInterrupted()
					end)
					v_u_53.CurrentPoint = 1
					v_u_53:OnPointReached(true)
				else
					v_u_53.PathFailed:Fire()
					if v_u_53.stopTraverseFunc then
						v_u_53.stopTraverseFunc()
					end
				end
			end
		else
			v_u_53.PathFailed:Fire()
			return
		end
	end
	local v106 = v_u_53.TargetPoint + v_u_53.TargetSurfaceNormal * 1.5
	local v107 = Ray.new(v106, Vector3.new(0, -50, 0))
	local v108 = v_u_5
	local v109
	if v_u_35 then
		v109 = v_u_35
	else
		v_u_35 = {}
		local v110 = v_u_35
		local v111 = v_u_17
		if v111 then
			v111 = v_u_17.Character
		end
		table.insert(v110, v111)
		v109 = v_u_35
	end
	local v112, v113 = v108:FindPartOnRayWithIgnoreList(v107, v109)
	if v112 then
		v_u_53.TargetPoint = v113
	end
	v_u_53:ComputePath()
	return v_u_53
end
local function v_u_117(p115) -- name: GetEquippedTool
	if p115 ~= nil then
		for _, v116 in pairs(p115:GetChildren()) do
			if not v116:IsA("Tool") then
				continue
			end
			return v116
		end
	end
end
local v_u_118 = nil
local v_u_119 = nil
local v_u_120 = nil
local function v_u_129(p121, p_u_122, p_u_123, p_u_124, p_u_125) -- name: HandleMoveTo
	-- upvalues: (ref) v_u_118, (ref) v_u_119, (ref) v_u_120, (copy) v_u_117, (ref) v_u_9, (copy) v_u_18
	if v_u_118 then
		if v_u_118 then
			v_u_118:Cancel()
			v_u_118 = nil
		end
		if v_u_119 then
			v_u_119:Disconnect()
			v_u_119 = nil
		end
		if v_u_120 then
			v_u_120:Disconnect()
			v_u_120 = nil
		end
	end
	v_u_118 = p121
	p121:Start(p_u_125)
	v_u_119 = p121.Finished.Event:Connect(function()
		-- upvalues: (ref) v_u_118, (ref) v_u_119, (ref) v_u_120, (copy) p_u_123, (ref) v_u_117, (copy) p_u_124
		if v_u_118 then
			v_u_118:Cancel()
			v_u_118 = nil
		end
		if v_u_119 then
			v_u_119:Disconnect()
			v_u_119 = nil
		end
		if v_u_120 then
			v_u_120:Disconnect()
			v_u_120 = nil
		end
		local v126 = p_u_123 and v_u_117(p_u_124)
		if v126 then
			v126:Activate()
		end
	end)
	v_u_120 = p121.PathFailed.Event:Connect(function()
		-- upvalues: (ref) v_u_118, (ref) v_u_119, (ref) v_u_120, (copy) p_u_125, (ref) v_u_9, (ref) v_u_18, (copy) p_u_122
		if v_u_118 then
			v_u_118:Cancel()
			v_u_118 = nil
		end
		if v_u_119 then
			v_u_119:Disconnect()
			v_u_119 = nil
		end
		if v_u_120 then
			v_u_120:Disconnect()
			v_u_120 = nil
		end
		if p_u_125 == nil or p_u_125 then
			local v127 = v_u_9
			if v127 then
				local v128 = v_u_118
				if v128 then
					v128 = v_u_118:IsActive()
				end
				v127 = not v128
			end
			if v127 then
				v_u_18.PlayFailureAnimation()
			end
			v_u_18.DisplayFailureWaypoint(p_u_122)
		end
	end)
end
function OnTap(p130, p131, p132) -- name: OnTap
	-- upvalues: (copy) v_u_5, (copy) v_u_17, (copy) v_u_34, (copy) v_u_19, (ref) v_u_35, (copy) v_u_4, (copy) v_u_3, (ref) v_u_118, (ref) v_u_119, (ref) v_u_120, (copy) v_u_114, (copy) v_u_129, (ref) v_u_9, (copy) v_u_18, (copy) v_u_117
	local v133 = v_u_5.CurrentCamera
	local v134 = v_u_17.Character
	local v135 = v_u_17
	local v136
	if v135 then
		v136 = v135.Character
	else
		v136 = v135
	end
	local v137
	if v136 then
		v137 = v_u_34[v135]
		if not v137 or v137.Parent ~= v136 then
			v_u_34[v135] = nil
			v137 = v136:FindFirstChildOfClass("Humanoid")
			if v137 then
				v_u_34[v135] = v137
			end
		end
	else
		v137 = nil
	end
	local v138
	if v137 == nil then
		v138 = false
	else
		v138 = v137.Health > 0
	end
	if v138 then
		if #p130 == 1 or p131 then
			if v133 then
				local v139 = v133:ScreenPointToRay(p130[1].x, p130[1].y)
				local v140 = Ray.new(v139.Origin, v139.Direction * 1000)
				local v141 = v_u_17
				local v142
				if v141 then
					v142 = v141.Character
				else
					v142 = v141
				end
				if v142 then
					local v143 = v_u_34[v141]
					if not v143 or v143.Parent ~= v142 then
						v_u_34[v141] = nil
						local v144 = v142:FindFirstChildOfClass("Humanoid")
						if v144 then
							v_u_34[v141] = v144
						end
					end
				end
				local v145 = v_u_19.Raycast
				local v146 = true
				local v147
				if v_u_35 then
					v147 = v_u_35
				else
					v_u_35 = {}
					local v148 = v_u_35
					local v149 = v_u_17
					if v149 then
						v149 = v_u_17.Character
					end
					table.insert(v148, v149)
					v147 = v_u_35
				end
				local v150, v151, v152 = v145(v140, v146, v147)
				local v153, v154 = v_u_19.FindCharacterAncestor(v150)
				if p132 and (v154 and (v_u_4:GetCore("AvatarContextMenuEnabled") and v_u_3:GetPlayerFromCharacter(v154.Parent))) then
					if v_u_118 then
						v_u_118:Cancel()
						v_u_118 = nil
					end
					if v_u_119 then
						v_u_119:Disconnect()
						v_u_119 = nil
					end
					if v_u_120 then
						v_u_120:Disconnect()
						v_u_120 = nil
					end
					return
				end
				if p131 then
					v153 = nil
				else
					p131 = v151
				end
				if p131 and v134 then
					if v_u_118 then
						v_u_118:Cancel()
						v_u_118 = nil
					end
					if v_u_119 then
						v_u_119:Disconnect()
						v_u_119 = nil
					end
					if v_u_120 then
						v_u_120:Disconnect()
						v_u_120 = nil
					end
					local v155 = v_u_114(p131, v152)
					if v155:IsValidPath() then
						v_u_129(v155, p131, v153, v134)
					else
						v155:Cleanup()
						if v_u_118 and v_u_118:IsActive() then
							v_u_118:Cancel()
						end
						if v_u_9 then
							v_u_18.PlayFailureAnimation()
						end
						v_u_18.DisplayFailureWaypoint(p131)
					end
				end
			end
		else
			local v156 = #p130 >= 2 and (v133 and v_u_117(v134))
			if v156 then
				v156:Activate()
			end
		end
	end
end
local v_u_157 = require(script.Parent:WaitForChild("Keyboard"))
local v_u_158 = setmetatable({}, v_u_157)
v_u_158.__index = v_u_158
function v_u_158.new(p159) -- name: new
	-- upvalues: (copy) v_u_157, (copy) v_u_158
	local v160 = v_u_157.new(p159)
	local v161 = v_u_158
	local v162 = setmetatable(v160, v161)
	v162.fingerTouches = {}
	v162.numUnsunkTouches = 0
	v162.mouse1Down = tick()
	v162.mouse1DownPos = Vector2.new()
	v162.mouse2DownTime = tick()
	v162.mouse2DownPos = Vector2.new()
	v162.mouse2UpTime = tick()
	v162.keyboardMoveVector = Vector3.new(0, 0, 0)
	v162.tapConn = nil
	v162.inputBeganConn = nil
	v162.inputChangedConn = nil
	v162.inputEndedConn = nil
	v162.humanoidDiedConn = nil
	v162.characterChildAddedConn = nil
	v162.onCharacterAddedConn = nil
	v162.characterChildRemovedConn = nil
	v162.renderSteppedConn = nil
	v162.menuOpenedConnection = nil
	v162.running = false
	v162.wasdEnabled = false
	return v162
end
function v_u_158.DisconnectEvents(p163) -- name: DisconnectEvents
	local v164 = p163.tapConn
	if v164 then
		v164:Disconnect()
	end
	local v165 = p163.inputBeganConn
	if v165 then
		v165:Disconnect()
	end
	local v166 = p163.inputChangedConn
	if v166 then
		v166:Disconnect()
	end
	local v167 = p163.inputEndedConn
	if v167 then
		v167:Disconnect()
	end
	local v168 = p163.humanoidDiedConn
	if v168 then
		v168:Disconnect()
	end
	local v169 = p163.characterChildAddedConn
	if v169 then
		v169:Disconnect()
	end
	local v170 = p163.onCharacterAddedConn
	if v170 then
		v170:Disconnect()
	end
	local v171 = p163.renderSteppedConn
	if v171 then
		v171:Disconnect()
	end
	local v172 = p163.characterChildRemovedConn
	if v172 then
		v172:Disconnect()
	end
	local v173 = p163.menuOpenedConnection
	if v173 then
		v173:Disconnect()
	end
end
function v_u_158.OnTouchBegan(p174, p175, p176) -- name: OnTouchBegan
	if p174.fingerTouches[p175] == nil and not p176 then
		p174.numUnsunkTouches = p174.numUnsunkTouches + 1
	end
	p174.fingerTouches[p175] = p176
end
function v_u_158.OnTouchChanged(p177, p178, p179) -- name: OnTouchChanged
	if p177.fingerTouches[p178] == nil then
		p177.fingerTouches[p178] = p179
		if not p179 then
			p177.numUnsunkTouches = p177.numUnsunkTouches + 1
		end
	end
end
function v_u_158.OnTouchEnded(p180, p181, _) -- name: OnTouchEnded
	if p180.fingerTouches[p181] ~= nil and p180.fingerTouches[p181] == false then
		p180.numUnsunkTouches = p180.numUnsunkTouches - 1
	end
	p180.fingerTouches[p181] = nil
end
function v_u_158.OnCharacterAdded(p_u_182, p183) -- name: OnCharacterAdded
	-- upvalues: (copy) v_u_1, (copy) v_u_13, (ref) v_u_118, (ref) v_u_119, (ref) v_u_120, (copy) v_u_18, (copy) v_u_7
	p_u_182:DisconnectEvents()
	p_u_182.inputBeganConn = v_u_1.InputBegan:Connect(function(p184, p185)
		-- upvalues: (copy) p_u_182, (ref) v_u_13, (ref) v_u_118, (ref) v_u_119, (ref) v_u_120, (ref) v_u_18
		if p184.UserInputType == Enum.UserInputType.Touch then
			p_u_182:OnTouchBegan(p184, p185)
		end
		if p_u_182.wasdEnabled and (p185 == false and (p184.UserInputType == Enum.UserInputType.Keyboard and v_u_13[p184.KeyCode])) then
			if v_u_118 then
				v_u_118:Cancel()
				v_u_118 = nil
			end
			if v_u_119 then
				v_u_119:Disconnect()
				v_u_119 = nil
			end
			if v_u_120 then
				v_u_120:Disconnect()
				v_u_120 = nil
			end
			v_u_18.CancelFailureAnimation()
		end
		if p184.UserInputType == Enum.UserInputType.MouseButton1 then
			p_u_182.mouse1DownTime = tick()
			p_u_182.mouse1DownPos = p184.Position
		end
		if p184.UserInputType == Enum.UserInputType.MouseButton2 then
			p_u_182.mouse2DownTime = tick()
			p_u_182.mouse2DownPos = p184.Position
		end
	end)
	p_u_182.inputChangedConn = v_u_1.InputChanged:Connect(function(p186, p187)
		-- upvalues: (copy) p_u_182
		if p186.UserInputType == Enum.UserInputType.Touch then
			p_u_182:OnTouchChanged(p186, p187)
		end
	end)
	p_u_182.inputEndedConn = v_u_1.InputEnded:Connect(function(p188, p189)
		-- upvalues: (copy) p_u_182, (ref) v_u_118
		if p188.UserInputType == Enum.UserInputType.Touch then
			p_u_182:OnTouchEnded(p188, p189)
		end
		if p188.UserInputType == Enum.UserInputType.MouseButton2 then
			p_u_182.mouse2UpTime = tick()
			local v190 = p188.Position
			local v191 = v_u_118 or p_u_182.keyboardMoveVector.Magnitude <= 0
			if p_u_182.mouse2UpTime - p_u_182.mouse2DownTime < 0.25 and ((v190 - p_u_182.mouse2DownPos).magnitude < 5 and v191) then
				OnTap({ v190 })
			end
		end
	end)
	p_u_182.tapConn = v_u_1.TouchTap:Connect(function(p192, p193)
		if not p193 then
			OnTap(p192, nil, true)
		end
	end)
	p_u_182.menuOpenedConnection = v_u_7.MenuOpened:Connect(function()
		-- upvalues: (ref) v_u_118, (ref) v_u_119, (ref) v_u_120
		if v_u_118 then
			v_u_118:Cancel()
			v_u_118 = nil
		end
		if v_u_119 then
			v_u_119:Disconnect()
			v_u_119 = nil
		end
		if v_u_120 then
			v_u_120:Disconnect()
			v_u_120 = nil
		end
	end)
	local function v_u_196(p194) -- name: OnCharacterChildAdded
		-- upvalues: (ref) v_u_1, (copy) p_u_182
		if v_u_1.TouchEnabled and p194:IsA("Tool") then
			p194.ManualActivationOnly = true
		end
		if p194:IsA("Humanoid") then
			local v195 = p_u_182.humanoidDiedConn
			if v195 then
				v195:Disconnect()
			end
			p_u_182.humanoidDiedConn = p194.Died:Connect(function() end)
		end
	end
	p_u_182.characterChildAddedConn = p183.ChildAdded:Connect(function(p197)
		-- upvalues: (copy) v_u_196
		v_u_196(p197)
	end)
	p_u_182.characterChildRemovedConn = p183.ChildRemoved:Connect(function(p198)
		-- upvalues: (ref) v_u_1
		if v_u_1.TouchEnabled and p198:IsA("Tool") then
			p198.ManualActivationOnly = false
		end
	end)
	for _, v199 in pairs(p183:GetChildren()) do
		v_u_196(v199)
	end
end
function v_u_158.Start(p200) -- name: Start
	p200:Enable(true)
end
function v_u_158.Stop(p201) -- name: Stop
	p201:Enable(false)
end
function v_u_158.CleanupPath(_) -- name: CleanupPath
	-- upvalues: (ref) v_u_118, (ref) v_u_119, (ref) v_u_120
	if v_u_118 then
		v_u_118:Cancel()
		v_u_118 = nil
	end
	if v_u_119 then
		v_u_119:Disconnect()
		v_u_119 = nil
	end
	if v_u_120 then
		v_u_120:Disconnect()
		v_u_120 = nil
	end
end
function v_u_158.Enable(p_u_202, p203, p204, p205) -- name: Enable
	-- upvalues: (copy) v_u_17, (ref) v_u_118, (ref) v_u_119, (ref) v_u_120, (copy) v_u_1
	if p203 then
		if not p_u_202.running then
			if v_u_17.Character then
				p_u_202:OnCharacterAdded(v_u_17.Character)
			end
			p_u_202.onCharacterAddedConn = v_u_17.CharacterAdded:Connect(function(p206)
				-- upvalues: (copy) p_u_202
				p_u_202:OnCharacterAdded(p206)
			end)
			p_u_202.running = true
		end
		p_u_202.touchJumpController = p205
		if p_u_202.touchJumpController then
			p_u_202.touchJumpController:Enable(p_u_202.jumpEnabled)
		end
	else
		if p_u_202.running then
			p_u_202:DisconnectEvents()
			if v_u_118 then
				v_u_118:Cancel()
				v_u_118 = nil
			end
			if v_u_119 then
				v_u_119:Disconnect()
				v_u_119 = nil
			end
			if v_u_120 then
				v_u_120:Disconnect()
				v_u_120 = nil
			end
			if v_u_1.TouchEnabled then
				local v207 = v_u_17.Character
				if v207 then
					for _, v208 in pairs(v207:GetChildren()) do
						if not v208:IsA("Tool") then
							continue
						end
						v208.ManualActivationOnly = false
					end
				end
			end
			p_u_202.running = false
		end
		if p_u_202.touchJumpController and not p_u_202.jumpEnabled then
			p_u_202.touchJumpController:Enable(true)
		end
		p_u_202.touchJumpController = nil
	end
	if v_u_1.KeyboardEnabled and p203 ~= p_u_202.enabled then
		p_u_202.forwardValue = 0
		p_u_202.backwardValue = 0
		p_u_202.leftValue = 0
		p_u_202.rightValue = 0
		p_u_202.moveVector = Vector3.new(0, 0, 0)
		if p203 then
			p_u_202:BindContextActions()
			p_u_202:ConnectFocusEventListeners()
		else
			p_u_202:UnbindContextActions()
			p_u_202:DisconnectFocusEventListeners()
		end
	end
	p_u_202.wasdEnabled = p203 and p204 and p204 or false
	p_u_202.enabled = p203
end
function v_u_158.OnRenderStepped(p209, p210) -- name: OnRenderStepped
	-- upvalues: (ref) v_u_118
	p209.isJumping = false
	if v_u_118 then
		v_u_118:OnRenderStepped(p210)
		if v_u_118 then
			p209.moveVector = v_u_118.NextActionMoveDirection
			p209.moveVectorIsCameraRelative = false
			if v_u_118.NextActionJump then
				p209.isJumping = true
			end
		else
			p209.moveVector = p209.keyboardMoveVector
			p209.moveVectorIsCameraRelative = true
		end
	else
		p209.moveVector = p209.keyboardMoveVector
		p209.moveVectorIsCameraRelative = true
	end
	if p209.jumpRequested then
		p209.isJumping = true
	end
end
function v_u_158.UpdateMovement(p211, p212) -- name: UpdateMovement
	if p212 == Enum.UserInputState.Cancel then
		p211.keyboardMoveVector = Vector3.new(0, 0, 0)
	elseif p211.wasdEnabled then
		local v213 = p211.leftValue + p211.rightValue
		local v214 = p211.forwardValue + p211.backwardValue
		p211.keyboardMoveVector = Vector3.new(v213, 0, v214)
	end
end
function v_u_158.UpdateJump(_) -- name: UpdateJump end
function v_u_158.SetShowPath(_, p215) -- name: SetShowPath
	-- upvalues: (ref) v_u_8
	v_u_8 = p215
end
function v_u_158.GetShowPath(_) -- name: GetShowPath
	-- upvalues: (ref) v_u_8
	return v_u_8
end
function v_u_158.SetWaypointTexture(_, p216) -- name: SetWaypointTexture
	-- upvalues: (copy) v_u_18
	v_u_18.SetWaypointTexture(p216)
end
function v_u_158.GetWaypointTexture(_) -- name: GetWaypointTexture
	-- upvalues: (copy) v_u_18
	return v_u_18.GetWaypointTexture()
end
function v_u_158.SetWaypointRadius(_, p217) -- name: SetWaypointRadius
	-- upvalues: (copy) v_u_18
	v_u_18.SetWaypointRadius(p217)
end
function v_u_158.GetWaypointRadius(_) -- name: GetWaypointRadius
	-- upvalues: (copy) v_u_18
	return v_u_18.GetWaypointRadius()
end
function v_u_158.SetEndWaypointTexture(_, p218) -- name: SetEndWaypointTexture
	-- upvalues: (copy) v_u_18
	v_u_18.SetEndWaypointTexture(p218)
end
function v_u_158.GetEndWaypointTexture(_) -- name: GetEndWaypointTexture
	-- upvalues: (copy) v_u_18
	return v_u_18.GetEndWaypointTexture()
end
function v_u_158.SetWaypointsAlwaysOnTop(_, p219) -- name: SetWaypointsAlwaysOnTop
	-- upvalues: (copy) v_u_18
	v_u_18.SetWaypointsAlwaysOnTop(p219)
end
function v_u_158.GetWaypointsAlwaysOnTop(_) -- name: GetWaypointsAlwaysOnTop
	-- upvalues: (copy) v_u_18
	return v_u_18.GetWaypointsAlwaysOnTop()
end
function v_u_158.SetFailureAnimationEnabled(_, p220) -- name: SetFailureAnimationEnabled
	-- upvalues: (ref) v_u_9
	v_u_9 = p220
end
function v_u_158.GetFailureAnimationEnabled(_) -- name: GetFailureAnimationEnabled
	-- upvalues: (ref) v_u_9
	return v_u_9
end
function v_u_158.SetIgnoredPartsTag(_, p221) -- name: SetIgnoredPartsTag
	-- upvalues: (copy) v_u_49
	v_u_49(p221)
end
function v_u_158.GetIgnoredPartsTag(_) -- name: GetIgnoredPartsTag
	-- upvalues: (ref) v_u_36
	return v_u_36
end
function v_u_158.SetUseDirectPath(_, p222) -- name: SetUseDirectPath
	-- upvalues: (ref) v_u_10
	v_u_10 = p222
end
function v_u_158.GetUseDirectPath(_) -- name: GetUseDirectPath
	-- upvalues: (ref) v_u_10
	return v_u_10
end
function v_u_158.SetAgentSizeIncreaseFactor(_, p223) -- name: SetAgentSizeIncreaseFactor
	-- upvalues: (ref) v_u_11
	v_u_11 = 1 + p223 / 100
end
function v_u_158.GetAgentSizeIncreaseFactor(_) -- name: GetAgentSizeIncreaseFactor
	-- upvalues: (ref) v_u_11
	return (v_u_11 - 1) * 100
end
function v_u_158.SetUnreachableWaypointTimeout(_, p224) -- name: SetUnreachableWaypointTimeout
	-- upvalues: (ref) v_u_12
	v_u_12 = p224
end
function v_u_158.GetUnreachableWaypointTimeout(_) -- name: GetUnreachableWaypointTimeout
	-- upvalues: (ref) v_u_12
	return v_u_12
end
function v_u_158.SetUserJumpEnabled(p225, p226) -- name: SetUserJumpEnabled
	p225.jumpEnabled = p226
	if p225.touchJumpController then
		p225.touchJumpController:Enable(p226)
	end
end
function v_u_158.GetUserJumpEnabled(p227) -- name: GetUserJumpEnabled
	return p227.jumpEnabled
end
function v_u_158.MoveTo(_, p228, p229, p230) -- name: MoveTo
	-- upvalues: (copy) v_u_17, (copy) v_u_114, (copy) v_u_129
	local v231 = v_u_17.Character
	if v231 == nil then
		return false
	end
	local v232 = v_u_114(p228, Vector3.new(0, 1, 0), p230)
	if not (v232 and v232:IsValidPath()) then
		return false
	end
	v_u_129(v232, p228, nil, v231, p229)
	return true
end
return v_u_158