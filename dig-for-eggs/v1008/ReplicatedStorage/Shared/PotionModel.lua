local createVector = vector.create
local PotionConfig = require(script.Parent.PotionConfig)
local PotionAssets = require(script.Parent.PotionAssets)
local PotionHoldConfig = require(script.Parent.PotionHoldConfig)
local PotionModel = {}
local color = Color3.fromRGB(241, 185, 72)
local color2 = Color3.fromRGB(255, 244, 202)

function PotionModel.create(potionId)
	local v = assert(PotionConfig.Types[potionId], "Unknown potion")
	local color3 = Color3.fromRGB(table.unpack(v.Color))
	local model = Instance.new("Model")
	model.Name = v.Name
	model:SetAttribute("PotionId", potionId)

	local function part(name, size, cframe, color4, p, p2, value)
		local part2 = Instance.new("Part")
		part2.Name = name
		part2.Size = size
		part2.CFrame = cframe
		local material = p2 or Enum.Material.SmoothPlastic
		part2.Color = color4
		part2.Material = material
		local shape

		if p == Enum.PartType.Ball then
			shape = Enum.PartType.Block
		else
			shape = p or Enum.PartType.Block
		end

		part2.Shape = shape

		if p == Enum.PartType.Ball then
			local specialMesh = Instance.new("SpecialMesh")
			specialMesh.MeshType = Enum.MeshType.Sphere
			specialMesh.Parent = part2
		end

		part2.Transparency = value or 0
		part2.Anchored = true
		part2.CanCollide = false
		part2.CanTouch = false
		part2.CanQuery = false
		part2.CastShadow = false
		part2.Massless = true
		part2.Parent = model
		return part2
	end

	local function cylinder(p, p2, p3, p4, p5, p6)
		return (part(
			p,
			Vector3.new(p4, p3 * 2, p3 * 2),
			CFrame.new(0, p2, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
			p5,
			Enum.PartType.Cylinder,
			p6
		))
	end

	model.PrimaryPart = part(
		"Handle",
		createVector(1.12, 1.25, 0.88),
		CFrame.new(0, 0, 0),
		color3:Lerp(Color3.new(1, 1, 1), 0.55),
		Enum.PartType.Ball,
		Enum.Material.Glass,
		0.3
	)
	part(
		"Elixir",
		createVector(0.94, 0.92, 0.72),
		CFrame.new(0, -0.1, 0),
		color3,
		Enum.PartType.Ball,
		Enum.Material.SmoothPlastic
	)
	local metal = Enum.Material.Metal
	part(
		"Foot",
		createVector(0.12, 0.68, 0.68),
		CFrame.new(0, -0.55, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
		color,
		Enum.PartType.Cylinder,
		metal
	)
	local lerped = color3:Lerp(color2, 0.55)
	local glass = Enum.Material.Glass
	part(
		"Neck",
		createVector(0.42, 0.44, 0.44),
		CFrame.new(0, 0.61, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
		lerped,
		Enum.PartType.Cylinder,
		glass
	)
	local metal2 = Enum.Material.Metal
	part(
		"Collar",
		createVector(0.16, 0.58, 0.58),
		CFrame.new(0, 0.64, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
		color,
		Enum.PartType.Cylinder,
		metal2
	)
	local glass2 = Enum.Material.Glass
	part(
		"Lip",
		createVector(0.1, 0.54, 0.54),
		CFrame.new(0, 0.85, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
		color2,
		Enum.PartType.Cylinder,
		glass2
	)
	local color4, v2 = Color3.fromRGB(134, 81, 47)
	part(
		"Cork",
		createVector(0.22, 0.41, 0.41),
		CFrame.new(0, 0.99, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
		color4,
		Enum.PartType.Cylinder,
		v2
	)
	local metal3 = Enum.Material.Metal
	part(
		"Cap",
		createVector(0.07, 0.47, 0.47),
		CFrame.new(0, 1.11, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
		color,
		Enum.PartType.Cylinder,
		metal3
	)
	part(
		"Seal",
		createVector(0.61, 0.61, 0.12),
		CFrame.new(0, 0, -0.435),
		color,
		Enum.PartType.Ball,
		Enum.Material.Metal
	)
	part(
		"SealInset",
		createVector(0.48, 0.48, 0.1),
		CFrame.new(0, 0, -0.5),
		color3:Lerp(Color3.new(0, 0, 0), 0.55),
		Enum.PartType.Ball
	)

	local function emblem(p, p2, p3, p4, p5, value)
		part(p, Vector3.new(p4, p5, 0.045), CFrame.new(p2, p3, -0.565) * CFrame.Angles(0, 0, value or 0), color2)
	end

	if potionId == "Training" then
		part(
			"Shaft",
			createVector(0.055, 0.28, 0.045),
			CFrame.new(0, 0.025, -0.565) * CFrame.Angles(0, 0, -0.4),
			color2
		)
		part(
			"Spade",
			createVector(0.18, 0.2, 0.045),
			CFrame.new(-0.07, -0.1, -0.565) * CFrame.Angles(0, 0, -0.4),
			color2,
			Enum.PartType.Ball
		)
		part(
			"Grip",
			createVector(0.13, 0.05, 0.045),
			CFrame.new(0.065, 0.16, -0.565) * CFrame.Angles(0, 0, -0.4),
			color2
		)
	elseif potionId == "Cash" then
		part("Coin", createVector(0.29, 0.29, 0.05), CFrame.new(0, 0, -0.565), color2, Enum.PartType.Ball)
		part("CoinMark", createVector(0.04, 0.18, 0.045), CFrame.new(0, 0, -0.565) * CFrame.Angles(0, 0, 0), color2)
	elseif potionId == "DigSpeed" then
		part(
			"BoltTop",
			createVector(0.085, 0.23, 0.045),
			CFrame.new(0.025, 0.09, -0.565) * CFrame.Angles(0, 0, -0.45),
			color2
		)
		part("BoltMiddle", createVector(0.19, 0.065, 0.045), CFrame.new(0, 0, -0.565) * CFrame.Angles(0, 0, 0), color2)
		part(
			"BoltBottom",
			createVector(0.085, 0.23, 0.045),
			CFrame.new(-0.025, -0.09, -0.565) * CFrame.Angles(0, 0, -0.45),
			color2
		)
	elseif potionId == "HatchLuck" then
		part("StarRay", createVector(0.055, 0.35, 0.045), CFrame.new(0, 0, -0.565) * CFrame.Angles(0, 0, 0), color2)
		part(
			"StarRay",
			createVector(0.055, 0.35, 0.045),
			CFrame.new(0, 0, -0.565) * CFrame.Angles(0, 0, 0.7853981633974483),
			color2
		)
		part(
			"StarRay",
			createVector(0.055, 0.35, 0.045),
			CFrame.new(0, 0, -0.565) * CFrame.Angles(0, 0, 1.5707963267948966),
			color2
		)
		part(
			"StarRay",
			createVector(0.055, 0.35, 0.045),
			CFrame.new(0, 0, -0.565) * CFrame.Angles(0, 0, 2.356194490192345),
			color2
		)
	else
		part(
			"Leaf",
			createVector(0.18, 0.32, 0.05),
			CFrame.new(0, 0.015, -0.565) * CFrame.Angles(0, 0, -0.45),
			color2,
			Enum.PartType.Ball
		)
		part(
			"Stem",
			createVector(0.035, 0.13, 0.045),
			CFrame.new(-0.045, -0.12, -0.565) * CFrame.Angles(0, 0, -0.45),
			color2
		)
	end

	part(
		"Glint",
		createVector(0.11, 0.32, 0.045),
		CFrame.new(-0.33, 0.22, -0.32) * CFrame.Angles(0, 0, -0.22),
		color2,
		Enum.PartType.Ball,
		Enum.Material.SmoothPlastic,
		0.2
	)
	return model
end

function PotionModel.tool(potionId)
	local kind = PotionConfig.Types[potionId]
	local tool = Instance.new("Tool")
	local name = kind.Name
	local formatted = `{kind.Label} · +{kind.Seconds}s per drink`
	tool.Name = name
	tool.ToolTip = formatted
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool.ManualActivationOnly = false
	tool.TextureId = PotionAssets.Icons[potionId] or ""
	tool:SetAttribute("ItemId", "Potion")
	tool:SetAttribute("PotionId", potionId)
	tool:AddTag("PotionTool")
	tool.Grip = PotionHoldConfig.Grip
	local v = PotionModel.create(potionId)
	v:ScaleTo(PotionHoldConfig.Scale)
	local primaryPart = v.PrimaryPart

	for _, child in v:GetChildren() do
		child.Anchored = false
		child.Parent = tool

		if child == primaryPart then
			continue
		end

		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = primaryPart
		weldConstraint.Part1 = child
		weldConstraint.Parent = child
	end

	v:Destroy()
	return tool
end

return PotionModel