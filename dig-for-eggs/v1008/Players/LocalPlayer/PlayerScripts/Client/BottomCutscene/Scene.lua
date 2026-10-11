local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EggModel = require(ReplicatedStorage.Shared.EggModel)
local Timeline = require(script.Parent.Timeline)
local Avatar = require(script.Parent.Avatar)
local color = Color3.fromRGB(255, 207, 82)
local color2 = Color3.fromRGB(17, 20, 31)
return {
	new = function(parent, p)
		local function part(name, size, p2, color3, p3)
			local part2 = Instance.new("Part")
			local cframe = CFrame.new(createVector(2048, 256, 2048)) * p2
			part2.Name = name
			part2.Size = size
			part2.CFrame = cframe
			local material = p3 or Enum.Material.Slate
			part2.Color = color3
			part2.Material = material
			part2.Anchored = true
			part2.CanCollide = false
			part2.CanTouch = false
			part2.CanQuery = false
			local smooth = Enum.SurfaceType.Smooth
			local smooth2 = Enum.SurfaceType.Smooth
			part2.TopSurface = smooth
			part2.BottomSurface = smooth2
			part2.Parent = parent
			return part2
		end

		local function disc(name, p2, p3, p4, color3, p5)
			local v = part(
				name,
				Vector3.new(p3, p2 * 2, p2 * 2),
				CFrame.new(0, p4, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
				color3,
				p5
			)
			v.Shape = Enum.PartType.Cylinder
			return v
		end

		part("BackdropFloor", createVector(260, 2, 260), CFrame.new(0, -2.5, 0), color2)
		part("BackdropCeiling", createVector(260, 2, 260), CFrame.new(0, 110, 0), color2)

		for _, v in { 0, 1.5707963267948966, 3.141592653589793, 4.71238898038469 } do
			part("BackdropWall", createVector(260, 112, 2), CFrame.Angles(0, v, 0) * CFrame.new(0, 54, 125), color2)
		end

		local parent2 = part("SoftOverheadLight", createVector(28, 0.2, 28), CFrame.new(0, 18, 0), color2)
		parent2.Transparency = 1
		parent2.CastShadow = false
		local surfaceLight = Instance.new("SurfaceLight")
		local bottom = Enum.NormalId.Bottom
		surfaceLight.Name = "StageFill"
		surfaceLight.Face = bottom
		surfaceLight.Color = Color3.fromRGB(255, 244, 224)
		surfaceLight.Brightness = 0.8
		surfaceLight.Range = 36
		surfaceLight.Angle = 120
		surfaceLight.Shadows = false
		surfaceLight.Parent = parent2
		local color3, v = Color3.fromRGB(31, 34, 44)
		local part_2 = part(
			"Dais",
			createVector(1.4, 26, 26),
			CFrame.new(0, -0.8, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
			color3,
			v
		)
		part_2.Shape = Enum.PartType.Cylinder
		local v2 = color
		local neon = Enum.Material.Neon
		local part_3 = part(
			"GoldenRim",
			createVector(0.12, 25, 25),
			CFrame.new(0, -0.08, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
			v2,
			neon
		)
		part_3.Shape = Enum.PartType.Cylinder
		local color5 = color2
		local part_4 = part(
			"DaisTop",
			createVector(0.12, 24.4, 24.4),
			CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
			color5,
			nil
		)
		part_4.Shape = Enum.PartType.Cylinder
		local color4, v3 = Color3.fromRGB(49, 44, 42)
		local part_5 = part(
			"HeroPedestal",
			createVector(0.6, 5.2, 5.2),
			CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
			color4,
			v3
		)
		part_5.Shape = Enum.PartType.Cylinder
		local adornee, height = Avatar.create(p, parent, createVector(2048, 256.6, 2048))
		local highlight = Instance.new("Highlight")
		highlight.Adornee = adornee
		highlight.FillTransparency = 1
		highlight.OutlineColor = color
		highlight.OutlineTransparency = 0.65
		highlight.Parent = parent
		local parent3 = part("Sparkles", createVector(1, 1, 1), CFrame.new(0, 10, -7), color)
		parent3.Transparency = 1
		local particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		particleEmitter.Color = ColorSequence.new(color)
		particleEmitter.LightEmission = 1
		particleEmitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.2, 0.16),
			NumberSequenceKeypoint.new(1, 0)
		})
		particleEmitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.1),
			NumberSequenceKeypoint.new(1, 1)
		})
		local numberRange = NumberRange.new(2, 3.5)
		local numberRange2 = NumberRange.new(1, 3)
		particleEmitter.Lifetime = numberRange
		particleEmitter.Speed = numberRange2
		particleEmitter.Rate = 18
		particleEmitter.SpreadAngle = Vector2.new(180, 180)
		particleEmitter.Acceleration = createVector(0, 1, 0)
		particleEmitter.Parent = parent3
		local folder = EggModel.create("Supernova")
		folder.Parent = parent
		local v4 = {}
		local v5 = {}

		for _, part2 in folder:GetDescendants() do
			if part2:IsA("BasePart") and part2.Material == Enum.Material.Neon then
				part2.Material = Enum.Material.Plastic
			end
		end

		folder:ScaleTo(folder:GetScale() * 1.2)
		local v6 = folder:GetAttribute("BottomOffset") * 1.2

		for i = 1, Timeline.EggCount do
			local v7 = (i - 1) / Timeline.EggCount * 3.141592653589793 * 2
			local vector = Vector3.new(math.sin(v7) * Timeline.RingRadius, 0, math.cos(v7) * Timeline.RingRadius)
			local plastic = Enum.Material.Plastic
			local pad = part(
				"EggPedestal",
				createVector(0.45, 3.8, 3.8),
				CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, 1.5707963267948966),
				color,
				plastic
			)
			pad.Shape = Enum.PartType.Cylinder
			pad.CFrame += vector
			local clone = folder:Clone()
			clone.Name = "DivineVision"
			clone.Parent = parent
			local pose = CFrame.new(createVector(2048, 256, 2048) + vector + createVector(0, 1, 0) * (v6 + 1.3)) * CFrame.Angles(0, v7, 0)
			clone:PivotTo(pose - createVector(0, 8, 0))
			table.insert(v4, { Model = clone, Pose = pose, Pad = pad })
			local part_6 = part(
				"GoldenSpire",
				createVector(0.15, 18, 0.15),
				CFrame.new(vector * 1.6 + createVector(0, 8, 0)),
				color,
				Enum.Material.Neon
			)
			part_6.Transparency = 0.68
		end

		folder:Destroy()

		for i = 1, 24 do
			table.insert(v5, {
				Part = part(
					"Starlight",
					createVector(1, 1, 1) * (i % 3 * 0.025 + 0.06),
					CFrame.identity,
					color,
					Enum.Material.Neon
				),
				Angle = i * 2.39996,
				Radius = i % 11 + 3,
				Phase = i / 24
			})
		end

		local v7 = { Height = height, Origin = createVector(2048, 256, 2048) }

		function v7.Update(_, p2, p3)
			for k, v8 in v4 do
				local ease = Timeline.ease((p2 - 0.6 - k * 0.11) / 0.9)
				local v9 = math.sin(p2 * 1.7 + k * 0.8) * 0.25
				v8.Model:PivotTo(v8.Pose + createVector(0, 1, 0) * (-8 * (1 - ease) + v9))
				v8.Pad.Transparency = math.sin(p2 * 2 + k) * 0.12 + 0.3
			end

			for _, v8 in v5 do
				local v9 = v8.Angle + p2 * 0.12
				local v10 = (v8.Phase + p2 * 0.09) % 1
				v8.Part.Position = createVector(2048, 256, 2048) + Vector3.new(
					math.sin(v9) * v8.Radius,
					0.5 + v10 * 9,
					math.cos(v9) * v8.Radius
				)
				v8.Part.Transparency = 1 - math.sin(v10 * 3.141592653589793) * 0.8
			end

			local viewportSize = p3.ViewportSize
			local shot = Timeline.shot(p2, viewportSize.X / math.max(1, viewportSize.Y), height)
			local v8 = createVector(2048, 256, 2048) + createVector(0, 1, 0) * shot.TargetY
			p3.CFrame = CFrame.lookAt(v8 + Vector3.new(shot.X, shot.Y, shot.Z), v8)
			local cframe = CFrame.new(v8)
			local fieldOfView = shot.FieldOfView
			p3.Focus = cframe
			p3.FieldOfView = fieldOfView
		end

		return v7
	end
}