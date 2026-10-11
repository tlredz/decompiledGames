local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DevelopmentConfig = require(ReplicatedStorage.Shared.DevelopmentConfig)
local bindableEvent = Instance.new("BindableEvent")
local ProductPrices = { Changed = bindableEvent.Event }
local v = {}
local v2 = {}
local nows = {}

function ProductPrices.get(p)
	if not p then
		return nil
	end

	local passId = p.PassId or p.ProductId

	if not passId or passId <= 0 then
		return nil
	end

	if game.GameId == DevelopmentConfig.UniverseId then
		return 0
	end

	local gamePass

	if p.PassId then
		gamePass = Enum.InfoType.GamePass
	else
		gamePass = Enum.InfoType.Product
	end

	local v3 = (p.PassId and "Pass:" or "Product:") .. tostring(passId)

	if nows[v3] and os.clock() - nows[v3] < (v[v3] and 60 or 10) then
		return v[v3] or nil
	end

	if not v2[v3] then
		v2[v3] = true
		task.spawn(function()
			local success, result = pcall(function()
				return MarketplaceService:GetProductInfoAsync(passId, gamePass)
			end)
			local v4 = v
			local v5

			if
				success
				and type(result) == "table"
				and result.IsForSale ~= false
				and type(result.PriceInRobux) == "number"
			then
				v5 = result.PriceInRobux
			else
				v5 = false
			end

			v4[v3] = v5
			nows[v3] = os.clock()
			v2[v3] = nil
			bindableEvent:Fire(passId)
		end)
	end

	return v[v3] or nil
end

return ProductPrices