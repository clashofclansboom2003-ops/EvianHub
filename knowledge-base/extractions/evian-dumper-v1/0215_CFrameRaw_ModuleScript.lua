-- Object: ReplicatedStorage.Util.Tween.types.CFrameRaw
-- Class: ModuleScript
-- Decompiled by executor if supported.

return function(p1, p2, p3)
	local v4, v5, v6 = p1:toEulerAnglesXYZ()
	local v7, v8, v9 = p2:toEulerAnglesXYZ()
	return CFrame.new((p2.p - p1.p) * p3 + p1.p) * CFrame.Angles((v7 - v4) * p3 + v4, (v8 - v5) * p3 + v5, (v9 - v6) * p3 + v6)
end