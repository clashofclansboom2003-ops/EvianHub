-- Object: ReplicatedStorage.Util.Tween.types.UDim2
-- Class: ModuleScript
-- Decompiled by executor if supported.

return function(p1, p2, p3)
	return UDim2.new((p2.X.Scale - p1.X.Scale) * p3 + p1.X.Scale, (p2.X.Offset - p1.X.Offset) * p3 + p1.X.Offset, (p2.Y.Scale - p1.Y.Scale) * p3 + p1.Y.Scale, (p2.Y.Offset - p1.Y.Offset) * p3 + p1.Y.Offset)
end