-- Object: ReplicatedStorage.Util.Tween.types.PhysicalProperties
-- Class: ModuleScript
-- Decompiled by executor if supported.

return function(p1, p2, p3)
	return PhysicalProperties.new((p2.Density - p1.Density) * p3 + p1.Density, (p2.Friction - p1.Friction) * p3 + p1.Friction, (p2.Elasticity - p1.Elasticity) * p3 + p1.Elasticity, (p2.FrictionWeight - p1.FrictionWeight) * p3 + p1.FrictionWeight, (p2.ElasticityWeight - p1.ElasticityWeight) * p3 + p1.ElasticityWeight)
end