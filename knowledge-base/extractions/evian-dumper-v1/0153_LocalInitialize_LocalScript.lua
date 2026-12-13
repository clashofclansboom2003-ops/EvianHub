-- Object: Players.Rvlxzzzzz23.PlayerGui.ServerInitializing.LocalInitialize
-- Class: LocalScript
-- Decompiled by executor if supported.

local v1 = game.Players.LocalPlayer
local v2 = workspace.CurrentCamera
local v_u_3 = game.ReplicatedStorage.StoreAssetsLoaded
local v_u_4 = game.ReplicatedStorage.RegionInfo
local v5 = game:GetService("RunService")
function getTreeCount() -- name: getTreeCount
	-- upvalues: (copy) v_u_4
	local v6 = 0
	for _, v7 in pairs(v_u_4:GetChildren()) do
		if not (v7:FindFirstChild("MaxTreeCount") and v7:FindFirstChild("TreeCount")) then
			continue
		end
		v6 = v6 + v7.MaxTreeCount.Value - v7.TreeCount.Value
	end
	return v6
end
function getLoadCount() -- name: getLoadCount
	-- upvalues: (copy) v_u_4
	local v8 = 0
	for _, v9 in pairs(v_u_4:GetChildren()) do
		if not v9:FindFirstChild("SuperSpeed") then
			continue
		end
		v8 = v8 + (v9.SuperSpeed.Value and 1 or 0)
	end
	return v8
end
local v10 = game.ReplicatedStorage.RegionInfo
for _, v11 in pairs(v10:GetChildren()) do
	local _ = v11.SuperSpeed.Value
end
function getAssetCount() -- name: getAssetCount
	-- upvalues: (copy) v_u_3
	return v_u_3.NumAssets.Value - v_u_3.LoadedAssets.Value
end
while #v10:GetChildren() < 1 do
	task.wait()
end
if getLoadCount() > 1 or not v_u_3.Value then
	script.Parent.Label.Visible = true
	local v_u_12 = {}
	function setWorkspaceGuis(p13) -- name: setWorkspaceGuis
		-- upvalues: (copy) v_u_12
		for _, v14 in pairs(p13:GetChildren()) do
			if (v14:IsA("BillboardGui") or v14:IsA("SurfaceGui")) and v14.Enabled then
				local v15 = v_u_12
				table.insert(v15, v14)
				v14.Enabled = false
			end
			setWorkspaceGuis(v14)
		end
	end
	setWorkspaceGuis(workspace)
	local v16 = {}
	for v17 = 0, 10 do
		local v18 = Instance.new("Part", workspace.Effects)
		v18.Material = Enum.Material.Neon
		v18.BrickColor = BrickColor.new("Really black")
		v18.Transparency = 0.85
		v18.Anchored = true
		v18.CanCollide = false
		v18.CanQuery = false
		v18.Size = Vector3.new(10, 10, 0.2)
		v18.Name = "NeonBlur"
		v18.CFrame = v2.CoordinateFrame * CFrame.new(0, 0, -0.65 - v17 * 0.05)
		table.insert(v16, v18)
		v5.RenderStepped:wait()
	end
	while getLoadCount() > 1 or not v_u_3.Value do
		for v19, v20 in pairs(v16) do
			v20.CFrame = v2.CoordinateFrame * CFrame.new(0, 0, -0.65 - v19 * 0.05)
		end
		script.Parent.Label.TreeCount.Text = "Tree " .. getTreeCount()
		script.Parent.Label.LoadCount.Text = "Region " .. getLoadCount()
		script.Parent.Label.AssetCount.Text = ""
		v5.RenderStepped:wait()
	end
	script.Parent.Label.Visible = false
	for _, v21 in pairs(v16) do
		v21:Destroy()
		v5.RenderStepped:wait()
	end
	for _, v22 in pairs(workspace.Effects:GetChildren()) do
		if v22.Name ~= "NeonBlur" then
			continue
		end
		v22:Destroy()
	end
	for _, v23 in pairs(v_u_12) do
		v23.Enabled = true
	end
end
v1:WaitForChild("IsChatting").Value = 0
script.Parent.Initializing.Value = false
script.Parent.Parent:WaitForChild("MenuGUI"):WaitForChild("Open").Visible = true