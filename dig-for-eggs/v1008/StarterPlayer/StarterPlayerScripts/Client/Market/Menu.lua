local UI = require(script.Parent.Parent.UI)
return {
	new = function()
		return UI.Menu.new({
			Name = "MarketMenu",
			Title = "MARKET",
			Icon = UI.Theme.Assets.MenuHeaderIcon,
			HeaderTone = "Green",
			DisplayOrder = 50,
			CloseActionName = "CloseMarketMenu"
		})
	end
}