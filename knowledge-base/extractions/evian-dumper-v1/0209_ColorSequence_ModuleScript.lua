-- Object: ReplicatedStorage.Util.Tween.types.ColorSequence
-- Class: ModuleScript
-- Decompiled by executor if supported.

return function(p1, p2, p3)
	local v4 = {}
	for v5 = 1, #p1.Keypoints do
		v4[v5] = Color3.new((p2[v5].r - p1[v5].r) * p3 + p1[v5].r, (p2[v5].g - p1[v5].g) * p3 + p1[v5].g, (p2[v5].b - p1[v5].b) * p3 + p1[v5].b)
	end
	return ColorSequence.new(v4[1], v4[2])
end