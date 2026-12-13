-- Object: Players.Rvlxzzzzz23.PlayerGui.Scripts.ServerUpdateClientProperty
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = {}
local v_u_2 = {}
function game.ReplicatedStorage.Interaction.ServerUpdateClientProperty.OnClientInvoke(p3, p4, p5) -- name: OnClientInvoke
	-- upvalues: (copy) v_u_1, (copy) v_u_2
	if p3.Name == "Needle" then
		if v_u_1[p3] then
			p3 = v_u_1[p3]
		else
			local v6 = p3.Parent
			v_u_1[p3] = p3:Clone()
			p3.Parent = nil
			p3 = v_u_1[p3]
			p3.Parent = v6
			p3.Parent.HingeConstraint.Attachment0 = p3.Attachment0
		end
	elseif p3.Name == "HingeConstraint" then
		if v_u_2[p3] then
			p3 = v_u_2[p3]
		else
			local v7 = p3.Parent
			v_u_2[p3] = p3:Clone()
			p3.Parent = nil
			p3 = v_u_2[p3]
			p3.Parent = v7
		end
	end
	p3[p4] = p5
end