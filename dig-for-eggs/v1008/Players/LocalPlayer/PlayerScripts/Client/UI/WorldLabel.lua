local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local AnimalRarities = require(Shared.AnimalRarities)
local FormatNumber = require(Shared.FormatNumber)
local WorldLabel = {}
local color = Color3.new(1, 1, 1)
local color2 = Color3.fromRGB(20, 17, 25)
WorldLabel.CashColor = Color3.fromRGB(102, 255, 68)

local function line(billboardGui, line2, total, p)
	local textLabel = Instance.new("TextLabel")
	local name = line2.Name
	local text = line2.Text
	textLabel.Name = name
	textLabel.Text = text
	textLabel.AnchorPoint = Vector2.new(0.5, 0)
	local udim = UDim2.fromScale(0.5, total)
	local udim2 = UDim2.fromScale(line2.Width or 1, p)
	textLabel.Position = udim
	textLabel.Size = udim2
	textLabel.BackgroundTransparency = 1
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.TextScaled = true
	textLabel.TextColor3 = line2.Color or color
	textLabel.Parent = billboardGui
	local uiStroke = Instance.new("UIStroke")
	uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	uiStroke.Thickness = 0.07
	uiStroke.Color = color2
	uiStroke.Parent = textLabel
	return textLabel
end

local function topY(boundingBox, data, p) -- 1 equivalent call inferred from this helper
	local v = math.abs(boundingBox.XVector.Y) * data.X / 2 + math.abs(boundingBox.YVector.Y) * data.Y / 2 + math.abs(boundingBox.ZVector.Y) * data.Z / 2
	return boundingBox.Position.Y + v + p
end

function WorldLabel.topOffset(instance, p, p2)
	local boundingBox, v = instance:GetBoundingBox()
	return (Vector3.new(0, topY(boundingBox, v, p2) - p.Position.Y, 0)) -- inferred equivalent call
end

function WorldLabel.worldOffsetAbove(items, p, p2)
	local vector = createVector(1e999, 1e999, 1e999)
	local vector2 = createVector(-1e999, -1e999, -1e999)
	local flag = false

	for _, part in items do
		if not part:IsA("BasePart") then
			continue
		end

		local cframe = part.CFrame
		local halfSize = part.Size / 2
		local vector3 = Vector3.new(
			math.abs(cframe.XVector.X) * halfSize.X + math.abs(cframe.YVector.X) * halfSize.Y + math.abs(cframe.ZVector.X) * halfSize.Z,
			math.abs(cframe.XVector.Y) * halfSize.X + math.abs(cframe.YVector.Y) * halfSize.Y + math.abs(cframe.ZVector.Y) * halfSize.Z,
			math.abs(cframe.XVector.Z) * halfSize.X + math.abs(cframe.YVector.Z) * halfSize.Y + math.abs(cframe.ZVector.Z) * halfSize.Z
		)
		local v = cframe.Position - vector3
		local v2 = cframe.Position + vector3
		vector = Vector3.new(math.min(vector.X, v.X), math.min(vector.Y, v.Y), (math.min(vector.Z, v.Z)))
		vector2 = Vector3.new(math.max(vector2.X, v2.X), math.max(vector2.Y, v2.Y), (math.max(vector2.Z, v2.Z)))
		flag = true
	end

	local v

	if flag then
		v = Vector3.new((vector.X + vector2.X) / 2, vector2.Y + p2, (vector.Z + vector2.Z) / 2)
	else
		v = p.Position + createVector(0, 1, 0) * p2
	end

	return v - p.Position
end

function WorldLabel.worldAnchorAbove(folder, parent, p)
	local v = parent.Position + WorldLabel.worldOffsetAbove(folder:GetDescendants(), parent, p)
	local attachment = Instance.new("Attachment")
	attachment.Name = "WorldLabelAnchor"
	attachment.CFrame = parent.CFrame:ToObjectSpace(CFrame.new(v))
	attachment.Parent = parent
	return attachment
end

function WorldLabel.create(instance)
	local total = 0

	for _, line2 in instance.Lines do
		total += line2.Height or 1
	end

	local billboardGui = Instance.new("BillboardGui")
	local name = instance.Name
	local adornee = instance.Adornee
	billboardGui.Name = name
	billboardGui.Adornee = adornee
	billboardGui.Size = UDim2.fromScale(6.2, total * 0.75)
	billboardGui.StudsOffsetWorldSpace = instance.Offset or createVector(0, 0, 0)
	billboardGui.AlwaysOnTop = true
	billboardGui.LightInfluence = 0
	billboardGui.MaxDistance = instance.MaxDistance or 75
	billboardGui.Enabled = instance.Enabled == true
	billboardGui.Parent = instance.Parent or instance.Adornee
	local total2 = 0

	for _, line2 in instance.Lines do
		local v = (line2.Height or 1) / total
		line(billboardGui, line2, total2, v)
		total2 += v
	end

	return billboardGui
end

function WorldLabel:item()
	local lines

	if self.EffectText then
		lines = {
			{ Name = "Effect", Text = self.EffectText, Color = self.EffectColor, Height = 0.8 }
		}
	else
		lines = {
			{
				Name = "Rarity",
				Text = self.Rarity,
				Color = AnimalRarities.Colors[self.Rarity],
				Height = 0.8,
				Width = 0.8
			}
		}
	end

	self.Lines = lines

	if self.ItemName then
		table.insert(self.Lines, 1, { Name = "ItemName", Text = self.ItemName })
	end

	if self.SellPrice then
		table.insert(self.Lines, {
			Name = "SellPrice",
			Text = "$" .. FormatNumber(self.SellPrice),
			Color = WorldLabel.CashColor,
			Width = 0.9
		})
	end

	return WorldLabel.create(self)
end

return WorldLabel