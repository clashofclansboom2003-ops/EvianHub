-- Object: Players.Rvlxzzzzz23.PlayerGui.Scripts.LocalHealthFlash
-- Class: LocalScript
-- Decompiled by executor if supported.

local v1 = require(game.ReplicatedStorage:WaitForChild("ChinaPolicyService")):WaitForReady()
while not Game do
	task.wait(0.016666666666666666)
end
while not Game:GetService("Players") do
	task.wait(0.016666666666666666)
end
Game:GetService("ContentProvider"):Preload("http://www.roblox.com/asset/?id=34854607")
local v_u_2 = nil
local v_u_3 = 100
local v_u_4 = nil
while not Game:GetService("Players").LocalPlayer do
	task.wait(0.016666666666666666)
end
function CreateGui() -- name: CreateGui
	-- upvalues: (ref) v_u_2
	if v_u_2 and #v_u_2:GetChildren() > 0 then
		v_u_2.Parent = Game:GetService("CoreGui").RobloxGui
	else
		local v5 = Instance.new("ImageLabel")
		v5.Name = "HurtOverlay"
		v5.BackgroundTransparency = 1
		v5.Image = "http://www.roblox.com/asset/?id=34854607"
		v5.Position = UDim2.new(-10, 0, -10, 0)
		v5.Size = UDim2.new(20, 0, 20, 0)
		v5.Visible = false
		v5.Parent = v_u_2
		local v6 = Instance.new("ScreenGui", script.Parent.Parent)
		v6.Name = "HealthFlash"
		v_u_2.Parent = v6
	end
end
function UpdateGui(p7) -- name: UpdateGui
	-- upvalues: (ref) v_u_3, (ref) v_u_4
	local v8 = v_u_3 - p7
	v_u_3 = p7
	if not (v_u_4.Parent:FindFirstChild("Floating") and v_u_4.Parent.Floating.Value) then
		local v9 = v8 / v_u_4.MaxHealth
		local v10 = math.abs(v9)
		local v11 = math.min(v10, 1)
		local v12 = math.max(v11, 0)
		local _ = v12 == v12
		if v_u_4.MaxHealth * 0.001 <= v8 then
			AnimateHurtOverlay()
		end
	end
end
function AnimateHurtOverlay() -- name: AnimateHurtOverlay
	-- upvalues: (ref) v_u_2
	if v_u_2 then
		local v_u_13 = v_u_2:FindFirstChild("HurtOverlay")
		if v_u_13 then
			local v_u_14 = UDim2.new(20, 0, 20, 0)
			local v_u_15 = UDim2.new(-10, 0, -10, 0)
			if v_u_13:IsDescendantOf(Game) then
				v_u_13:TweenSizeAndPosition(v_u_14, v_u_15, Enum.EasingDirection.Out, Enum.EasingStyle.Linear, 0, true, function()
					-- upvalues: (copy) v_u_13, (copy) v_u_14, (copy) v_u_15
					v_u_13.Size = UDim2.new(1, 0, 1, 0)
					v_u_13.Position = UDim2.new(0, 0, 0, 0)
					v_u_13.Visible = true
					if v_u_13:IsDescendantOf(Game) then
						v_u_13:TweenSizeAndPosition(v_u_14, v_u_15, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 10, false, function()
							-- upvalues: (ref) v_u_13
							v_u_13.Visible = false
						end)
					else
						v_u_13.Size = v_u_14
						v_u_13.Position = v_u_15
					end
				end)
			else
				v_u_13.Size = v_u_14
				v_u_13.Position = v_u_15
			end
		else
			return
		end
	else
		return
	end
end
function humanoidDied() -- name: humanoidDied
	UpdateGui(0)
end
function startGui() -- name: startGui
	-- upvalues: (ref) v_u_4
	local v16 = Game:GetService("Players").LocalPlayer.Character
	if v16 then
		v_u_4 = v16:WaitForChild("Humanoid")
		if v_u_4 then
			if Game:GetService("StarterGui"):GetCoreGuiEnabled(Enum.CoreGuiType.Health) then
				healthChangedConnection = v_u_4.HealthChanged:connect(UpdateGui)
				humanoidDiedConnection = v_u_4.Died:connect(humanoidDied)
				UpdateGui(v_u_4.Health)
			end
		else
			return
		end
	else
		return
	end
end
if not v1 then
	local v17 = Instance.new("Frame")
	v17.Name = "HealthGui"
	v17.BackgroundTransparency = 1
	v17.Size = UDim2.new(1, 0, 1, 0)
	game.Players.LocalPlayer.CharacterAdded:wait()
	startGui()
	CreateGui()
	game.Players.LocalPlayer.CharacterAdded:connect(startGui)
end