local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CounterPulse = require(script.Parent.UI.CounterPulse)
local View = require(script.View)
local Reward = require(script.Reward)
local Effects = require(script.Parent.Digging.Effects)
local Animations = require(script.Parent.Digging.Animations)
local TrainingMaterialConfig = require(ReplicatedStorage.Shared.TrainingMaterialConfig)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local AfkSigns = require(script.AfkSigns)
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
local Audio = require(script.Parent.Audio)
local FastForward = require(script.FastForward)
local CashFastForward = require(script.CashFastForward)
local CheckmarkContestConfig = require(ReplicatedStorage.Shared.CheckmarkContestConfig)
local AdminAbuseEligibility = require(ReplicatedStorage.Shared.AdminAbuseEligibility)
local PowerCounter = require(script.PowerCounter)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		localPlayer:GetAttributeChangedSignal("AfkTraining"):Connect(function()
			Audio.play(localPlayer:GetAttribute("AfkTraining") and "TrainingStart" or "TrainingStop")
		end)
		AfkSigns.start()
		task.spawn(FastForward.start)
		task.spawn(CashFastForward.start)
		local v = View.create(localPlayer:WaitForChild("PlayerGui"))

		for k, v2 in v do
			local v3 = nil
			local v4 = k
			local v5 = v2

			local function refresh()
				local attribute = localPlayer:GetAttribute(v4)

				if v4 == "DigPower" then
					attribute = PowerCounter.value(localPlayer)
				end

				if v4 == CheckmarkContestConfig.CurrencyAttribute then
					local v6 = v5
					local allowed = AdminAbuseEligibility.allowed(localPlayer)

					if allowed then
						if localPlayer:GetAttribute(CheckmarkContestConfig.RoundAttribute) == nil then
							allowed = false
						else
							allowed = typeof(attribute) == "number"
						end
					end

					v6.Visible = allowed

					if not v5.Visible then
						v3 = nil
						return
					end
				end

				if typeof(attribute) ~= "number" then
					return
				end

				v5.Value.Text = (v4 == "Cash" and "$" or "") .. FormatNumber(attribute)

				if v3 and v3 < attribute then
					CounterPulse.play(v5)
				end

				v3 = attribute
			end

			localPlayer:GetAttributeChangedSignal(k):Connect(refresh)

			if k == "DigPower" then
				PowerCounter.bind(localPlayer, refresh)
			end

			if k == CheckmarkContestConfig.CurrencyAttribute then
				for _, v6 in { CheckmarkContestConfig.RoundAttribute, "TutorialStage", "DataResetting" } do
					localPlayer:GetAttributeChangedSignal(v6):Connect(refresh)
				end
			end

			refresh()
		end

		local folder = Instance.new("Folder")
		folder.Name = "TrainingEffects"
		folder.Parent = workspace
		ReplicatedStorage:WaitForChild("TrainingEffect").OnClientEvent:Connect(function(p, player, p2, p3, p4)
			local character = player.Character
			local digEquipment = character and character:FindFirstChild("DigEquipment")
			local shovel = digEquipment and digEquipment:FindFirstChild("Shovel")

			if p == "Swing" then
				if player == localPlayer and shovel then
					Animations.swing(shovel, p4 or ProgressionConfig.TrainingInterval)
				end

				if player == localPlayer then
					Audio.play("Swing", { Volume = 0.65 })
				end
			elseif p == "Impact" then
				local layer = TrainingMaterialConfig.layer(player:GetAttribute("TrainingLevel"))
				Audio.impact(p2, false, nil, layer.Name, player)
				Effects.burst(folder, p2, createVector(0, 1, 0), layer.Color)

				if player == localPlayer then
					Reward.play(localPlayer, p3)
				end
			end
		end)
	end
}