local parentModule = require(script.Parent)
local LocalPlayer = game.Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
local CommunityStoresRemoteFunction = game.ReplicatedStorage.Events:WaitForChild("CommunityStoresRemoteFunction")
require(game.ReplicatedStorage.CatalogModule)
local frames = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores"):WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Frames")
local viewTopBidders = frames:WaitForChild("ViewTopBidders")
local sponsorStore = frames:WaitForChild("SponsorStore")
local topBidders = viewTopBidders:WaitForChild("Display"):WaitForChild("TopBidders")
local list = topBidders:WaitForChild("List")
local currentSponsorPoolStatistics = viewTopBidders:WaitForChild("Display"):WaitForChild("CurrentSponsorPoolStatistics")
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

local function DisplayTopBidders()
	local v = true
	local v2 = {}
	local v3 = 1

	for _, child in pairs(list:GetChildren()) do
		if child.Name == "TopBidderCard" then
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
				Action = "GetTopBidders",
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
					list.NoSponsorsNotice.Visible = true
				else
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire("There are no more pages.")
				end
			else
				for _, child in pairs(list:GetChildren()) do
					if child.Name == "TopBidderCard" then
						child:Destroy()
					end
				end

				for k, v5 in pairs(v4) do
					local clone = list.UIListLayout.TopBidderCard:Clone()
					clone.BackgroundTransparency = 1 - k % 2
					clone.LayoutOrder = k
					clone.TextLabel.Text = `Store: {v5.Name}\nDaily Bid: {v5.Bids or "N/A"} Token{v5.Bids == 1 and "" or "s"}`
					clone.StoreImage.Image = `rbxthumb://type={v5.ImageType or "Asset"}&id={v5.Image or 0}&w=150&h=150`
					clone.Parent = list
				end

				v3 = batchNumber
				topBidders.PageSelector.TextLabel.Text = `Page {v3}`
			end
		end

		task.wait(0.1)
		v = true
	end

	GoToPage(1)
	table.insert(connections, topBidders.PageSelector.Next.Activated:Connect(function()
		GoToPage(v3 + 1)
	end))
	table.insert(connections, topBidders.PageSelector.Previous.Activated:Connect(function()
		GoToPage(math.max(v3 - 1, 1))
	end))
end

local visibleChangedConnection = nil
visibleChangedConnection = viewTopBidders:GetPropertyChangedSignal("Visible"):Connect(function()
	if viewTopBidders.Visible then
		visibleChangedConnection:Disconnect()
		DisplayTopBidders()
	end
end)
viewTopBidders.Back.Activated:Connect(function()
	parentModule:DisplayFrame(sponsorStore)
	Clear()
end)
sponsorStore.List.ViewTopBidders.Activated:Connect(function()
	parentModule:DisplayFrame(viewTopBidders)
	currentSponsorPoolStatistics.Text = sponsorStore.List.CurrentSponsorPoolStatistics.Text
end)
return {}