-- Object: ReplicatedStorage.Util.Tween.types.Color3
-- Class: ModuleScript
-- Decompiled by executor if supported.

return function(p1, p2, p3)
	return Color3.new((p2.r - p1.r) * p3 + p1.r, (p2.g - p1.g) * p3 + p1.g, (p2.b - p1.b) * p3 + p1.b)
end