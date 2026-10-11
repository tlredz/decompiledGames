local Players = game:GetService("Players")
game:GetService("ReplicatedStorage")
local VisualConfig = require(script.Parent.VisualConfig)

local function removeTether(p, p2)
	local tether = p.Tethers[p2]

	if not tether then
		return
	end

	p.Tethers[p2] = nil

	for _, v in { tether.Beam, tether.Highlight, tether.TargetAttachment } do
		if v and v.Parent then
			v:Destroy()
		end
	end
end

local function createTether(data, player, humanoidRootPart)
	local config = data.Config
	local attachment = Instance.new("Attachment")
	attachment.Name = `OverdriveTether_{player.UserId}`
	attachment.Parent = humanoidRootPart
	local beam = Instance.new("Beam")
	beam.Name = `OverdriveBolt_{player.UserId}`
	beam.Attachment0 = data.SourceAttachment
	beam.Attachment1 = attachment
	beam.Color = ColorSequence.new(config.BoltColor)
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Segments = config.BeamSegments
	beam.Transparency = NumberSequence.new(0.05)
	beam.Width0 = config.BeamWidth
	beam.Width1 = config.BeamWidth * 0.72
	beam.Parent = data.SourceAttachment.Parent
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Name = "BoltContact"
	particleEmitter.Color = ColorSequence.new(config.BoltColor, config.ForgeColor)
	particleEmitter.Lifetime = NumberRange.new(0.3, 0.65)
	particleEmitter.LightEmission = 1
	particleEmitter.Rate = 16
	particleEmitter.Size = NumberSequence.new(1.8, 0)
	particleEmitter.Speed = NumberRange.new(2, 7)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Transparency = NumberSequence.new(0.1, 1)
	particleEmitter.Parent = attachment
	local pointLight = Instance.new("PointLight")
	pointLight.Brightness = 2.5
	pointLight.Color = config.BoltColor
	pointLight.Range = 24
	pointLight.Shadows = false
	pointLight.Parent = attachment
	local highlight = Instance.new("Highlight")
	highlight.Name = "OverdriveCharge"
	highlight.Adornee = player.Character
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillColor = config.ForgeColor
	highlight.FillTransparency = 0.82
	highlight.OutlineColor = config.BoltColor
	highlight.OutlineTransparency = 0.18
	highlight.Parent = data.Folder
	data.Tethers[player] = {
		Beam = beam,
		Contact = particleEmitter,
		Highlight = highlight,
		Light = pointLight,
		Root = humanoidRootPart,
		TargetAttachment = attachment
	}
end

local function refreshPlayer(data, player)
	if data.Destroyed then
		return
	end

	local v = player:GetAttribute(data.Config.CaptureAttribute) == data.EventId
	local character = player.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if not (v and humanoidRootPart and humanoidRootPart:IsA("BasePart")) then
		removeTether(data, player)
		return
	end

	local tether = data.Tethers[player]

	if tether and tether.Root == humanoidRootPart then
		return
	end

	removeTether(data, player)
	createTether(data, player, humanoidRootPart)
end

local function refreshPlayerSoon(p, player) -- 3 equivalent calls inferred from this helper
	task.spawn(function()
		if player:GetAttribute(p.Config.CaptureAttribute) == p.EventId then
			local character = player.Character

			if character and not character:FindFirstChild("HumanoidRootPart") then
				character:WaitForChild("HumanoidRootPart", 2)
			end
		end

		refreshPlayer(p, player)
	end)
end

local function registerPlayer(p, object)
	if p.PlayerConnections[object] then
		return
	end

	p.PlayerConnections[object] = {
		object:GetAttributeChangedSignal(p.Config.CaptureAttribute):Connect(function()
			refreshPlayerSoon(p, object) -- inferred equivalent call
		end),
		object.CharacterAdded:Connect(function()
			refreshPlayerSoon(p, object) -- inferred equivalent call
		end),
		object.CharacterRemoving:Connect(function()
			removeTether(p, object)
		end)
	}
	refreshPlayerSoon(p, object) -- inferred equivalent call
end

local function unregisterPlayer(p, p2) -- 2 equivalent calls inferred from this helper
	removeTether(p, p2)
	local playerConnection = p.PlayerConnections[p2]
	p.PlayerConnections[p2] = nil

	if playerConnection then
		for _, connection in playerConnection do
			connection:Disconnect()
		end
	end
end

local function runFlicker(data)
	local random = Random.new(data.Seed + 31)

	while not data.Destroyed do
		for _, tether in data.Tethers do
			if not tether.Beam.Parent then
				continue
			end

			local number = random:NextNumber(0.82, 1.22)
			tether.Beam.CurveSize0 = random:NextNumber(-52, 52)
			tether.Beam.CurveSize1 = random:NextNumber(-52, 52)
			tether.Beam.Width0 = data.Config.BeamWidth * number
			tether.Beam.Width1 = data.Config.BeamWidth * 0.72 * number
			tether.Beam.Transparency = NumberSequence.new(random:NextNumber(0.02, 0.17))
		end

		task.wait(data.Config.BoltFlickerSeconds)
	end
end

local OverdriveTetherEffects = {}

function OverdriveTetherEffects.create(parent, sourceAttachment, eventId, p)
	local folder = Instance.new("Folder")
	folder.Name = "OverdriveTethers"
	folder.Parent = parent
	local v = {
		Config = VisualConfig.getEvent(VisualConfig.EventKinds.TrainingOverdrive),
		Destroyed = false,
		EventId = eventId,
		Folder = folder,
		PlayerConnections = {},
		Seed = math.floor(tonumber(p) or 1),
		SourceAttachment = sourceAttachment,
		Tethers = {}
	}
	v.PlayerAddedConnection = Players.PlayerAdded:Connect(function(player)
		registerPlayer(v, player)
	end)
	v.PlayerRemovingConnection = Players.PlayerRemoving:Connect(function(player)
		unregisterPlayer(v, player) -- inferred equivalent call
	end)

	for _, v2 in Players:GetPlayers() do
		registerPlayer(v, v2)
	end

	task.spawn(runFlicker, v)
	return v
end

function OverdriveTetherEffects:destroy()
	if not self or self.Destroyed then
		return
	end

	self.Destroyed = true

	for _, connection in { self.PlayerAddedConnection, self.PlayerRemovingConnection } do
		if connection then
			connection:Disconnect()
		end
	end

	local v = {}

	for k in self.PlayerConnections do
		table.insert(v, k)
	end

	for _, v2 in v do
		unregisterPlayer(self, v2) -- inferred equivalent call
	end

	if self.Folder.Parent then
		self.Folder:Destroy()
	end
end

return OverdriveTetherEffects