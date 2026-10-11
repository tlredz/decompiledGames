local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
game:GetService("TweenService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Assets")
local module2 = require("@SFXManager")
local module3 = require("@Emit")
local _ = {
	ShotWidth = 1,
	ShotGlowWidthMultiplier = 1.8,
	TrailLength = 14,
	GroundPenetration = 5,
	ImpactFlashDuration = 0.14,
	MuzzleFlashDuration = 0.08,
	ImpactVisualScale = 5
}

local function payloadType(p)
	if type(p) ~= "table" then
		return false, "payload must be a table"
	end

	if type(p.ExecutorId) == "number" then
		return true
	end

	return false, "ExecutorId must be a number"
end

local function tryGetAsset(...)
	local v = module

	for _, v2 in { ... } do
		local v3 = v2
		local success, result = pcall(function()
			return v[v3]
		end)

		if not success or result == nil then
			return nil
		end

		v = result
	end

	return v
end

local model = tryGetAsset("Meteors", "VFX", "SmallExplosion")

local function segmentCFrame(p, lerped)
	local midpoint = (p + lerped) / 2
	local unit = (lerped - p).Unit
	local unit2 = (math.abs((unit:Dot(createVector(0, 1, 0)))) < 0.99 and createVector(0, 1, 0) or createVector(0, 0, 1)):Cross(unit).Unit
	return CFrame.fromMatrix(midpoint, unit2, unit)
end

local function fadeAndDestroy(items, pointLight, p) -- 3 equivalent calls inferred from this helper
	task.spawn(function()
		local v = p / 8

		for i = 1, 8 do
			local transparency = i / 8

			for _, item in items do
				if item.Parent then
					item.Transparency = transparency
				end
			end

			if pointLight then
				pointLight.Brightness = 1 - transparency
			end

			task.wait(v)
		end

		for _, item in items do
			if item.Parent then
				item:Destroy()
			end
		end
	end)
end

local function spawnMuzzleFlash(position, p, p2)
	local part = Instance.new("Part")
	part.Name = "UfoLaserMuzzleFlash"
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Shape = Enum.PartType.Ball
	part.Color = Color3.fromRGB(160, 255, 255)
	part.Size = createVector(1, 1, 1) * (p * 1.8)
	part.CFrame = CFrame.new(position)
	part.Parent = Workspace
	local pointLight = Instance.new("PointLight")
	pointLight.Brightness = 1
	pointLight.Range = 24
	pointLight.Color = Color3.fromRGB(185, 255, 255)
	pointLight.Parent = part
	fadeAndDestroy({ part }, pointLight, math.max(p2, 0.04)) -- inferred equivalent call
end

local function spawnImpactBurst(position, p)
	if model and model:IsA("Model") then
		local clone = model:Clone()
		clone:ScaleTo(p)
		clone:PivotTo(CFrame.new(position))
		clone.Parent = Workspace
		module3(clone)
		task.delay(6, function()
			if clone.Parent then
				clone:Destroy()
			end
		end)
	else
		local part = Instance.new("Part")
		part.Name = "UfoImpactFlash"
		part.Anchored = true
		part.CanCollide = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
		part.Shape = Enum.PartType.Ball
		part.Color = Color3.fromRGB(255, 196, 96)
		part.Size = createVector(4, 4, 4) * p
		part.CFrame = CFrame.new(position)
		part.Parent = Workspace
		local pointLight = Instance.new("PointLight")
		pointLight.Brightness = 1
		pointLight.Range = 40
		pointLight.Color = Color3.fromRGB(255, 228, 153)
		pointLight.Parent = part
		fadeAndDestroy({ part }, pointLight, 0.16) -- inferred equivalent call
	end
end

local function spawnLaserShot(worldPosition, strikePos, p, p2, value, value2, value3, p3, p4, p5)
	local magnitude = (strikePos - worldPosition).Magnitude

	if magnitude <= 0.01 then
		return
	end

	local unit = (strikePos - worldPosition).Unit
	local v = strikePos + unit * math.max(0, value2 or 0)
	local magnitude2 = (v - worldPosition).Magnitude
	local v2 = math.max(value3 or 0, 0.02)

	if magnitude > 0 then
		v2 = math.max(v2 * (magnitude2 / magnitude), v2)
	end

	local v3 = math.max(value or 0, 2)
	spawnMuzzleFlash(worldPosition, p, p4)
	local part = Instance.new("Part")
	part.Name = "UfoLaserShot"
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Shape = Enum.PartType.Ball
	part.Color = Color3.fromRGB(120, 248, 255)
	part.Size = createVector(1, 1, 1) * p
	part.CFrame = CFrame.new(worldPosition)
	part.Parent = Workspace
	local part2 = Instance.new("Part")
	part2.Name = "UfoLaserTrail"
	part2.Anchored = true
	part2.CanCollide = false
	part2.CastShadow = false
	part2.Material = Enum.Material.Neon
	part2.Color = Color3.fromRGB(120, 248, 255)
	part2.Size = Vector3.new(p, 0.01, p)
	part2.Parent = Workspace
	local part3 = Instance.new("Part")
	part3.Name = "UfoLaserGlow"
	part3.Anchored = true
	part3.CanCollide = false
	part3.CastShadow = false
	part3.Material = Enum.Material.Neon
	part3.Color = Color3.fromRGB(213, 255, 255)
	part3.Transparency = 0.35
	part3.Size = Vector3.new(p * p2, 0.01, p * p2)
	part3.Parent = Workspace
	module2:PlayVolumetric(`AlienAttackLaserShoot{math.random(1, 10)}`, {
		CFrame = CFrame.new(worldPosition),
		Size = createVector(1, 1, 1) * p
	})
	task.spawn(function()
		local lastTime = os.clock()
		local v4 = false

		while part.Parent and part2.Parent and part3.Parent do
			local v5 = math.clamp((os.clock() - lastTime) / v2, 0, 1)
			local lerped = worldPosition:Lerp(v, v5)
			part.CFrame = CFrame.new(lerped)
			local magnitude3 = (lerped - worldPosition).Magnitude
			local v6 = math.min(v3, magnitude3)
			local v7 = lerped - unit * v6
			part2.Size = Vector3.new(p, math.max(v6, 0.01), p)
			part3.Size = Vector3.new(p * p2, math.max(v6, 0.01), p * p2)
			part2.CFrame = segmentCFrame(v7, lerped)
			part3.CFrame = part2.CFrame

			if not v4 and magnitude <= magnitude3 then
				local part4 = Instance.new("Part")
				part4.Name = "UfoLaserImpact"
				part4.Anchored = true
				part4.CanCollide = false
				part4.CastShadow = false
				part4.Material = Enum.Material.Neon
				part4.Color = Color3.fromRGB(255, 241, 173)
				part4.Shape = Enum.PartType.Ball
				part4.Size = createVector(5, 5, 5) * p5
				part4.CFrame = CFrame.new(strikePos)
				part4.Parent = Workspace
				local pointLight = Instance.new("PointLight")
				pointLight.Brightness = 1
				pointLight.Range = 60
				pointLight.Color = Color3.fromRGB(193, 255, 255)
				pointLight.Parent = part4
				module2:PlayVolumetric(`AlienAttackLaserImpact{math.random(1, 9)}`, {
					CFrame = CFrame.new(strikePos),
					Size = createVector(15, 15, 15)
				})
				spawnImpactBurst(strikePos, p5)
				fadeAndDestroy({ part4 }, pointLight, math.max(p3, 0.05)) -- inferred equivalent call
				v4 = true
			end

			if v5 >= 1 then
				break
			else
				task.wait()
			end
		end

		if part.Parent then
			part:Destroy()
		end

		if part2.Parent then
			part2:Destroy()
		end

		if part3.Parent then
			part3:Destroy()
		end
	end)
end

local AlienAttackClientExecutor = {}
AlienAttackClientExecutor.PayloadType = payloadType

function AlienAttackClientExecutor.Start(data)
	local instanceId = data.InstanceId
	data.Janitor:Add(data.Server.Strike:Connect(function(data2)
		local child = Workspace:FindFirstChild(`AlienAttack_{instanceId}`)
		local child2 = child and child:FindFirstChild(`UfoRig_{data2.ufoId}`)
		local mover = child2 and child2:FindFirstChild("Mover")
		local laserOrigin = child2 and child2:FindFirstChild("LaserOrigin", true)
		local worldPosition

		if laserOrigin and laserOrigin:IsA("Attachment") then
			worldPosition = laserOrigin.WorldPosition
		elseif mover then
			worldPosition = mover.Position
		else
			worldPosition = data2.strikePos
		end

		local v = math.max(0.01, data2.impactTime - Workspace:GetServerTimeNow())
		spawnLaserShot(worldPosition, data2.strikePos, 1, 1.8, 14, 5, v, 0.14, 0.08, 5)
	end))
end

function AlienAttackClientExecutor.Stop(_) end

return AlienAttackClientExecutor