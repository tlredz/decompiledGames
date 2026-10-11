local createVector = vector.create
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local MoonTotemConfig = require(Shared.MoonTotemConfig)
local GearModel = require(Shared.GearModel)
local MoonTotemEffects = require(script.Parent.MoonTotemEffects)
local FormatDuration = require(Shared.FormatDuration)
local WorldLabel = require(script.Parent.Parent.UI.WorldLabel)
local EggText = require(script.Parent.Parent.UI.EggText)

local function create(attribute)
	local placed = GearModel.placed("MoonTotem")
	local boundingBox, v = placed:GetBoundingBox()
	placed:PivotTo((CFrame.new(attribute + createVector(0, 1, 0) * (v.Y / 2 - boundingBox.Position.Y + 0.04))))
	local effects = MoonTotemEffects.attach(placed)
	local label = WorldLabel.create({
		Name = "MoonCountdown",
		Parent = placed,
		Adornee = placed.PrimaryPart,
		Enabled = true,
		Offset = createVector(0, 4.6, 0),
		Lines = {
			{ Name = "Title", Text = "MOON TOTEM", Height = 0.8 },
			{ Name = "Timer", Text = "5x EGG GROWTH · 10m", Height = 0.8 }
		}
	})
	EggText.apply(label.Title)
	EggText.apply(label.Timer)
	local workspace = workspace
	placed.Name = "ActiveMoonTotem"
	placed.Parent = workspace
	return { Model = placed, Effects = effects, Label = label, Position = attribute }
end

return {
	start = function()
		local v = {}
		local total = 0
		RunService.RenderStepped:Connect(function(dt)
			local serverTimeNow = workspace:GetServerTimeNow()

			for _, v2 in v do
				MoonTotemEffects.update(v2.Effects, serverTimeNow)
			end

			total += dt

			if total < 0.05 then
				return
			end

			total = 0
			local currentCamera = workspace.CurrentCamera
			local v2 = {}

			for _, v3 in Players:GetPlayers() do
				local attribute = v3:GetAttribute(MoonTotemConfig.UntilAttribute)
				local attribute2 = v3:GetAttribute(MoonTotemConfig.PositionAttribute)

				if
					type(attribute) ~= "number"
					or attribute <= serverTimeNow
					or typeof(attribute2) ~= "Vector3"
					or not currentCamera
				then
					continue
				end

				if (currentCamera.CFrame.Position - attribute2).Magnitude > 180 then
					continue
				end

				v2[v3] = true
				local v4 = v[v3]

				if v4 and v4.Position ~= attribute2 then
					v4.Model:Destroy()
					v4 = nil
				end

				if not v4 then
					v4 = create(attribute2)
					v[v3] = v4
				end

				v4.Label.Timer.Text = "5x EGG GROWTH · " .. FormatDuration((math.ceil(attribute - serverTimeNow)))
			end

			for k, v3 in v do
				if v2[k] then
					continue
				end

				v3.Model:Destroy()
				v[k] = nil
			end
		end)
	end
}