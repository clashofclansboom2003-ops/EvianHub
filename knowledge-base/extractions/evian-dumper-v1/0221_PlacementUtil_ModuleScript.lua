-- Object: ReplicatedStorage.Util.PlacementUtil
-- Class: ModuleScript
-- Decompiled by executor if supported.

local v_u_16 = {
	["SetModelAppearance"] = function(p1, p2) -- name: SetModelAppearance
		local v3 = p1:FindFirstChild("Highlight")
		if not v3 then
			v3 = Instance.new("Highlight")
			v3.OutlineColor = Color3.new(1, 1, 1)
			v3.OutlineTransparency = 0.5
			v3.FillTransparency = 0.5
			v3.Parent = p1
		end
		v3.FillColor = p2 and BrickColor.Green().Color or BrickColor.Red().Color
	end,
	["SetBoundingBoxAppearance"] = function(p4, p5) -- name: SetBoundingBoxAppearance
		p4.SelectionBox.Color3 = p5 and BrickColor.Green().Color or BrickColor.Red().Color
		p4.SelectionBox.SurfaceColor3 = p5 and BrickColor.Green().Color or BrickColor.Red().Color
	end,
	["GetDraggerBoundingBox"] = function(p6) -- name: GetDraggerBoundingBox
		local v7 = Instance.new("Model")
		local v8 = Instance.new("Part")
		v8.CanCollide = false
		v8.CanTouch = false
		v8.CanQuery = false
		v8.Anchored = true
		v8.Transparency = 1
		v8.TopSurface = Enum.SurfaceType.Smooth
		v8.BottomSurface = Enum.SurfaceType.Smooth
		v8.Size = p6:GetExtentsSize()
		v8.CFrame = p6.Main.CFrame * CFrame.new(0, v8.Size.Y / 2 - p6.Main.Size.Y / 2, 0)
		v8.Parent = v7
		local v9 = Instance.new("SelectionBox")
		v9.Transparency = 0.5
		v9.SurfaceTransparency = 0.7
		v9.LineThickness = 0.07
		v9.Adornee = v8
		v9.Parent = v7
		v7.PrimaryPart = v8
		v7.Parent = workspace.Effects
		return v7
	end,
	["PrepareModel"] = function(p10) -- name: PrepareModel
		-- upvalues: (copy) v_u_16
		for _, v11 in pairs(p10:GetChildren()) do
			local v12
			if v11:IsA("Seat") or v11:IsA("VehicleSeat") then
				v12 = Instance.new("Part", v11.Parent)
				v12.Transparency = v11.Transparency
				v12.Size = v11.Size
				v12.CFrame = v11.CFrame
				v12.Material = v11.Material
				v12.Parent = v11.Parent
				v11:Destroy()
			else
				v12 = v11
			end
			if v12:IsA("BasePart") then
				if v12:IsA("UnionOperation") then
					v12.UsePartColor = true
				end
				v12.CanCollide = false
				v12.CanTouch = false
				v12.CanQuery = false
				v12.Anchored = true
				v12.TopSurface = Enum.SurfaceType.Smooth
				v12.BottomSurface = Enum.SurfaceType.Smooth
				v12.LeftSurface = Enum.SurfaceType.Smooth
				v12.RightSurface = Enum.SurfaceType.Smooth
				v12.FrontSurface = Enum.SurfaceType.Smooth
				v12.BackSurface = Enum.SurfaceType.Smooth
				local _ = v12.Transparency < 0.7
				v12.CollisionGroupId = 10
				v12.BrickColor = BrickColor.new("Light grey")
				v_u_16.PrepareModel(v12)
			elseif v12:IsA("Model") then
				v_u_16.PrepareModel(v12)
			elseif v12:IsA("DataModelMesh") then
				if not v12:IsA("FileMesh") then
					continue
				end
				v12.TextureId = ""
			else
				v12:Destroy()
			end
		end
	end,
	["GetParts"] = function(_, p13) -- name: GetParts
		local v14 = {}
		for _, v15 in pairs(p13:GetDescendants()) do
			if not v15:IsA("BasePart") then
				continue
			end
			table.insert(v14, v15)
		end
		return v14
	end
}
return v_u_16