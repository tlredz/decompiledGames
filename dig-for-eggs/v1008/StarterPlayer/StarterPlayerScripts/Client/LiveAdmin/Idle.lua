local IdlePose = require(script.Parent.IdlePose)
local Idle = {}
local v = {
	[Enum.HumanoidRigType.R15] = {
		{ Id = "rbxassetid://507766388", Chance = 9 },
		{ Id = "rbxassetid://507766666", Chance = 1 }
	},
	[Enum.HumanoidRigType.R6] = {
		{ Id = "rbxassetid://180435571", Chance = 9 },
		{ Id = "rbxassetid://180435792", Chance = 1 }
	}
}

local function roll(p)
	local total = 0

	for _, entry in p.Entries do
		total += entry.Chance
	end

	local v2 = math.random() * total

	for _, entry in p.Entries do
		v2 -= entry.Chance

		if v2 <= 0 then
			return entry
		end
	end

	return p.Entries[1]
end

local function switch(state, current)
	if state.Destroyed or current == state.Current then
		return
	end

	if state.Current then
		state.Current.Track:Stop(0.4)
	end

	state.Current = current
	current.Track:Play(0.4, state.Weight)
end

function Idle.play(instance)
	local humanoid = instance.Humanoid

	if not humanoid then
		return nil
	end

	local v2 = humanoid:FindFirstChildOfClass("Animator")

	if not v2 then
		v2 = Instance.new("Animator")
		v2.Parent = humanoid
	end

	local v3 = { Entries = {}, Weight = 1 }

	for k, v4 in v[humanoid.RigType] or v[Enum.HumanoidRigType.R15] do
		local animation = Instance.new("Animation")
		animation.Name = `LiveAdminIdle{k}`
		animation.AnimationId = v4.Id
		animation.Parent = instance.Avatar
		local success, result = pcall(v2.LoadAnimation, v2, animation)

		if success and result then
			result.Looped = true
			result.Priority = Enum.AnimationPriority.Idle
			local v5 = { Track = result, Animation = animation, Chance = v4.Chance }
			v5.Looped = result.DidLoop:Connect(function()
				if v3.Current == v5 then
					local v6 = v3
					local current = roll(v3)

					if not v6.Destroyed then
						if current == v6.Current then
							return
						end

						if v6.Current then
							v6.Current.Track:Stop(0.4)
						end

						v6.Current = current
						current.Track:Play(0.4, v6.Weight)
					end
				end
			end)
			table.insert(v3.Entries, v5)
		else
			animation:Destroy()
			warn(`Could not load the live admin idle animation: {result}`)
		end
	end

	if #v3.Entries == 0 then
		return nil
	end

	local entry = v3.Entries[1]

	if not v3.Destroyed and entry ~= v3.Current then
		if v3.Current then
			v3.Current.Track:Stop(0.4)
		end

		v3.Current = entry
		entry.Track:Play(0.4, v3.Weight)
	end

	v3.Pose = IdlePose.create(instance, function()
		return Idle.getWeight(v3)
	end)
	return v3
end

function Idle:setWeight(weight, p)
	if self and not self.Destroyed then
		self.Weight = weight
		self.Current.Track:AdjustWeight(weight, p)
	end
end

function Idle.getWeight(p)
	local total = 0

	for _, entry in p.Entries do
		if entry.Track.IsPlaying then
			total += entry.Track.WeightCurrent
		end
	end

	return (math.clamp(total, 0, 1))
end

function Idle.setMuted(p, p2)
	if p then
		IdlePose.setMuted(p.Pose, p2)
	end
end

function Idle:destroy()
	if not self or self.Destroyed then
		return
	end

	self.Destroyed = true
	IdlePose.destroy(self.Pose)

	for _, entry in self.Entries do
		entry.Looped:Disconnect()
		entry.Track:Stop(0)
		entry.Track:Destroy()
		entry.Animation:Destroy()
	end
end

return Idle