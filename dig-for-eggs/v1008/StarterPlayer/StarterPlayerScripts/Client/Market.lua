local CollectionService = game:GetService("CollectionService")
local Menu = require(script.Menu)
local Shovels = require(script.Shovels)
local SellLoot = require(script.SellLoot)
local Market = {}
local GuideTargets = require(script.Parent.UI.GuideTargets)

function Market.start()
	local v = Menu.new()
	GuideTargets.register("CloseMarket", v.Close)
	local v2 = Shovels.new(v)
	local v3 = SellLoot.new(v)
	local Gear = require(script.Gear)
	local v4 = Gear.new(v)
	local v5 = {}

	local function open(marketType) -- 2 equivalent calls inferred from this helper
		if marketType == "Shovels" then
			v2:Open()
		elseif marketType == "SellLoot" then
			v3:Open()
		elseif marketType == "Gear" then
			v4:Open()
		end
	end

	Market.open = open

	local function add(proximityPrompt)
		if v5[proximityPrompt] or not proximityPrompt:IsA("ProximityPrompt") then
			return
		end

		v5[proximityPrompt] = proximityPrompt.Triggered:Connect(function()
			open(proximityPrompt:GetAttribute("MarketType")) -- inferred equivalent call
		end)
	end

	local function remove(p)
		local connection = v5[p]

		if connection then
			connection:Disconnect()
			v5[p] = nil
		end
	end

	CollectionService:GetInstanceAddedSignal("MarketPrompt"):Connect(add)
	CollectionService:GetInstanceRemovedSignal("MarketPrompt"):Connect(remove)

	for _, proximityPrompt in CollectionService:GetTagged("MarketPrompt") do
		if v5[proximityPrompt] or not proximityPrompt:IsA("ProximityPrompt") then
			continue
		end

		local v6 = proximityPrompt
		v5[proximityPrompt] = proximityPrompt.Triggered:Connect(function()
			open(v6:GetAttribute("MarketType")) -- inferred equivalent call
		end)
	end
end

return Market