-- Object: Players.Rvlxzzzzz23.PlayerGui.BumpButton
-- Class: ModuleScript
-- Decompiled by executor if supported.

game:GetService("RunService")
local v_u_1 = game:GetService("TweenService")
local v_u_2 = TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true)
local v_u_3 = game.Players.LocalPlayer.PlayerGui:WaitForChild("ClientSounds").Bump
local v4 = {}
local v_u_5 = {}
local v_u_6 = false
local v_u_7 = nil
function v4.Bump(p8, p9) -- name: Bump
	-- upvalues: (ref) v_u_6, (ref) v_u_7, (copy) v_u_5, (copy) v_u_3, (copy) v_u_1, (copy) v_u_2
	if v_u_6 and tick() - v_u_7 > 1 then
		v_u_6 = false
	end
	if v_u_5[p8] and tick() - v_u_5[p8] > 1 then
		v_u_5[p8] = false
	end
	if v_u_5[p8] or v_u_6 then
		return false
	end
	v_u_6 = true
	v_u_7 = tick()
	v_u_5[p8] = tick()
	local v10 = p8.BackgroundColor3
	v_u_3:play()
	if not p9 then
		local v11 = v_u_1:Create(p8, v_u_2, {
			["BackgroundColor3"] = Color3.new(v10.r * 0.5, v10.g * 0.5, v10.b * 0.5)
		})
		v11:Play()
		v11.Completed:Wait()
		p8.BackgroundColor3 = v10
	end
	v_u_6 = false
	v_u_5[p8] = false
	return true
end
return v4