local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local DailyRewardsConfig = require(Shared.DailyRewardsConfig)
local ProgressionConfig = require(Shared.ProgressionConfig)
local EggCatalog = require(Shared.EggCatalog)
local Presentation = {}
local v = { Uncommon = "Green", Rare = "Blue", Epic = "Purple" }
local v2 = {
	[1] = "SMALL CASH",
	[3] = "BIG DIG POWER",
	[4] = "HUGE CASH",
	[5] = "HUGE DIG POWER",
	[6] = "INSANE CASH"
}

function Presentation.art(p)
	if p.Kind == "Egg" then
		return DailyRewardsConfig.EggImages[p.EggType] or ""
	end

	if p.Kind == "Cash" then
		return ProgressionConfig.CashIcon
	end

	return ProgressionConfig.PowerIcon
end

function Presentation.outline(p)
	if p.Kind == "Egg" then
		return DailyRewardsConfig.EggOutlines[p.EggType]
	end

	return nil
end

function Presentation.title(data, p)
	if data.Kind == "Egg" then
		local kind = EggCatalog.Types[data.EggType]
		local v3

		if kind then
			v3 = kind.Name
		else
			v3 = data.EggType .. " Egg"
		end

		return string.upper(v3)
	else
		local v3 = v2[p or data.Day]

		if v3 then
			return v3
		end

		if data.Kind == "Cash" then
			return "CASH"
		end

		return "DIG POWER"
	end
end

function Presentation.tone(p)
	if p.Kind == "Egg" then
		local kind = EggCatalog.Types[p.EggType]

		if kind then
			return v[kind.Rarity] or "Gold"
		end

		return "Gold"
	elseif p.Kind == "Cash" then
		return "Green"
	else
		return "Blue"
	end
end

function Presentation.duration(p)
	local v3 = math.max(0, (math.ceil(p)))
	local v4 = math.floor(v3 / 3600)
	local v5 = math.floor(v3 / 60) % 60

	if v4 > 0 then
		return string.format("%02d:%02d:%02d", v4, v5, v3 % 60)
	end

	return string.format("%02d:%02d", v5, v3 % 60)
end

function Presentation.status(data, p)
	if not data then
		return "Loading your rewards..."
	end

	if not data.TutorialComplete then
		return "Finish the tutorial to unlock your first gift."
	end

	if data.CanClaim then
		return `Day {data.Day} is ready to claim!`
	end

	if data.TotalClaims == 0 then
		return "Play for " .. Presentation.duration((data.PlaytimeRemaining or 0) - p) .. " more to unlock."
	end

	local v3 = data.Rewards and data.Rewards[data.Day]

	if v3 then
		if v3.Kind == "Egg" then
			v3 = EggCatalog.Types[v3.EggType]
		else
			v3 = false
		end
	end

	return ((data.Day ~= 2 or not v3) and "Next gift" or v3.Name) .. " in " .. Presentation.duration((data.NextClaimAt or 0) - data.ServerTime - p)
end

return Presentation