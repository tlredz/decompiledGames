local parentModule = require(script.Parent)
local LocalPlayer = game.Players.LocalPlayer
local CommunityStoresRemoteFunction = game.ReplicatedStorage.Events:WaitForChild("CommunityStoresRemoteFunction")
local ViewStoreHandler = require(script.Parent.ViewStoreHandler)
require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local ContentProvider = game:GetService("ContentProvider")
game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")
local communityStores = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores")
local scriptTemplates = communityStores:WaitForChild("ScriptTemplates")
local holder = communityStores:WaitForChild("Holder")
local frames = holder:WaitForChild("Main"):WaitForChild("Frames")
local homePage = frames:WaitForChild("HomePage")
local createStoreSplashScreen = frames:WaitForChild("CreateStoreSplashScreen")
local displayParts = createStoreSplashScreen:WaitForChild("DisplayParts")
local part1 = displayParts:WaitForChild("Part1")
local part2 = displayParts:WaitForChild("Part2")
local myStores = part1:WaitForChild("MyStores")

function DisplayMyStores()
	for _, guiObject in pairs(myStores.List:GetChildren()) do
		if guiObject:IsA("GuiObject") and guiObject ~= myStores.List.GoToCreationButton then
			guiObject:Destroy()
		end
	end

	local v = CommunityStoresRemoteFunction:InvokeServer({
		Action = "SearchStores",
		SearchBody = {
			Owner = LocalPlayer.UserId,
			SortType = "Most Popular",
			AllowUnpublishedStores = true,
			AllowBannedStores = true
		}
	})

	for _, v2 in pairs(v.Result or {}) do
		local storeButton = parentModule:CreateStoreButton(v2)
		storeButton.Size = UDim2.fromScale(0.75, 1)
		storeButton.SizeConstraint = Enum.SizeConstraint.RelativeYY
		storeButton.Parent = myStores.List
	end

	local v2 = CommunityStoresRemoteFunction:InvokeServer({
		Action = "GetIncomingStoreTransferRequests"
	})

	if v2 and v2.Success and v2.Result and #v2.Result > 0 then
		local v3 = {}
		local storeIds = {}

		for _, v4 in pairs(v2.Result) do
			if not v4.StoreId then
				continue
			end

			v3[v4.StoreId] = v4
			table.insert(storeIds, v4.StoreId)
		end

		local v4 = CommunityStoresRemoteFunction:InvokeServer({
			Action = "SearchStores",
			SearchBody = { FromStoreIds = storeIds, AllowUnpublishedStores = true }
		})

		for _, v5 in pairs(v4.Result or {}) do
			local v6 = v3[v5.Id]
			local v7 = v5
			local storeButton = parentModule:CreateStoreButton(v5, function()
				ModalPrompt.Prompt({
					Title = "Store ownership transfer",
					Text = `<b>{v6 and v6.FromUsername or "[Username N/A]"}</b> wants to transfer ownership of this store to you.\n\nWould you like to accept?`,
					Buttons = {
						{ Text = "Later" },
						{
							Text = "Decline",
							OnClick = function()
								local v8 = CommunityStoresRemoteFunction:InvokeServer({
									Action = "DeclineStoreOwnershipTransfer",
									StoreId = v7.Id
								})
								game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v8 and v8.Message or "An error occurred. Please try again.")
								DisplayMyStores()
							end
						},
						{
							Text = "Accept",
							OnClick = function()
								local v8 = CommunityStoresRemoteFunction:InvokeServer({
									Action = "AcceptStoreOwnershipTransfer",
									StoreId = v7.Id
								})
								game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v8 and v8.Message or "An error occurred. Please try again.")
								DisplayMyStores()
							end
						}
					}
				})
			end)
			local clone = scriptTemplates.Assets.StoreButtonRedBanner:Clone()
			clone.TextLabel.Text = "INCOMING TRANSFER"
			clone.Parent = storeButton.StoreImage
			storeButton.Size = UDim2.fromScale(0.75, 1)
			storeButton.SizeConstraint = Enum.SizeConstraint.RelativeYY
			storeButton.Parent = myStores.List
		end
	end
end

createStoreSplashScreen:GetPropertyChangedSignal("Visible"):Connect(function()
	if createStoreSplashScreen.Visible then
		Analytics.FunnelStep("StoreCreation", "ReachedCreateSplash", Analytics.UserSession())
		displayParts.CanvasPosition = Vector2.new(0, 0)
		DisplayMyStores()
	end
end)
homePage.CreateNewStore.Activated:Connect(function()
	parentModule:DisplayFrame(createStoreSplashScreen)
end)
createStoreSplashScreen.Back.Activated:Connect(function()
	parentModule:DisplayFrame(homePage)
end)
local v = true
myStores.List.GoToCreationButton.Activated:Connect(function()
	if not v then
		return
	end

	v = false
	task.delay(1, function()
		v = true
	end)
	local v2 = displayParts.Part2.ScrollLocation.AbsolutePosition.Y - displayParts.AbsolutePosition.Y
	local v3 = displayParts.CanvasPosition.Y + v2
	TweenService:Create(displayParts, TweenInfo.new(1, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut), {
		CanvasPosition = Vector2.new(0, v3)
	}):Play()
end)
part2.BackToTop.Activated:Connect(function()
	if not v then
		return
	end

	v = false
	task.delay(1, function()
		v = true
	end)
	TweenService:Create(displayParts, TweenInfo.new(1, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut), {
		CanvasPosition = Vector2.new(0, 0)
	}):Play()
end)
part2.CreateStoreButton.Activated:Connect(function()
	if not LocalPlayer:IsInGroup(15102943) then
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Join the <b>Catalog Avatar Creator</b> group to create a store!")
	end

	local v2 = CommunityStoresRemoteFunction:InvokeServer({ Action = "CreateNewStore" })

	if not v2.Success then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v2.Message)
		return
	end

	ViewStoreHandler:LoadStore(v2.Result.Id)
	ViewStoreHandler:ToggleEditMode(true)
end)
holder:GetPropertyChangedSignal("Visible"):Connect(function()
	if holder.Visible and not script:GetAttribute("PreloadedCSSS") then
		script:SetAttribute("PreloadedCSSS", true)
		ContentProvider:PreloadAsync(createStoreSplashScreen:GetDescendants())
	end
end)
return {}