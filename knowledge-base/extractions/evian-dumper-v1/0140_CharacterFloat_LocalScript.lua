-- Object: Players.Rvlxzzzzz23.PlayerGui.Scripts.CharacterFloat
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("RunService")
local v_u_2 = game.Players.LocalPlayer
local v_u_3 = script:WaitForChild("UnderwaterOverlay")
v_u_3.Image.Visible = false
v_u_3.Parent = script.Parent.Parent
local v_u_4 = {}
function newCharacter() -- name: newCharacter
	-- upvalues: (ref) v_u_4, (copy) v_u_2, (copy) v_u_3, (copy) v_u_1
	v_u_4 = {}
	getWater(workspace)
	local v5 = Instance.new("BodyPosition")
	v5.D = 6
	v5.P = 180
	local v6 = Instance.new("BodyVelocity")
	v6.velocity = Vector3.new()
	v6.maxForce = Vector3.new(100, 0, 100)
	local v7 = Instance.new("BodyAngularVelocity")
	v7.maxTorque = Vector3.new(100, 0, 100)
	v7.angularvelocity = Vector3.new()
	local v8 = { v5, v6, v7 }
	local v9 = v_u_2.Character or v_u_2.CharacterAdded:wait()
	local v10 = v_u_2.Character:WaitForChild("Humanoid")
	local v11 = v9:WaitForChild("HumanoidRootPart")
	local v_u_12 = workspace.CurrentCamera
	local v_u_13 = v_u_2:GetMouse()
	local v14 = Instance.new("BoolValue", v9)
	v14.Name = "Floating"
	local v15 = {
		v11,
		v9:WaitForChild("Torso"),
		v9:WaitForChild("Head"),
		v9:WaitForChild("Left Arm"),
		v9:WaitForChild("Right Arm"),
		v9:WaitForChild("Left Leg"),
		v9:WaitForChild("Right Leg")
	}
	local v_u_16 = {}
	local v17 = 0
	for _, v18 in pairs(v15) do
		local v19 = {
			["p"] = v18,
			["mass"] = v18:GetMass()
		}
		table.insert(v_u_16, v19)
	end
	local v20 = 0
	for _, v21 in pairs(v_u_16) do
		v20 = v20 + v21.p:GetMass()
	end
	local v22 = {
		{
			["p"] = v11,
			["mass"] = v20
		}
	}
	task.wait(1)
	local function v34() -- name: doGui
		-- upvalues: (copy) v_u_12, (ref) v_u_3, (copy) v_u_13
		local v23, v24 = withinWaterBoundsXZ(v_u_12.CoordinateFrame.p)
		local v25
		if v23 < 0 then
			local v26 = v_u_12.CoordinateFrame
			local v27 = CFrame.new
			local v28 = v_u_12.FieldOfView / 2
			v25 = (v26 * v27(0, math.tan(v28) * 0.5, -0.5)).p.Y
		else
			v25 = false
		end
		local v29
		if v23 < 0 then
			local v30 = v_u_12.CoordinateFrame
			local v31 = CFrame.new
			local v32 = v_u_12.FieldOfView / 2
			v29 = (v30 * v31(0, math.tan(v32) * -0.5, -0.5)).p.Y
		else
			v29 = false
		end
		if v23 < 0 and v29 < v24 then
			v_u_3.Image.Visible = true
			if v25 < v24 then
				v_u_3.Image.Position = UDim2.new()
			else
				local v33 = (v24 - v29) / (v25 - v29)
				v_u_3.Image.Position = UDim2.new(0, 0, 0, v_u_13.ViewSizeY - v_u_13.ViewSizeY * v33)
			end
		else
			v_u_3.Image.Visible = false
			return
		end
	end
	local v_u_35 = v22
	local v_u_36 = false
	v10.Died:connect(function()
		-- upvalues: (ref) v_u_35, (copy) v_u_16, (ref) v_u_36
		v_u_35 = v_u_16
		v_u_36 = true
	end)
	local v37 = v_u_36
	local v38 = v_u_35
	local v39 = nil
	while v9.Parent do
		v_u_1.RenderStepped:wait()
		local v40 = nil
		for _, v41 in pairs(v38) do
			local v42, v43 = isInWater(v41)
			v39 = v43 or v39
			local v44 = v41.p:FindFirstChild("BodyPosition")
			if v42 > 0 and not v37 then
				if v44 then
					for _, v45 in pairs(v8) do
						if not v41.p:FindFirstChild(v45.Name) then
							continue
						end
						v41.p[v45.Name]:Destroy()
					end
					v14.Value = false
					v_u_3.Image.Visible = false
				end
				v17 = tick()
			else
				if v42 > 0 and not (v37 and v14.Value) then
					continue
				end
				if v44 then
					if v41.p:FindFirstChild("BodyPosition") then
						local v46 = v41.p.BodyPosition
						local v47 = v39 - 0.2
						v46.position = Vector3.new(0, v47, 0)
					end
				else
					for _, v48 in pairs(v8) do
						if v41.p:FindFirstChild(v48.Name) then
							continue
						end
						if v48.Name == "BodyPosition" then
							local v49 = 4000 * v41.mass
							v48.maxForce = Vector3.new(0, v49, 0)
							local v50 = v39 - 0.2
							v48.position = Vector3.new(0, v50, 0)
						end
						v48:clone().Parent = v41.p
					end
				end
				v14.Value = true
				v_u_3.Image.Visible = true
				if v40 then
					continue
				end
				v40 = true
				if tick() - v17 <= 1.5 then
					continue
				end
				game.ReplicatedStorage.Interaction.DamageHumanoid:FireServer(15)
				v17 = tick()
			end
		end
		if v37 then
			break
		end
		v34()
	end
	while v9.Parent do
		v_u_1.RenderStepped:wait()
		v34()
	end
end
function isInWater(p51) -- name: isInWater
	local v52, v53 = withinWaterBoundsXZ(p51.p.Position)
	if v52 > 0 then
		return 1
	else
		return v52, v53
	end
end
function getWater(p54) -- name: getWater
	-- upvalues: (ref) v_u_4
	for _, v55 in pairs(p54:GetChildren()) do
		if v55:IsA("BasePart") and (v55.Name == "Water" or v55:FindFirstChild("WaterForce")) then
			local v56 = v_u_4
			table.insert(v56, v55)
		end
		getWater(v55)
	end
end
function withinWaterBoundsXZ(p57) -- name: withinWaterBoundsXZ
	-- upvalues: (ref) v_u_4
	for _, v58 in pairs(v_u_4) do
		if v58.Transparency >= 1 then
			continue
		end
		local v59 = v58.CFrame * CFrame.new(v58.Size / -2)
		local v60 = v58.CFrame * CFrame.new(v58.Size / 2)
		local v61 = v59.X
		local v62 = v60.X
		local v63 = math.min(v61, v62)
		local v64 = v59.Z
		local v65 = v60.Z
		local v66 = math.min(v64, v65)
		local v67 = Vector3.new(v63, 0, v66)
		local v68 = v59.X
		local v69 = v60.X
		local v70 = math.max(v68, v69)
		local v71 = v59.Z
		local v72 = v60.Z
		local v73 = math.max(v71, v72)
		local v74 = Vector3.new(v70, 0, v73)
		if p57.X <= v67.X or (p57.Z <= v67.Z or (p57.X >= v74.X or p57.Z >= v74.Z)) then
			continue
		end
		local v75 = p57.Y - v58.CFrame.p.Y
		if v75 < -40 then
			return 1
		else
			return v75, v58.CFrame.p.Y
		end
	end
	return 1
end
if not v_u_2.Character then
	v_u_2.CharacterAdded:wait()
end
v_u_2.CharacterAdded:connect(newCharacter)
newCharacter()