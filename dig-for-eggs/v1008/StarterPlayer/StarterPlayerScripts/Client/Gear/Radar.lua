local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local EggModel = require(ReplicatedStorage.Shared.EggModel)
local EggCatalog = require(ReplicatedStorage.Shared.EggCatalog)
local AnimalRarities = require(ReplicatedStorage.Shared.AnimalRarities)
local Colors = AnimalRarities.Colors
local FitFindToCell = require(ReplicatedStorage.Shared.FitFindToCell)
local WorldLabel = require(script.Parent.Parent.UI.WorldLabel)
local Radar = {}
local v = nil
local v2 = {}
local v3 = 0

function Radar.clear(p)
	if p and p ~= v then
		return
	end

	for _, v4 in v2 do
		v4:Destroy()
	end

	table.clear(v2)
	v = nil
end

function Radar.scan(p, items, p2)
	if v ~= p then
		Radar.clear()
		v = p
	end

	v3 = p2
	local v4 = {}

	for _, item in items do
		local kind = EggCatalog.Types[item.Id]

		if not kind then
			continue
		end

		local v5 = tostring(item.Frame.Position) .. item.Id
		v4[v5] = true

		if v2[v5] then
			continue
		end

		local folder = EggModel.create(item.Id)
		folder.Name = "RadarEgg"
		FitFindToCell(folder, item.Frame, item.Size)

		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") and part.Transparency < 1 then
				part.Transparency = 0.92
			end
		end

		local highlight = Instance.new("Highlight")
		local alwaysOnTop = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Adornee = folder
		highlight.DepthMode = alwaysOnTop
		local color = Colors[kind.Rarity]
		local color2 = Color3.fromRGB(218, 255, 255)
		highlight.FillColor = color
		highlight.OutlineColor = color2
		highlight.FillTransparency = 0.58
		highlight.OutlineTransparency = 0.08
		highlight.Parent = folder
		WorldLabel.create({
			Name = "RadarInfo",
			Parent = folder,
			Adornee = folder.PrimaryPart,
			Enabled = true,
			Offset = WorldLabel.topOffset(folder, folder.PrimaryPart, 0.7),
			MaxDistance = 100,
			Lines = {
				{ Name = "Name", Text = kind.Name, Color = Colors[kind.Rarity], Height = 0.7 }
			}
		})
		folder.Parent = workspace
		v2[v5] = folder
	end

	for k, v5 in v2 do
		if v4[k] then
			continue
		end

		v5:Destroy()
		v2[k] = nil
	end
end

RunService.Heartbeat:Connect(function()
	if v then
		local serverTimeNow = workspace:GetServerTimeNow()

		if v3 <= serverTimeNow then
			Radar.clear()
		end
	end
end)
return Radar