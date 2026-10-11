local LocalPlayer = game.Players.LocalPlayer
local parentModule = require(script.Parent)
local loyaltyProgrammeRemoteFunction = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("LoyaltyProgrammeRemoteFunction")
require(game.ReplicatedStorage.CatalogModule)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local holder = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CACLP"):WaitForChild("Holder")
local options = holder:WaitForChild("Frames"):WaitForChild("RedeemRewards"):WaitForChild("Options")

local function HasRedeemedReward(localPlayer, id: number) -- 1 equivalent call inferred from this helper
	return table.find(string.split(localPlayer:GetAttribute("RedeemedLoyaltyRewards") or "", ","), (tostring(id))) ~= nil
end

local function HasPurchasedReward(localPlayer, id: number) -- 1 equivalent call inferred from this helper
	return table.find(string.split(localPlayer:GetAttribute("PurchasedLoyaltyRewards") or "", ","), (tostring(id))) ~= nil
end

local function SetRedeemButtonStatus(p: string, p2)
	if p == "CLAIM ITEM" then
		p2.Redeem.BackgroundColor3 = Color3.fromRGB(85, 255, 127)
		p2.Redeem.TextColor3 = Color3.fromRGB(0, 0, 0)
		p2.Redeem.Text = "CLAIM ITEM"
	elseif p == "REDEEMED" then
		p2.Redeem.BackgroundColor3 = Color3.fromRGB(85, 255, 127)
		p2.Redeem.TextColor3 = Color3.fromRGB(0, 0, 0)
		p2.Redeem.Text = "REDEEMED"
	elseif p == "SOLD OUT" then
		p2.Redeem.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
		p2.Redeem.TextColor3 = Color3.fromRGB(0, 0, 0)
		p2.Redeem.Text = "SOLD OUT"
	end
end

local function CreateItemCard(data)
	local clone = options.UIGridLayout.ItemCard:Clone()
	clone.ItemImage.Image = `rbxthumb://type=Asset&id={data.Id}&w=150&h=150`
	clone.ItemName.Text = data.Name
	clone.Redeem.Text = `{data.Points} POINTS`

	if data.QuantityRemaining == nil then
		clone.QuantityRemaining.Text = "Coming soon!"
		clone.Redeem.Activated:Connect(function()
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Join our communications server for updates on when this item will release!")
		end)
	else
		local v = data.QuantityRemaining - 1000

		if HasPurchasedReward(LocalPlayer, data.Id) then -- inferred equivalent call
			clone.Redeem.BackgroundColor3 = Color3.fromRGB(85, 255, 127)
			clone.Redeem.TextColor3 = Color3.fromRGB(0, 0, 0)
			clone.Redeem.Text = "REDEEMED"
		elseif HasRedeemedReward(LocalPlayer, data.Id) then -- inferred equivalent call
			clone.Redeem.BackgroundColor3 = Color3.fromRGB(85, 255, 127)
			clone.Redeem.TextColor3 = Color3.fromRGB(0, 0, 0)
			clone.Redeem.Text = "CLAIM ITEM"
		elseif v <= 0 then
			clone.Redeem.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
			clone.Redeem.TextColor3 = Color3.fromRGB(0, 0, 0)
			clone.Redeem.Text = "SOLD OUT"
		end

		if v > 0 then
			clone.QuantityRemaining.Text = `{NumbersUtil:addComas(v)} remaining!`
		else
			clone.QuantityRemaining.Text = `{data.Points} points`
		end

		clone.Redeem.Activated:Connect(function()
			if v <= 0 then
				return parentModule:PopupMessage({
					Success = false,
					Message = "This item has sold out!"
				})
			end

			local AvatarEditorService = game:GetService("AvatarEditorService")

			if AvatarEditorService:GetItemDetails(data.Id, Enum.AvatarItemType.Asset).UnitsAvailableForConsumption - 1000 <= 0 then
				return parentModule:PopupMessage({
					Success = false,
					Message = "This item has sold out!"
				})
			end

			local v2 = loyaltyProgrammeRemoteFunction:InvokeServer({
				Action = "RedeemReward",
				Id = data.Id
			})

			if v2.Success then
				local v3 = clone
				v3.Redeem.BackgroundColor3 = Color3.fromRGB(85, 255, 127)
				v3.Redeem.TextColor3 = Color3.fromRGB(0, 0, 0)
				v3.Redeem.Text = "REDEEMED"
				game.ReplicatedStorage.Events.ClientConfettiParticles:Fire()
			end

			parentModule:PopupMessage(v2)
		end)
	end

	clone.Parent = options
	return clone
end

local function NotifyOfRobloxError(ids)
	if script:GetAttribute("NotifyOfRobloxErrorSetup") then
		return
	end

	script:SetAttribute("NotifyOfRobloxErrorSetup", true)
	local MarketplaceService = game:GetService("MarketplaceService")
	MarketplaceService.PromptPurchaseFinished:Connect(function(p, p2, p3)
		if not p3 and LocalPlayer == p and table.find(ids, p2) then
			local MarketplaceService2 = game:GetService("MarketplaceService")

			if not MarketplaceService2:PlayerOwnsAsset(LocalPlayer, p2) then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
					"<font color=\"#ff0000\">[Error]:</font> There is currently a Roblox error with in-game UGC Limited purchases. We've submitted a bug report and are waiting for Roblox to fix it.",
					8
				)
			end
		end
	end)
end

local function GenerateList()
	for _, guiObject in pairs(options:GetChildren()) do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	local v = loyaltyProgrammeRemoteFunction:InvokeServer({ Action = "GetRewards" })
	local ids = {}

	for _, v2 in pairs(v) do
		table.insert(ids, v2.Id)
	end

	local AvatarEditorService = game:GetService("AvatarEditorService")
	local batchItemDetails = AvatarEditorService:GetBatchItemDetails(ids, Enum.AvatarItemType.Asset)
	local batchItemDetailsById = {}

	for _, batchItemDetail in pairs(batchItemDetails) do
		batchItemDetailsById[tostring(batchItemDetail.Id)] = batchItemDetail
	end

	NotifyOfRobloxError(ids)

	for _, v2 in pairs(v) do
		v2.QuantityRemaining = batchItemDetailsById[tostring(v2.Id)].UnitsAvailableForConsumption
		CreateItemCard(v2)
	end
end

holder:GetPropertyChangedSignal("Visible"):Connect(function()
	if holder.Visible then
		GenerateList()
	end
end)
return {}