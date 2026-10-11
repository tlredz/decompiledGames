local color = Color3.fromRGB(0, 255, 0)
local color2 = Color3.fromRGB(255, 35, 35)
return {
	new = function(parent, p, data)
		local part = Instance.new("Part")
		part.Name = "PlacementBase"
		part.Size = Vector3.new(data.X + 0.4, 0.08, data.Z + 0.4)
		part.CFrame = CFrame.new(p.Position.X, p.Position.Y - data.Y / 2, p.Position.Z)
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		local smoothPlastic = Enum.Material.SmoothPlastic
		part.CastShadow = false
		part.Material = smoothPlastic
		part.Transparency = 0.7
		local smooth = Enum.SurfaceType.Smooth
		local smooth2 = Enum.SurfaceType.Smooth
		part.TopSurface = smooth
		part.BottomSurface = smooth2
		part.Color = color2
		part.Parent = parent
		local selectionBox = Instance.new("SelectionBox")
		selectionBox.Name = "Outline"
		selectionBox.Adornee = part
		selectionBox.LineThickness = 0.045
		selectionBox.SurfaceTransparency = 1
		selectionBox.Color3 = color2
		selectionBox.Parent = part
		return function(p2)
			local color3

			if p2 then
				color3 = color
			else
				color3 = color2
			end

			local v = selectionBox
			part.Color = color3
			v.Color3 = color3
		end
	end
}