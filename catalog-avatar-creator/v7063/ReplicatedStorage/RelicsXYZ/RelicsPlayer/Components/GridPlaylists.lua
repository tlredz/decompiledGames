local parent = script.Parent.Parent
local Shared = parent.Parent.Shared
local hooks = parent.Hooks
local usePlaylists = require(hooks.usePlaylists)
require(parent.State)
local React = require(Shared.React)
local GamePasses = require(Shared.GamePasses)
local components = parent.Components
local ItemInventory = require(components.ItemInventory)

local function GridPlaylists(p)
	local v = usePlaylists()
	local items = React.useMemo(function()
		local v2 = {}
		local v3 = {}
		local configsById = {}

		for _, v4 in pairs(v) do
			local name = v4.Name
			local productId = v4.ProductId
			local v5 = productId and GamePasses.FindGamePassFromProductId(productId)
			local config = {
				Target = { RenderContext = "ItemTile", Type = "PLAYLIST", Id = name }
			}

			if v5 and v5.IsActive and v5.IsFeatured and v5.RelicsAssetType == "PLAYLIST" then
				config.Order = v4.SortPriority or 0
				table.insert(v2, { id = name, config = config })
			else
				config.Order = (v4.SortPriority or 0) + 10000
				config.OverrideStrokeColor = Color3.fromRGB(80, 80, 80)
				table.insert(v3, { id = name, config = config })
			end
		end

		for _, v4 in pairs(v2) do
			configsById[v4.id] = v4.config
		end

		for _, v4 in pairs(v3) do
			configsById[v4.id] = v4.config
		end

		return configsById
	end, { v })
	return React.createElement(ItemInventory, {
		[React.Tag] = p[React.Tag],
		Items = items,
		RequireOwnership = p.RequireOwnership
	})
end

return GridPlaylists