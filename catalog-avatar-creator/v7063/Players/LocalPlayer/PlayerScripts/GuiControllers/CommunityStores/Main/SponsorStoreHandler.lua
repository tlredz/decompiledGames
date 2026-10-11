local SponsorStoreHandler = {}
local parentModule = require(script.Parent)
local ViewStoreHandler = require(script.Parent.ViewStoreHandler)
local LocalPlayer = game.Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local CommunityStoresRemoteFunction = game.ReplicatedStorage.Events:WaitForChild("CommunityStoresRemoteFunction")
require(game.ReplicatedStorage.CatalogModule)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local image = ""
local holder = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores"):WaitForChild("Holder")
local frames = holder:WaitForChild("Main"):WaitForChild("Frames")
local prompts = holder:WaitForChild("Main"):WaitForChild("Prompts")
local sponsorStore = frames:WaitForChild("SponsorStore")
local list = sponsorStore:WaitForChild("List")
local sponsorHistory = list:WaitForChild("SponsorHistory")
local list2 = sponsorHistory:WaitForChild("List")
local createNewSponsor = list:WaitForChild("CreateNewSponsor")
local purchaseSponsorTokens = prompts:WaitForChild("PurchaseSponsorTokens")
local storeInfo = frames:WaitForChild("ViewStore"):WaitForChild("StoreLayout"):WaitForChild("_StoreInfo")
pcall(function()
	local productInfoAsync = MarketplaceService:GetProductInfoAsync(game.ReplicatedStorage.Configs.CommunityStoreSponsorTokenDevProducts:GetAttribute("1"))

	if productInfoAsync and productInfoAsync.PriceInRobux then
		game.ReplicatedStorage.Configs.CommunityStoreSponsorTokenDevProducts:SetAttribute(
			"CostInRobuxPerToken",
			productInfoAsync.PriceInRobux
		)
	end
end)
local connections = {}

function Clear()
	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	connections = {}

	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v:Destroy()
	end
end

local function DisplaySponsorshipHistory(p)
	list2.NoSponsorsNotice.Visible = false
	local v = true
	local v2 = {}
	local v3 = 1

	for _, child in pairs(list2:GetChildren()) do
		if child.Name == "SponsorCard" then
			child:Destroy()
		end
	end

	local function GoToPage(batchNumber: number)
		if not v then
			return
		end

		v = false

		if v2[batchNumber] == nil then
			local v4 = CommunityStoresRemoteFunction:InvokeServer({
				Action = "GetSponsorshipHistory",
				StoreId = p.Id,
				BatchNumber = batchNumber,
				BatchSize = 5
			})

			if v4.Success and v4.Result then
				v2[batchNumber] = v4.Result
			else
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v4.Message)
			end
		end

		local v4 = v2[batchNumber]

		if v4 then
			if #v4 == 0 then
				if batchNumber == 1 then
					list2.NoSponsorsNotice.Visible = true

					for _, child in pairs(list2:GetChildren()) do
						if child.Name == "SponsorCard" then
							child:Destroy()
						end
					end
				else
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire("There are no more pages.")
				end
			else
				for _, child in pairs(list2:GetChildren()) do
					if child.Name == "SponsorCard" then
						child:Destroy()
					end
				end

				local costInRobuxPerToken = game.ReplicatedStorage.Configs.CommunityStoreSponsorTokenDevProducts:GetAttribute("CostInRobuxPerToken")

				for k, v5 in pairs(v4) do
					local v6 = DateTime.fromIsoDate(v5.EndTime).UnixTimestampMillis < DateTime.now().UnixTimestampMillis
					local clone = list2.UIListLayout.SponsorCard:Clone()
					clone.SponsorInfo.Text = `Spent: {NumbersUtil:addComas(v5.Bids * v5.Duration)} Token{v5.Bids * v5.Duration == 1 and "" or "s"} ({NumbersUtil:addComas(v5.Bids * v5.Duration * costInRobuxPerToken)})\nDaily Bid: {NumbersUtil:addComas(v5.Bids)} Token{v5.Bids == 1 and "" or "s"} ({NumbersUtil:addComas(v5.Bids * costInRobuxPerToken)})\nDuration: {v5.Duration} day{v5.Duration == 1 and "" or "s"}\nStart: {DateTime.fromIsoDate(v5.StartTime):FormatLocalTime("DD MMM YYYY, h:mm A", LocalPlayer.LocaleId)}\nEnd: {DateTime.fromIsoDate(v5.EndTime):FormatLocalTime("DD MMM YYYY, h:mm A", LocalPlayer.LocaleId)}`
					clone.SponsorAnalytics.Text = `Clicks: {NumbersUtil:addComas(v5.Clicks or 0)}\nImpressions: {NumbersUtil:addComas(v5.Impressions or 0)}\nUnique Visitors: {NumbersUtil:addComas(v5.UniqueClickers or 0)}\nUnique Sessions: {NumbersUtil:addComas(v5.UniquePlaySessionClicks or 0)}\nStatus: {v6 and "<font color=\"#ff0000\">Ended</font>" or "<font color=\"#00ff00\">Running</font>"}`
					clone.BackgroundTransparency = 1 - k % 2
					clone.StoreImage.Image = image
					clone.Parent = list2
				end

				v3 = batchNumber
				sponsorHistory.PageSelector.TextLabel.Text = `Page {v3}`
			end
		end

		task.wait(0.5)
		v = true
	end

	GoToPage(1)
	table.insert(connections, sponsorHistory.PageSelector.Next.Activated:Connect(function()
		GoToPage(v3 + 1)
	end))
	table.insert(connections, sponsorHistory.PageSelector.Previous.Activated:Connect(function()
		GoToPage(math.max(v3 - 1, 1))
	end))
end

local function DisplayCurrentSponsorPoolStatistics()
	local v = CommunityStoresRemoteFunction:InvokeServer({ Action = "GetSponsorPoolStatistics" })

	if not v.Success then
		list.CurrentSponsorPoolStatistics.Text = "Unable to load current sponsor pool statistics."
		return
	end

	local totalBids = v.Result.TotalBids or 0
	list.CurrentSponsorPoolStatistics.Text = `There {totalBids == 1 and "is" or "are"} currently {NumbersUtil:addComas(totalBids)} total bid{totalBids == 1 and "" or "s"} in the sponsor pool`
end

local function SetupCreateNewSponsorFrame(p)
	createNewSponsor.DurationSlider:SetAttribute("Value", 1)
	createNewSponsor.BidInput.TextBox.Text = ""

	local function RecalculatePrice()
		local value = createNewSponsor.DurationSlider:GetAttribute("Value") or 0
		local v = tonumber((string.gsub(createNewSponsor.BidInput.TextBox.Text, "%D", "")))

		if not (v and value) then
			createNewSponsor.PriceCalculation.Visible = false
			return
		end

		local v2 = v * value
		local _ = v2 * game.ReplicatedStorage.Configs.CommunityStoreSponsorTokenDevProducts:GetAttribute("CostInRobuxPerToken")
		createNewSponsor.PriceCalculation.Text = `This sponsor will cost you {NumbersUtil:addComas(v2)} Token{v2 == 1 and "" or "s"} <i><font color="#bebebe">({NumbersUtil:addComas(v)} bid{v == 1 and "" or "s"} x {NumbersUtil:addComas(value)} day{value == 1 and "" or "s"})</font></i>`
		createNewSponsor.PriceCalculation.Visible = true
	end

	table.insert(
		connections,
		createNewSponsor.DurationSlider:GetAttributeChangedSignal("Value"):Connect(RecalculatePrice)
	)
	table.insert(
		connections,
		createNewSponsor.BidInput.TextBox:GetPropertyChangedSignal("Text"):Connect(RecalculatePrice)
	)
	RecalculatePrice()
	table.insert(connections, createNewSponsor.SponsorNow.Activated:Connect(function()
		local duration = createNewSponsor.DurationSlider:GetAttribute("Value") or 0
		local bids = tonumber((string.gsub(createNewSponsor.BidInput.TextBox.Text, "%D", ""))) or 0
		ModalPrompt.Prompt({
			Title = "Confirm sponsor?",
			Text = `Sponsor this store for {NumbersUtil:addComas(duration)} day{duration == 1 and "" or "s"} with a daily bid of {NumbersUtil:addComas(bids)}?`,
			Buttons = {
				{ Text = "Cancel" },
				{
					Text = "Confirm",
					OnClick = function()
						local v = CommunityStoresRemoteFunction:InvokeServer({
							Action = "SponsorStore",
							StoreId = p.Id,
							Bids = bids,
							Duration = duration
						})
						game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v.Message)

						if v.Success then
							SponsorStoreHandler:OpenMenuForStore(p)
						elseif v.InsufficientSponsorTokens then
							parentModule:DisplayPrompt(purchaseSponsorTokens)
						end
					end
				}
			}
		})
	end))
end

function SponsorStoreHandler:OpenMenuForStore(p)
	parentModule:DisplayFrame(frames.Loading)
	Clear()
	image = storeInfo.StoreImage.Image
	task.defer(DisplaySponsorshipHistory, p)
	task.defer(SetupCreateNewSponsorFrame, p)
	task.defer(DisplayCurrentSponsorPoolStatistics)
	parentModule:DisplayFrame(sponsorStore)
end

storeInfo.RightAligned.SponsorStore.Activated:Connect(function()
	SponsorStoreHandler:OpenMenuForStore(ViewStoreHandler.CURRENT_STORE_INFO)
end)
sponsorStore.Back.Activated:Connect(function()
	parentModule:DisplayFrame(frames.ViewStore)
	Clear()
end)
local CommunityStoreSponsorTokenDevProducts = game.ReplicatedStorage.Configs.CommunityStoreSponsorTokenDevProducts
purchaseSponsorTokens:GetPropertyChangedSignal("Visible"):Once(function()
	for k, v in pairs(CommunityStoreSponsorTokenDevProducts:GetAttributes()) do
		if not tonumber(k) then
			continue
		end

		local layoutOrder = tonumber(k)
		local clone = purchaseSponsorTokens.Options.List.UIGridLayout.PurchaseOption:Clone()
		clone.TextLabel.Text = `{NumbersUtil:addComas(layoutOrder)} Token{layoutOrder == 1 and "" or "s"}\n<font color="#bebebe">{NumbersUtil:addComas(layoutOrder * CommunityStoreSponsorTokenDevProducts:GetAttribute("CostInRobuxPerToken"))}</font>`
		clone.LayoutOrder = layoutOrder
		clone.Parent = purchaseSponsorTokens.Options.List
		local v2 = v
		clone.Activated:Connect(function()
			MarketplaceService:PromptProductPurchase(LocalPlayer, v2)
		end)
	end
end)
purchaseSponsorTokens.Options.Exit.Activated:Connect(function()
	purchaseSponsorTokens.Visible = false
end)
list.SponsorTokenBalance.GetMore.Activated:Connect(function()
	parentModule:DisplayPrompt(purchaseSponsorTokens)
end)

local function UpdateTokenBalance() -- 1 equivalent call inferred from this helper
	local storeSponsorTokens = LocalPlayer:GetAttribute("StoreSponsorTokens") or 0
	local formatted = `You have {storeSponsorTokens} Sponsor Token{storeSponsorTokens == 1 and "" or "s"}`
	list.SponsorTokenBalance.Text = formatted
	purchaseSponsorTokens.Options.Balance.Text = formatted
end

LocalPlayer:GetAttributeChangedSignal("StoreSponsorTokens"):Connect(UpdateTokenBalance)
UpdateTokenBalance() -- inferred equivalent call
return SponsorStoreHandler