local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local EggCatalog = require(Shared.EggCatalog)
local AnimalRarities = require(Shared.AnimalRarities)
local WorldLabel = require(script.Parent.Parent.UI.WorldLabel)
local Style = require(script.Parent.Style)
local View = {}
local v = false
local v2 = false

function View.setFrenzyActive(p)
	v = p == true
end

function View.setGiantPresent(p)
	v2 = p == true
end

function View:timerVisibility(p)
	local currentCamera = workspace.CurrentCamera
	local alwaysOnTop = v or v2

	if alwaysOnTop then
		if currentCamera == nil then
			alwaysOnTop = false
		else
			alwaysOnTop = currentCamera.CFrame.Position.Y >= p.Position.Y
		end
	end

	self.AlwaysOnTop = alwaysOnTop
end

local function anchor(parent, name, position) -- 2 equivalent calls inferred from this helper
	local part = Instance.new("Part")
	part.Name = name
	part.Position = position
	part.Size = createVector(1, 1, 1)
	part.Anchored = true
	part.Transparency = 1
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Parent = parent
	return part
end

function View.timers(parent, p, parent2)
	local adornee = anchor(parent, "CountdownAnchor", (p * CFrame.new(0, 19, 0)).Position) -- inferred equivalent call
	local v3 = WorldLabel.create({
		Name = "EggEventCountdowns",
		Parent = parent2,
		Adornee = adornee,
		Enabled = true,
		MaxDistance = 250,
		Lines = {
			{ Name = "Slot1", Text = "" },
			{ Name = "Slot2", Text = "" },
			{ Name = "Slot3", Text = "" }
		}
	})
	v3.Size = UDim2.fromScale(34, 7.2)
	View.timerVisibility(v3, p)
	v3.ResetOnSpawn = false
	return v3
end

function View:countdown(p, p2)
	local kind = EggCatalog.Types[p]

	if not kind then
		self.Text = ""
		return
	end

	Style.apply(self, kind.Rarity)
	local v3

	if kind.Titanic then
		v3 = "TITANIC " .. string.upper(kind.Rarity) .. " EGG"
	elseif kind.Huge then
		v3 = "HUGE " .. string.upper(kind.Rarity) .. " EGG"
	else
		v3 = kind.Rarity .. " egg"
	end

	local text

	if p2 > 0 then
		text = string.format("%s in %dm %ds", v3, math.floor(p2 / 60), p2 % 60)
	else
		text = v3 .. " spawning..."
	end

	self.Text = text
end

function View.marker(parent, instance, parent2)
	local eggId = instance:GetAttribute("EggId")
	local position = instance:GetAttribute("Position")
	local kind = EggCatalog.Types[eggId]

	if not kind or typeof(position) ~= "Vector3" then
		return nil
	end

	local v3 = anchor(parent, "EventEgg" .. instance.Name, position) -- inferred equivalent call
	local create = WorldLabel.create
	local text

	if kind.Titanic then
		text = "TITANIC " .. string.upper(kind.Rarity) .. " EGG"
	elseif kind.Huge then
		text = "HUGE " .. string.upper(kind.Rarity) .. " EGG"
	else
		text = kind.Rarity .. " EVENT EGG"
	end

	local v4 = { Name = "Rarity", Text = text, Color = AnimalRarities.Colors[kind.Rarity] }
	local gui = create({
		Name = "EventEggMarker",
		Parent = parent2,
		Adornee = v3,
		Enabled = true,
		MaxDistance = 0,
		Offset = createVector(0, 4, 0),
		Lines = {
			v4,
			{ Name = "Distance", Text = "", Height = 0.7, Width = 0.8 },
			{
				Name = "Pointer",
				Text = "▼",
				Color = AnimalRarities.Colors[kind.Rarity],
				Height = 0.65,
				Width = 0.2
			}
		}
	})
	gui.Size = UDim2.fromOffset(160, 60)
	gui.ResetOnSpawn = false
	Style.apply(gui:FindFirstChild("Rarity"), kind.Rarity)
	Style.apply(gui:FindFirstChild("Pointer"), kind.Rarity)
	return { gui = gui, part = v3, rarity = kind.Rarity, distance = gui:FindFirstChild("Distance") }
end

function View.distance(p, p2)
	local magnitude

	if p2 then
		magnitude = math.round((p.part.Position - p2).Magnitude)
	end

	p.distance.Text = not magnitude and ""
		or string.format("%d %s away", magnitude, magnitude == 1 and "stud" or "studs")
end

function View.pulse(p, p2)
	local v3 = math.max(0, 1 - math.max(0, p2) / 1.5) * 0.3 + 1
	p.gui.Size = UDim2.fromOffset(v3 * 160, v3 * 60)
end

return View