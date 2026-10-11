script.Parent.Activated:Connect(function()
	game.ReplicatedStorage.Events.ClientCheckoutShoppingCart:Fire()
end)

local function GetShoppingCart(localPlayer)
	if localPlayer:GetAttribute("ShoppingCart") and localPlayer:GetAttribute("ShoppingCart") ~= "" then
		return string.split(localPlayer:GetAttribute("ShoppingCart"), ",")
	end

	return {}
end

local function UpdateNumItems() -- 1 equivalent call inferred from this helper
	local shoppingCart = GetShoppingCart(game.Players.LocalPlayer)
	script.Parent.NumItems.Text = #shoppingCart
	script.Parent.NumItems.Visible = #shoppingCart > 0
end

game.Players.LocalPlayer:GetAttributeChangedSignal("ShoppingCart"):Connect(UpdateNumItems)
UpdateNumItems() -- inferred equivalent call