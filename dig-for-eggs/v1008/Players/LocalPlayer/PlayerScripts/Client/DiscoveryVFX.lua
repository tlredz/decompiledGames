local createVector = vector.create
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Pack = require(script.Pack)
local Tuning = require(script.Tuning)
local DiscoveryVFX = {}
local v = {}
local count = 0
local states = {}
local heartbeatConnection = nil
local folder = nil
local v2 = true
local total = 0
local v3 = 0
task.defer(function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local discoveryVFXPack = ReplicatedStorage:WaitForChild("DiscoveryVFXPack", 15)

	if discoveryVFXPack then
		pcall(function()
			local ContentProvider = game:GetService("ContentProvider")
			ContentProvider:PreloadAsync({ discoveryVFXPack })
		end)
	end
end)

local function rootPart(name) -- 2 equivalent calls inferred from this helper
	local part = Instance.new("Part")
	part.Name = name
	part.Transparency = 1
	part.Anchored = true
	part.CastShadow = false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	return part
end

local function unmount(p) -- 4 equivalent calls inferred from this helper
	if p.Root then
		p.Root:Destroy()
	end

	p.Root = nil
	p.Particles = nil
end

local function pose(data)
	local v4 = not data.Owner:IsA("Model") and 1 or data.Owner:GetScale() / data.Scale
	return data.Handle.CFrame * CFrame.new(data.Offset * v4), (math.max(0.08, data.Radius * v4))
end

local function mount(state)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "LocalDiscoveryVFX"
		folder.Parent = workspace
	end

	local cframe, v4 = pose(state)
	local root = rootPart("DiscoveryAura") -- inferred equivalent call
	local size = createVector(1, 1, 1) * v4 * 2.15
	local parent = folder
	root.CFrame = cframe
	root.Size = size
	root.Parent = parent
	state.Root = root
	state.Particles = Pack.new(root, state.Profile, v4, state.EndAt ~= nil)

	if state.Particles then
		state.Immediate = nil

		if not state.Revealed then
			state.Particles:Burst(state.Prime)
			state.Revealed = true

			if state.EndAt then
				state.EndAt = os.clock() + 1.7
			end
		end
	else
		unmount(state) -- inferred equivalent call
		state.RetryAt = os.clock() + 1
	end
end

local function allocate(now)
	local currentCamera = workspace.CurrentCamera
	local v4 = {}

	for _, state in v do
		state.Selected = false

		if not (currentCamera and state.Requested and state.Handle:IsDescendantOf(workspace)) then
			continue
		end

		local magnitude = (currentCamera.CFrame.Position - state.Handle.Position).Magnitude
		table.insert(v4, {
			State = state,
			Rank = Tuning.rank(magnitude, state.Profile.Tier, state.Root ~= nil) - (state.EndAt and 40 or 0)
		})
	end

	table.sort(v4, function(a, b)
		if a.Rank < b.Rank then
			return true
		elseif a.Rank == b.Rank then
			return a.State.Id < b.State.Id
		else
			return false
		end
	end)
	local mobileCount

	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		mobileCount = Tuning.MobileCount
	else
		mobileCount = Tuning.MaxCount
	end

	table.clear(states)

	for k, v5 in v4 do
		if mobileCount < k then
			break
		end

		v5.State.Selected = true
		table.insert(states, v5.State)
	end

	for _, v5 in v do
		if not v5.Selected then
			unmount(v5) -- inferred equivalent call
		end
	end

	v3 = now + 0.18
	v2 = false
end

function DiscoveryVFX.flushDiscoveries()
	v2 = true
end

local function start() -- 1 equivalent call inferred from this helper
	if heartbeatConnection then
		return
	end

	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt

		if total < 1 / 30 then
			return
		end

		total = 0
		local now = os.clock()

		if v2 or v3 <= now then
			allocate(now)
		end

		local lastTime = os.clock()
		local count2 = 0

		for _, v4 in states do
			if v4.Destroyed or not v4.Selected or v4.Root or not (count2 < 2) then
				continue
			end

			if not (os.clock() - lastTime < 0.0015 and (not v4.EndAt or now < v4.EndAt) and (not v4.RetryAt or v4.RetryAt <= now)) then
				continue
			end

			mount(v4)
			count2 += 1
		end

		for _, v4 in v do
			if v4.EndAt and v4.EndAt <= now then
				v4.Effect.destroy()
			elseif v4.Root then
				local cframe, v5 = pose(v4)
				local root = v4.Root
				local root2 = v4.Root
				local size = createVector(1, 1, 1) * v5 * 2.15
				root.CFrame = cframe
				root2.Size = size
				v4.Particles:Step(cframe, v5)
			end
		end
	end)
end

function DiscoveryVFX.attach(model, instance, profile, options)
	assert(model and instance and profile, "Discovery VFX needs an item, handle and style")
	local v4 = options or {}
	local offset = v4.Offset or createVector(0, 0, 0)
	local radius = v4.Radius
	local scale = not model:IsA("Model") and 1 or model:GetScale()

	if model:IsA("Model") then
		local boundingBox, v5 = model:GetBoundingBox()
		offset = v4.Offset or instance.CFrame:PointToObjectSpace(boundingBox.Position)
		radius = radius or Tuning.radius((math.max(v5.X, v5.Y, v5.Z)))
	elseif not radius then
		radius = 0.45

		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				radius = math.max(radius, (part.Position - instance.Position).Magnitude + part.Size.Magnitude * 0.35)
			end
		end
	end

	count += 1
	local v5 = {
		Id = count,
		Owner = model,
		Handle = instance,
		Profile = profile,
		Scale = scale,
		Radius = radius,
		Offset = offset,
		Selected = false,
		Requested = false,
		Revealed = v4.Reveal == false,
		Prime = v4.Prime,
		Born = os.clock()
	}
	local effect = {}
	v5.Effect = effect

	function effect.show(requested, p)
		if v5.Destroyed or v5.Requested == requested then
			return
		end

		v5.Requested = requested
		v2 = true
		v5.Immediate = requested and p

		if not requested then
			v5.Selected = false
			unmount(v5) -- inferred equivalent call
		end
	end

	function effect.destroy()
		if v5.Destroyed then
			return
		end

		v5.Destroyed = true
		v[v5.Id] = nil
		unmount(v5) -- inferred equivalent call

		if v5.Connection then
			v5.Connection:Disconnect()
		end

		if v5.EndAt then
			v5.Owner:Destroy()
		end

		v2 = true

		if next(v) == nil then
			table.clear(states)

			if heartbeatConnection then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end

			if folder then
				folder:Destroy()
				folder = nil
			end
		end
	end

	v5.Connection = instance.Destroying:Connect(effect.destroy)
	v[v5.Id] = v5
	v2 = true

	if v4.Lifetime then
		v5.EndAt = v5.Born + v4.Lifetime
	end

	start() -- inferred equivalent call
	return effect
end

function DiscoveryVFX.burst(p, cframe, value)
	local part = rootPart("DiscoveryBurstOrigin") -- inferred equivalent call
	local workspace = workspace
	part.Size = createVector(0.1, 0.1, 0.1)
	part.CFrame = cframe
	part.Parent = workspace
	local v4 = DiscoveryVFX.attach(part, part, p, {
		Radius = value or 1.7,
		Lifetime = 2
	})
	v4.show(true)
	return v4
end

return DiscoveryVFX