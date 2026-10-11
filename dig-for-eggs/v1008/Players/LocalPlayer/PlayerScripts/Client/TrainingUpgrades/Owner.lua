local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlotConfig = require(ReplicatedStorage.Shared.PlotConfig)
local Owner = {}

local function findPlot(instance)
	local parent = instance.Parent

	while parent and parent ~= workspace do
		if parent:GetAttribute(PlotConfig.PlotIndexAttribute) ~= nil then
			return parent
		end

		parent = parent.Parent
	end

	return nil
end

function Owner.get(instance)
	if not instance:IsDescendantOf(workspace) then
		return nil
	end

	local plot = findPlot(instance)

	if not plot then
		return nil
	end

	local attribute = tonumber(plot:GetAttribute(PlotConfig.ClaimedUserIdAttribute)) or 0

	if attribute == 0 then
		return nil
	end

	return (Players:GetPlayerByUserId(attribute))
end

function Owner.watch(instance, callback)
	local v = nil
	local connections = {}
	local connections2 = {}

	local function bindOwner(p)
		for _, connection in connections2 do
			connection:Disconnect()
		end

		table.clear(connections2)
		v = p

		if v then
			for _, v2 in {
				"Cash",
				"TrainingLevel",
				"DigPowerPerSwing",
				"ShovelMultiplier",
				"DigPowerMultiplierTier",
				"DoubleDigPower",
				"VerifiedDigPower",
				"PlotLevel",
				"CurrenciesReady",
				"HatchLuckLevel",
				"AnimalIncomeLevel",
				"Rebirths"
			} do
				table.insert(connections2, v:GetAttributeChangedSignal(v2):Connect(function()
					callback(v)
				end))
			end
		end

		callback(v)
	end

	local function refreshOwner() -- 1 equivalent call inferred from this helper
		bindOwner(Owner.get(instance))
	end

	local function bindPlot()
		for _, connection in connections do
			connection:Disconnect()
		end

		table.clear(connections)
		local plot = findPlot(instance)

		if plot then
			table.insert(
				connections,
				plot:GetAttributeChangedSignal(PlotConfig.ClaimedUserIdAttribute):Connect(refreshOwner)
			)
		end

		refreshOwner() -- inferred equivalent call
	end

	local v2 = {
		instance.AncestryChanged:Connect(bindPlot),
		Players.PlayerAdded:Connect(refreshOwner),
		Players.PlayerRemoving:Connect(function(player)
			if player == v then
				bindOwner(nil)
			end
		end)
	}
	bindPlot()
	return function()
		for _, connection in connections do
			connection:Disconnect()
		end

		for _, connection in connections2 do
			connection:Disconnect()
		end

		for _, connection in v2 do
			connection:Disconnect()
		end
	end
end

return Owner