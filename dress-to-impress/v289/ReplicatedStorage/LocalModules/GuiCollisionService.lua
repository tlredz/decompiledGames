local GuiCollisionService = {}
GuiCollisionService.__index = GuiCollisionService

local function intersects(corner, p)
	local x = p.a.x
	local y = p.a.y
	local x2 = p.b.x
	local y2 = p.b.y
	local x3 = corner.x
	local y3 = corner.y
	local v = corner.x + 2147483647
	local y4 = corner.y
	local v2 = (x - x2) * (y3 - y4) - (y - y2) * (x3 - v)

	if v2 == 0 then
		return false
	end

	local v3 = ((x - x3) * (y3 - y4) - (y - y3) * (x3 - v)) / v2
	local v4 = -((x - x2) * (y - y3) - (y - y2) * (x - x3)) / v2

	if v3 and v4 and v3 > 0 and v3 < 1 and v4 > 0 then
		return true
	end

	return false
end

local function solidCollision(i, i2)
	local absolutePosition = i.AbsolutePosition
	local absoluteSize = i.AbsoluteSize
	local absolutePosition2 = i2.AbsolutePosition
	local absoluteSize2 = i2.AbsoluteSize
	local colliding, v = GuiCollisionService.isColliding(i, i2)

	if colliding then
		local v2 = {
			Vector2.new(absolutePosition.x - (absolutePosition2.x + absoluteSize2.x), 0),
			Vector2.new(absolutePosition.x + absoluteSize.x - absolutePosition2.x, 0),
			Vector2.new(0, absolutePosition.y - (absolutePosition2.y + absoluteSize2.y)),
			Vector2.new(0, absolutePosition.y + absoluteSize.y - absolutePosition2.y)
		}
		table.sort(v2, function(a, b)
			return a.magnitude < b.magnitude
		end)
		v = v2[1]
	end

	return colliding, v or Vector2.new()
end

local function getCorners(instance)
	local absolutePosition = instance.AbsolutePosition
	local absoluteSize = instance.AbsoluteSize
	local rotation = instance.Rotation
	local topleft = absolutePosition + absoluteSize / 2 - math.sqrt((absoluteSize.X / 2) ^ 2 + (absoluteSize.Y / 2) ^ 2) * Vector2.new(
		math.cos(math.rad(rotation) + math.atan2(absoluteSize.Y, absoluteSize.X)),
		(math.sin(math.rad(rotation) + math.atan2(absoluteSize.Y, absoluteSize.X)))
	)
	local bottomleft = absolutePosition + absoluteSize / 2 - math.sqrt((absoluteSize.X / 2) ^ 2 + (absoluteSize.Y / 2) ^ 2) * Vector2.new(
		math.cos(math.rad(rotation) - math.atan2(absoluteSize.Y, absoluteSize.X)),
		(math.sin(math.rad(rotation) - math.atan2(absoluteSize.Y, absoluteSize.X)))
	)
	local bottomright = absolutePosition + absoluteSize / 2 + math.sqrt((absoluteSize.X / 2) ^ 2 + (absoluteSize.Y / 2) ^ 2) * Vector2.new(
		math.cos(math.rad(rotation) + math.atan2(absoluteSize.Y, absoluteSize.X)),
		(math.sin(math.rad(rotation) + math.atan2(absoluteSize.Y, absoluteSize.X)))
	)
	return {
		topleft = topleft,
		bottomleft = bottomleft,
		topright = absolutePosition + absoluteSize / 2 + math.sqrt((absoluteSize.X / 2) ^ 2 + (absoluteSize.Y / 2) ^ 2) * Vector2.new(
			math.cos(math.rad(rotation) - math.atan2(absoluteSize.Y, absoluteSize.X)),
			(math.sin(math.rad(rotation) - math.atan2(absoluteSize.Y, absoluteSize.X)))
		),
		bottomright = bottomright
	}
end

local function checkCollisions(p, p2)
	if p.solid then
		local v, v2 = solidCollision(p2.i, p.i)

		if v then
			if p2.t then
				for i, v3 in ipairs(p2.t) do
					if v3.PlaybackState ~= Enum.PlaybackState.Playing then
						continue
					end

					v3:Pause()
					table.remove(p2.t, i)
				end
			end

			p2.i.Position = p2.i.Position - UDim2.new(0, v2.x, 0, v2.y)
		end
	end

	if GuiCollisionService.isColliding(p2.i, p.i) then
		return true
	end

	return false
end

local function check(hitter, colliders, hierarchy)
	local result = {}

	for _, v in ipairs(colliders) do
		if hierarchy then
			if hitter.i.ZIndex == v.i.ZIndex and checkCollisions(v, hitter) then
				table.insert(result, v.i)
			end
		elseif checkCollisions(v, hitter) then
			table.insert(result, v.i)
		end
	end

	if #result > 0 then
		return result
	end

	return nil
end

local function inRange(p, numberRange) -- 2 equivalent calls inferred from this helper
	return numberRange.Min < p and p < numberRange.Max
end

function GuiCollisionService.isInCore(instance, instance2)
	local v = typeof(instance) == "Instance" and typeof(instance2) == "Instance"
	assert(v, "argument must be an instance")

	if instance.AbsoluteSize.x > instance2.AbsoluteSize.x or instance.AbsoluteSize.y > instance2.AbsoluteSize.y then
		return false
	end

	local corners = getCorners(instance)
	local corners2 = getCorners(instance2)
	local numberRange = NumberRange.new(corners2[1].x, corners2[4].x)
	local numberRange2 = NumberRange.new(corners2[1].y, corners2[2].y)
	local count = 0

	for _, corner in ipairs(corners) do
		if not (inRange(corner.x, numberRange) and inRange(corner.y, numberRange2)) then -- inferred equivalent call
			continue
		end

		count += 1
	end

	return count == 4
end

function GuiCollisionService.isColliding(instance, instance2)
	if typeof(instance) ~= "Instance" or typeof(instance2) ~= "Instance" then
		error("argument must be an instance")
		return
	end

	local absolutePosition = instance.AbsolutePosition
	local v = absolutePosition + instance.AbsoluteSize
	local absolutePosition2 = instance2.AbsolutePosition
	local v2 = absolutePosition2 + instance2.AbsoluteSize
	local corners = getCorners(instance)
	local corners2 = getCorners(instance2)
	local v3 = {
		{ a = corners2.topleft, b = corners2.bottomleft },
		{ a = corners2.topleft, b = corners2.topright },
		{ a = corners2.bottomleft, b = corners2.bottomright },
		{ a = corners2.topright, b = corners2.bottomright }
	}
	local count = 0

	for _, corner in ipairs(corners) do
		for _, v4 in pairs(v3) do
			if intersects(corner, v4) then
				count += 1
			end
		end
	end

	if count % 2 == 0 then
		return absolutePosition.x < v2.x
			and v.x > absolutePosition2.x
			and absolutePosition.y < v2.y
			and v.y > absolutePosition2.y
	end

	return true
end

function GuiCollisionService.createCollisionGroup()
	local object = setmetatable({ ColliderTouched = Instance.new("BindableEvent").Event }, GuiCollisionService)
	object.colliders = {}
	object.hitters = {}
	object.hierarchy = false
	local RunService = game:GetService("RunService")
	RunService.RenderStepped:Connect(function(_)
		for _, hitter in ipairs(object.hitters) do
			local v = check(hitter, object.colliders, object.hierarchy)

			if v then
				local v2 = {}

				for i, v3 in ipairs(v) do
					if table.find(v2, v3) then
						table.remove(v, i)
					else
						table.insert(v2, v3)
					end
				end

				hitter.i.CollidersTouched:Fire(v)
				hitter.i.Colliding.Value = true
				break
			else
				hitter.i.Colliding.Value = false
				local v2 = hitter
				hitter.i.Colliding:GetPropertyChangedSignal("Value"):Connect(function()
					if v2.i.Colliding.Value then
						return
					end

					v2.i.OnCollisionEnded:Fire()
				end)
			end
		end
	end)
	return object
end

function GuiCollisionService:setZIndexHierarchy(flag: boolean)
	assert(typeof(flag) == "boolean", "argument must be a boolean")
	self.hierarchy = true
end

function GuiCollisionService.addHitter(p, parent, p2)
	assert(typeof(parent) == "Instance", "argument must be an instance")
	assert(typeof(p2) == "table", "argument must be a table")
	local bindableEvent = Instance.new("BindableEvent")
	bindableEvent.Name = "CollidersTouched"
	bindableEvent.Parent = parent
	local clone = bindableEvent:Clone()
	clone.Name = "OnCollisionEnded"
	clone.Parent = parent
	local boolValue = Instance.new("BoolValue")
	boolValue.Name = "Colliding"
	boolValue.Value = false
	boolValue.Parent = parent
	table.insert(p.hitters, { i = parent, t = p2 })
	return {
		index = #p.hitters,
		instance = parent
	}
end

function GuiCollisionService.updateHitter(p, value: number, instance, options)
	assert(typeof(value) == "number", "argument must be a table")
	assert(typeof(instance) == "Instance", "argument must be an instance")
	assert(typeof(options) == "table", "argument must be a table")
	p.hitters[value] = {
		i = instance,
		t = options or {}
	}
	return { index = value, instance = p.hitters[value].i }
end

function GuiCollisionService.getHitter(p, p2)
	return p.hitters[p2].i
end

function GuiCollisionService.getHitterTweens(p, p2)
	return p.hitters[p2].t
end

function GuiCollisionService.getHitters(p)
	local result = {}

	for _, hitter in ipairs(p.hitters) do
		table.insert(result, hitter.i)
	end

	return result
end

function GuiCollisionService.removeHitter(p, p2)
	table.remove(p.hitters, p2)
end

function GuiCollisionService:addCollider(instance, solid: boolean)
	assert(typeof(instance) == "Instance", "argument must be an instance")
	assert(typeof(solid) == "boolean", "argument must be a boolean")

	if not self.colliders then
		self.colliders = {}
	end

	if solid then
		table.insert(self.colliders, { i = instance, solid = true })
	else
		table.insert(self.colliders, { i = instance })
	end

	return {
		index = #self.colliders,
		instance = instance,
		solid = solid
	}
end

function GuiCollisionService.updateCollider(p, value: number, instance, solid: boolean)
	assert(typeof(value) == "number", "argument must be a table")
	assert(typeof(instance) == "Instance", "argument must be an instance")
	assert(typeof(solid) == "boolean", "argument must be a boolean")
	p.colliders[value] = { i = instance, solid = solid }
	return {
		index = value,
		instance = p.colliders[value].i,
		p.colliders[value].solid
	}
end

function GuiCollisionService.getColliders(p)
	local result = {}

	for _, collider in ipairs(p.colliders) do
		table.insert(result, collider.i)
	end

	return result
end

function GuiCollisionService.removeCollider(p, p2)
	table.remove(p.colliders, p2)
end

local function draw(p: number, _: Vector2, value: number, parent, p2, image: string?, color: Color3?)
	local v = p2 or image and Instance.new("ImageLabel") or Instance.new("Frame")
	v.Name = "ConstraintLine"
	v.AnchorPoint = Vector2.new(0.5, 0.5)
	v.Size = UDim2.new(0, p, 0, (value or 5) + (image and 15 or 0))
	v.BackgroundTransparency = image and 1 or 0
	v.BorderSizePixel = 0
	v.ZIndex = 9999

	if image then
		v.Image = image
		v.ImageColor3 = color or Color3.fromRGB(255, 255, 255)
	else
		v.BackgroundColor3 = color or Color3.fromRGB(255, 255, 255)
	end

	v.Parent = parent
	return v
end

function GuiCollisionService.draw(_, point: Vector2, point2: Vector2, parent, p: number, p2, image: string?, color: Color3?, value: number)
	local v = draw((point2 - point).Magnitude * (value or 1), point, p, parent, p2, image, color)
	local mid = (point + point2) / 2
	local v2 = math.atan2((point2 - mid).Y, (point2 - mid).X)
	v.Position = UDim2.fromOffset(mid.x, mid.y + 36)
	v.Rotation = math.deg(v2)
	return v, { mid = mid }
end

return GuiCollisionService