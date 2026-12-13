-- Object: ReplicatedStorage.Util.GetItem
-- Class: ModuleScript
-- Decompiled by executor if supported.

function findHighestParent(p1) -- name: findHighestParent
	if p1 then
		if p1.Parent:FindFirstChild("Owner") then
			return p1.Parent
		elseif p1.Parent == workspace then
			return nil
		else
			return findHighestParent(p1.Parent)
		end
	else
		return nil
	end
end
return findHighestParent