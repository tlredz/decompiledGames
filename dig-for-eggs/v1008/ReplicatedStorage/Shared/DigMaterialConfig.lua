local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

local fn = not Color3 and function(p, p2, p3)
	return { R = p, G = p2, B = p3 }
end or Color3.fromRGB
local v = {
	fn(116, 78, 48),
	fn(226, 190, 95),
	fn(190, 92, 64),
	fn(129, 150, 169),
	fn(207, 205, 169),
	fn(143, 113, 126),
	fn(76, 103, 128),
	fn(54, 52, 58),
	fn(43, 34, 55),
	fn(213, 115, 61),
	fn(54, 63, 116),
	fn(40, 23, 62),
	fn(86, 108, 117),
	fn(146, 124, 84),
	fn(37, 42, 50),
	fn(55, 100, 116),
	fn(139, 112, 176),
	fn(107, 72, 161),
	fn(180, 147, 223),
	fn(83, 37, 36),
	fn(207, 106, 48),
	fn(36, 44, 105),
	fn(87, 65, 150),
	fn(121, 163, 205)
}
local v2 = { Layers = {} }
local v3 = {
	"The Rootwild",
	"Gilded Sands",
	"Crimson Hollow",
	"Stoneveil",
	"Ivory Reach",
	"Titan's Rest",
	"Midnight Shale",
	"Blackrock Depths",
	"Obsidian Maw",
	"Emberheart",
	"Astral Rift",
	"The Hollow Void",
	"Eternity's End",
	"The Sunken Crown",
	"The Last Abyss",
	"The Empyrean Gate",
	"Genesis Core",
	"The Shattered Firmament",
	"Crown of Infinity",
	"Before the First Dawn",
	"The Worldheart",
	"The Starfield",
	"The Comet Trail",
	"Heart of the Cosmos"
}

for k, v4 in EconomyConfig.Strata do
	table.insert(v2.Layers, table.freeze({
		MinDepth = v4.Depth,
		Name = v4.Name,
		Color = v[k],
		ZoneName = v3[k]
	}))
end

function v2.layer(p: number)
	local layer = v2.Layers[1]

	for _, layer2 in v2.Layers do
		if p < layer2.MinDepth then
			break
		else
			layer = layer2
		end
	end

	local v4 = math.max(0, (math.floor((p - layer.MinDepth) / EconomyConfig.DeepstoneStep)))
	local v5

	if
		layer == v2.Layers[#v2.Layers]
		or layer.Name == "Deepstone"
		or layer.Name == "Genesisstone"
		or layer.Name == "Worldheart"
	then
		v5 = v4 > 0
	else
		v5 = false
	end

	local minDepth

	if v5 then
		minDepth = layer.MinDepth + v4 * EconomyConfig.DeepstoneStep
	else
		minDepth = layer.MinDepth
	end

	return {
		MinDepth = minDepth,
		Name = layer.Name .. (not v5 and "" or " " .. tostring(v4 + 1)),
		Hardness = EconomyConfig.health(p),
		Color = layer.Color
	}
end

table.freeze(v2.Layers)
return table.freeze(v2)