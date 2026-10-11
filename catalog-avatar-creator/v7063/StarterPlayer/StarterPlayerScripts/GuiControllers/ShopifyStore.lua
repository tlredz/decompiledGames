local LocalPlayer = game.Players.LocalPlayer
local CommerceService = game:GetService("CommerceService")
local PolicyService = game:GetService("PolicyService")
local success, result = pcall(function()
	return PolicyService:GetPolicyInfoForPlayerAsync(LocalPlayer)
end)
local v = {}
local v2 = nil
local shopifyStore = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ShopifyStore")
local scriptTemplates = shopifyStore:WaitForChild("ScriptTemplates")
local main = shopifyStore:WaitForChild("Main")
local productsList = main:WaitForChild("ProductsList")
local productInfo = main:WaitForChild("ProductInfo")
main.Visible = false

function ViewProduct(data, p)
	if v.CommerceProductId == data.CommerceProductId then
		return
	end

	v = data
	v2 = p
	shopifyStore.OnProductViewed:Fire(data, p)
	local commerceProductInfoAsync = CommerceService:GetCommerceProductInfoAsync(data.CommerceProductId)
	productInfo.ProductName.Text = commerceProductInfoAsync.Item.Name
	productInfo.ProductImage.Image = "rbxassetid://" .. commerceProductInfoAsync.Item.IconImageAssetId

	if data.PreorderEndTime == nil then
		productInfo.Purchase.Text = "BUY NOW\n(" .. commerceProductInfoAsync.Item.DisplayPrice .. ")"
		productInfo.Purchase.BackgroundColor3 = Color3.fromRGB(85, 255, 127)
	elseif os.time() > data.PreorderEndTime then
		if data.OnSaleAfterPreorderTime then
			productInfo.Purchase.Text = "BUY NOW\n(" .. commerceProductInfoAsync.Item.DisplayPrice .. ")"
			productInfo.Purchase.BackgroundColor3 = Color3.fromRGB(85, 255, 127)
		else
			productInfo.Purchase.Text = "OFF SALE"
			productInfo.Purchase.BackgroundColor3 = Color3.fromRGB(255, 90, 90)
		end
	else
		productInfo.Purchase.Text = "PREORDER NOW\n(" .. commerceProductInfoAsync.Item.DisplayPrice .. ")"
		productInfo.Purchase.BackgroundColor3 = Color3.fromRGB(170, 170, 255)
	end

	productInfo.VirtualItem.ImageLabel:ClearAllChildren()
	local child = scriptTemplates.VirtualItemImages:FindFirstChild(p.Name)

	if not child then
		productInfo.VirtualItem.ImageLabel.Image = `rbxthumb://type=Asset&id={data.VirtualBenefitId}&w=420&h=420`
		return
	end

	productInfo.VirtualItem.ImageLabel.Image = ""
	local clone = child:Clone()
	clone.Parent = productInfo.VirtualItem.ImageLabel
end

productInfo.Purchase.Activated:Connect(function()
	if v2:GetAttribute("ShowAsOffSale") then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("This product is no longer on sale.")
	else
		CommerceService:PromptCommerceProductPurchase(LocalPlayer, v.CommerceProductId)
	end
end)

for _, button in pairs(productsList:GetChildren()) do
	if not (button:IsA("GuiButton") and button:GetAttribute("CommerceProductId")) then
		continue
	end

	local v3 = button
	button.Activated:Connect(function()
		ViewProduct(v3:GetAttributes(), v3)
	end)
	button.ProductImage:SetAttribute("SelectedImage", button.ProductImage.Image)

	if not button:FindFirstChild("ColourOptions") then
		continue
	end

	for _, button2 in pairs(button.ColourOptions:GetChildren()) do
		if not button2:IsA("GuiButton") then
			continue
		end

		local texture = scriptTemplates.ProductImages[button.Name][button2.Name].MainImage.Texture
		local v4 = button
		button2.MouseEnter:Connect(function()
			v4.ProductImage.Image = texture
		end)
		local v5 = button
		button2.MouseLeave:Connect(function()
			v5.ProductImage.Image = v5.ProductImage:GetAttribute("SelectedImage")
		end)
		local v6 = button
		button2.Activated:Connect(function()
			v6.ProductImage:SetAttribute("SelectedImage", texture)
			v6.ProductImage.Image = texture
			ViewProduct(v6:GetAttributes(), v6)
		end)
	end
end

local visible = false

function ToggleOpen(flag: boolean?)
	if flag == nil then
		visible = not visible
	else
		visible = flag
	end

	main.Visible = visible

	if not visible then
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
		return
	end

	game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(shopifyStore)
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false, {}, true)
end

game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if visible and p ~= shopifyStore then
		ToggleOpen(false)
	end
end)
main:WaitForChild("Exit").Activated:Connect(function()
	ToggleOpen(false)
end)
OpenButton = scriptTemplates:WaitForChild("OpenCACMerchStoreTopBarButton")
OpenButton.Activated:Connect(function()
	ToggleOpen()
end)

if success and result and result.IsEligibleToPurchaseCommerceProduct then
	local _ = os.time() >= 1732046400
end

OpenButton.Visible = false

if not OpenButton.Visible then
	game.TextChatService.ChatCommands.MerchStore.Triggered:Connect(function(player, _: string)
		if player.UserId == LocalPlayer.UserId then
			OpenButton.Visible = true
			OpenButton.Parent = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBarAlignedRight")
			ToggleOpen()
		end
	end)
end

game:GetService("ContentProvider")
local visibleChangedConnection = nil
visibleChangedConnection = main:GetPropertyChangedSignal("Visible"):Connect(function()
	if main.Visible then
		visibleChangedConnection:Disconnect()
		local v3 = {}

		for _, descendant in pairs(scriptTemplates.ProductImages:GetDescendants()) do
			if descendant.Name == "MainImage" then
				table.insert(v3, descendant)
			end
		end
	end
end)
productsList.BonkHammerPlushie.PREORDER.Activated:Connect(function()
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire("This is a pre-order product, estimated to ship in February 2025.")
end)

if
	productsList.BonkHammerPlushie:GetAttribute("OnSaleAfterPreorderTime")
	and os.time() >= productsList.BonkHammerPlushie:GetAttribute("PreorderEndTime")
then
	productsList.BonkHammerPlushie.PREORDER.Visible = false
end

productInfo.SeePromoVideo.Activated:Connect(function()
	productInfo.BonkHammerPromoVideo.Visible = true
end)
productInfo.BonkHammerPromoVideo.Activated:Connect(function()
	productInfo.BonkHammerPromoVideo.Visible = false
end)
productInfo.BonkHammerPromoVideo:GetPropertyChangedSignal("Visible"):Connect(function()
	if not productInfo.BonkHammerPromoVideo.Visible then
		productInfo.BonkHammerPromoVideo.VideoFrame:Pause()
		return
	end

	productInfo.BonkHammerPromoVideo.VideoFrame.TimePosition = 0
	productInfo.BonkHammerPromoVideo.VideoFrame:Play()
end)
shopifyStore.OnProductViewed.Event:Connect(function(p, _)
	productInfo.BonkHammerPromoVideo.Visible = false

	if p.CommerceProductId == productsList.BonkHammerPlushie:GetAttribute("CommerceProductId") then
		productInfo.SeePromoVideo.Visible = true
	else
		productInfo.SeePromoVideo.Visible = false
	end
end)
productsList.BonkHammerPlushie.PreorderCountdown.Visible = false
main:GetPropertyChangedSignal("Visible"):Once(function()
	productInfo.BonkHammerPromoVideo.Visible = true
end)