-- Object: StarterPlayer.StarterPlayerScripts.SitPermissions
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("RunService")
local v_u_2 = game:GetService("CollectionService")
local v_u_3 = game.Players.LocalPlayer
local v_u_4 = v_u_3.Character or v_u_3.CharacterAdded:wait()
local v_u_5 = v_u_4:WaitForChild("HumanoidRootPart")
local v_u_6 = v_u_4:WaitForChild("Humanoid")
local v_u_7 = require(game.ReplicatedStorage.Interaction.InteractionPermission)
require(game.Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("ClientUserSettings"))
local v_u_8 = 0
local function v_u_9() -- name: jumpBoot
	-- upvalues: (copy) v_u_1, (ref) v_u_6
	v_u_1:BindToRenderStep("JumpBoot", Enum.RenderPriority.Input.Value + 1, function(_)
		-- upvalues: (ref) v_u_6
		v_u_6.Jump = true
	end)
	while v_u_6.SeatPart do
		task.wait(0.1)
	end
	v_u_1:UnbindFromRenderStep("JumpBoot")
end
local function v_u_14() -- name: seatChanged
	-- upvalues: (ref) v_u_6, (copy) v_u_7, (copy) v_u_3, (copy) v_u_9, (ref) v_u_8
	if v_u_6.SeatPart then
		if v_u_6.SeatPart then
			wait(1)
			local v10 = v_u_6.SeatPart
			local v11 = v10 and v10.Parent
			if v11 then
				v11 = v10.Parent:FindFirstChild("Owner")
			end
			local v12
			if v11 then
				local v13 = v10.Name == "DriveSeat" and "Drive" or "Sit"
				v12 = v_u_7:UserCanInteract(v_u_3, v10.Parent, v13) and true or false
			else
				v12 = true
			end
			if v12 then
				continue
			end
			v_u_9()
			return
		end
	else
		v_u_8 = os.clock()
	end
end
function charTouched(p15) -- name: charTouched
	-- upvalues: (copy) v_u_2, (copy) v_u_7, (copy) v_u_3, (ref) v_u_6
	if v_u_2:HasTag(p15, "Seat") then
		local v16 = p15 and p15.Parent
		if v16 then
			v16 = p15.Parent:FindFirstChild("Owner")
		end
		local v17
		if v16 then
			local v18 = p15.Name == "DriveSeat" and "Drive" or "Sit"
			v17 = v_u_7:UserCanInteract(v_u_3, p15.Parent, v18) and true or false
		else
			v17 = true
		end
		if v17 and not v_u_6.SeatPart then
			p15:Sit(v_u_6)
		end
	end
end
function newCharacter() -- name: newCharacter
	-- upvalues: (ref) v_u_4, (copy) v_u_3, (ref) v_u_5, (ref) v_u_6, (copy) v_u_14
	v_u_4 = v_u_3.Character
	v_u_5 = v_u_4:WaitForChild("HumanoidRootPart")
	v_u_6 = v_u_4:WaitForChild("Humanoid")
	v_u_6:GetPropertyChangedSignal("SeatPart"):connect(v_u_14)
	v_u_6.Touched:Connect(charTouched)
end
newCharacter()
v_u_3.CharacterAdded:connect(newCharacter)