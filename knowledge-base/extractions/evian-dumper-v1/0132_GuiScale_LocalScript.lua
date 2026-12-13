-- Object: Players.Rvlxzzzzz23.PlayerGui.Scripts.GuiScale
-- Class: LocalScript
-- Decompiled by executor if supported.

local v_u_1 = game:GetService("CollectionService")
local v2 = game:GetService("GuiService")
local v3 = game:GetService("RunService")
local v_u_4 = game.Players.LocalPlayer.PlayerGui
local v5 = workspace.CurrentCamera.ViewportSize
local v_u_6 = 1
local function v_u_8(p7) -- name: getLayerCollector
	-- upvalues: (copy) v_u_8
	if p7:IsA("LayerCollector") then
		return p7
	elseif p7 == game or not p7 then
		return nil
	else
		return v_u_8(p7.Parent)
	end
end
local function v_u_11(p9) -- name: scaleGuiElement
	-- upvalues: (copy) v_u_1, (copy) v_u_8, (ref) v_u_6
	if v_u_1:HasTag(p9, "GuiScaled") then
		return
	else
		v_u_1:AddTag(p9, "GuiScaled")
		local v10
		if p9:IsA("LayerCollector") then
			v10 = p9
		elseif p9 == game or not p9 then
			v10 = nil
		else
			v10 = v_u_8(p9.Parent)
		end
		if v10 and v_u_1:HasTag(v10, "GameLayerCollector") then
			if p9:IsA("GuiObject") then
				p9.Size = UDim2.new(p9.Size.X.Scale, p9.Size.X.Offset * v_u_6, p9.Size.Y.Scale, p9.Size.Y.Offset * v_u_6)
				p9.Position = UDim2.new(p9.Position.X.Scale, p9.Position.X.Offset * v_u_6, p9.Position.Y.Scale, p9.Position.Y.Offset * v_u_6)
				if p9:IsA("TextLabel") or (p9:IsA("TextButton") or p9:IsA("TextBox")) then
					p9.TextSize = p9.TextSize * v_u_6
					return
				end
			else
				if p9:IsA("UITextSizeConstraint") then
					p9.MaxTextSize = p9.MaxTextSize * v_u_6
					return
				end
				if p9:IsA("UIGridLayout") then
					p9.CellPadding = UDim2.new(p9.CellPadding.X.Scale, p9.CellPadding.X.Offset * v_u_6, p9.CellPadding.Y.Scale, p9.CellPadding.Y.Offset * v_u_6)
					p9.CellSize = UDim2.new(p9.CellSize.X.Scale, p9.CellSize.X.Offset * v_u_6, p9.CellSize.Y.Scale, p9.CellSize.Y.Offset * v_u_6)
					return
				end
				if p9:IsA("UIPadding") then
					p9.PaddingBottom = UDim.new(p9.PaddingBottom.Scale, p9.PaddingBottom.Offset * v_u_6)
					p9.PaddingTop = UDim.new(p9.PaddingTop.Scale, p9.PaddingTop.Offset * v_u_6)
					p9.PaddingRight = UDim.new(p9.PaddingRight.Scale, p9.PaddingRight.Offset * v_u_6)
					p9.PaddingLeft = UDim.new(p9.PaddingLeft.Scale, p9.PaddingLeft.Offset * v_u_6)
				end
			end
		end
	end
end
local function v13() -- name: setUIScale
	-- upvalues: (copy) v_u_4, (copy) v_u_11
	for _, v12 in pairs(v_u_4:GetDescendants()) do
		v_u_11(v12)
	end
	v_u_4.DescendantAdded:Connect(v_u_11)
end
local v14 = v5.X
local v15 = v5.Y
local v16 = math.min(v14, v15)
if v3:IsStudio() then
	v_u_6 = 1
elseif v16 < 460 then
	v_u_6 = 0.5
	v13()
elseif v16 < 650 then
	v_u_6 = 0.75
	v13()
elseif v2:IsTenFootInterface() then
	v_u_6 = 1.25
	v13()
end