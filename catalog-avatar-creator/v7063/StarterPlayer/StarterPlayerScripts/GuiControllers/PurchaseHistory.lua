local LocalPlayer = game.Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
local StarterGui = game:GetService("StarterGui")
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local GuiService = game:GetService("GuiService")
local v = nil
local v2 = 1
local v3 = "Grid"
local purchaseHistory = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PurchaseHistory")
local scriptTemplates = purchaseHistory:WaitForChild("ScriptTemplates")
local holder = purchaseHistory:WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local topbarKeepOutPadding = holder:WaitForChild("TopbarKeepOutPadding")
local pageButtons = main:WaitForChild("PageButtons")
local listedPage = main:WaitForChild("ListedPage")
local griddedPage = main:WaitForChild("GriddedPage")

function EquipOnClicked(p, data)
	p.Activated:Connect(function()
		if data.AssetId then
			if CatalogModule:DoesHumanDescHave(LocalPlayer.Character.Humanoid:GetAppliedDescription(), data.AssetId) then
				CatalogModule:TakeOffItem(data.AssetId)
				StarterGui:SetCore("SendNotification", {
					Title = "Item Unequipped",
					Text = data.AssetName,
					Duration = 2.5,
					Icon = `rbxthumb://type=Asset&id={data.AssetId}&w=150&h=150`
				})
			else
				CatalogModule:TryItem(data.AssetId, Enum.AvatarItemType.Asset, data.AssetTypeId)
				StarterGui:SetCore("SendNotification", {
					Title = "Item Equipped",
					Text = data.AssetName,
					Duration = 2.5,
					Icon = `rbxthumb://type=Asset&id={data.AssetId}&w=150&h=150`
				})
			end
		elseif data.BundleId then
			if CatalogModule:IsPlayerWearingBundle(LocalPlayer, data.BundleId) then
				CatalogModule:TakeOffItem(data.BundleId, Enum.AvatarItemType.Bundle)
				StarterGui:SetCore("SendNotification", {
					Title = "Bundle Unequipped",
					Text = data.BundleName,
					Duration = 2.5,
					Icon = `rbxthumb://type=BundleThumbnail&id={data.BundleId}&w=150&h=150`
				})
			else
				CatalogModule:TryItem(data.BundleId, Enum.AvatarItemType.Bundle)
				StarterGui:SetCore("SendNotification", {
					Title = "Bundle Equipped",
					Text = data.BundleName,
					Duration = 2.5,
					Icon = `rbxthumb://type=BundleThumbnail&id={data.BundleId}&w=150&h=150`
				})
			end
		end
	end)
end

function CreateListItem(data, p)
	local clone = scriptTemplates.ListItem:Clone()
	clone.ItemImage.Image = "rbxthumb://type=" .. (data.BundleId and "BundleThumbnail" or "Asset") .. "&id=" .. (data.BundleId or data.AssetId) .. "&w=150&h=150"
	clone.ItemName.Text = (data.BundleName or data.AssetName) .. " for " .. NumbersUtil:addComas(data.BundlePrice or data.AssetPrice)
	clone.DatePurchased.Text = os.date("%a %d %b %Y", data.Time)
	clone.Size = UDim2.new(1, 0, 0.125, 0)
	clone.BackgroundTransparency = p % 2 == 0 and 0.925 or 1
	EquipOnClicked(clone, data)
	CollectionService:AddTag(clone, script:GetFullName())
	return clone
end

function CreateGridItem(data)
	local clone = scriptTemplates.GridItem:Clone()
	clone.ItemImage.Image = "rbxthumb://type=" .. (data.BundleId and "BundleThumbnail" or "Asset") .. "&id=" .. (data.BundleId or data.AssetId) .. "&w=150&h=150"
	clone.Info.ItemName.Text = data.BundleName or data.AssetName
	clone.ItemImage.Price.Amount.Text = NumbersUtil:addComas(data.BundlePrice or data.AssetPrice)
	clone.Info.DatePurchased.Text = os.date("%a %d %b %Y", data.Time)
	EquipOnClicked(clone, data)
	CollectionService:AddTag(clone, script:GetFullName())
	return clone
end

function RenderPage()
	main.LoadingCircles.Visible = true
	main.NoPurchasesText.Visible = false
	main.TotalCounter.Visible = false

	for _, v4 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v4:Destroy()
	end

	if v == nil then
		v = game.ReplicatedStorage.Events.GetPurchaseHistory:InvokeServer()
	end

	local v4 = (v2 - 1) * 8 + 1
	local v5 = v2 * 8
	local total = 0

	for k, v6 in pairs(v) do
		total += v6.AssetPrice or v6.BundlePrice or 0

		if not (v4 <= k and k <= v5) then
			continue
		end

		local createListItem = CreateListItem(v6, k)
		createListItem.Parent = listedPage
		local createGridItem = CreateGridItem(v6)
		createGridItem.Parent = griddedPage
	end

	main.NoPurchasesText.Visible = #v <= 0
	pageButtons.PageNumber.Text = `Page {v2}`
	main.TotalCounter.Text = `{NumbersUtil:addComas(#v)} Purchases\n{NumbersUtil:addComas(total)} Total`
	main.TotalCounter.Visible = total > 0
	main.LoadingCircles.Visible = false
end

holder:GetPropertyChangedSignal("Visible"):Once(RenderPage)
pageButtons.Next.Activated:Connect(function()
	v2 += 1

	if math.ceil(#v / 8) < v2 then
		v2 = 1
	end

	RenderPage()
end)
pageButtons.Previous.Activated:Connect(function()
	v2 -= 1

	if v2 <= 0 then
		v2 = math.ceil(#v / 8)
	end

	RenderPage()
end)
game.ReplicatedStorage.Events.UpdatePurchaseHistoryRemoteEvent.OnClientEvent:Connect(function(p)
	v = p
	local v4 = math.ceil(#v / 8)

	if v2 == v4 then
		RenderPage()
	end
end)
game.TextChatService.ChatCommands.PurchaseLogChecker.Triggered:Connect(function(_, value: string)
	local v4 = string.match(value:lower(), "/purchases%s*([%w_%s]+)")

	if LocalPlayer:GetAttribute("Moderator") then
		local success, result = pcall(function()
			return game.Players:GetUserIdFromNameAsync(v4)
		end)

		if v4 and success and result then
			v = game.ReplicatedStorage.Events.GetPurchaseHistory:InvokeServer(result)
			v2 = 1
			RenderPage()
			ToggleOpen(true)
		end
	end
end)

local function UpdateDisplayType() -- 2 equivalent calls inferred from this helper
	main.ListedPage.Visible = v3 == "List"
	main.GriddedPage.Visible = v3 == "Grid"
	main.ToggleDisplayType.ImageLabel.Image = v3 == "List" and "rbxassetid://7370089703" or "rbxassetid://7352113465"
end

main.ToggleDisplayType.Activated:Connect(function()
	v3 = v3 == "Grid" and "List" or "Grid"
	UpdateDisplayType() -- inferred equivalent call
end)
UpdateDisplayType() -- inferred equivalent call
local purchaseHistory2 = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBar"):WaitForChild("DropdownMenu"):WaitForChild("List"):WaitForChild("List"):WaitForChild("PurchaseHistory")

function OnOpened()
	LocalPlayer.CameraMinZoomDistance = 5
end

function OnClosed()
	LocalPlayer.CameraMinZoomDistance = 0.5
end

local v4 = false

function ToggleOpen(p)
	if p == nil then
		v4 = not v4
	else
		v4 = p
	end

	if v4 then
		topbarKeepOutPadding.PaddingTop = UDim.new(0, GuiService.TopbarInset.Max.Y)
		Transitions.Show(holder, main)
	else
		Transitions.Hide(holder, main)
	end

	if not v4 then
		OnClosed()
		return
	end

	game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(purchaseHistory)
	OnOpened()
end

purchaseHistory2.Activated:Connect(function()
	ToggleOpen()
end)
main.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)
game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if p ~= purchaseHistory and v4 then
		ToggleOpen(false)
	end
end)