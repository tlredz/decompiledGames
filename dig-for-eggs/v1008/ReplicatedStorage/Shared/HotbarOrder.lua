local EggCatalog

if script then
	EggCatalog = require(script.Parent.EggCatalog)
else
	EggCatalog = require("./EggCatalog")
end

local ArtifactCatalog

if script then
	ArtifactCatalog = require(script.Parent.ArtifactCatalog)
else
	ArtifactCatalog = require("./ArtifactCatalog")
end

local v = {}
local HotbarOrder = {}

for k, v2 in EggCatalog.Order do
	v[v2] = k
end

local function priority(instance)
	local itemId = instance:GetAttribute("ItemId")

	if itemId == "Gear" or itemId == "Drill" then
		return -1, 0
	end

	if itemId == "Potion" then
		return 0, 0
	elseif itemId == "Egg" then
		return 1, v[instance:GetAttribute("EggType")] or 0
	elseif itemId == "Pet" then
		return 2, instance:GetAttribute("PetBaseIncome") or 0
	end

	if itemId == "Artifact" then
		local kind = ArtifactCatalog.Types[instance:GetAttribute("ArtifactId")]
		local v2 = 3

		if kind then
			return v2, kind.SellPrice
		end

		return v2, 0
	elseif itemId == "Material" then
		return 4, instance:GetAttribute("MaterialDepth") or 0
	else
		return itemId == "Dirt" and 4 or 5, -1
	end
end

local function before(p, p2) -- 3 equivalent calls inferred from this helper
	local v2, v3 = priority(p)
	local v4, v5 = priority(p2)

	if v2 == v4 then
		return v5 < v3
	end

	return v2 < v4
end

local function insertNew(list, items, p, frame, p2, callback)
	local v2 = {}
	local tools = {}
	local v3 = nil

	for k, v4 in list do
		local tool = v4.Tool

		if v4.Frame == frame then
			v3 = tool
		end

		local v5

		if tool and not p2[tool] then
			v5 = tool
		else
			v5 = false
		end

		v2[k] = v5

		if tool and p2[tool] then
			table.insert(tools, tool)
		end
	end

	table.sort(tools, function(a, b)
		if before(a, b) then -- inferred equivalent call
			return true
		end

		return not before(b, a) and items[a].Index < items[b].Index -- inferred equivalent call
	end)

	for _, v4 in tools do
		local v5 = 1

		for k, v6 in v2 do
			if not v6 then
				continue
			end

			if before(v4, v6) then -- inferred equivalent call
				break
			else
				v5 = k + 1
			end
		end

		local v6 = v5

		while v2[v6] do
			v6 += 1
		end

		for i = v6, v5 + 1, -1 do
			v2[i] = v2[i - 1]
		end

		v2[v5] = v4
	end

	local v4 = false

	while #list < #v2 do
		callback()
		v4 = true
	end

	for k, v5 in v2 do
		if not (v5 and list[k].Tool ~= v5) then
			continue
		end

		items[v5]:Swap(list[k])
		v4 = true
	end

	for i = #list, p + 1, -1 do
		local v5 = list[i]

		if v5.Tool then
			continue
		end

		if v5.Frame == frame then
			frame = nil
		end

		v5:Delete()
		v4 = true
	end

	if v3 and items[v3] then
		frame = items[v3].Frame
	end

	return frame, v4
end

local function compactHotbar(list, p, frame)
	local v2 = 1
	local v3 = false

	for i = 1, p do
		local v4 = list[i]

		if not v4.Tool then
			continue
		end

		if i ~= v2 then
			local v5 = list[v2]

			if frame == v4.Frame then
				frame = v5.Frame
			end

			v4:Swap(v5)
			v3 = true
		end

		v2 += 1
	end

	for i = v2, p do
		if frame ~= list[i].Frame then
			continue
		end

		if v2 > 1 then
			frame = list[v2 - 1].Frame
		else
			frame = nil
		end
	end

	return frame, v3
end

function HotbarOrder.new(p)
	local v2 = {}
	local v3 = {}
	return function(p2, items, p3, p4, items2, p5)
		local v4 = {}

		for k, item in items do
			v4[k] = true

			if not v2[k] then
				v3[k] = item
			end

			if v3[k] and v3[k] ~= item then
				v3[k] = nil
			end
		end

		v2 = v4

		for k in v3 do
			if not v4[k] then
				v3[k] = nil
			end
		end

		if p5 or items2 and next(items2) then
			return p4, false
		end

		local v5

		if next(v3) then
			p4, v5 = insertNew(p2, items, p3, p4, v3, p)
			table.clear(v3)
		else
			v5 = false
		end

		local v6, v7 = compactHotbar(p2, p3, p4)
		return v6, v5 or v7
	end
end

return HotbarOrder