local PromptControl = {}
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local SeasonController = require(ReplicatedStorage.Client.Controllers.SeasonController)
local RobuxSets = require(ReplicatedStorage.Content.RobuxSets)
local Spring = require(ReplicatedStorage.LocalModules.Spring)
local Registry = require(ReplicatedStorage.Content.Item.Registry)
local ButtonHandler = require(ReplicatedStorage.LocalModules.ButtonHandler)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local Registry2 = require(ReplicatedStorage.Content.Marketplace.Product.Registry)
local Player = require(ReplicatedStorage.Utilities.Player)
local PageControl = require(script.Parent.PageControl)
local Currency = require(script.Parent.Parent.Pages.Currency)
local LocalPlayer = Players.LocalPlayer
local playerGui = Player.GetPlayerGui()
local Current = SeasonController.Current
local pages = playerGui:WaitForChild("Shop"):WaitForChild("Background"):WaitForChild("Pages")
local Shop = ReplicatedStorage.Assets.UI.Templates.Shop
local prompt = playerGui:WaitForChild("Shop"):WaitForChild("Prompt")
local gifting = playerGui:WaitForChild("Shop"):WaitForChild("Gifting")
local giftPrompt = playerGui:WaitForChild("Shop"):WaitForChild("GiftPrompt")
local whenGifted = playerGui:WaitForChild("Shop"):WaitForChild("WhenGifted")
local remoteFunction = GetRemoteFunction("BuyItem")
local prompt2 = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Prompt")
local v = DataController:WaitForMyReplica()
local v2 = ""
local v3 = ""
local playerAddedConnection = nil
local playerRemovingConnection = nil
local v4 = nil
local currency = false
local v5 = {
	player = nil,
	giftType = nil,
	giftData = nil,
	productID = nil,
	card = nil,
	isCurrency = nil
}
local v6 = nil
local clones = {}
local v7 = {}
local v8 = {
	PermVIP = {
		giftName = "Permanent VIP Gift",
		displayName = "Permanent VIP",
		statName = "PermVIPProps",
		productID = Registry2:Get("Permanent VIP Gift Prop").ProductId,
		gamepassID = 647191068
	},
	MonthlyVIP = {
		giftName = "Monthly VIP Gift",
		displayName = "Monthly VIP",
		statName = "MonthlyVIPProps",
		productID = Registry2:Get("Monthly VIP Gift Prop").ProductId
	},
	["Custom Makeup"] = {
		giftName = "Custom Makeup Gift",
		displayName = "Custom Makeup",
		statName = "CustomMakeupProps",
		productID = Registry2:Get("Custom Makeup Gift").ProductId,
		gamepassID = 646065677
	},
	["Run Faster"] = {
		giftName = "Run Faster Gift",
		displayName = "Run Faster",
		statName = "RunFasterProps",
		productID = Registry2:Get("Run Faster Gift").ProductId,
		gamepassID = 662806020
	},
	["Increased Item Limit"] = {
		giftName = "Increased Item Limit Gift",
		displayName = "Increased Item Limit",
		statName = "IncreasedItemLimitProps",
		productID = Registry2:Get("Increased Item Limit Gift").ProductId,
		gamepassID = 934358381
	},
	["x2 Money"] = {
		giftName = "x2 Money Gift",
		displayName = "x2 Money",
		statName = "x2MoneyProps",
		productID = Registry2:Get("x2 Money Gift").ProductId,
		gamepassID = 886484135
	},
	["Materials +"] = {
		giftName = "Materials + Gift",
		displayName = "Materials +",
		statName = "MaterialsProps",
		productID = Registry2:Get("Materials + Gift").ProductId,
		gamepassID = 1700703530
	},
	["Moonlight Butterfly"] = {
		giftName = "Moonlight Butterfly Gift",
		displayName = "Moonlight Butterfly",
		statName = "LuxuryDressProps",
		productID = Registry2:Get("Moonlight Butterfly Gift").ProductId,
		gamepassID = RobuxSets.LuxuryDress.GamepassId
	},
	["Futuristic Suit"] = {
		giftName = "Futuristic Suit Gift",
		displayName = RobuxSets.FuturisticSuit.Name,
		statName = "FuturisticSuitProps",
		productID = Registry2:Get("Futuristic Suit Gift").ProductId,
		gamepassID = RobuxSets.FuturisticSuit.GamepassId
	},
	["Rich Girl Set"] = {
		giftName = "Rich Girl Set Gift",
		displayName = RobuxSets.RichGirlSet.Name,
		statName = "RichGirlSetProps",
		productID = Registry2:Get("Rich Girl Set Gift").ProductId,
		gamepassID = RobuxSets.RichGirlSet.GamepassId
	},
	["Denim Star Set"] = {
		giftName = "Denim Set Gift",
		displayName = RobuxSets.DenimSet.Name,
		statName = "DenimSetProps",
		productID = Registry2:Get("Denim Star Set Gift").ProductId,
		gamepassID = RobuxSets.DenimSet.GamepassId
	},
	["Moongazer Set"] = {
		giftName = "Moongazer Set Gift",
		displayName = RobuxSets.MoongazerSet.Name,
		statName = "MoongazerSetProps",
		productID = Registry2:Get("Moongazer Set Gift").ProductId,
		gamepassID = RobuxSets.MoongazerSet.GamepassId
	},
	["Haunting Beauty"] = {
		giftName = "Haunting Beauty Gift",
		displayName = RobuxSets.HauntingBeauty.Name,
		statName = "HauntingBeautyProps",
		productID = Registry2:Get("Haunting Beauty Gift").ProductId,
		gamepassID = RobuxSets.HauntingBeauty.GamepassId
	},
	["Queen of Hearts"] = {
		giftName = "Queen Of Hearts Gift",
		displayName = RobuxSets.QueenOfHearts.Name,
		statName = "QueenOfHeartsProps",
		productID = Registry2:Get("Queen of Hearts Gift").ProductId,
		gamepassID = RobuxSets.QueenOfHearts.GamepassId
	},
	["French Luxury Set"] = {
		giftName = "French Luxury Set Gift",
		displayName = RobuxSets.FrenchLuxuryBag.Name,
		statName = "FrenchLuxuryBagProps",
		productID = Registry2:Get("French Luxury Set Gift").ProductId,
		gamepassID = RobuxSets.FrenchLuxuryBag.GamepassId
	},
	["Sweet Berry Set"] = {
		giftName = "Sweet Berry Set Gift",
		displayName = RobuxSets.SweetBerrySet.Name,
		statName = "SweetBerryProps",
		productID = Registry2:Get("Sweet Berry Set Gift").ProductId,
		gamepassID = RobuxSets.SweetBerrySet.GamepassId
	},
	SeasonalTier1 = {
		giftName = "Seasonal Currency Tier 1 Gift",
		displayName = "Seasonal Currency Tier 1",
		statName = "SeasonalTier1",
		productID = Registry2:Get("SeasonalTier1Gift").ProductId,
		currency = true
	},
	SeasonalTier2 = {
		giftName = "Seasonal Currency Tier 2 Gift",
		displayName = "Seasonal Currency Tier 2",
		statName = "SeasonalTier2",
		productID = Registry2:Get("SeasonalTier2Gift").ProductId,
		currency = true
	},
	SeasonalTier3 = {
		giftName = "Seasonal Currency Tier 3 Gift",
		displayName = "Seasonal Currency Tier 3",
		statName = "SeasonalTier3",
		productID = Registry2:Get("SeasonalTier3Gift").ProductId,
		currency = true
	},
	SeasonalTier4 = {
		giftName = "Seasonal Currency Tier 4 Gift",
		displayName = "Seasonal Currency Tier 4",
		statName = "SeasonalTier4",
		productID = Registry2:Get("SeasonalTier4Gift").ProductId,
		currency = true
	},
	SeasonalTier5 = {
		giftName = "Seasonal Currency Tier 5 Gift",
		displayName = "Seasonal Currency Tier 5",
		statName = "SeasonalTier5",
		productID = Registry2:Get("SeasonalTier5Gift").ProductId,
		currency = true
	}
}
local v9 = {
	GetGiftablePlayers = GetRemoteFunction("GetGiftablePlayers"),
	GiftPlayer = GetRemoteFunction("BuyGift"),
	GiftReceived = GetRemoteEvent("GiftReceived")
}
local v10 = {
	"MonthlyVIPProps",
	"PermVIPProps",
	"CustomMakeupProps",
	"RunFasterProps",
	"IncreasedItemLimitProps",
	"x2MoneyProps",
	"MaterialsProps",
	"LuxuryDressProps",
	"FuturisticSuitProps",
	"FrenchLuxuryBagProps",
	"RichGirlSetProps",
	"DenimSetProps",
	"MoongazerSetProps",
	"QueenOfHeartsProps",
	"HauntingBeautyProps",
	"DiamondPassProps",
	"SweetBerryProps",
	"SeasonalTier1",
	"SeasonalTier2",
	"SeasonalTier3",
	"SeasonalTier4",
	"SeasonalTier5"
}
local v11 = { "Money", Current.Currency }

local function setupCard(player)
	local clone = Shop.GiftingTemplate:Clone()
	clone.Name = player.Name
	clone.Username.Text = "@" .. player.Name
	clone.DisplayName.Text = player.DisplayName
	clone.Player.Image = Players:GetUserThumbnailAsync(
		player.UserId,
		Enum.ThumbnailType.HeadShot,
		Enum.ThumbnailSize.Size180x180
	)
	clone.Visible = false
	ButtonHandler(clone.Gift, function()
		PromptControl.promptGiftConfirm(player.Name, v6, v4, v4.productID, clone, currency)
	end)
	clone.Parent = gifting.Content
	table.insert(clones, clone)
end

function PromptControl.promptGiftConfirm(player: string, giftType: string, giftData, productID: number, card, isCurrency: boolean)
	giftPrompt.Desc.Text = "Are you sure you want to gift: " .. player .. "?"
	v5 = {
		player = player,
		giftType = giftType,
		giftData = giftData,
		productID = productID,
		card = card,
		isCurrency = isCurrency
	}
	Spring.target(giftPrompt, 1, 3, { Position = UDim2.fromScale(0.5, 0.5) })
end

function PromptControl.promptGift(p: string, flag: boolean?)
	if playerAddedConnection then
		playerAddedConnection:Disconnect()
	end

	if playerRemovingConnection then
		playerRemovingConnection:Disconnect()
	end

	local v12, diamondPassProps

	if flag then
		v12 = {
			giftName = "Diamond Baddie Pass Gift",
			displayName = "Diamond Baddie Pass",
			statName = "DiamondPassProps",
			productID = Registry2:Get("Diamond Baddie Pass - Gifting Prop").ProductId
		}
		diamondPassProps = v.Data.Stats.DiamondPassProps
	else
		v12 = v8[p]
		diamondPassProps = v.Data.Stats[v12.statName]
	end

	v4 = v12
	currency = v12.currency or false
	gifting:SetAttribute("currentStat", v12.statName)
	gifting:SetAttribute("propTxt", v12.displayName .. " Gift Props: ")
	gifting.BuyProps:SetAttribute("ProductID", v12.productID)
	gifting.PropsCounter.Text = gifting:GetAttribute("propTxt") .. diamondPassProps

	local function populatePlayerList(p2)
		local players

		if currency then
			players = Players:GetPlayers()
		else
			players = v9.GetGiftablePlayers:InvokeServer(v12.giftName, v12.giftName)
		end

		for _, v13 in clones do
			v13.Visible = false
		end

		if p2 then
			for _, v13 in clones do
				if v13.Name ~= p2.Name then
					continue
				end

				table.remove(v7, table.find(v7, p2.Name))
				v13:Destroy()
				return
			end
		else
			for _, player in players do
				if player.Name ~= LocalPlayer.Name and gifting.Content:FindFirstChild(player.Name) then
					gifting.Content[player.Name].Visible = true
				end
			end
		end
	end

	populatePlayerList()
	Spring.target(gifting, 1, 3, { Position = UDim2.fromScale(0.5, 0.5) })
	v6 = p
	playerAddedConnection = Players.PlayerAdded:Connect(function(_)
		task.wait(1)
		populatePlayerList()
	end)
	playerRemovingConnection = Players.PlayerRemoving:Connect(function(player)
		task.wait(1)
		populatePlayerList(player)
	end)
end

function PromptControl.promptConfirm(p: string, p2: number, p3: string)
	v2 = p3
	v3 = p
	prompt.Desc.Text = "Do you want to complete this purchase for $" .. p2 .. "?"
	PromptControl.toggle(true)
end

function PromptControl.toggle(flag: boolean)
	Spring.target(prompt, 1, 3, {
		Position = UDim2.fromScale(0.5, flag and 0.5 or -0.5)
	})
end

function PromptControl.init()
	ButtonHandler(prompt.Options.Buy, function()
		local v12 = remoteFunction:InvokeServer(v3)
		local v13 = Registry:Get(v3)
		local success = v12.Success
		local response = v12.Response
		PromptControl.toggle(false)

		if success then
			Sound.byName("PurchaseSuccess")({ Parent = workspace })
			NotificationController:Notify(response, 2)

			if v2 == "Clothing" then
				if pages:WaitForChild("ClothingSet").Content:FindFirstChild(v3) then
					local clothingSet = pages:WaitForChild("ClothingSet")
					clothingSet.Content[v3].Owned.Visible = true
				end

				if pages:WaitForChild("Clothing").Content:FindFirstChild(v3) then
					local clothing = pages:WaitForChild("Clothing")
					clothing.Content[v3].Owned.Visible = true
					local clothing_2 = pages:WaitForChild("Clothing")
					clothing_2.Content[v3].Buttons.Buy.Label.Text = "Owned"
				end
			elseif v2 == "PosePack" then
				return
			end
		else
			Sound.byName("PurchaseFail")({ Parent = workspace })
			NotificationController:Notify(response, 2)

			if v13 and v13.Metadata and v13.Metadata.Currency and not table.find(v11, v13.Metadata.Currency) then
				return
			end

			Currency:updatePage(
				playerGui:WaitForChild("Shop"):WaitForChild("Background"):WaitForChild("Pages"):WaitForChild("Currency"),
				Current and v13.Metadata.Currency == Current.Currency and "Seasonal" or "Money"
			)
			PageControl.swapPage("Currency")
		end
	end)
	ButtonHandler(prompt.Options.Cancel, function()
		PromptControl.toggle(false)
	end)
	ButtonHandler(gifting.BuyProps, function()
		if not gifting.BuyProps:GetAttribute("ProductID") then
			return
		end

		MarketplaceService:PromptProductPurchase(LocalPlayer, gifting.BuyProps:GetAttribute("ProductID"))
	end)
	ButtonHandler(gifting.Close, function()
		v6 = nil
		v5 = {
			player = nil,
			giftType = nil,
			giftData = nil,
			productID = nil,
			card = nil,
			isCurrency = nil
		}
		Spring.target(gifting, 1, 3, { Position = UDim2.fromScale(0.5, -0.5) })
	end)

	for _, button in giftPrompt.Options:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		local v12 = button
		ButtonHandler(button, function()
			Spring.target(giftPrompt, 1, 3, { Position = UDim2.fromScale(0.5, -0.5) })

			if v12.Name == "Buy" then
				if not Players:FindFirstChild(v5.player) then
					return
				end

				local v13 = v9.GiftPlayer:InvokeServer(Players:FindFirstChild(v5.player), v4.giftName)

				if v13.Success then
					NotificationController:Notify("Successfully gifted!")

					if v4.isCurrency then
						v5.card.Visible = false
					end
				else
					NotificationController:Notify(v13.Response, nil, "Error")

					if v13.Response == "Not enough props." then
						MarketplaceService:PromptProductPurchase(LocalPlayer, v5.productID)
					end
				end
			end

			v5 = {
				player = nil,
				giftType = nil,
				giftData = nil,
				productID = nil,
				card = nil
			}
		end)
	end

	for _, v12 in v10 do
		local v13 = v12
		v:ListenToChange("Stats." .. v12, function(p, _)
			if gifting:GetAttribute("currentStat") == v13 then
				gifting.PropsCounter.Text = gifting:GetAttribute("propTxt") .. p
			end
		end)
	end

	prompt2.Event:Connect(function(p: string, flag: boolean?)
		PromptControl.promptGift(p, flag)
	end)
	v9.GiftReceived.OnClientEvent:Connect(function(p: string, p2: string, image: string)
		whenGifted.TextLabel.Text = p .. " has gifted you " .. p2 .. "!"
		local _, _ = pcall(function()
			whenGifted.Inner.Star.Image = image
		end)
		Spring.target(whenGifted, 1, 3, { Position = UDim2.fromScale(0.5, 0.5) })
	end)
	ButtonHandler(whenGifted.Close, function()
		Spring.target(whenGifted, 1, 3, { Position = UDim2.fromScale(0.5, -0.5) })
	end)

	for _, v12 in Players:GetPlayers() do
		setupCard(v12)
	end

	Players.PlayerAdded:Connect(setupCard)
end

return PromptControl