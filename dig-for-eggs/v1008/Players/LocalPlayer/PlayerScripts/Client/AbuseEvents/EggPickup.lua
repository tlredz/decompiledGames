local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local EggModel = require(ReplicatedStorage.Shared.EggModel)
local EggCatalog = require(ReplicatedStorage.Shared.EggCatalog)
local PickupEffects = require(script.Parent.Parent.Dirt.PickupEffects)
local Effects = require(script.Parent.Parent.LiveAdmin.Effects)
local VisualConfig = require(script.Parent.VisualConfig)
local event = VisualConfig.getEvent("EggRain")
local EggPickupModel = require(script.Parent.EggPickupModel)
local EggPickupDetail = require(script.Parent.EggPickupDetail)
local EggPickup = {}

local function part(folder, name, position) -- 2 equivalent calls inferred from this helper
	local part2 = Instance.new("Part")
	local cframe = CFrame.new(position)
	part2.Name = name
	part2.CFrame = cframe
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanTouch = false
	part2.CanQuery = false
	part2.CastShadow = false
	part2.Parent = folder
	return part2
end

function EggPickup.create(p, state)
	if not EggCatalog.Types[state.EggId] then
		state.Expired = true
		return
	end

	local orb = part(p.Folder, "PersonalEggBubble", state.Position) -- inferred equivalent call
	orb.Shape = Enum.PartType.Ball
	local beaconColor = event.BeaconColor
	orb.Size = createVector(4.4, 4.4, 4.4)
	orb.Color = beaconColor
	orb.Material = Enum.Material.Glass
	orb.Transparency = 0.78
	local egg = EggPickupModel.create(state.EggId)
	egg:PivotTo(CFrame.new(state.Position))
	egg.Parent = p.Folder
	local v = part(p.Folder, "EggLandingGlow", state.Position - createVector(0, 2.25, 0)) -- inferred equivalent call
	local cylinder = Enum.PartType.Cylinder
	local neon = Enum.Material.Neon
	local beaconColor2 = event.BeaconColor
	v.Shape = cylinder
	v.Material = neon
	v.Color = beaconColor2
	v.Size = createVector(0.2, 5, 5)
	v.Transparency = 0.6
	v.CFrame *= CFrame.Angles(0, 0, 1.5707963267948966)
	local attachment = Instance.new("Attachment")
	local attachment2 = Instance.new("Attachment")
	attachment.Parent = v
	attachment2.Parent = v
	attachment2.Position = createVector(46, 0, 0)
	local beam = Instance.new("Beam")
	beam.Attachment0 = attachment
	beam.Attachment1 = attachment2
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Width0 = 1.6
	beam.Width1 = 0.6
	beam.Color = ColorSequence.new(event.BeaconColor, event.CometColor)
	beam.Transparency = NumberSequence.new(0.65, 1)
	beam.Parent = v
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxassetid://81475002202718"
	particleEmitter.Color = ColorSequence.new(event.BeaconColor)
	particleEmitter.Lifetime = NumberRange.new(0.7, 1.3)
	particleEmitter.Rate = 3
	local numberSequence = NumberSequence.new(1.4, 0)
	local numberRange = NumberRange.new(3, 8)
	particleEmitter.Size = numberSequence
	particleEmitter.Speed = numberRange
	local vector = Vector2.new(25, 25)
	particleEmitter.LightEmission = 1
	particleEmitter.SpreadAngle = vector
	particleEmitter.Parent = attachment

	if not p.SkipPresentation then
		particleEmitter:Emit(24)
	end

	state.Beacon = v
	state.Orb = orb
	state.Egg = egg
	state.FastAnimation = false
end

function EggPickup.refreshDetail(p, p2)
	local v = EggPickupDetail.select(p.Drops, p2)

	for _, drop in p.Drops do
		drop.FastAnimation = v[drop] == true
	end
end

function EggPickup.update(data, p, p2)
	if not (data.Egg and data.Egg.Parent and (data.FastAnimation or p2)) then
		return
	end

	local v = data.Position + Vector3.new(0, math.sin(p * 2 + data.Index) * 0.35, 0)
	data.Egg:PivotTo(CFrame.new(v) * CFrame.Angles(0, p * 0.7, 0))

	if data.Orb then
		data.Orb.CFrame = CFrame.new(v)
	end
end

function EggPickup:fade()
	if self.Egg then
		self.Egg:Destroy()
		self.Egg = nil
	end

	for _, folder in { self.Beacon, self.Orb } do
		if not folder then
			continue
		end

		for _, effect in folder:GetDescendants() do
			if effect:IsA("Beam") or effect:IsA("ParticleEmitter") then
				effect.Enabled = false
			end
		end

		local tween = TweenService:Create(folder, TweenInfo.new(0.6), {
			Transparency = 1,
			Size = folder.Size * 1.5
		})
		tween:Play()
		local v = folder
		tween.Completed:Once(function()
			v:Destroy()
		end)
	end

	self.Beacon = nil
	self.Orb = nil
end

local function celebrate(data, p)
	if data.Destroyed then
		return
	end

	Effects.playSound(event.CollectSoundId, 1.1, 1)
	local kind = EggCatalog.Types[p.EggId]
	PickupEffects.collectEgg(kind.Name, kind.Rarity)
	local v = EggModel.create(p.EggId)
	local scale = v:GetScale()
	v:PivotTo(CFrame.new(p.Position))
	v.Parent = data.Folder
	task.spawn(function()
		local lastTime = os.clock()

		while not data.Destroyed and v.Parent do
			local v2 = math.clamp((os.clock() - lastTime) / 0.45, 0, 1)
			local character = Players.LocalPlayer.Character
			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

			if humanoidRootPart then
				v:PivotTo(CFrame.new(p.Position:Lerp(humanoidRootPart.Position, v2 * v2)) * CFrame.Angles(0, v2 * 7, 0))
			end

			v:ScaleTo(scale * math.max(0.05, 1 - v2))

			if v2 >= 1 then
				break
			else
				RunService.RenderStepped:Wait()
			end
		end

		v:Destroy()
	end)
end

function EggPickup.claim(data, p)
	p.Claiming = true
	task.spawn(function()
		local success, result = pcall(data.ClaimEgg, data.State.id, p.Index)

		if data.Destroyed then
			return
		end

		if success and type(result) == "table" then
			local reason = result.reason

			if
				result.success
				or reason == "already_claimed"
				or reason == "too_late"
				or reason == "no_event"
				or reason == "not_eligible"
			then
				p.Claimed = true
				EggPickup.fade(p)

				if result.success then
					celebrate(data, p)
				end

				return
			end
		end

		task.delay(0.6, function()
			p.Claiming = false
		end)
	end)
end

return EggPickup