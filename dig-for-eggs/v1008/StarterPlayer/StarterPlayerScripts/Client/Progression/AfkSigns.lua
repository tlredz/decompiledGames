local createVector = vector.create
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
local UI = require(script.Parent.Parent:WaitForChild("UI"))
local Owner = require(script.Parent.Parent.TrainingUpgrades.Owner)
local BedVisuals = require(script.Parent.BedVisuals)
local BedChargeAura = require(script.Parent.BedChargeAura)
local RunService = game:GetService("RunService")
local AdminRateClock = require(ReplicatedStorage.Shared.AdminRateClock)
local AdminAbuseEligibility = require(ReplicatedStorage.Shared.AdminAbuseEligibility)
local LocalPlayer = Players.LocalPlayer
local v = {}

local function gainText(instance) -- 1 equivalent call inferred from this helper
	return `+{FormatNumber(instance:GetAttribute("DigPowerPerSwing") or ProgressionConfig.BaseTrainingGain)}`
end

local function create(part, playerGui)
	if v[part] or not part:IsA("BasePart") then
		return
	end

	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "AfkSign"
	billboardGui.Adornee = part
	billboardGui.AlwaysOnTop = false
	billboardGui.LightInfluence = 0
	billboardGui.MaxDistance = 90
	billboardGui.ResetOnSpawn = false
	billboardGui.Size = UDim2.fromScale(5, 3)
	billboardGui.StudsOffsetWorldSpace = createVector(0, 5.7, 0)
	billboardGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	billboardGui.Parent = playerGui
	local frame = Instance.new("Frame")
	frame.Name = "Gain"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 2 / 3)
	frame.Parent = billboardGui
	local label = UI.Panel.label({
		Parent = frame,
		Name = "Amount",
		Tone = "Gold",
		Text = "",
		Position = UDim2.fromScale(0.02, 0.1),
		Size = UDim2.fromScale(0.56, 0.8),
		TextXAlignment = Enum.TextXAlignment.Right,
		StrokeThickness = 0.08
	})
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "DigPowerIcon"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = ProgressionConfig.PowerIcon
	imageLabel.Position = UDim2.fromScale(0.62, 0.06)
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.Size = UDim2.fromScale(0.34, 0.88)
	imageLabel.Parent = frame
	local label2 = UI.Panel.label({
		Parent = billboardGui,
		Name = "DigFasterHint",
		Tone = "Gold",
		Text = "DIG FASTER",
		Position = UDim2.fromScale(0.02, 0.72),
		Size = UDim2.fromScale(0.96, 0.24),
		StrokeThickness = 0.08
	})
	local appearance = BedVisuals.create(part)
	v[part] = {
		Gui = billboardGui,
		Cleanup = Owner.watch(part, function(instance)
			appearance.refresh(instance)
			billboardGui.Enabled = instance ~= nil
			label.Text = not instance and "" or gainText(instance) -- inferred equivalent call
		end),
		Appearance = appearance,
		Hint = label2,
		Aura = BedChargeAura.create(part)
	}
end

local function remove(p)
	local v2 = v[p]

	if v2 then
		v[p] = nil
		v2.Cleanup()
		v2.Appearance.destroy()
		BedChargeAura.destroy(v2.Aura)
		v2.Gui:Destroy()
	end
end

return {
	start = function()
		local playerGui = LocalPlayer:WaitForChild("PlayerGui")
		local afkSignTag = ProgressionConfig.AfkSignTag
		CollectionService:GetInstanceAddedSignal(afkSignTag):Connect(function(adornee)
			create(adornee, playerGui)
		end)
		CollectionService:GetInstanceRemovedSignal(afkSignTag):Connect(remove)

		for _, v2 in CollectionService:GetTagged(afkSignTag) do
			create(v2, playerGui)
		end

		local v2 = 0
		RunService.Heartbeat:Connect(function(dt)
			v2 += dt

			if v2 < 0.2 then
				return
			end

			v2 %= 0.2
			local serverTimeNow = workspace:GetServerTimeNow()

			for k, v3 in v do
				local v4 = Owner.get(k)
				local trainingAbuseUntil = v4 and v4:GetAttribute("TrainingAbuseUntil")
				local v5 = not (v4 and AdminAbuseEligibility.allowed(LocalPlayer)) and 1
					or AdminRateClock.multiplier(
						serverTimeNow,
						v4:GetAttribute("TrainingAbuseStartsAt"),
						trainingAbuseUntil
					)
				local v6 = math.max(0, (math.ceil((trainingAbuseUntil or 0) - serverTimeNow)))
				v3.Hint.Text = not (v5 > 1) and "DIG FASTER"
					or string.format("5× RATE · %d:%02d", math.floor(v6 / 60), v6 % 60)
				BedChargeAura.update(v3.Aura, v5 > 1)
			end
		end)
	end
}