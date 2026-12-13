-- Object: ReplicatedStorage.Util.Tween.types.UDim
-- Class: ModuleScript
-- Decompiled by executor if supported.

return function(p1, p2, p3)
	return UDim.new((p2.Scale - p1.Scale) * p3 + p1.Scale, (p2.Offset - p1.Offset) * p3 + p1.Offset)
end