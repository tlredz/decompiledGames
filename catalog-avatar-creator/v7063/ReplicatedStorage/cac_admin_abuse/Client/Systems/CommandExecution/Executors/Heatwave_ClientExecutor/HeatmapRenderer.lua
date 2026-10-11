local createVector = vector.create

local function sampleHeat(p, data, p2, p3)
	local noiseScale = data.NoiseScale or p3.Server.NoiseScale
	local seed = data.Seed or 0
	local driftVector = data.DriftVector or {}
	local x = driftVector.X or 0
	local y = driftVector.Y or 0
	local z = driftVector.Z or 0.03
	local v = seed + x * p2
	local v2 = seed * 1.618 + y * p2
	local v3 = seed * 2.414 + z * p2
	return (math.clamp((math.noise((p.X + v) * noiseScale, (p.Z + v2) * noiseScale, v3) + 1) * 0.5, 0, 1))
end

local function coolingInfluenceAt(p, items, p2)
	if typeof(items) ~= "table" then
		return 0
	end

	local vector = Vector2.new(p.X, p.Z)
	local v = 0

	for _, item in items do
		if not (typeof(item) == "table" and typeof(item.Center) == "Vector3" and typeof(item.Radius) == "number") then
			continue
		end

		local v2 = math.max(0.01, item.Radius)
		local magnitude = (vector - Vector2.new(item.Center.X, item.Center.Z)).Magnitude

		if not (magnitude <= v2) then
			continue
		end

		local v3 = 1 - magnitude / v2

		if item.Active == false then
			v3 *= p2.CoolZoneInactiveFactor
		end

		v = math.max(v, v3)
	end

	return v
end

local function createGroundCells(data, heatmapOverlaySizeStuds, p, object)
	local v = heatmapOverlaySizeStuds * 0.5
	local v2 = heatmapOverlaySizeStuds / p.GridDim
	local result = {}

	for i = 1, p.GridDim do
		for j = 1, p.GridDim do
			local v3 = data.X - v + (i - 0.5) * v2
			local v4 = data.Z - v + (j - 0.5) * v2
			local vector = Vector3.new(v3, data.Y + 420, v4)
			local raycastResult = workspace:Raycast(vector, createVector(0, -1200, 0))
			local v5

			if raycastResult then
				v5 = raycastResult.Position.Y + p.CellHeight
			else
				v5 = data.Y + p.CellHeight
			end

			local part = Instance.new("Part")
			part.Name = "HeatCell"
			part.Anchored = true
			part.CanCollide = false
			part.Material = Enum.Material.Neon
			part.Transparency = 0.92
			part.Color = Color3.fromRGB(255, 190, 120)
			part.Size = Vector3.new(v2 * 0.86, 0.1, v2 * 0.86)
			part.CFrame = CFrame.new(v3, v5, v4)
			part.Parent = workspace
			table.insert(result, part)
			object:Add(part, "Destroy")
		end
	end

	return result
end

local function createEditableHeatOverlay(p, heatmapOverlaySizeStuds, data, object, object2)
	local part = Instance.new("Part")
	part.Name = "HeatEditableOverlay"
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.Size = Vector3.new(heatmapOverlaySizeStuds, 0.01, heatmapOverlaySizeStuds)
	part.CFrame = CFrame.new(p.X, data.EditableHeightOffset, p.Z)
	part.Parent = workspace
	object:Add(part, "Destroy")
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Name = "HeatEditableSurface"
	surfaceGui.Face = Enum.NormalId.Top
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui.PixelsPerStud = data.EditablePixelsPerStud
	surfaceGui.AlwaysOnTop = true
	surfaceGui.Adornee = part
	surfaceGui.Parent = part
	object:Add(surfaceGui, "Destroy")
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "HeatEditableImage"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.ImageTransparency = data.EditableImageTransparency
	imageLabel.ScaleType = Enum.ScaleType.Stretch
	imageLabel.Parent = surfaceGui
	local imageContent = nil

	if not (pcall(function()
		imageContent = object2:CreateEditableImage({
			Size = Vector2.new(data.EditableResolution, data.EditableResolution)
		})
	end) and imageContent) then
		return nil
	end

	local v = false
	pcall(function()
		imageLabel.ImageContent = Content.fromObject(imageContent)
		v = true
	end)

	if not v and typeof(imageContent.GetContent) == "function" then
		pcall(function()
			imageLabel.Image = imageContent:GetContent()
			v = true
		end)
	end

	if not v then
		pcall(function()
			imageLabel.ImageContent = imageContent
			v = true
		end)
	end

	if not v then
		part:Destroy()
		return nil
	end

	local editableResolution = data.EditableResolution
	local v2 = heatmapOverlaySizeStuds * 0.5
	local buf = buffer.create(editableResolution * editableResolution * 4)
	local v3 = v2 * 2 / (editableResolution - 1)
	local v4 = p.Z - v2
	local v5 = p.X - v2

	local function render(data2, p2, list, p3, p4, callback)
		debug.profilebegin("Calculate heatmap buffer")
		local noiseScale = data2.NoiseScale or p3.Server.NoiseScale
		local seed = data2.Seed or 0
		local driftVector = data2.DriftVector or {}
		local v6 = seed + (driftVector.X or 0) * p2
		local v7 = seed * 1.618 + (driftVector.Y or 0) * p2
		local v8 = seed * 2.414 + (driftVector.Z or 0.03) * p2
		local v9

		if typeof(list) == "table" then
			v9 = #list > 0
		else
			v9 = false
		end

		local coolZoneBlendMax = data.CoolZoneBlendMax
		local coolZoneColor = data.CoolZoneColor
		local coolZoneInactiveFactor = data.CoolZoneInactiveFactor
		local heatAlphaBase = data.HeatAlphaBase
		local heatAlphaExponent = data.HeatAlphaExponent
		local heatAlphaScale = data.HeatAlphaScale
		local heatAlphaCoolBonus = data.HeatAlphaCoolBonus
		local total = 0

		for i = 0, editableResolution - 1 do
			local v10 = v4 + i * v3
			local v11 = (v10 + v7) * noiseScale

			for j = 0, editableResolution - 1 do
				local v12 = v5 + j * v3
				local v13 = math.clamp((math.noise((v12 + v6) * noiseScale, v11, v8) + 1) * 0.5, 0, 1)
				local v14 = v13 * v13 * (3 - v13 * 2)
				local v15 = 0

				if v9 then
					for _, v16 in list do
						if not (typeof(v16) == "table" and typeof(v16.Center) == "Vector3" and typeof(v16.Radius) == "number") then
							continue
						end

						local v17 = math.max(0.01, v16.Radius)
						local v18 = v12 - v16.Center.X
						local v19 = v10 - v16.Center.Z
						local v20 = math.sqrt(v18 * v18 + v19 * v19)

						if not (v20 <= v17) then
							continue
						end

						local v21 = 1 - v20 / v17

						if v16.Active == false then
							v21 *= coolZoneInactiveFactor
						end

						if v15 < v21 then
							v15 = v21
						end
					end
				end

				local v16 = callback(v14)

				if v15 > 0 then
					local v17 = math.clamp(v15 * coolZoneBlendMax, 0, coolZoneBlendMax)
					v16 = p4.lerpColor(v16, coolZoneColor, v17)
				end

				local v17 = math.clamp(heatAlphaBase + v14 ^ heatAlphaExponent * heatAlphaScale, 0, 1)

				if v15 > 0 then
					v17 = math.clamp(v17 + v15 * heatAlphaCoolBonus, 0, 1)
				end

				buffer.writeu8(buf, total, (math.clamp(math.floor(v16.R * 255 + 0.5), 0, 255)))
				buffer.writeu8(buf, total + 1, (math.clamp(math.floor(v16.G * 255 + 0.5), 0, 255)))
				buffer.writeu8(buf, total + 2, (math.clamp(math.floor(v16.B * 255 + 0.5), 0, 255)))
				buffer.writeu8(buf, total + 3, (math.clamp(math.floor(v17 * 255 + 0.5), 0, 255)))
				total += 4
			end
		end

		debug.profileend()

		if typeof(imageContent.WritePixelsBuffer) ~= "function" then
			return false
		end

		debug.profilebegin("Write to Editable Image")
		local v10 = pcall(function()
			imageContent:WritePixelsBuffer(Vector2.zero, Vector2.new(editableResolution, editableResolution), buf)
		end)
		debug.profileend()

		if v10 then
			return true
		end

		return false
	end

	return { Render = render }
end

local HeatmapRenderer = {}

function HeatmapRenderer.createState(center, p, p2, p3, p4, p5)
	local editableHeatOverlay = createEditableHeatOverlay(
		center,
		p2.HeatmapOverlaySizeStuds or (p.MapRadius or p4.Server.MapRadius) * 2,
		p2,
		p3,
		p5
	)
	return {
		EditableOverlay = editableHeatOverlay,
		Cells = editableHeatOverlay and {} or createGroundCells(
			center,
			p2.HeatmapOverlaySizeStuds or (p.MapRadius or p4.Server.MapRadius) * 2,
			p2,
			p3
		),
		Center = center,
		OverlaySizeStuds = p2.HeatmapOverlaySizeStuds or (p.MapRadius or p4.Server.MapRadius) * 2
	}
end

function HeatmapRenderer:ensureOverlay(p, p2, p3, p4, p5)
	if self.EditableOverlay or #self.Cells > 0 then
		return
	end

	local center = p.Center or createVector(0, 0, 0)
	local mapRadius = p.MapRadius or p4.Server.MapRadius
	local heatmapOverlaySizeStuds = p2.HeatmapOverlaySizeStuds or mapRadius * 2
	self.EditableOverlay = createEditableHeatOverlay(center, heatmapOverlaySizeStuds, p2, p3, p5)

	if not self.EditableOverlay then
		self.Cells = createGroundCells(center, heatmapOverlaySizeStuds, p2, p3)
	end
end

function HeatmapRenderer.renderEditable(p, p2, p3, p4, p5, p6, p7)
	if p.EditableOverlay then
		return p.EditableOverlay.Render(p2, p3, p4, p5, p6, p7)
	end

	return false
end

function HeatmapRenderer.renderGridCells(p, data, p2, list, p3, p4, callback, p5)
	local config = p.Config
	local noiseScale = data.NoiseScale or p3.Server.NoiseScale
	local seed = data.Seed or 0
	local driftVector = data.DriftVector or {}
	local v = seed + (driftVector.X or 0) * p2
	local v2 = seed * 1.618 + (driftVector.Y or 0) * p2
	local v3 = seed * 2.414 + (driftVector.Z or 0.03) * p2
	local v4

	if typeof(list) == "table" then
		v4 = #list > 0
	else
		v4 = false
	end

	local coolZoneBlendMax = config.CoolZoneBlendMax
	local coolZoneColor = config.CoolZoneColor
	local coolZoneInactiveFactor = config.CoolZoneInactiveFactor
	local cellTransparencyCool = config.CellTransparencyCool
	local cellTransparencyHot = config.CellTransparencyHot
	local fallbackPulseStrength = config.FallbackPulseStrength
	local v5 = (math.sin(p5 * config.FallbackPulseSpeed) + 1) * 0.5

	for _, cell in p.Cells do
		local x = cell.Position.X
		local z = cell.Position.Z
		local v6 = math.clamp((math.noise((x + v) * noiseScale, (z + v2) * noiseScale, v3) + 1) * 0.5, 0, 1)
		local v7 = v6 * v6 * (3 - v6 * 2)
		local v8 = 0

		if v4 then
			for _, v9 in list do
				if not (typeof(v9) == "table" and typeof(v9.Center) == "Vector3" and typeof(v9.Radius) == "number") then
					continue
				end

				local v10 = math.max(0.01, v9.Radius)
				local v11 = x - v9.Center.X
				local v12 = z - v9.Center.Z
				local v13 = math.sqrt(v11 * v11 + v12 * v12)

				if not (v13 <= v10) then
					continue
				end

				local v14 = 1 - v13 / v10

				if v9.Active == false then
					v14 *= coolZoneInactiveFactor
				end

				if v8 < v14 then
					v8 = v14
				end
			end
		end

		local color = callback(v7)

		if v8 > 0 then
			local v9 = math.clamp(v8 * coolZoneBlendMax, 0, coolZoneBlendMax)
			color = p4.lerpColor(color, coolZoneColor, v9)
		end

		cell.Color = color
		cell.Transparency = p4.lerp(cellTransparencyCool, cellTransparencyHot, v7) - fallbackPulseStrength * v5 * v7
	end
end

function HeatmapRenderer:fallbackToGrid(p, p2, p3, p4, _)
	self.EditableOverlay = nil

	if #self.Cells == 0 then
		local center = p.Center or createVector(0, 0, 0)
		local mapRadius = p.MapRadius or p4.Server.MapRadius
		local heatmapOverlaySizeStuds = p2.HeatmapOverlaySizeStuds or mapRadius * 2
		self.Cells = createGroundCells(center, heatmapOverlaySizeStuds, p2, p3)
	end
end

return HeatmapRenderer