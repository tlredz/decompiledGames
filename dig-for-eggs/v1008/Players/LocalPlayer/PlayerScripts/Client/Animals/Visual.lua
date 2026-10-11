local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local AnimalCatalog = require(ReplicatedStorage.Shared.AnimalCatalog)
local AnimalVariants = require(ReplicatedStorage.Shared.AnimalVariants)
local Animations = require(script.Parent.Animations)
local Motion = require(script.Parent.Motion)
local Footsteps = require(script.Parent.Footsteps)
local Nameplate = require(script.Parent.Nameplate)
local AdminRateClock = require(ReplicatedStorage.Shared.AdminRateClock)
local AdminAbuseEligibility = require(ReplicatedStorage.Shared.AdminAbuseEligibility)
local RateBoostVisuals = require(script.Parent.RateBoostVisuals)

local function setVisible(state, p) -- 1 equivalent call inferred from this helper
	if state.visible == p then
		return
	end

	state.visible = p
	state.nameplate.Enabled = p

	for _, part in state.parts do
		part.LocalTransparencyModifier = p and 0 or 1
	end
end

local Visual = {}

function Visual.create(folder, parent, callback)
	if not (callback() and (folder:IsA("Folder") and folder.Parent)) then
		return nil
	end

	local species = folder:GetAttribute("Species")
	local v = species and AnimalCatalog[species]

	if not v then
		return nil
	end

	local v2 = AnimalVariants.read(folder:GetAttribute("Variant"))

	if not v2 then
		return nil
	end

	local v3 = {
		DisplayName = AnimalVariants.displayName(v.DisplayName, v2),
		Rarity = v.Rarity,
		IncomePerSecond = folder:GetAttribute("IncomePerSecond") or AnimalVariants.income(v.IncomePerSecond, v2)
	}
	local folder2 = ReplicatedStorage:WaitForChild("AnimalTemplates"):WaitForChild(
		AnimalVariants.templateKey(species, v2),
		5
	)

	if not folder2 then
		return nil
	end

	local v4 = os.clock() + 5

	while not folder2.PrimaryPart or #folder2:GetDescendants() < (folder2:GetAttribute("DescendantCount") or 1e999) do
		if v4 <= os.clock() or not callback() then
			return nil
		else
			task.wait()
		end
	end

	if not (callback() and folder.Parent) then
		return nil
	end

	local home = folder:GetAttribute("Home")
	local plotFrame = folder:GetAttribute("PlotFrame")
	local revealUntil = folder:GetAttribute("RevealUntil")
	local ownerUserId = folder:GetAttribute("OwnerUserId")

	if
		not home
		or not plotFrame
		or not revealUntil
		or type(ownerUserId) ~= "number"
		or not (folder:GetAttribute("Outer") and folder:GetAttribute("Inner") and folder:GetAttribute("Seed"))
	then
		return nil
	end

	local clone = folder2:Clone()
	clone.Name = v3.DisplayName
	clone:SetAttribute("Variant", v2)
	clone:SetAttribute("OwnerUserId", ownerUserId)
	clone:SetAttribute("RevealUntil", revealUntil)
	clone:SetAttribute("Stored", folder:GetAttribute("Stored") == true)
	clone:SetAttribute("Rarity", v.Rarity)
	clone:SetAttribute("IncomePerSecond", v3.IncomePerSecond)
	local lastPivot = plotFrame * CFrame.new(home)
	clone:PivotTo(lastPivot)
	local parts = {}

	for _, part in clone:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		part.LocalTransparencyModifier = 1
		table.insert(parts, part)
	end

	clone.Parent = parent
	local v5 = {
		model = clone,
		parts = parts,
		frame = plotFrame,
		offset = home.Y,
		lastPivot = lastPivot,
		owner = Players:GetPlayerByUserId(ownerUserId),
		rateBoost = RateBoostVisuals.new(clone, parts),
		incomeMultiplier = 1,
		footsteps = Footsteps.new(clone),
		nameplate = Nameplate.create(clone, v3),
		revealUntil = revealUntil,
		visible = false,
		motion = Motion.new(
			home,
			folder:GetAttribute("Outer"),
			folder:GetAttribute("Inner"),
			folder:GetAttribute("Seed"),
			math.max(workspace:GetServerTimeNow(), revealUntil),
			folder:GetAttribute("Front")
		)
	}
	v5.boundsConnection = folder:GetAttributeChangedSignal("Outer"):Connect(function()
		Motion.setBounds(v5.motion, folder:GetAttribute("Outer"), workspace:GetServerTimeNow())
	end)

	local function refreshIncome() -- 1 equivalent call inferred from this helper
		local incomePerSecond = folder:GetAttribute("IncomePerSecond") or v3.IncomePerSecond
		clone:SetAttribute("IncomePerSecond", incomePerSecond)
		Nameplate.updateIncome(v5.nameplate, clone, incomePerSecond, v5.incomeMultiplier)
	end

	v5.incomeConnection = folder:GetAttributeChangedSignal("IncomePerSecond"):Connect(refreshIncome)
	refreshIncome() -- inferred equivalent call
	v5.species = species
	return v5
end

function Visual:animate()
	if self.destroyed then
		return
	end

	local loaded = Animations.load(self.model, self.species)

	if self.destroyed then
		loaded.destroy()
		return
	end

	self.animations = loaded
	loaded.play(self.motion.walking)
end

function Visual:hide()
	if self.visible == false then
		return
	end

	self.visible = false
	self.nameplate.Enabled = false

	for _, part in self.parts do
		part.LocalTransparencyModifier = 1
	end
end

function Visual:destroy()
	if self.destroyed then
		return
	end

	self.destroyed = true
	self.visible = false

	if self.animations then
		self.animations.destroy()
	end

	self.boundsConnection:Disconnect()
	self.incomeConnection:Disconnect()

	if self.incomePopup then
		self.incomePopup.destroy()
	end

	self.rateBoost.destroy()
	self.model:Destroy()
end

function Visual.update(instance, state, p)
	local owner = state.owner

	if not owner then
		owner = Players:GetPlayerByUserId(instance:GetAttribute("OwnerUserId"))
		state.owner = owner
	end

	local incomeMultiplier = not (owner and AdminAbuseEligibility.allowed(Players.LocalPlayer)) and 1
		or AdminRateClock.multiplier(
			p,
			owner:GetAttribute("IncomeAbuseStartsAt"),
			owner:GetAttribute("IncomeAbuseUntil")
		)

	if state.incomeMultiplier ~= incomeMultiplier then
		state.incomeMultiplier = incomeMultiplier
		Nameplate.updateIncome(
			state.nameplate,
			state.model,
			state.model:GetAttribute("IncomePerSecond"),
			incomeMultiplier
		)
	end

	local v = not instance:GetAttribute("Stored")

	if v then
		if state.revealUntil <= p then
			v = not state.revealing
		else
			v = false
		end
	end

	state.rateBoost.update(v and incomeMultiplier > 1, p)
	local sample, v2, v3, v4 = Motion.sample(state.motion, p)
	local lastPivot = state.frame * CFrame.new(sample, state.offset, v2) * CFrame.Angles(0, v3, 0)

	if lastPivot ~= state.lastPivot then
		state.model:PivotTo(lastPivot)
		state.lastPivot = lastPivot
	end

	if state.animations then
		state.animations.play(v4)
	end

	setVisible(state, v) -- inferred equivalent call
	Footsteps.update(
		state.footsteps,
		state.model,
		v4 and state.visible,
		p,
		state.animations and state.animations.stepInterval()
	)
end

return Visual