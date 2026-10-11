local createVector = vector.create
local HttpService = game:GetService("HttpService")

local function clearItemFromFolder(childName, childName2) -- 1 equivalent call inferred from this helper
	local child = workspace:FindFirstChild(childName)

	if child == nil then
		return
	end

	local child2 = child:FindFirstChild(childName2)

	if child2 then
		child2:Destroy()
	end
end

local v = { __mode = "v" }
local v2 = {}

local function upsertGroup(groupName: string?) -- 1 equivalent call inferred from this helper
	local v3 = groupName or "Default"

	if not v2[v3] then
		v2[v3] = setmetatable({}, v)
	end

	return v2[v3]
end

local part = Instance.new("Part")
part.Name = "Debug_Part"
part.Size = createVector(1, 1, 1)
part.Anchored = true
part.CanCollide = false
part.CanTouch = false
part.CanQuery = false
part.CastShadow = false
local DrawUtil = {
	part = function(options)
		local v3

		if options == nil then
			v3 = false
		else
			v3 = typeof(options) == "table"
		end

		local v4 = options or {}
		local id = v4.Id or HttpService:GenerateGUID(false)
		v4.Id = nil
		local clonesById = upsertGroup(v4.GroupName) -- inferred equivalent call
		v4.GroupName = nil
		local clone

		if clonesById[id] then
			clone = clonesById[id]
		else
			clone = part:Clone()
			clonesById[id] = clone
		end

		clone:SetAttribute("DebugId", id)

		if not v3 then
			return clone
		end

		if typeof(v4.Position) == "Vector2" then
			v4.Position = Vector3.new(v4.Position.X, 1, v4.Position.Y)
		end

		for k, v5 in pairs(v4) do
			local v6 = k
			local v7 = v5
			local success, result = pcall(function()
				clone[v6] = v7
			end)

			if not success then
				warn("Failed to set property " .. k .. " on part: " .. result)
			end
		end

		if v4.Shape == Enum.PartType.Cylinder and not (v4.Orientation or v4.CFrame) then
			clone.Orientation = createVector(0, 0, 90)
		end

		return clone
	end,
	clearGroup = function(value: string?)
		local v3 = value or "Default"
		local v4 = v2[v3]

		if v4 then
			for _, part2 in pairs(v4) do
				if part2:IsA("Part") then
					part2:Destroy()
				end
			end

			v2[v3] = nil
		end
	end,
	clearPart = function(p: string, value: string?)
		local v3 = value or "Default"
		local v4 = v2[v3]

		if v4 then
			local v5 = v4[p]

			if v5 then
				v5:Destroy()
				v4[p] = nil
			else
				warn("Part with id " .. p .. " not found in group " .. v3)
			end
		end
	end
}

function DrawUtil.vectorFromCFrame(p: string?, cframe: CFrame, color: Color3?, p2: number?)
	return DrawUtil.vector(p, cframe.Position, cframe.Position + cframe.LookVector, color, p2)
end

function DrawUtil.vector(p: string?, pivot, position, color: Color3?, value: number?)
	local name = p or "Vector_" .. HttpService:GenerateGUID(false)

	if typeof(pivot) == "Instance" then
		if pivot:IsA("PVInstance") then
			pivot = pivot:GetPivot()
		elseif pivot:IsA("Attachment") then
			pivot = pivot.WorldCFrame
		end

		assert(typeof(pivot) == "CFrame", "Instance must be a PVInstance or Attachment")

		if position ~= nil then
			pivot = pivot.Position
		end
	end

	if typeof(position) == "Instance" then
		if position:IsA("BasePart") then
			position = position.Position
		elseif position:IsA("Attachment") then
			position = position.WorldPosition
		end

		assert(typeof(position) == "CFrame", "Instance must be a BasePart or Attachment")
	end

	if typeof(pivot) == "CFrame" and position == nil then
		local lookVector = pivot.LookVector
		position = pivot.Position
		pivot = position + lookVector * -10
	end

	assert(typeof(pivot) == "Vector3", "Passed parameters are of invalid types")
	local v3

	if position == nil then
		v3 = pivot + createVector(0, 10, 0)
		position = pivot
	else
		v3 = pivot
	end

	assert(typeof(position) == "Vector3", "Passed parameters are of invalid types")
	local v4 = value or 1
	local arrows = workspace:FindFirstChild("Arrows") or Instance.new("Folder")
	arrows.Name = "Arrows"
	arrows.Parent = workspace
	local parent = arrows:FindFirstChild(name)

	if not parent then
		parent = Instance.new("Model")
		parent.Name = name
	end

	local v5 = parent:FindFirstChild(name .. "_shaft")
	local color2

	if v5 then
		color2 = color or v5.Color3
	else
		v5 = Instance.new("CylinderHandleAdornment")
		color2 = color or BrickColor.random().Color
	end

	if v5.Parent == nil then
		v5.Name = name .. "_shaft"
		v5.Color3 = color2
		v5.Radius = 0.15
		v5.Adornee = workspace.Terrain
		v5.Transparency = 0
		v5.Radius = 0.15 * v4
		v5.Transparency = 0
		v5.AlwaysOnTop = true
		v5.ZIndex = 5 - math.ceil(v4)
	end

	v5.Height = (v3 - position).Magnitude - 2
	v5.CFrame = CFrame.lookAt((v3 + position) / 2 - (position - v3).Unit * 1, position)
	v5.Parent = parent
	local v6 = parent:FindFirstChild(name .. "_head") or Instance.new("ConeHandleAdornment")
	local v7 = v4 == 1 and 1 or 1.4

	if v6.Parent == nil then
		v6.Name = name .. "_head"
		v6.Color3 = color2
		v6.Radius = 0.5 * v7
		v6.Transparency = 0
		v6.Adornee = workspace.Terrain
		v6.Height = 2 * v7
		v6.AlwaysOnTop = true
		v6.ZIndex = 5 - math.ceil(v7)
	end

	v6.CFrame = CFrame.lookAt((CFrame.lookAt(position, v3) * CFrame.new(0, 0, -2 - (v7 - 1) / 2)).Position, position)
	v6.Parent = parent
	parent.Parent = arrows

	if v7 == 1 then
		DrawUtil.vector(name .. "_backdrop", v3, position, Color3.new(0, 0, 0), 2)
	end
end

function DrawUtil.clearVector(childName: string)
	local arrows = workspace:FindFirstChild("Arrows")
	local child = arrows ~= nil and arrows:FindFirstChild(childName)

	if child then
		child:Destroy()
	end

	clearItemFromFolder("Arrows", childName .. "_backdrop") -- inferred equivalent call
end

function DrawUtil.point(p: string?, position, value: number?, color: Color3?)
	local name = p or "Point_" .. HttpService:GenerateGUID(false)
	local points = workspace:FindFirstChild("Points") or Instance.new("Folder")
	points.Name = "Points"
	points.Parent = workspace
	local color2 = color or Color3.new(1, 1, 1)
	local v3 = points:FindFirstChild(name) or Instance.new("Part")

	if v3.Parent == nil then
		v3.Name = name
		v3.CanQuery = false
		v3.Anchored = true
		v3.CanCollide = false
		v3.CastShadow = false
		v3.Shape = Enum.PartType.Ball
	end

	if typeof(position) == "CFrame" then
		position = position.Position
	end

	v3.Position = position
	v3.Size = createVector(1, 1, 1) * (value or 0.25)
	v3.Color = color2
	v3.Parent = points
	return v3
end

function DrawUtil.clearPoint(childName: string)
	local points = workspace:FindFirstChild("Points")

	if points == nil then
		return
	end

	local child = points:FindFirstChild(childName)

	if child then
		child:Destroy()
	end
end

function DrawUtil.line(p: string, vector: Vector3, vector2: Vector3, value: number?, color: Color3?)
	local name = p or "Line_" .. HttpService:GenerateGUID(false)
	local lines = workspace:FindFirstChild("Lines") or Instance.new("Folder")
	lines.Name = "Lines"
	lines.Parent = workspace
	local v3 = value or 0.25
	local v4 = lines:FindFirstChild(name) or Instance.new("Part")

	if v4.Parent == nil then
		v4.Name = name
		v4.CanQuery = false
		v4.Anchored = true
		v4.CanCollide = false
		v4.CastShadow = false
		v4.Shape = Enum.PartType.Cylinder
	end

	v4.CFrame = CFrame.lookAt(vector, vector2) * CFrame.new(0, 0, -((vector - vector2).Magnitude / 2)) * CFrame.Angles(0, 1.5707963267948966, 0)
	v4.Size = Vector3.new((vector - vector2).Magnitude, v3, v3)
	v4.Color = color or Color3.new(1, 1, 1)
	v4.Parent = lines
	return v4
end

function DrawUtil.clearLine(childName: string)
	local lines = workspace:FindFirstChild("Lines")

	if lines == nil then
		return
	end

	local child = lines:FindFirstChild(childName)

	if child then
		child:Destroy()
	end
end

return DrawUtil