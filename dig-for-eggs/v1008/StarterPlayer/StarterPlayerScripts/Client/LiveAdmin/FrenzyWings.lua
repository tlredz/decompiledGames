local ReplicatedStorage = game:GetService("ReplicatedStorage")
local avatarScale = require(ReplicatedStorage.Shared.LiveAdminConfig).AvatarScale
local color = Color3.fromRGB(255, 247, 217)
local color2 = Color3.fromRGB(255, 205, 82)

local function feather(folder, vector, tip, width, color3)
	local part = Instance.new("Part")
	local ball = Enum.PartType.Ball
	part.Name = "FlightFeather"
	part.Shape = ball
	part.Anchored = true
	part.Massless = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = color3
	part.Transparency = 1
	part.Parent = folder
	return { Part = part, From = vector, Tip = tip, Width = width }
end

local FrenzyWings = {}

function FrenzyWings.create(p)
	local avatar = p.Avatar
	local upperTorso = avatar:FindFirstChild("UpperTorso") or avatar:FindFirstChild("Torso") or p.Root
	local folder = Instance.new("Folder")
	folder.Name = "DigFrenzyWings"
	folder.Parent = avatar
	local v = { Folder = folder, Torso = upperTorso, Feathers = {} }

	for _, side in { -1, 1 } do
		for i = 0, 9 do
			local v2 = i / 9
			local vector = Vector3.new(v2 * 3.9 + 0.25, math.sin(v2 * 3.141592653589793 * 0.7) * 1.65 + 0.2, 0)
			local v3 = feather(
				folder,
				vector,
				vector + Vector3.new(v2 * 1.8 + 0.8, v2 * 2.3 + -2.6, 0.04),
				0.6 - v2 * 0.17,
				color
			)
			v3.Side = side
			table.insert(v.Feathers, v3)
		end

		for i = 0, 6 do
			local v2 = i / 6
			local vector = Vector3.new(v2 * 4 + 0.12, math.sin(v2 * 3.141592653589793 * 0.7) * 1.65 + 0.38, -0.17)
			local v3 = feather(folder, vector, vector + Vector3.new(0.8, v2 * 0.6 + -0.9, 0), 0.63, color2)
			v3.Side = side
			table.insert(v.Feathers, v3)
		end
	end

	return v
end

function FrenzyWings.step(p, p2)
	local v = math.max(0.01, p2.Growth)

	for _, feather2 in p.Feathers do
		local side = feather2.Side
		local v2 = p.Torso.CFrame * CFrame.new(side * 0.45 * avatarScale, 0.45 * avatarScale, 0.65 * avatarScale) * CFrame.Angles(
			0,
			-side * 1.1344640137963142 * (1 - v),
			side * p2.Flap
		)
		local v3 = Vector3.new(feather2.From.X * side, feather2.From.Y, feather2.From.Z) * avatarScale * v
		local v4 = Vector3.new(feather2.Tip.X * side, feather2.Tip.Y, feather2.Tip.Z) * avatarScale * v
		local v5 = (v3 + v4) * 0.5
		feather2.Part.Size = Vector3.new(feather2.Width, (v4 - v3).Magnitude / (avatarScale * v), 0.17) * avatarScale * v
		feather2.Part.CFrame = v2 * CFrame.lookAt(v5, v4) * CFrame.Angles(1.5707963267948966, 0, 0)
		feather2.Part.Transparency = 1 - math.clamp(p2.Growth * 5, 0, 1)
	end
end

function FrenzyWings.destroy(p)
	if p then
		p.Folder:Destroy()
	end
end

return FrenzyWings