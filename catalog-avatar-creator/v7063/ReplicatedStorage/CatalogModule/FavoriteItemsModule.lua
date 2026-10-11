local RunService = game:GetService("RunService")
local attributes = {}
return {
	GetFavoriteItems = function(_, p)
		local v = p or RunService:IsClient() and game.Players.LocalPlayer
		table.clear(attributes)

		if v:FindFirstChild("FavoriteItems") then
			for _, child in pairs(v.FavoriteItems:GetChildren()) do
				table.insert(attributes, child:GetAttributes() or {})
			end
		end

		local success, result = pcall(function()
			table.sort(attributes, function(a, b)
				if a.TimeFavorited ~= nil and b.TimeFavorited ~= nil then
					return a.TimeFavorited > b.TimeFavorited
				end

				if a.TimeFavorited ~= nil and b.TimeFavorited == nil then
					return true
				end

				if b.TimeFavorited == nil or a.TimeFavorited ~= nil then
					return (a.Id or a.AssetId or a.id or a.assetid or 0) > (b.Id or b.AssetId or b.id or b.assetid or 0)
				end

				return false
			end)
		end)

		if not success then
			warn("Error Sorting Favorite Items:", result)
		end

		return attributes
	end
}