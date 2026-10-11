local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local Packages = ReplicatedStorage.Packages
local Registry = require(Content.Item.Registry)
local t = require(Packages.t)
require(Content.Types)
require(Content.Statistic)
local Registry2 = require(Content.Statistic.Registry)
local Reward = {
	Type = {
		Item = "Item",
		Statistic = "Statistic",
		Gamepass = "Gamepass",
		SeasonalExperience = "SeasonalExperience",
		RunwayEffect = "RunwayEffect",
		ItemToggle = "ItemToggle",
		Badge = "Badge",
		MonthlyVIP = "MonthlyVIP"
	},
	Icons = { Experience = "rbxassetid://112591246729589" }
}
Reward.strictInterfaceCheck = t.strictInterface({
	Icon = t.optional(t.string),
	Icons = t.optional(t.map(t.string, t.string)),
	Type = t.valueOf(Reward.Type),
	ItemName = t.optional(t.string),
	StatisticName = t.optional(t.string),
	Increment = t.optional(t.number),
	Gamepass = t.optional(t.table),
	ToggleName = t.optional(t.string),
	BadgeId = t.optional(t.number)
})

function Reward.new(p)
	local strictInterfaceCheck, v = Reward.strictInterfaceCheck(p)

	if not strictInterfaceCheck then
		error(`{p} was not created properly: {v}`)
	end

	return p
end

function Reward.getIcon(data, flag: boolean?)
	if data.Icon then
		return data.Icon
	end

	if data.Type == Reward.Type.Item then
		local v = Registry:Get(data.ItemName)

		if v and v.Render then
			if flag then
				return v.Render[1]
			end

			return v.Render[2] or v.Render[1]
		end
	elseif data.Type == Reward.Type.Statistic then
		local v = Registry2:Get(data.StatisticName)

		if v then
			return v.Icon
		end

		return Reward.Icons[data.StatisticName]
	else
		if data.Type == Reward.Type.Gamepass and data.Gamepass then
			return data.Gamepass.Icon
		end

		if data.Type == Reward.Type.SeasonalExperience then
			return Reward.Icons.Experience
		end

		if data.Type == Reward.Type.MonthlyVIP then
			return "rbxassetid://70944570144797"
		end
	end

	return nil
end

function Reward.getDisplayText(data)
	if data.Type == Reward.Type.Item then
		return data.ItemName
	end

	if data.Type == Reward.Type.Statistic or data.Type == Reward.Type.SeasonalExperience then
		return `+{data.Increment}`
	end

	if data.Type == Reward.Type.Gamepass and data.Gamepass then
		return data.Gamepass.Name
	end

	if data.Type == Reward.Type.RunwayEffect then
		return `+{data.Increment} {data.StatisticName}`
	end

	if data.Type == Reward.Type.MonthlyVIP then
		return "Monthly VIP"
	end

	return nil
end

function Reward.fromItemNames(...)
	local result = {}

	for _, itemName in { ... } do
		table.insert(result, Reward.new({ Type = Reward.Type.Item, ItemName = itemName }))
	end

	return result
end

function Reward.equals(data, data2)
	if data.Type ~= data2.Type then
		return false
	end

	if data.Type == Reward.Type.Item then
		return data.ItemName == data2.ItemName
	end

	if data.Type == Reward.Type.SeasonalExperience or data.Type == Reward.Type.Statistic then
		return data.Increment == data2.Increment
	end

	if data.Type ~= Reward.Type.Gamepass then
		return data.Type == Reward.Type.MonthlyVIP
	end

	local gamepass = data.Gamepass
	local gamepass2 = data2.Gamepass
	return gamepass.GamepassId == gamepass2.GamepassId
end

return Reward