local Giant = require(script.Parent.Giant)
local FrenzyFlightClock = require(script.Parent.FrenzyFlightClock)
local FrenzyWings = require(script.Parent.FrenzyWings)
local FrenzyFlight = {}

local function viable(data)
	return data and not (data.Destroyed or data.Sinking) and data.AvatarRecord.Avatar.Parent ~= nil
end

local function hideHammer(avatarRecord)
	local result = {}

	if not avatarRecord.Hammer then
		return result
	end

	for _, descendant in avatarRecord.Hammer:GetDescendants() do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			result[descendant] = descendant.Transparency
			descendant.Transparency = 1
		elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") or descendant:IsA("Beam") then
			result[descendant] = descendant.Enabled
			descendant.Enabled = false
		end
	end

	return result
end

local function restoreHammer(hiddenHammer)
	for k, item in hiddenHammer do
		if not k.Parent then
			continue
		end

		if type(item) == "boolean" then
			k.Enabled = item
		else
			k.Transparency = item
		end
	end
end

function FrenzyFlight:setEmptyHanded(emptyHanded)
	if not self or self.Destroyed or self.EmptyHanded == emptyHanded then
		return
	end

	local giant = self.Giant

	if emptyHanded then
		if
			not giant
			or giant.Destroyed
			or giant.Sinking
			or giant.AvatarRecord.Avatar.Parent == nil
			or giant.HoverCleanup ~= self.Cleanup
		then
			return
		end

		Giant.restHammer(giant)
		self.HiddenHammer = hideHammer(giant.AvatarRecord)
	else
		restoreHammer(self.HiddenHammer)
		self.HiddenHammer = {}
	end

	self.EmptyHanded = emptyHanded
end

function FrenzyFlight:create(impactAt, boostEndTime, p)
	local serverTimeNow = workspace:GetServerTimeNow()

	if
		not self
		or self.Destroyed
		or self.Sinking
		or self.AvatarRecord.Avatar.Parent == nil
		or not FrenzyFlightClock.sample(impactAt, boostEndTime, serverTimeNow).Active
	then
		return nil
	end

	if self.HoverCleanup then
		self.HoverCleanup()
	end

	local v = {
		Giant = self,
		ImpactAt = impactAt,
		BoostEndTime = boostEndTime,
		Wings = FrenzyWings.create(self.AvatarRecord),
		EmptyHanded = false,
		HiddenHammer = {}
	}

	function v.Cleanup()
		FrenzyFlight.destroy(v)
	end

	self.HoverCleanup = v.Cleanup
	FrenzyFlight.setEmptyHanded(v, p ~= false)
	FrenzyFlight.step(v, serverTimeNow)
	return v
end

function FrenzyFlight.step(data, p)
	if not data or data.Destroyed then
		return false
	end

	local giant = data.Giant

	if
		not giant
		or giant.Destroyed
		or giant.Sinking
		or giant.AvatarRecord.Avatar.Parent == nil
		or giant.HoverCleanup ~= data.Cleanup
	then
		FrenzyFlight.destroy(data)
		return false
	end

	local sample = FrenzyFlightClock.sample(data.ImpactAt, data.BoostEndTime, p)

	if not sample.Active then
		FrenzyFlight.destroy(data)
		return false
	end

	giant.HoverHeight = sample.Hover
	FrenzyWings.step(data.Wings, sample)
	return true
end

function FrenzyFlight:destroy()
	if not self or self.Destroyed then
		return
	end

	FrenzyFlight.setEmptyHanded(self, false)
	self.Destroyed = true
	FrenzyWings.destroy(self.Wings)
	local giant = self.Giant

	if giant.HoverCleanup == self.Cleanup then
		giant.HoverCleanup = nil
		giant.HoverHeight = 0
	end
end

return FrenzyFlight