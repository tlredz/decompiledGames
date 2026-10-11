local Giant = require(script.Parent.Parent.LiveAdmin.Giant)
local Effects = require(script.Parent.Parent.LiveAdmin.Effects)
local SmashConfig = require(script.Parent.SmashConfig)
return {
	play = function(p, p2, p3)
		task.spawn(function()
			local serverTimeNow = workspace:GetServerTimeNow()
			local v = p3 + SmashConfig.MiningSwingImpactSeconds

			if serverTimeNow < v then
				task.wait((math.max(0, p3 - serverTimeNow)))

				if p.Destroyed or v <= workspace:GetServerTimeNow() then
					return
				end

				Giant.swingHammer(p2, {
					Elapsed = math.max(0, workspace:GetServerTimeNow() - p3)
				})
				task.wait((math.max(0, v - workspace:GetServerTimeNow())))

				if p.Destroyed or workspace:GetServerTimeNow() - v >= 0.5 then
					return
				end

				Effects.flash(0.55, Color3.fromRGB(255, 224, 150), 0.7)
				Effects.playSound(
					SmashConfig.HammerHitSoundId,
					SmashConfig.HammerHitSoundVolume,
					SmashConfig.HammerHitSoundPlaybackSpeed
				)
				Effects.playSound(
					SmashConfig.ImpactSoundId,
					SmashConfig.ImpactSoundVolume,
					SmashConfig.ImpactSoundPlaybackSpeed
				)
				Effects.shake(3, 0.85)
			end
		end)
	end
}