local function IsPointInBox(vector: Vector3, center: Vector3, size: number)
	local halfSize = size / 2
	return vector.X >= center.X - halfSize
		and vector.X <= center.X + halfSize
		and vector.Y >= center.Y - halfSize
		and vector.Y <= center.Y + halfSize
		and vector.Z >= center.Z - halfSize
		and vector.Z <= center.Z + halfSize
end

local function RoundTo(p: number, p2: number) -- 6 equivalent calls inferred from this helper
	return math.round(p / p2) * p2
end

local function SwapRemove(list, index) -- 2 equivalent calls inferred from this helper
	local count = #list
	list[index] = list[count]
	list[count] = nil
end

local function CountNodesInRegion(region)
	local total = 0

	if region.Nodes then
		return #region.Nodes
	end

	for _, region2 in ipairs(region.Regions) do
		total += CountNodesInRegion(region2)
	end

	return total
end

local function GetTopRegion(p, vector: Vector3, flag: boolean)
	local size = p.Size
	local vector2 = Vector3.new(RoundTo(vector.X, size), RoundTo(vector.Y, size), RoundTo(vector.Z, size)) -- inferred equivalent call
	local region = p.Regions[vector2]

	if not region and flag then
		region = {
			Regions = {},
			Level = 1,
			Size = size,
			Radius = math.sqrt(size * size + size * size + size * size),
			Center = vector2
		}
		table.freeze(region)
		p.Regions[vector2] = region
	end

	return region
end

local function GetRegionsInRadius(p, vector: Vector3, p2: number)
	local result = {}
	local function ScanRegions(regions)
		for _, v in ipairs(regions) do
			if not ((vector - v.Center).Magnitude < p2 + v.Radius) then
				continue
			end

			if v.Nodes then
				table.insert(result, v)
			else
				ScanRegions(v.Regions)
			end
		end
	end

	local v = {}
	local size = p.Size
	local v2 = math.ceil(p2 / size)

	if p2 < p.Size then
		for i = 0, 26 do
			local v3 = math.floor(i / 9) - 1
			local v4 = math.floor(i / 3) % 3 - 1
			local topRegion = GetTopRegion(p, vector + Vector3.new((i % 3 - 1) * p2, v3 * p2, v4 * p2), false)

			if not topRegion or v[topRegion] then
				continue
			end

			v[topRegion] = true
			ScanRegions(topRegion.Regions)
		end
	elseif v2 <= 3 then
		for i = -v2, v2 do
			for j = -v2, v2 do
				for k = -v2, v2 do
					local topRegion = GetTopRegion(p, vector + Vector3.new(i * size, j * size, k * size), false)

					if not topRegion or v[topRegion] then
						continue
					end

					v[topRegion] = true
					ScanRegions(topRegion.Regions)
				end
			end
		end
	else
		for _, region in p.Regions do
			if (vector - region.Center).Magnitude < p2 + region.Radius then
				ScanRegions(region.Regions)
			end
		end
	end

	return result
end

local class = {}
class.__index = class

local function CreateOctree(value: number?)
	local self = setmetatable({}, class)
	self.Size = value or 512
	self.Regions = {}
	return self
end

function class.ClearAllNodes(p)
	table.clear(p.Regions)
end

function class:GetAllNodes()
	local v = {}
	local function GetNodes(regions)
		for _, item in regions do
			local nodes = item.Nodes

			if nodes then
				table.move(nodes, 1, #nodes, #v + 1, v)
			else
				GetNodes(item.Regions)
			end
		end
	end

	GetNodes(self.Regions)
	return v
end

function class:ForEachNode()
	local function GetNodes(regions)
		for _, v in regions or self.Regions do
			local nodes = v.Nodes

			if nodes then
				for _, node in nodes do
					coroutine.yield(node)
				end
			else
				GetNodes(v.Regions)
			end
		end
	end

	return coroutine.wrap(GetNodes)
end

function class:FindFirstNode(p)
	for k in self:ForEachNode() do
		if k.Object == p then
			return k
		end
	end

	return nil
end

function class:CountNodes()
	return #self:GetAllNodes()
end

function class:CreateNode(vector: Vector3, object)
	local region = self:_getRegion(4, vector)
	local v = { Region = region, Position = vector, Object = object }

	if region.Nodes then
		table.insert(region.Nodes, v)
		return v
	end

	error("region does not contain nodes array")
	return v
end

function class:RemoveNode(p)
	if not p.Region then
		return
	end

	local nodes = p.Region.Nodes
	local index = table.find(nodes, p)

	if index then
		SwapRemove(nodes, index) -- inferred equivalent call
	end

	if #nodes == 0 then
		local region = p.Region

		while region do
			local parent = region.Parent

			if parent and CountNodesInRegion(region) == 0 then
				local index2 = table.find(parent.Regions, region)

				if index2 then
					SwapRemove(parent.Regions, index2) -- inferred equivalent call
				end
			end

			region = parent
		end
	end

	p.Region = nil
end

function class:ChangeNodePosition(p, position: Vector3)
	p.Position = position
	local region = self:_getRegion(4, position)

	if region == p.Region then
		return
	end

	table.insert(region.Nodes, p)
	self:RemoveNode(p)
	p.Region = region
end

function class:SearchRadius(vector: Vector3, p: number)
	local regionsInRadius = GetRegionsInRadius(self, vector, p)
	local nodes = {}

	for _, v in ipairs(regionsInRadius) do
		if v.Nodes == nil then
			continue
		end

		for _, node in ipairs(v.Nodes) do
			if (node.Position - vector).Magnitude < p then
				table.insert(nodes, node)
			end
		end
	end

	return nodes
end

function class.ForEachInRadius(p, vector: Vector3, p2: number)
	local regionsInRadius = GetRegionsInRadius(p, vector, p2)
	return coroutine.wrap(function()
		for _, v in ipairs(regionsInRadius) do
			if v.Nodes == nil then
				continue
			end

			for _, node in ipairs(v.Nodes) do
				if (node.Position - vector).Magnitude < p2 then
					coroutine.yield(node)
				end
			end
		end
	end)
end

function class:GetNearest(vector: Vector3, p: number, p2: number?)
	local radius = self:SearchRadius(vector, p)
	table.sort(radius, function(a, b)
		return (a.Position - vector).Magnitude < (b.Position - vector).Magnitude
	end)

	if p2 == nil or not (p2 < #radius) then
		return radius
	end

	return table.move(radius, 1, p2, 1, table.create(p2))
end

function class:_getRegion(p: number, vector: Vector3)
	local function GetRegion(parent, regions, level: number)
		local v = nil

		for _, v2 in regions do
			if not IsPointInBox(vector, v2.Center, v2.Size) then
				continue
			end

			v = v2
			break
		end

		if not v then
			local size = self.Size / 2 ^ (level - 1)
			local center

			if parent then
				center = parent.Center
			else
				center = Vector3.new(RoundTo(vector.X, size), RoundTo(vector.Y, size), RoundTo(vector.Z, size)) -- inferred equivalent call
			end

			if parent then
				local v2

				if vector.X > center.X then
					v2 = size / 2
				else
					v2 = -size / 2
				end

				local v3

				if vector.Y > center.Y then
					v3 = size / 2
				else
					v3 = -size / 2
				end

				local v4

				if vector.Z > center.Z then
					v4 = size / 2
				else
					v4 = -size / 2
				end

				center += Vector3.new(v2, v3, v4)
			end

			v = {
				Regions = {},
				Level = level,
				Size = size,
				Radius = math.sqrt(size * size + size * size + size * size),
				Center = center,
				Parent = parent,
				Nodes = level == 4 and {} or nil
			}
			table.freeze(v)
			table.insert(regions, v)
		end

		if level == p then
			return v
		end

		return GetRegion(v, v.Regions, level + 1)
	end

	local topRegion = GetTopRegion(self, vector, true)
	return GetRegion(topRegion, topRegion.Regions, 2)
end

class.__iter = class.ForEachNode
return { new = CreateOctree }