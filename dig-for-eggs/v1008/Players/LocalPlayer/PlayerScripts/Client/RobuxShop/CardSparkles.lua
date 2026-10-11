local Assets = require(script.Parent.Assets)
local CardSparkles = {}
CardSparkles.__index = CardSparkles

local function noise(p, seed) -- 6 equivalent calls inferred from this helper
	return math.sin(p * 127.1 + seed * 311.7) * 43758.5453 % 1
end

local function build(state)
	local frame = Instance.new("Frame")
	frame.Name = "SparkleSea"
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromScale(1, 1)
	frame.ZIndex = 12
	frame.ClipsDescendants = true
	frame.Active = false
	frame.Selectable = false
	frame.Interactable = false
	frame.Parent = state.Parent
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.015, 0)
	uiCorner.Parent = frame
	state.Root = frame
	state.Stars = {}
	local v = math.clamp(math.ceil(state.Parent.AbsoluteSize.X / state.Parent.AbsoluteSize.Y * 6), 6, 12)

	for i = 1, v * 6 do
		local imageLabel = Instance.new("ImageLabel")
		local sparkle = Assets.Sparkle
		imageLabel.Name = "Sparkle"
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = sparkle
		local vector = Vector2.new(0.5, 0.5)
		local fit = Enum.ScaleType.Fit
		local color = Color3.new(1, 1, 1)
		imageLabel.AnchorPoint = vector
		imageLabel.ScaleType = fit
		imageLabel.ImageColor3 = color
		imageLabel.Active = false
		imageLabel.Selectable = false
		imageLabel.Interactable = false
		imageLabel.ZIndex = 12
		imageLabel.Parent = frame
		local v2 = (i - 1) % v
		local v3 = math.floor((i - 1) / v)
		local stars = state.Stars
		local v4 = {
			Image = imageLabel,
			X = 0.06 + (v2 + 0.15 + noise(i, state.Seed) * 0.7) / v * 0.88, -- inferred equivalent call
			Y = 0.06 + (v3 + 0.15 + noise(i + 40, state.Seed) * 0.7) / 6 * 0.88, -- inferred equivalent call
			Size = 0.07 + noise(i + 80, state.Seed) * 0.055, -- inferred equivalent call
			Period = 2.8 + noise(i + 120, state.Seed) * 1.8, -- inferred equivalent call
			Phase = noise(i + 160, state.Seed), -- inferred equivalent call
			Brightness = 0.75 + noise(i + 200, state.Seed) * 0.25 -- inferred equivalent call
		}
		table.insert(stars, v4)
	end
end

function CardSparkles.new(parent, seed)
	return (setmetatable({ Parent = parent, Seed = seed, Clock = 0 }, CardSparkles))
end

function CardSparkles:step(p, p2)
	if p2 then
		local absoluteSize = self.Parent.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		if not self.Root then
			build(self)
		end

		self.Root.Visible = true
		self.Clock += p
		local v = absoluteSize.Y / absoluteSize.X

		for _, star in self.Stars do
			local v2 = (self.Clock / star.Period + star.Phase) % 1
			local v3 = math.sin(v2 * 3.141592653589793) ^ 2
			local v4 = star.Size * v3
			star.Image.Size = UDim2.fromScale(v4 * v, v4)
			star.Image.Position = UDim2.fromScale(star.X, star.Y - math.sin(v2 * 3.141592653589793 * 2) * 0.012)
			star.Image.ImageTransparency = 1 - 0.85 * star.Brightness * v3
		end
	elseif self.Root then
		self.Root.Visible = false
	end
end

return CardSparkles