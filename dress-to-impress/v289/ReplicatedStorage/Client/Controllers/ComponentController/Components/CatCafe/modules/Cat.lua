local createVector = vector.create
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Bezier = require(ReplicatedStorage.Utilities.Bezier)
local class = {}
class.__index = class
local v = {
	Sit = 116450786731200,
	Rest = 101335170922752,
	Sleep = 111529014960290,
	Idle = 86452412907137,
	Walk = 101754865017119,
	Jump = 118519344780145,
	Land = 120002581024103
}
local v2 = {
	80726728142648,
	130850835281606,
	135732624669725,
	93476339792629,
	117338628587360,
	134583806018552,
	82417558951146
}

local function makeVizPart(parent, position: Vector3, color: Color3, p: number)
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = createVector(1, 1, 1) * p
	part.Position = position
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Parent = parent
	return part
end

function class.new(folder, debugFolder)
	local clone = folder:Clone()
	clone.Name = folder.Name .. "_Display"
	clone.Parent = folder.Parent

	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		part.Transparency = 1
		part.CanCollide = false
	end

	for _, part in clone:GetDescendants() do
		if part:IsA("BasePart") then
			part.CollisionGroup = "Player"
		end
	end

	local humanoid = clone:FindFirstChildOfClass("Humanoid")
	assert(humanoid, "Cat model is missing a Humanoid: " .. folder:GetFullName())
	local animator = humanoid:FindFirstChildOfClass("Animator")
	local primaryPart = clone.PrimaryPart
	local prompt = clone:FindFirstChild("Prompt", true)
	local agentRadius = math.max(primaryPart.Size.X, primaryPart.Size.Z) / 2
	local y = primaryPart.Size.Y
	local cat = clone:FindFirstChild("Cat")
	local cframe = cat.CFrame
	local size = cat.Size
	local catLandingOffset = primaryPart.Position.Y - (cframe.Position.Y - size.Y / 2)
	primaryPart.Anchored = false
	local path = PathfindingService:CreatePath({
		AgentRadius = agentRadius,
		AgentHeight = y,
		AgentCanJump = false,
		AgentCanClimb = false,
		WaypointSpacing = 1,
		Costs = { NoCross = 1e999 }
	})
	local maid = Janitor.new()
	maid:Add(folder.DescendantAdded:Connect(function(part)
		if part:IsA("BasePart") then
			part.Transparency = 1
			part.CanCollide = false
		end
	end))
	folder:GetAttributeChangedSignal("Meow"):Connect(function()
		if not folder:GetAttribute("Meow") then
			return
		end

		local v3 = v2[math.random(#v2)]
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://" .. v3
		sound.Volume = 0.2
		sound.RollOffMaxDistance = 50
		sound.Parent = clone.PrimaryPart
		sound:Play()
		Debris:AddItem(sound, 1)
	end)
	folder:GetAttributeChangedSignal("Cooldown"):Connect(function()
		if not folder:GetAttribute("Cooldown") then
			prompt.Enabled = true
		end
	end)
	task.spawn(function()
		while clone.Parent ~= nil do
			if not folder:GetAttribute("HeldBy") and Random.new():NextNumber() <= 0.4 then
				local v3 = v2[math.random(#v2)]
				local sound = Instance.new("Sound")
				sound.SoundId = "rbxassetid://" .. v3
				sound.Volume = 0.2
				sound.RollOffMaxDistance = 50
				sound.Parent = clone.PrimaryPart
				sound:Play()
				Debris:AddItem(sound, 1)
			end

			task.wait(math.random(3, 10))
		end
	end)
	return (setmetatable({
		Model = folder,
		Status = "Idle",
		_displayModel = clone,
		_humanoid = humanoid,
		_animator = animator,
		_primary = primaryPart,
		_prompt = prompt,
		_path = path,
		_janitor = maid,
		_navId = 0,
		_debugFolder = debugFolder,
		_atStation = false,
		_catLandingOffset = catLandingOffset,
		_jumpFromPosition = nil,
		_tracks = {}
	}, class))
end

function class:Animate(status: string)
	self.Status = status
	local v3 = v[status]

	if not v3 or v3 == 0 then
		return
	end

	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. v3
	local v4 = self._tracks[status] or self._animator:LoadAnimation(animation)
	v4.Looped = status ~= "Jump" and status ~= "Land"
	v4.Priority = Enum.AnimationPriority.Action4

	for _, track in self._tracks do
		track:Stop(0.15)
	end

	self._tracks[status] = v4
	v4:Play(0.1)
	self._janitor:Add(v4)
end

function class:_followPath(cframe: CFrame, p: string, callback)
	self._primary.Anchored = false
	self._navId += 1
	local navId = self._navId
	local path = self._path
	local v3 = p == "GoToStation"
	local v4 = {}

	local function clearViz() -- 3 equivalent calls inferred from this helper
		for _, v5 in v4 do
			v5:Destroy()
		end

		table.clear(v4)
	end

	local function drawViz(_) end

	local function drawFailedViz() end

	local jumpFromPosition

	if self._atStation and self._jumpFromPosition ~= nil then
		jumpFromPosition = self._jumpFromPosition
	else
		jumpFromPosition = self._primary.Position
	end

	path:ComputeAsync(jumpFromPosition, cframe.Position)

	if self._navId ~= navId then
		warn("[CatCafe] Navigation request cancelled for " .. self.Model.Name)
		return
	end

	if path.Status ~= Enum.PathStatus.Success then
		if v3 then
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Include
			raycastParams.FilterDescendantsInstances = CollectionService:GetTagged("CatFloor")
			local vector = Vector3.new(cframe.X, cframe.Y + 100, cframe.Z)
			local raycastResult = workspace:Raycast(vector, createVector(0, -200, 0), raycastParams)
			local v5

			if raycastResult then
				v5 = raycastResult.Position.Y
			else
				v5 = jumpFromPosition.Y
			end

			path:ComputeAsync(jumpFromPosition, (Vector3.new(cframe.X, v5, cframe.Z)))
		end

		if path.Status ~= Enum.PathStatus.Success then
			task.spawn(function()
				task.wait(1.5)
				clearViz() -- inferred equivalent call
			end)
			return
		end
	end

	local waypoints = path:GetWaypoints()

	if #waypoints < 2 then
		warn("[CatCafe] Path has insufficient waypoints for " .. self.Model.Name)
		clearViz() -- inferred equivalent call

		if callback then
			callback()
		end
	else
		local v5 = 2
		local moveToFinishedConnection = nil
		local blockedConnection = nil

		local function cleanup() -- 6 equivalent calls inferred from this helper
			clearViz() -- inferred equivalent call

			if moveToFinishedConnection then
				moveToFinishedConnection:Disconnect()
			end

			if blockedConnection then
				blockedConnection:Disconnect()
			end
		end

		local function moveNext()
			if self._navId == navId then
				if v5 > #waypoints and not v3 then
					cleanup() -- inferred equivalent call

					if callback then
						callback()
					end

					self:Animate("Idle")
				else
					local waypoint = waypoints[v5]

					if waypoint.Action == Enum.PathWaypointAction.Jump then
						self._humanoid.Jump = true
					end

					self._humanoid:MoveTo(waypoint.Position)
				end
			else
				cleanup() -- inferred equivalent call
			end
		end

		moveToFinishedConnection = self._humanoid.MoveToFinished:Connect(function(flag: boolean)
			if self._navId == navId then
				if flag then
					v5 += 1
					moveNext()
				else
					path:ComputeAsync(self._primary.Position, cframe.Position)

					if self._navId == navId and path.Status == Enum.PathStatus.Success then
						waypoints = path:GetWaypoints()
						v5 = 2
						moveNext()
					else
						cleanup() -- inferred equivalent call
					end
				end
			else
				cleanup() -- inferred equivalent call
			end
		end)
		blockedConnection = path.Blocked:Connect(function(p2: number)
			if self._navId == navId then
				if p2 < v5 then
					return
				end

				task.spawn(function()
					if self._navId ~= navId then
						return
					end

					path:ComputeAsync(self._primary.Position, cframe.Position)

					if self._navId ~= navId then
						return
					end

					if path.Status == Enum.PathStatus.Success then
						waypoints = path:GetWaypoints()
						v5 = 2
						moveNext()
					else
						cleanup() -- inferred equivalent call
					end
				end)
			else
				cleanup() -- inferred equivalent call
			end
		end)
		local heartbeatConnection = nil

		if v3 then
			local position = nil
			local v6 = nil
			local _ = createVector(0, 0, 1)
			local total = 0
			local total2 = 0
			local v7 = 0
			local v8 = false
			local v9 = nil
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				position = self._primary.Position
				local v10 = position.X - cframe.X
				local v11 = position.Z - cframe.Z

				if math.sqrt(v10 * v10 + v11 * v11) < 6 then
					if not v8 then
						v8 = true
						self._primary.Anchored = true
						moveToFinishedConnection:Disconnect()
						blockedConnection:Disconnect()
						self:Animate("Jump")
					end

					total += dt

					if total < 0 then
						return
					end

					if not v6 then
						self._jumpFromPosition = position
						local v12 = cframe.Position + Vector3.new(0, self._catLandingOffset, 0)
						v6 = Bezier.new({
							position,
							Vector3.new(
								(position.X + cframe.X) / 2,
								math.max(position.Y, cframe.Y) + 3,
								(position.Z + cframe.Z) / 2
							),
							v12
						})
						local vector = Vector3.new(cframe.X - position.X, 0, cframe.Z - position.Z)
						local v13

						if vector.Magnitude > 0.001 then
							v13 = vector.Unit
						else
							v13 = Vector3.new(self._primary.CFrame.LookVector.X, 0, self._primary.CFrame.LookVector.Z).Unit
						end

						_ = v13
					end

					total2 += dt
					local v12 = math.clamp(total2 / 0.75, 0, 1)
					v7 = v12 * v12 * (3 - v12 * 2)
					local lookVector = cframe.LookVector
					local lerped = self._primary.CFrame.LookVector:Lerp(lookVector, v7)
					local deCasteljau = v6:DeCasteljau(v7)
					self._displayModel:PivotTo(CFrame.lookAlong(deCasteljau, lerped))

					if v12 >= 1 then
						heartbeatConnection:Disconnect()
						local v13 = cframe.Position + Vector3.new(0, self._catLandingOffset, 0)
						self._displayModel:PivotTo(CFrame.lookAlong(v13, cframe.LookVector))

						if v9 then
							v9:Destroy()
							v9 = nil
						end

						if callback then
							callback()
						end
					end
				end
			end)
			self._janitor:Add(heartbeatConnection)
		end

		local heartbeatConnection2 = nil
		local v6 = false

		if self._atStation then
			self._atStation = false

			if self._jumpFromPosition ~= nil then
				v6 = true
				self._primary.Anchored = true
				local position = self._primary.Position
				local _jumpFromPosition = self._jumpFromPosition
				local v7 = Bezier.new({
					position,
					Vector3.new(
						(position.X + _jumpFromPosition.X) / 2,
						math.max(position.Y, _jumpFromPosition.Y) + 3,
						(position.Z + _jumpFromPosition.Z) / 2
					),
					_jumpFromPosition
				})
				local total = 0
				local vector = Vector3.new(_jumpFromPosition.X - position.X, 0, _jumpFromPosition.Z - position.Z)
				local unit

				if vector.Magnitude > 0.001 then
					unit = vector.Unit
				else
					unit = self._primary.CFrame.LookVector
				end

				heartbeatConnection2 = RunService.Heartbeat:Connect(function(dt)
					total += dt
					local v8 = math.clamp(total / 0.75, 0, 1)
					local deCasteljau = v7:DeCasteljau(v8 * v8 * (3 - v8 * 2))
					self._displayModel:PivotTo(CFrame.lookAlong(deCasteljau, unit))

					if v8 >= 1 then
						heartbeatConnection2:Disconnect()
						self._displayModel:PivotTo(CFrame.lookAlong(_jumpFromPosition, unit))
						self._primary.Anchored = false
						self:Animate("Walk")
						moveNext()
					end
				end)
				self._janitor:Add(heartbeatConnection2)
			end
		end

		self._janitor:Add(moveToFinishedConnection)
		self._janitor:Add(blockedConnection)
		self:Animate("Walk")

		if not v6 then
			moveNext()
		end
	end
end

function class:MoveTo(cframe: CFrame)
	self.Status = "Walking"
	class._followPath(self, cframe, "WalkToPoint", nil)
end

function class:ToggleState(p)
	local anchored = p.Type == "Carried"
	self._prompt.Enabled = not (anchored or self.Model:GetAttribute("Cooldown"))

	local function toggle(displayModel)
		for _, part in displayModel:GetChildren() do
			if not part:IsA("BasePart") then
				continue
			end

			if string.match(part.Name, "RootPart") then
				part.Anchored = anchored
			elseif part.Name ~= "RootPart" then
				part.Transparency = anchored and 1 or 0
			end
		end
	end

	toggle(self._displayModel)
end

function class:ApplyDecision(data)
	self._janitor:Cleanup()
	self:ToggleState(data)
	local kind = data.Type

	if kind == "GoToStation" then
		local targetCFrame = data.TargetCFrame
		local action = data.Action
		self.Status = "Walking"
		class._followPath(self, targetCFrame, "GoToStation", function()
			self._atStation = true
			self:Animate(action)
		end)
	elseif kind == "WalkToPoint" then
		self:MoveTo(CFrame.new(data.Point))
	elseif kind == "ActHere" then
		self._primary.Anchored = true
		self:Animate(data.Action)
	elseif kind == "Dropped" then
		self:Animate(data.Action)
		self._displayModel:PivotTo(self.Model:GetPivot())
		task.delay(1, function()
			if not self.Model:GetAttribute("HeldBy") then
				self._prompt.Enabled = true
			end
		end)
	end
end

function class:Destroy()
	self._janitor:Destroy()
	self._displayModel:Destroy()
end

return { new = class.new, DEBUG_PATH = false }