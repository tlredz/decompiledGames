local Parts = {
	new = function(parent, name, size, cframe, color, p, shape, p2)
		local instance = Instance.new(shape == "Wedge" and "WedgePart" or "Part")
		instance.Name = name
		instance.Size = size
		instance.CFrame = cframe
		local material = p or Enum.Material.SmoothPlastic
		instance.Color = color
		instance.Material = material
		local smooth = Enum.SurfaceType.Smooth
		local smooth2 = Enum.SurfaceType.Smooth
		instance.TopSurface = smooth
		instance.BottomSurface = smooth2
		instance.Anchored = true
		instance.CanCollide = false
		instance.CanTouch = false
		instance.CanQuery = false
		instance.Massless = true

		if shape and shape ~= "Wedge" then
			instance.Shape = shape
		end

		if p2 then
			instance:SetAttribute("DrillRotorPart", true)
		end

		instance.Parent = parent
		return instance
	end
}

function Parts.ring(p, p2, p3, p4, p5, p6, p7, p8)
	return Parts.new(
		p,
		p2,
		Vector3.new(p5, p4 * 2, p4 * 2),
		CFrame.new(0, p3, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
		p6,
		p7,
		Enum.PartType.Cylinder,
		p8
	)
end

function Parts.attachment(parent, name, position)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Position = position
	attachment.Parent = parent
	return attachment
end

return Parts