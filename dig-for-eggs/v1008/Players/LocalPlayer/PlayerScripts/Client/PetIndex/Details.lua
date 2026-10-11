local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local UI = require(script.Parent.Parent.UI)
local AnimalCatalog = require(Shared.AnimalCatalog)
local BoothUpgradeConfig = require(Shared.BoothUpgradeConfig)
local PetIndexRules = require(Shared.PetIndexRules)
local ProgressionConfig = require(Shared.ProgressionConfig)
local FormatNumber = require(Shared.FormatNumber)
local Style = require(script.Parent.Style)
local AnimalPortrait = require(script.Parent.Parent.UI.AnimalPortrait)

local function reward(content, name, image, p)
	local panel = Style.panel({
		Parent = content,
		Name = name,
		Position = UDim2.fromScale(p, 0.41),
		Size = UDim2.fromScale(0.28, 0.43),
		ZIndex = 18
	}, "Dark")
	local imageLabel = Instance.new("ImageLabel")
	local fit = Enum.ScaleType.Fit
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = image
	imageLabel.ScaleType = fit
	local udim = UDim2.fromScale(0.04, 0)
	local udim2 = UDim2.fromScale(0.92, 0.78)
	local content2 = panel.Content
	imageLabel.Position = udim
	imageLabel.Size = udim2
	imageLabel.ZIndex = 22
	imageLabel.Parent = content2
	return Style.label({
		Parent = panel.Content,
		Position = UDim2.fromScale(0.01, 0.71),
		Size = UDim2.fromScale(0.98, 0.27),
		ZIndex = 24
	})
end

local Details = {}

function Details.create(parent, onActivated)
	local panel = Style.panel({
		Parent = parent,
		Name = "SelectedPet",
		Position = UDim2.fromScale(0.849, 0.312),
		Size = UDim2.fromScale(0.282, 0.604),
		ZIndex = 13
	}, "Hero", false)
	panel.Outline.Color = Color3.fromRGB(83, 83, 87)
	local content = panel.Content
	local frame = Style.frame(content, "SelectedAnimal", 0.045, 0.018, 0.91, 0.57, 20)
	local label = Style.label({
		Parent = content,
		Position = UDim2.fromScale(0.02, 0.575),
		Size = UDim2.fromScale(0.96, 0.13),
		ZIndex = 24
	})
	local label2 = Style.label({
		Parent = content,
		Position = UDim2.fromScale(0.03, 0.735),
		Size = UDim2.fromScale(0.94, 0.105),
		ZIndex = 24
	})
	local label3 = Style.label({
		Parent = content,
		Position = UDim2.fromScale(0.03, 0.86),
		Size = UDim2.fromScale(0.94, 0.105),
		TextColor = Color3.fromRGB(106, 255, 100),
		ZIndex = 24
	})
	local panel2 = Style.panel({
		Parent = parent,
		Name = "DiscoveryReward",
		Position = UDim2.fromScale(0.849, 0.811),
		Size = UDim2.fromScale(0.282, 0.354),
		ZIndex = 13
	}, "Reward", false)
	panel2.Outline.Color = Color3.fromRGB(26, 146, 51)
	Style.label({
		Parent = panel2.Content,
		Text = "Rewards:",
		Position = UDim2.fromScale(0.035, 0.025),
		Size = UDim2.fromScale(0.9, 0.12),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 22
	})
	local cash = reward(panel2.Content, "Cash", ProgressionConfig.CashIcon, 0.345)
	local power = reward(panel2.Content, "DigPower", ProgressionConfig.PowerIcon, 0.655)
	local button = UI.Button.new({
		Parent = panel2.Content,
		Text = "LOCKED",
		Tone = "Green",
		Position = UDim2.fromScale(0.5, 0.817),
		Size = UDim2.fromScale(0.83, 0.29),
		UseAspectRatio = false,
		ZIndex = 24,
		GamepadKeyCode = Enum.KeyCode.ButtonX,
		OnActivated = onActivated
	})
	Style.button(button, "Green")
	return {
		Panel = panel,
		Picture = frame,
		Name = label,
		Rarity = label2,
		Income = label3,
		Cash = cash,
		Power = power,
		Claim = button
	}
end

function Details:refresh(species, p, p2)
	local v = AnimalCatalog[species]
	local rewardFor = PetIndexRules.rewardFor(p, species, AnimalCatalog)
	local unlocked = p.Unlocked and p.Unlocked[species] == true
	local v2 = p.Claimed and p.Claimed[species] == true

	if self.Species ~= species or self.Unlocked ~= unlocked then
		self.Species = species
		self.Unlocked = unlocked
		self.Picture:ClearAllChildren()
		AnimalPortrait.mount(self.Picture, species, unlocked)
	end

	self.Name.Text = not unlocked and "???" or v.DisplayName
	self.Rarity.Text = v.Rarity
	self.Income.Text = not unlocked and "Hatch to discover!"
		or "$" .. FormatNumber(BoothUpgradeConfig.income(v.IncomePerSecond, 0)) .. "/s"
	local cash = self.Cash
	local power = self.Power
	local text = "$" .. FormatNumber(rewardFor.Cash)
	local text2 = "+" .. FormatNumber(rewardFor.DigPower)
	cash.Text = text
	power.Text = text2
	self.Claim:SetText(v2 and "CLAIMED!" or unlocked and "CLAIM" or "LOCKED")
	self.Claim:SetTone(v2 and "Neutral" or "Green")
	Style.button(self.Claim, v2 and "Neutral" or "Green")
	self.Claim:SetEnabled(unlocked and not v2 and not p2)
end

return Details