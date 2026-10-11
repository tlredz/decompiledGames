local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local ClientComm = require(ReplicatedStorage.Client.Modules.ClientComm)
require(ReplicatedStorage.Content.Types)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local InterfaceController = require(ReplicatedStorage.Client.Controllers.InterfaceController)
require(ReplicatedStorage.Client.Modules.WateringCan)
local specialRoundTimer = PlayerGui:WaitForChild("HUD"):WaitForChild("SpecialRoundTimer")
local Hydrate = Fusion.Hydrate
local Computed = Fusion.Computed
local value = Fusion.Value
local property = ClientComm:GetProperty("NextRoundModifier")
local v = {
	GardenOfEden = "rbxassetid://121017508637052",
	Mermaids = "rbxassetid://134524129562317",
	DefyingGravity = "rbxassetid://89372762944622",
	BubbleGalore = "rbxassetid://83144547051309"
}
local v2 = {
	GardenOfEden = { font = Enum.Font.SpecialElite, strokeColor = Color3.fromRGB(95, 179, 44) },
	Mermaids = { font = Enum.Font.FredokaOne, strokeColor = Color3.fromRGB(33, 215, 228) },
	BubbleGalore = {
		font = Enum.Font.FredokaOne,
		strokeColor = Color3.fromRGB(252, 159, 229),
		position = UDim2.fromScale(0.5, 0.526),
		size = UDim2.fromScale(0.5, 0.291)
	},
	DefyingGravity = {
		font = Enum.Font.FredokaOne,
		strokeColor = Color3.fromRGB(33, 215, 228),
		position = UDim2.fromScale(0.5, 0.515),
		size = UDim2.fromScale(0.5, 0.275)
	}
}
local RoundController = { Name = "RoundController" }

function RoundController:Init()
	self:_BootRoundModifierCountdown()
end

function RoundController:_BootRoundModifierCountdown()
	local v3 = value(property:Get())
	property:Observe(function(p)
		if not p then
			v3:set(nil)
			return
		end

		v3:set(p)
		specialRoundTimer.Visible = true
	end)
	Hydrate(specialRoundTimer)({
		Visible = Computed(function()
			return v3:get() ~= nil
		end)
	})
	Hydrate(specialRoundTimer.CountdownText)({
		Text = Computed(function()
			local v4 = v3:get()

			if not v4 then
				return ""
			end

			local v5 = math.max(0, v4.NextTimestamp - InterfaceController.CurrentTimestamp:get())

			if v5 <= 0 then
				return "NEXT ROUND!"
			end

			return string.format("%02d:%02d:%02d", math.floor(v5 / 3600), math.floor(v5 / 60) % 60, v5 % 60)
		end),
		Font = Computed(function()
			local v4 = v3:get()

			if v4 then
				return v2[v4.Name].font or Enum.Font.FredokaOne
			end

			return Enum.Font.FredokaOne
		end),
		Position = Computed(function()
			local v4 = v3:get()

			if v4 then
				return v2[v4.Name].position or UDim2.fromScale(0.5, 0.503)
			end

			return UDim2.fromScale(0.506, 0.503)
		end),
		Size = Computed(function()
			local v4 = v3:get()

			if v4 then
				return v2[v4.Name].size or UDim2.fromScale(0.63, 0.272)
			end

			return UDim2.fromScale(0.63, 0.272)
		end)
	})
	Hydrate(specialRoundTimer.CountdownText.UIStroke)({
		Color = Computed(function()
			local v4 = v3:get()

			if v4 then
				return v2[v4.Name].strokeColor or Color3.fromRGB(0, 0, 0)
			end

			return Color3.fromRGB(0, 0, 0)
		end)
	})
	Hydrate(specialRoundTimer.Title)({
		Font = Computed(function()
			local v4 = v3:get()

			if v4 then
				return v2[v4.Name].font or Enum.Font.FredokaOne
			end

			return Enum.Font.FredokaOne
		end)
	})
	Hydrate(specialRoundTimer.Title.UIStroke)({
		Color = Computed(function()
			local v4 = v3:get()

			if v4 then
				return v2[v4.Name].strokeColor or Color3.fromRGB(0, 0, 0)
			end

			return Color3.fromRGB(0, 0, 0)
		end)
	})
	Hydrate(specialRoundTimer.Background)({
		Image = Computed(function()
			local v4 = v3:get()

			if v4 then
				return v[v4.Name] or ""
			end

			return ""
		end)
	})
end

return RoundController