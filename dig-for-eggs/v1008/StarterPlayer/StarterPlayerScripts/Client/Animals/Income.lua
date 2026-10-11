local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local AnimalIncomeConfig = require(ReplicatedStorage.Shared.AnimalIncomeConfig)
local AdminAbuseEligibility = require(ReplicatedStorage.Shared.AdminAbuseEligibility)
local AdminRateClock = require(ReplicatedStorage.Shared.AdminRateClock)
local IncomePopup = require(script.Parent.IncomePopup)
local Audio = require(script.Parent.Parent.Audio)
return {
	start = function(callback)
		ReplicatedStorage:WaitForChild("AnimalIncomePulse").OnClientEvent:Connect(function(items)
			local currentCamera = workspace.CurrentCamera

			if not currentCamera then
				return
			end

			local flag = false

			for _, item in items do
				local v = callback(item[1])

				if not (v and v.visible and v.model.Parent) then
					continue
				end

				local serverTimeNow = workspace:GetServerTimeNow()
				local owner = v.owner

				if
					not AdminAbuseEligibility.allowed(LocalPlayer)
					and owner
					and AdminRateClock.multiplier(
						serverTimeNow,
						owner:GetAttribute("IncomeAbuseStartsAt"),
						owner:GetAttribute("IncomeAbuseUntil")
					) > 1
				then
					if serverTimeNow - (v.lastTutorialPulse or -1e999) < AnimalIncomeConfig.Interval then
						continue
					else
						v.lastTutorialPulse = serverTimeNow
					end
				end

				if v.rateBoost then
					v.rateBoost.pulse(workspace:GetServerTimeNow())
				end

				local position = v.model.PrimaryPart.Position

				if (currentCamera.CFrame.Position - position).Magnitude > AnimalIncomeConfig.PopupDistance then
					continue
				end

				local worldToViewportPoint, v2 = currentCamera:WorldToViewportPoint(position)

				if not v2 or worldToViewportPoint.Z <= 0 then
					continue
				end

				v.incomePopup = v.incomePopup or IncomePopup.create(v.model, v.nameplate)
				v.incomePopup.play(item[2], not AdminAbuseEligibility.allowed(LocalPlayer) and 1 or v.incomeMultiplier)

				if item[2] > 0 then
					flag = true
				end
			end

			if flag then
				Audio.play("Income")
			end
		end)
	end
}