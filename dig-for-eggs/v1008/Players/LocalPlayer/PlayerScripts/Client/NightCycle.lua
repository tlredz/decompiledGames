local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NightCycleRules = require(ReplicatedStorage.Shared.NightCycleRules)
local Effects = require(script.Parent.LiveAdmin.Effects)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local v = {
			ClockTime = Lighting.ClockTime,
			Brightness = Lighting.Brightness,
			Ambient = Lighting.Ambient,
			OutdoorAmbient = Lighting.OutdoorAmbient
		}
		local v2 = {
			ClockTime = 0,
			Brightness = 1.25,
			Ambient = Color3.fromRGB(79, 86, 121),
			OutdoorAmbient = Color3.fromRGB(97, 107, 153)
		}
		local v3 = nil
		local v4 = nil

		local function update()
			if Effects.ownsSky() then
				if v4 then
					v4:Cancel()
					v4 = nil
				end

				v3 = nil
			else
				local night = NightCycleRules.isNight(
					workspace:GetServerTimeNow(),
					ReplicatedStorage:GetAttribute(NightCycleRules.OffsetAttribute)
				)

				if night == v3 then
					return
				end

				v3 = night

				if v4 then
					v4:Cancel()
				end

				local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
				local v5

				if night then
					v5 = v2
				else
					v5 = v
				end

				v4 = TweenService:Create(Lighting, tweenInfo, v5)
				v4:Play()
			end
		end

		update()
		RunService.Heartbeat:Connect(update)
	end
}