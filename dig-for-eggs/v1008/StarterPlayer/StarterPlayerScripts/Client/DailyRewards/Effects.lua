local Audio = require(script.Parent.Parent.Audio)
local RewardPopup = require(script.Parent.Parent.UI.RewardPopup)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
local Presentation = require(script.Parent.Presentation)
return {
	play = function(p, p2)
		Audio.play("Unlock")
		local play = RewardPopup.play
		local v = {
			Name = p2.Kind,
			Icon = Presentation.art(p2),
			Outline = Presentation.outline(p2),
			Text = 0
		}
		local text

		if p2.Kind == "Cash" then
			text = "+$" .. FormatNumber(p2.Amount)
		elseif p2.Kind == "DigPower" then
			text = "+" .. FormatNumber(p2.Amount)
		else
			text = Presentation.title(p2)
		end

		v.Text = text
		play(p, { v }, { Name = "DailyRewardPopup" })
	end
}