local SponsoredOutfitsHandler = {}
local LocalPlayer = game.Players.LocalPlayer
local CommunityOutfitsRemote = game.ReplicatedStorage.Events:WaitForChild("CommunityOutfitsRemote")
require(game.ReplicatedStorage.CatalogModule)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local OutfitSerializationFunctions = require(game.ReplicatedStorage.OutfitSerializationFunctions)
pcall(function()
	local productInfoAsync = MarketplaceService:GetProductInfoAsync(game.ReplicatedStorage.Configs.CommunityOutfitSponsorTokenDevProducts:GetAttribute("1"))

	if productInfoAsync and productInfoAsync.PriceInRobux then
		game.ReplicatedStorage.Configs.CommunityOutfitSponsorTokenDevProducts:SetAttribute(
			"CostInRobuxPerToken",
			productInfoAsync.PriceInRobux
		)
	end
end)
local costInRobuxPerToken = game.ReplicatedStorage.Configs.CommunityOutfitSponsorTokenDevProducts:GetAttribute("CostInRobuxPerToken")
local sponsorOutfit = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityOutfits"):WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("SponsorOutfit")
local list = sponsorOutfit:WaitForChild("List")
local createNewSponsor = list:WaitForChild("CreateNewSponsor")
local sponsorHistory = list:WaitForChild("SponsorHistory")
local purchaseSponsorTokens = sponsorOutfit:WaitForChild("PurchaseSponsorTokens")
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

local function SetupCreateNewSponsorFrame(p)
	createNewSponsor.BidInput.TextBox.Text = ""
	createNewSponsor.DurationSlider:SetAttribute("Value", 1)

	local function UpdatePrice()
		local text = tonumber(createNewSponsor.BidInput.TextBox.Text)
		local value = createNewSponsor.DurationSlider:GetAttribute("Value")

		if not (text and value) then
			createNewSponsor.PriceCalculation.Visible = false
			return
		end

		local v = text * value
		createNewSponsor.PriceCalculation.Text = `This sponsor will cost you {NumbersUtil:addComas(v)} Token{v == 1 and "" or "s"} <i><font color="#bebebe">({NumbersUtil:addComas(text)} bids x {value} day{value == 1 and "" or "s"})</font></i>`
		createNewSponsor.PriceCalculation.Visible = true
	end

	table.insert(connections, createNewSponsor.BidInput.TextBox:GetPropertyChangedSignal("Text"):Connect(UpdatePrice))
	table.insert(connections, createNewSponsor.DurationSlider:GetAttributeChangedSignal("Value"):Connect(UpdatePrice))
	UpdatePrice()
	table.insert(connections, createNewSponsor.SponsorNow.Activated:Connect(function()
		local value = createNewSponsor.DurationSlider:GetAttribute("Value") or 0
		local v = tonumber((string.gsub(createNewSponsor.BidInput.TextBox.Text, "%D", ""))) or 0
		local v2 = p.ApprovedByModerator ~= nil
		warn("IsApproved1:", v2)

		if not v2 then
			local v3 = CommunityOutfitsRemote:InvokeServer({
				Action = "GetOutfitFromId",
				OutfitId = p.Id
			})
			v2 = v3 and v3.ApprovedByModerator and true or v2
			warn("IsApproved2:", v2)
		end

		if v2 then
			ModalPrompt.Prompt({
				Title = "Confirm sponsor?",
				Text = `Sponsor this outfit for {NumbersUtil:addComas(value)} day{value == 1 and "" or "s"} with a daily bid of {NumbersUtil:addComas(v)}?`,
				Buttons = {
					{ Text = "Cancel" },
					{
						Text = "Confirm",
						OnClick = function()
							local v3 = CommunityOutfitsRemote:InvokeServer({
								Action = "SponsorOutfit",
								OutfitId = p.Id,
								Duration = createNewSponsor.DurationSlider:GetAttribute("Value"),
								Bids = tonumber(createNewSponsor.BidInput.TextBox.Text)
							})
							game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v3.Message)

							if v3.Success then
								SponsoredOutfitsHandler:OpenSponsorMenuForOutfit(p)
							elseif v3.InsufficientSponsorTokens then
								purchaseSponsorTokens.Visible = true
							end
						end
					}
				}
			})
		else
			ModalPrompt.Prompt({
				Title = "Request approval?",
				Text = [[
This outfit needs to be approved by a moderator before it can be sponsored.

Would you like to request approval?]],
				Buttons = {
					{ Text = "Cancel" },
					{
						Text = "Request",
						OnClick = function()
							local v3 = CommunityOutfitsRemote:InvokeServer({
								Action = "RequestOutfitApproval",
								OutfitId = p.Id
							})
							game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v3.Message)
						end
					}
				}
			})
		end
	end))
end

local function DisplayCurrentSponsorPoolStatistics()
	local v = CommunityOutfitsRemote:InvokeServer({ Action = "GetSponsorPoolStatistics" })

	if not v.Success then
		list.CurrentSponsorPoolStatistics.Text = "An error occurred whilst loading current sponsor pool statistics."
		return
	end

	local totalBids = v.Result.TotalBids
	list.CurrentSponsorPoolStatistics.Text = `There {totalBids == 1 and "is" or "are"} currently {NumbersUtil:addComas(totalBids)} bid{totalBids == 1 and "" or "s"} in the sponsor pool.`
end

local function DisplaySponsorHistory(data)
	local humanDescFromPropertyValues = OutfitSerializationFunctions:CreateHumanDescFromPropertyValues(data.Items)
	local v = 0
	local v2 = true
	sponsorHistory.List.NoSponsorsNotice.Visible = false
	local v3 = {}

	local function LoadPage(value: number)
		local batchNumber = math.clamp(value, 1, 1e999)

		if batchNumber ~= v and v2 then
			v2 = false
			local v4 = v3[batchNumber]
				or CommunityOutfitsRemote:InvokeServer({
					Action = "GetSponsorshipHistory",
					OutfitId = data.Id,
					BatchNumber = batchNumber,
					BatchSize = 5
				})

			if v4.Success then
				v3[batchNumber] = v4

				for _, child in pairs(sponsorHistory.List:GetChildren()) do
					if child.Name == "SponsorCard" then
						child:Destroy()
					end
				end

				sponsorHistory.PageSelector.TextLabel.Text = `Page {batchNumber}`
				v = batchNumber

				for k, v5 in pairs(v4.Result) do
					local v6 = v5.Bids * v5.Duration
					local v7 = DateTime.fromIsoDate(v5.EndTime).UnixTimestampMillis < DateTime.now().UnixTimestampMillis
					local clone = sponsorHistory.List.UIListLayout.SponsorCard:Clone()
					clone.SponsorInfo.Text = `Spent: {NumbersUtil:addComas(v6)} Token{v6 == 1 and "" or "s"} ({NumbersUtil:addComas(v6 * costInRobuxPerToken)})\nDaily Bid: {NumbersUtil:addComas(v5.Bids)} ({v5.Bids * costInRobuxPerToken})\nDuration: {v5.Duration} day{v5.Duration == 1 and "" or "s"}\nStart Time: {DateTime.fromIsoDate(v5.StartTime):FormatLocalTime("DD MMM YYYY, h:mm A", LocalPlayer.LocaleId)}\nEnd Time: {DateTime.fromIsoDate(v5.EndTime):FormatLocalTime("DD MMM YYYY, h:mm A", LocalPlayer.LocaleId)}`
					clone.SponsorAnalytics.Text = `Impressions: {NumbersUtil:addComas(v5.Impressions or 0)}\nTry Ons: {NumbersUtil:addComas(v5.UniquePlaySessionTryOns or 0)}\nViewed Details: {NumbersUtil:addComas(v5.UniquePlaySessionViews or 0)}\nStatus: {v7 and "<font color=\"#ff0000\">Ended</font>" or "<font color=\"#00ff00\">Running</font>"}`
					clone.BackgroundTransparency = 1 - k % 2
					CollectionService:AddTag(clone, script:GetFullName())
					task.defer(function()
						local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(
							humanDescFromPropertyValues,
							Enum.HumanoidRigType[data.RigType or "R15"]
						)
						draggableVPFNPC:SetAttribute("ZoomingEnabled", false)
						draggableVPFNPC:SetAttribute("DraggingDisabled", true)
						draggableVPFNPC:SetAttribute("CameraOffsettingDisabled", true)
						draggableVPFNPC:SetAttribute("Zoom", 60)

						if clone.Parent then
							draggableVPFNPC.Parent = clone.Outfit
						else
							draggableVPFNPC:Destroy()
						end
					end)
					clone.Parent = sponsorHistory.List
				end

				if #v4.Result == 0 and batchNumber == 1 then
					sponsorHistory.List.NoSponsorsNotice.Visible = true
					return
				end
			else
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v4.Message)
			end

			v2 = true
		end
	end

	table.insert(connections, sponsorHistory.PageSelector.Next.Activated:Connect(function()
		local count = 0

		for _, child in pairs(sponsorHistory.List:GetChildren()) do
			if child.Name == "SponsorCard" then
				count += 1
			end
		end

		if count == 5 then
			LoadPage(v + 1)
		end
	end))
	table.insert(connections, sponsorHistory.PageSelector.Previous.Activated:Connect(function()
		LoadPage(v - 1)
	end))
	LoadPage(1)
end

local function UpdateTokenBalance()
	local outfitSponsorTokens = LocalPlayer:GetAttribute("OutfitSponsorTokens") or 0
	local formatted = `You have {outfitSponsorTokens} Outfit Sponsor Token{outfitSponsorTokens == 1 and "" or "s"}`
	list.SponsorTokenBalance.Text = formatted
	purchaseSponsorTokens.Options.Balance.Text = formatted
end

LocalPlayer:GetAttributeChangedSignal("OutfitSponsorTokens"):Connect(UpdateTokenBalance)
purchaseSponsorTokens:GetPropertyChangedSignal("Visible"):Once(function()
	for k, v in pairs(game.ReplicatedStorage.Configs.CommunityOutfitSponsorTokenDevProducts:GetAttributes()) do
		local layoutOrder = tonumber(k)

		if not layoutOrder then
			continue
		end

		local clone = purchaseSponsorTokens.Options.List.UIGridLayout.PurchaseOption:Clone()
		clone.TextLabel.Text = `{NumbersUtil:addComas(layoutOrder)} Token{layoutOrder == 1 and "" or "s"}\n<font color="#bebebe">{NumbersUtil:addComas(layoutOrder * costInRobuxPerToken)}</font>`
		clone.LayoutOrder = layoutOrder
		local v2 = v
		clone.Activated:Connect(function()
			MarketplaceService:PromptProductPurchase(LocalPlayer, v2)
		end)
		clone.Parent = purchaseSponsorTokens.Options.List
	end
end)
list.SponsorTokenBalance.GetMore.Activated:Connect(function()
	purchaseSponsorTokens.Visible = true
end)
purchaseSponsorTokens.Options.Exit.Activated:Connect(function()
	purchaseSponsorTokens.Visible = false
end)

function SponsoredOutfitsHandler:OpenSponsorMenuForOutfit(p)
	local v = CommunityOutfitsRemote:InvokeServer({ Action = "CheckOutfitSponsoringEligibility" })

	if not v.Success then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v.Message)
		return
	end

	Clear()
	purchaseSponsorTokens.Visible = false
	sponsorOutfit.Visible = true
	task.defer(SetupCreateNewSponsorFrame, p)
	task.defer(DisplayCurrentSponsorPoolStatistics)
	task.defer(DisplaySponsorHistory, p)
	task.defer(UpdateTokenBalance)
end

sponsorOutfit.Back.Activated:Connect(function()
	sponsorOutfit.Visible = false
end)
return SponsoredOutfitsHandler