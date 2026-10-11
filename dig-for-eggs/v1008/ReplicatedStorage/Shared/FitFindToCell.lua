return function(instance, p, p2)
	local _, v = instance:GetBoundingBox()
	local v2 = p2 * 0.86 / math.max(v.X, v.Y, v.Z)
	instance:ScaleTo(instance:GetScale() * v2)
	local boundingBox, v3 = instance:GetBoundingBox()
	local cframe = instance:GetPivot():ToObjectSpace(boundingBox)
	instance:PivotTo(p * CFrame.new(0, -p2 / 2 + 0.16 + v3.Y / 2, 0) * cframe:Inverse())

	for _, attributeName in { "TopOffset", "BottomOffset" } do
		local attribute = instance:GetAttribute(attributeName)

		if attribute then
			instance:SetAttribute(attributeName, attribute * v2)
		end
	end
end