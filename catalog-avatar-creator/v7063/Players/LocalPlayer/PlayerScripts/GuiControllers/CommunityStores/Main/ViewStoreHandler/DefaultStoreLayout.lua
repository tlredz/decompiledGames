return {
	GetDefaultStoreLayoutFor = function(_, p: number)
		local nameFromUserIdAsync = game.Players:GetNameFromUserIdAsync(p)
		return {
			{
				LayoutOrder = 1,
				Type = "CatalogSearchDisplay",
				SearchParams = { SortType = "Bestselling", CreatorName = nameFromUserIdAsync },
				HeaderText = "Bestsellers"
			},
			{
				LayoutOrder = 2,
				Type = "CatalogSearchDisplay",
				SearchParams = { SortType = "RecentlyCreated", CreatorName = nameFromUserIdAsync },
				HeaderText = "Latest Arrivals"
			}
		}
	end
}