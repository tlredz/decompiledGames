local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
require(Content.Types)
local InventoryUtil = {
	HasItem = function(items, p: string)
		for _, item in items do
			if item.Name == p then
				return true
			end
		end

		return false
	end,
	GetItem = function(items, p: string)
		for _, item in items do
			if item.Name == p then
				return item
			end
		end

		return nil
	end,
	GetFavoriteItems = function(items)
		local result = {}

		for _, item in items do
			if item.Favorited then
				table.insert(result, item)
			end
		end

		return result
	end
}

function InventoryUtil.IsItemFavorited(p, p2: string)
	local item = InventoryUtil.GetItem(p, p2)

	if item then
		return item.Favorited == true
	end

	return false
end

return InventoryUtil