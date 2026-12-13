-- Object: Players.Rvlxzzzzz23.PlayerGui.Scripts.SetGamepadIcons
-- Class: LocalScript
-- Decompiled by executor if supported.

local v1 = script.Parent.Parent
local v_u_2 = require(v1:WaitForChild("ButtonIcons"))
local v_u_3 = game:GetService("UserInputService")
function check(p4) -- name: check
	-- upvalues: (copy) v_u_2, (copy) v_u_3
	if p4:IsA("ImageLabel") or p4:IsA("ImageButton") then
		if v_u_2.xbox[p4.Image] then
			local v5 = p4.Image
			local v6
			if v_u_3:GetStringForKeyCode(Enum.KeyCode.ButtonA) == "ButtonCross" then
				v6 = v_u_2.ps[v5]
			else
				v6 = v_u_2.xbox[v5]
			end
			p4.Image = v6
			return
		end
		if p4:FindFirstChild("Gamepad") then
			local v7 = p4.Gamepad.Value
			local v8
			if v_u_3:GetStringForKeyCode(Enum.KeyCode.ButtonA) == "ButtonCross" then
				v8 = v_u_2.ps[v7]
			else
				v8 = v_u_2.xbox[v7]
			end
			p4.Gamepad.Value = v8
			p4.Image = v8
		end
	end
end
v1.DescendantAdded:connect(check)
function recurse(p9) -- name: recurse
	for _, v10 in pairs(p9:GetChildren()) do
		check(v10)
		recurse(v10)
	end
end
recurse(v1)