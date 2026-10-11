local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

local DigMaterialConfig

if script then
	DigMaterialConfig = require(script.Parent.DigMaterialConfig)
else
	DigMaterialConfig = require("./DigMaterialConfig")
end

local v = { Order = {}, Types = {} }

local function register(name, minDepth, color)
	local id = name:gsub("%s", "")
	v.Types[id] = table.freeze({ Id = id, Name = name, MinDepth = minDepth, Color = color })
	table.insert(v.Order, id)
end

for _, layer in DigMaterialConfig.Layers do
	register(layer.Name, layer.MinDepth, layer.Color)
end

local layer = DigMaterialConfig.Layers[#DigMaterialConfig.Layers]

for i = layer.MinDepth + EconomyConfig.DeepstoneStep, EconomyConfig.MineDepth - EconomyConfig.CellSize - 1, EconomyConfig.DeepstoneStep do
	register(layer.Name .. " " .. tostring(1 + (i - layer.MinDepth) / EconomyConfig.DeepstoneStep), i, layer.Color)
end

local layer2 = DigMaterialConfig.layer(11040)
local layer3 = DigMaterialConfig.layer(14040)

for k, v2 in { 14640, 15240, 15840 } do
	register("Genesisstone " .. tostring(k + 1), v2, layer3.Color)
end

for k, v2 in { 11640, 12240 } do
	register("Deepstone " .. tostring(k + 1), v2, layer2.Color)
end

local layer4 = DigMaterialConfig.layer(25740)

for k, v2 in { 26340, 26940 } do
	register("Worldheart " .. tostring(k + 1), v2, layer4.Color)
end

for k, v2 in { 31800, 32400 } do
	local name = "Deepstone " .. tostring(k + 3)

	if not v.Types[name:gsub("%s", "")] then
		register(name, v2, layer2.Color)
	end
end

table.sort(v.Order, function(a, b)
	return v.Types[a].MinDepth < v.Types[b].MinDepth
end)

function v.atDepth(value)
	if
		type(value) == "number"
		and value == value
		and not (value < 0 or EconomyConfig.MineDepth - EconomyConfig.CellSize <= value)
	then
		return v.Types[DigMaterialConfig.layer(value).Name:gsub("%s", "")]
	end

	return nil
end

table.freeze(v.Order)
table.freeze(v.Types)
return table.freeze(v)