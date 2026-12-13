-- Object: ReplicatedStorage.Util.Tween.types.NumberRange
-- Class: ModuleScript
-- Decompiled by executor if supported.

return function(p1, p2, p3)
	return NumberRange.new((p2.Min - p1.Min) * p3 + p1.Min, (p2.Max - p1.Max) * p3 + p1.Max)
end