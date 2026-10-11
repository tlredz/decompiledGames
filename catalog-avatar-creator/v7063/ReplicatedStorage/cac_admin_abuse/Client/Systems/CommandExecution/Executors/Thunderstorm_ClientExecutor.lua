local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
local module2 = require("@Emit")
local module3 = require("@Assets")
local module4 = require("@SFXManager")
local v = { "ThunderstormStrike1", "ThunderstormStrike2", "ThunderstormStrike3" }
local v2 = {
	"ThunderstormImpact1",
	"ThunderstormImpact2",
	"ThunderstormImpact3",
	"ThunderstormImpact4"
}
local color = Color3.fromRGB(124, 181, 255)
local color2 = Color3.fromRGB(229, 247, 255)

local function segmentCFrame(vector: Vector3, vector2: Vector3)
	local midpoint = (vector + vector2) / 2
	local unit = (vector2 - vector).Unit
	local unit2 = (math.abs((unit:Dot(createVector(0, 1, 0)))) < 0.99 and createVector(0, 1, 0) or createVector(0, 0, 1)):Cross(unit).Unit
	return CFrame.fromMatrix(midpoint, unit2, unit)
end

local function spawnLightningBolt(strikePos: Vector3, originHeight: number)
	local v3 = {}

	for _ = 1, math.random(6, 14) - 1 do
		table.insert(v3, math.random())
	end

	table.sort(v3)
	local v4 = strikePos.Y + originHeight
	local x = strikePos.X
	local z = strikePos.Z
	local vectors = { strikePos }

	for _, v5 in v3 do
		local v6 = strikePos.Y + originHeight * v5
		x += (math.random() * 2 - 1) * 12
		z += (math.random() * 2 - 1) * 12
		table.insert(vectors, (Vector3.new(x, v6, z)))
	end

	table.insert(vectors, (Vector3.new(x + (math.random() * 2 - 1) * 12, v4, z + (math.random() * 2 - 1) * 12)))
	local folder = Instance.new("Folder")
	folder.Name = "LightningBolt"
	folder.Parent = Workspace
	local v5 = {}

	for i = 1, #vectors - 1 do
		local v6 = vectors[i]
		local v7 = vectors[i + 1]
		local magnitude = (v7 - v6).Magnitude
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
		part.Color = color
		part.Size = Vector3.new(0.5, magnitude, 0.5)
		part.CFrame = segmentCFrame(v6, v7)
		part.Parent = folder
		table.insert(v5, part)
	end

	local part = Instance.new("Part")
	part.Name = "Flash"
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color2
	part.Shape = Enum.PartType.Ball
	part.Size = createVector(5, 5, 5)
	part.CFrame = CFrame.new(strikePos)
	part.Parent = folder
	table.insert(v5, part)
	local part2 = Instance.new("Part")
	part2.Size = createVector(50, 50, 50)
	part2.Transparency = 1
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.CFrame = CFrame.new(strikePos)
	part2.Parent = workspace
	module4:Play(v[math.random(1, #v)], { Parent = part2 })
	module4:Play(v2[math.random(1, #v2)], { Parent = part2 })
	local pointLight = Instance.new("PointLight")
	pointLight.Brightness = 1
	pointLight.Range = 80
	pointLight.Color = Color3.fromRGB(180, 210, 255)
	pointLight.Parent = part
	local clone = module3.ThunderStorm.Strike:Clone()
	clone:PivotTo(CFrame.new(strikePos))
	clone.Parent = workspace
	module2(clone)
	local pointLight2 = clone.Light.PointLight
	task.delay(0, function()
		for i = 0, 1, 0.02 do
			pointLight2.Brightness = 1 - i
			task.wait()
		end

		pointLight2:Destroy()
		task.delay(2, function()
			clone:Destroy()
		end)
	end)
	task.spawn(function()
		task.wait(0)

		for i = 1, 8 do
			local transparency = i / 8

			for _, v6 in v5 do
				if v6.Parent then
					v6.Transparency = transparency
				end
			end

			pointLight.Brightness = 1 - transparency
			task.wait(0.025)
		end

		pointLight.Brightness = 0

		if folder.Parent then
			folder:Destroy()
		end
	end)
	task.delay(5, function()
		part2:Destroy()
	end)
end

local ThunderstormClientExecutor = {}
ThunderstormClientExecutor.PayloadType = module.interface({
	Center = module.optional(module.Vector3)
})

function ThunderstormClientExecutor.Start(p)
	local lightningStrikeConnection = p.Server.LightningStrike:Connect(function(p2)
		spawnLightningBolt(p2.strikePos, p2.originHeight)
	end)
	p.Janitor:Add(lightningStrikeConnection)
	local janitor = p.Janitor
	local sound = module4:CreateSound("ThunderstormWindHarsh")
	sound.Looped = true
	local volume = sound.Volume
	sound.Volume = 0
	janitor:Add(function()
		local tween = TweenService:Create(sound, TweenInfo.new(4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Volume = 0
		})
		tween:Play()
		tween.Completed:Connect(function()
			sound:Destroy()
		end)
	end)
	sound:Play()
	TweenService:Create(sound, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Volume = volume
	}):Play()
	local v3 = janitor:Add(module4:CreateSound("ThunderstormRainHarsh"))
	v3.Looped = true
	local volume2 = v3.Volume
	v3.Volume = 0
	v3:Play()
	TweenService:Create(v3, TweenInfo.new(5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Volume = volume2
	}):Play()
	local v4 = janitor:Add(module4:CreateSound("ThunderstormLightning1"))
	v4.Looped = true
	local volume3 = v4.Volume
	v4.Volume = 0
	v4:Play()
	TweenService:Create(v4, TweenInfo.new(8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Volume = volume3
	}):Play()
end

function ThunderstormClientExecutor.Stop(_) end

return ThunderstormClientExecutor