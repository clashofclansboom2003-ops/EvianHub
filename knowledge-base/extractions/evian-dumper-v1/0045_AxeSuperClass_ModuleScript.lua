-- Object: ReplicatedStorage.AxeClasses.AxeSuperClass
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_1 = require(game.ReplicatedStorage:WaitForChild("ChinaPolicyService")):WaitForReady()
local v_u_2 = game:GetService("RunService"):IsClient()
if v_u_2 then
	v_u_2 = require(game.Players.LocalPlayer.PlayerGui:WaitForChild("Scripts"):WaitForChild("UserInput"))
end
local v_u_3 = require(game.ReplicatedStorage.Util.GetItem)
SuperAxe = {}
SuperAxe.__index = SuperAxe
function SuperAxe.new(p4) -- name: new
	local v_u_5 = {}
	local v6 = SuperAxe
	setmetatable(v_u_5, v6)
	if p4 then
		v_u_5.Player = game.Players.LocalPlayer
		v_u_5.Character = v_u_5.Player.Character or v_u_5.Player.CharacterAdded:wait()
		v_u_5.Humanoid = v_u_5.Character:WaitForChild("Humanoid")
		while v_u_5.Humanoid.Health <= 0 do
			task.wait()
			v_u_5.Character = v_u_5.Player.Character or v_u_5.Character
			v_u_5.Humanoid = v_u_5.Character:WaitForChild("Humanoid")
		end
		local v7 = 0
		for _, v8 in pairs(p4:GetChildren()) do
			if not v8:IsA("LocalScript") then
				continue
			end
			v7 = v7 + 1
		end
		if v7 > 2 then
			game.ReplicatedStorage.Transactions.AddLog:InvokeServer("Exploit", v_u_5.Player.Name .. " instanciated axe with " .. v7 .. " local scripts")
			p4:Destroy()
		else
			local v9, v10 = game.ReplicatedStorage.Interaction.ConfirmIdentity:InvokeServer(p4, p4.ToolName.Value)
			if v9 then
				local v11 = game.ReplicatedStorage.ClientItemInfo:FindFirstChild(p4.ToolName.Value)
				v_u_5.Tool = p4
				p4.ToolTip = v11.ItemName.Value
				v_u_5.Tool.Enabled = true
				v_u_5.Equipped = false
				for _, v12 in pairs(v_u_5.Tool:GetChildren()) do
					if not v12:IsA("BasePart") then
						continue
					end
					v12.CanCollide = false
					v12.Anchored = false
				end
				v_u_5.SlashSound = Instance.new("Sound")
				v_u_5.SlashSound.SoundId = "rbxasset://sounds\\swordslash.wav"
				v_u_5.SlashSound.Pitch = 0.95
				v_u_5.SlashSound.Volume = 0.25
				v_u_5.TorsoGyro = Instance.new("BodyGyro")
				v_u_5.TorsoGyro.Name = "AxeTorsoGyro"
				v_u_5.TorsoGyro.D = 2
				v_u_5.TorsoGyro.P = 15000
				v_u_5.TorsoGyro.maxTorque = Vector3.new(0, 10000, 0)
				Instance.new("NumberValue", p4).Name = "Range"
				v_u_5.ToolEnabledTick = v_u_5.Player.ToolEnableTick
				v_u_5.InteractPermission = require(game.ReplicatedStorage.Interaction.InteractionPermission)
				v_u_5.Input = require(v_u_5.Player.PlayerGui.Scripts.UserInput)
				v_u_5.Tool.Activated:connect(function(...)
					-- upvalues: (copy) v_u_5
					v_u_5:OnActivated(...)
				end)
				v_u_5.Tool.Deactivated:connect(function(...)
					-- upvalues: (copy) v_u_5
					v_u_5:OnDeactivated(...)
				end)
				v_u_5.Tool.Equipped:connect(function(...)
					-- upvalues: (copy) v_u_5
					v_u_5:onEquipped(...)
				end)
				v_u_5.Tool.Unequipped:connect(function(...)
					-- upvalues: (copy) v_u_5
					v_u_5:onUnequipped(...)
				end)
				v_u_5.Animations = {}
				v_u_5.AnimationsSetup = true
				for _, v13 in pairs(script:GetChildren()) do
					if not v13:IsA("Animation") then
						continue
					end
					v_u_5.Animations[v13.Name] = v_u_5.Humanoid:LoadAnimation(v13)
				end
				v_u_5.Ping = 0.2
				return v_u_5
			end
			game.ReplicatedStorage.Transactions.AddLog:InvokeServer("Exploit", v_u_5.Player.Name .. " instanciated axe that could not be confirmed: " .. v10)
			p4:Destroy()
		end
	else
		return v_u_5
	end
end
local v_u_14 = false
local function v22(p_u_15) -- name: OnActivated
	-- upvalues: (copy) v_u_2, (ref) v_u_14
	if p_u_15.MouseDownLoop then
		task.cancel(p_u_15.MouseDownLoop)
	end
	local v_u_16 = p_u_15.Player:GetMouse()
	v_u_16.TargetFilter = workspace.Effects
	if v_u_2.Device == "Touch" then
		local v_u_17 = false
		local v_u_18 = nil
		v_u_18 = v_u_16.Button1Down:Connect(function()
			-- upvalues: (ref) v_u_17, (ref) v_u_18, (copy) p_u_15, (copy) v_u_16
			v_u_17 = true
			v_u_18:Disconnect()
			v_u_18 = nil
			p_u_15.MouseButtonUpConnection = v_u_16.Button1Up:Connect(function()
				-- upvalues: (ref) p_u_15
				p_u_15:Deactivate()
			end)
		end)
		task.delay(p_u_15.SwingCooldown * 0.5, function()
			-- upvalues: (ref) v_u_17, (copy) p_u_15, (ref) v_u_18
			if not v_u_17 then
				p_u_15:Deactivate()
				if v_u_18 then
					v_u_18:Disconnect()
				end
			end
		end)
	end
	p_u_15.MouseDownLoop = task.spawn(function()
		-- upvalues: (copy) p_u_15, (ref) v_u_14
		while true do
			local v19 = tick()
			if p_u_15.ToolEnabledTick.Value < v19 then
				if not p_u_15.Character:FindFirstChild("Humanoid") or p_u_15.Character.Humanoid.Health <= 0 then
					return
				end
				p_u_15.ToolEnabledTick.Value = v19 + p_u_15.SwingCooldown
				local v20, _ = p_u_15:AttemptChop()
				if v20 then
					p_u_15.ToolEnabledTick.Value = v19 + p_u_15.SwingCooldown * 1.25
					task.spawn(function()
						-- upvalues: (ref) p_u_15, (ref) v_u_14
						p_u_15:Animate(p_u_15.Input.GetMouseHit().p)
						if not v_u_14 then
							v_u_14 = true
							task.wait(2)
							game.ReplicatedStorage.Notices.ShowUserInstruction:Fire("ChoppedWood")
						end
					end)
				else
					local v21 = Instance.new("StringValue")
					v21.Name = "toolanim"
					v21.Value = "Slash"
					v21.Parent = p_u_15.Tool
					p_u_15.Tool.Enabled = true
					p_u_15.ToolEnabledTick.Value = v19 + p_u_15.SwingCooldown * 0.3
				end
			end
			task.wait()
		end
	end)
end
SuperAxe.OnActivated = v22
function SuperAxe.OnDeactivated(p23) -- name: OnDeactivated
	-- upvalues: (copy) v_u_2
	if v_u_2.Device ~= "Touch" then
		p23:Deactivate()
	end
end
function SuperAxe.Deactivate(p24) -- name: Deactivate
	if p24.MouseDownLoop then
		task.cancel(p24.MouseDownLoop)
		p24.MouseDownLoop = nil
		p24.ToolEnabledTick.Value = p24.ToolEnabledTick.Value - 0.25 * p24.SwingCooldown
	end
	if p24.MouseButtonUpConnection then
		p24.MouseButtonUpConnection:Disconnect()
		p24.MouseButtonUpConnection = nil
	end
end
function SuperAxe.AttemptChop(p25) -- name: AttemptChop
	-- upvalues: (copy) v_u_3
	local v26 = p25.Input.GetMouseTarget()
	local v27
	if v26 then
		v27 = v26.Parent:FindFirstChild("CutEvent")
	else
		v27 = v26
	end
	local v28 = v26 and v26.Parent:FindFirstChild("TreeClass")
	if v28 then
		v28 = v26.Parent.TreeClass.Value
	end
	local v29 = v_u_3(v26)
	if v27 and (v26:FindFirstChild("ID") and v29) then
		if p25.InteractPermission:UserCanInteract(p25.Player, v29, "Interact") then
			local v30 = p25.Input.GetMouseHit().p
			local v31 = v26.CFrame:pointToObjectSpace(v30).Y + v26.Size.Y / 2
			local v32 = Ray.new(p25.Character.Head.Position, ((v26.CFrame * CFrame.new(0, v31 - v26.Size.Y / 2, 0)).p - p25.Character.Head.Position).unit * p25.Range)
			local v33, _, v34 = workspace:FindPartOnRay(v32, p25.Character)
			if v33 == v26 or v33 and v33.Parent == v26.Parent then
				local v35 = fixVector(v26.CFrame:vectorToObjectSpace(v34))
				if v35.Y == 0 then
					local v36 = CFrame.new(p25.Character.Head.Position, v30):toObjectSpace(v26.CFrame * CFrame.Angles(1.5707963267948966, 0, 0)).lookVector.Y >= 0 and 1 or -1
					if v35.X == 1 then
						v35 = Vector3.new(0, 0, -1) * v36
					elseif v35.X == -1 then
						v35 = Vector3.new(0, 0, 1) * v36
					elseif v35.Z == 1 then
						v35 = Vector3.new(1, 0, 0) * v36
					elseif v35.Z == -1 then
						v35 = Vector3.new(-1, 0, 0) * v36
					end
					local v37 = p25.Damage
					local v38 = p25.SwingCooldown
					p25.TargetWood = v26.Parent
					if p25.SpecialTrees and p25.SpecialTrees[v28] then
						v37 = p25.SpecialTrees[v28].Damage or v37
						v38 = p25.SpecialTrees[v28].SwingCooldown or v38
					elseif p25.OnProcessedWood and v26:IsDescendantOf(workspace.PlayerModels) then
						v37 = p25.OnProcessedWood.Damage or v37
						v38 = p25.OnProcessedWood.SwingCooldown or v38
					end
					game.ReplicatedStorage.Interaction.RemoteProxy:FireServer(v27, {
						["sectionId"] = nil,
						["faceVector"] = nil,
						["height"] = nil,
						["hitPoints"] = nil,
						["cooldown"] = nil,
						["cuttingClass"] = "Axe",
						["tool"] = nil,
						["sectionId"] = v26.ID.Value,
						["faceVector"] = v35,
						["height"] = v31,
						["hitPoints"] = v37,
						["cooldown"] = 0.65 * v38 - p25.Ping,
						["tool"] = p25.Tool
					})
					return true
				end
			end
		else
			return
		end
	else
		return
	end
end
function fixVector(p39) -- name: fixVector
	local v40 = p39.X + 0.5
	local v41 = math.floor(v40)
	local v42 = p39.Y + 0.5
	local v43 = math.floor(v42)
	local v44 = p39.Z + 0.5
	local v45 = math.floor(v44)
	return Vector3.new(v41, v43, v45)
end
local v_u_46 = 0
local function v52(p47, p48) -- name: Animate
	-- upvalues: (ref) v_u_46, (copy) v_u_1
	v_u_46 = tick()
	local v49 = v_u_46
	if not p47.Character.HumanoidRootPart:FindFirstChild("TorsoGyro") and p47.Humanoid:GetState() ~= Enum.HumanoidStateType.Seated then
		p47.TorsoGyro.cframe = CFrame.new(p47.Character.HumanoidRootPart.Position, p48)
		p47.TorsoGyro.Parent = p47.Character.HumanoidRootPart
	end
	local v50 = p47.Character.Head.CFrame:pointToObjectSpace(p48).unit
	local v51 = v50.Y < -0.6 and "AxeSwing1" or (v50.Y < -0.2 and "AxeSwing2" or (v50.Y < 0.2 and "AxeSwing3" or (v50.Y < 0.6 and "AxeSwing4" or (v50.Y < 1 and "AxeSwing5" or false))))
	if not v_u_1 then
		p47.Animations[v51]:Play(0.1, 1, 1 / p47.SwingCooldown)
	end
	p47.SlashSound:play()
	task.wait(0.8)
	if v49 == v_u_46 then
		p47.TorsoGyro.Parent = nil
	end
end
SuperAxe.Animate = v52
function SuperAxe.onEquipped(p53) -- name: onEquipped
	p53.Equipped = true
	p53.Tool.Range.Value = p53.Range or p53.Tool.Range.Value
	task.wait()
	local v54 = tick()
	game.ReplicatedStorage.TestPing:InvokeServer()
	p53.Ping = (tick() - v54) / 2
end
function SuperAxe.onUnequipped(p55) -- name: onUnequipped
	p55.Equipped = false
	p55.TorsoGyro.Parent = nil
	p55:Deactivate()
	for _, v56 in pairs(p55.Animations) do
		v56:Stop()
	end
end
return SuperAxe