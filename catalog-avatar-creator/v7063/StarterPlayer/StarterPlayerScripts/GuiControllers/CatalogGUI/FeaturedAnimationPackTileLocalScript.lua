local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local PurchasePrompter = require(game.ReplicatedStorage.CatalogModule.PurchasePrompter)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local ids = {}
local v = {}
pcall(function()
	local v2 = game.ReplicatedStorage.Data.Projections.GetAnimPacksConfig:InvokeServer("featured_animation_packs")

	if v2 then
		for _, v3 in pairs(v2) do
			if v3.NotOnRenderTile then
				continue
			end

			table.insert(ids, v3.Id)
			v[v3.Id] = v3
		end
	end
end)
local batchItemDetails = ItemDetailsFetcher:GetBatchItemDetails(ids, Enum.AvatarItemType.Bundle, 3) or {}
local batchItemDetails2 = {}

for _, batchItemDetail in pairs(batchItemDetails) do
	if not batchItemDetail.IsOffSale then
		table.insert(batchItemDetails2, batchItemDetail)
	end
end

local catalog = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI"):WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Catalog")
local searchBox = catalog:WaitForChild("TopLeft"):WaitForChild("SearchBox")
local mainCatalogDisplayList = catalog:WaitForChild("MainFrames"):WaitForChild("MainCatalogDisplayList")
local uiListLayout = mainCatalogDisplayList:WaitForChild("UIListLayout")
local featuredAnimationPackRenderTile = mainCatalogDisplayList:WaitForChild("FeaturedAnimationPackRenderTile")
local nextNode = featuredAnimationPackRenderTile.Next
featuredAnimationPackRenderTile.Visible = true
local v2 = {}

local function DisplayAnimationPack(data)
	for _, connection in pairs(v2) do
		connection:Disconnect()
	end

	table.clear(v2)

	if not data then
		featuredAnimationPackRenderTile.Visible = false
		return
	end

	featuredAnimationPackRenderTile.TextLabel.Text = data.Name
	featuredAnimationPackRenderTile.Buy.Text = CatalogModule:GetPriceLabelTextFromItemDetails(data, true)

	if CatalogModule:IsPlayerWearingBundle(game.Players.LocalPlayer, data.Id) then
		featuredAnimationPackRenderTile.Try.Text = "Take Off"
	else
		featuredAnimationPackRenderTile.Try.Text = "Try On"
	end

	CreateCharacterModel(data.BundledItems, data.Id)
	table.insert(v2, featuredAnimationPackRenderTile.Buy.Activated:Connect(function()
		PurchasePrompter:PromptItemPurchase(data.Id, Enum.AvatarItemType.Bundle)
	end))
	table.insert(v2, featuredAnimationPackRenderTile.Try.Activated:Connect(function()
		if featuredAnimationPackRenderTile.Try.Text == "Try On" then
			featuredAnimationPackRenderTile.Try.Text = "Take Off"
			CatalogModule:TryItem(data.Id, Enum.AvatarItemType.Bundle, nil, data)
			local v3 = v[data.Id]

			if v3 and v3.Accessories then
				for _, accessory in pairs(v3.Accessories) do
					CatalogModule:TryItem(
						accessory.Id,
						Enum.AvatarItemType.Asset,
						Enum.AssetType:FromName(accessory.AssetType)
					)
				end
			end
		else
			featuredAnimationPackRenderTile.Try.Text = "Try On"
			CatalogModule:TakeOffItem(data.Id, Enum.AvatarItemType.Bundle)
			local v3 = v[data.Id]

			if v3 and v3.Accessories then
				for _, accessory in pairs(v3.Accessories) do
					CatalogModule:TakeOffItem(accessory.Id)
				end
			end
		end
	end))
end

function CreateCharacterModel(items, p: number?)
	featuredAnimationPackRenderTile.ViewportFrame.WorldModel:ClearAllChildren()
	local humanoidDescriptionFromUserId = game.Players:GetHumanoidDescriptionFromUserId(game.Players.LocalPlayer.UserId)

	for _, item in pairs(items) do
		if item.AssetType then
			humanoidDescriptionFromUserId[item.AssetType] = item.Id
		end
	end

	local v3 = v[p]

	if v3 and v3.Accessories then
		local accessories = humanoidDescriptionFromUserId:GetAccessories(true)

		for _, accessory in pairs(v3.Accessories) do
			local AvatarEditorService = game:GetService("AvatarEditorService")
			local v4 = {
				AccessoryType = AvatarEditorService:GetAccessoryType(Enum.AvatarAssetType:FromName(accessory.AssetType)),
				AssetId = accessory.Id,
				Order = accessory.Order or nil,
				IsLayered = accessory.IsLayered or false
			}
			table.insert(accessories, v4)
		end

		humanoidDescriptionFromUserId:SetAccessories(accessories, true)
		local clone = humanoidDescriptionFromUserId:Clone()
		clone.Parent = workspace
	end

	local humanoidModelFromDescription = game.Players:CreateHumanoidModelFromDescription(
		humanoidDescriptionFromUserId,
		Enum.HumanoidRigType.R15,
		Enum.AssetTypeVerification.Always
	)
	local humanoid = humanoidModelFromDescription:WaitForChild("Humanoid")
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local humanoidRootPart = humanoidModelFromDescription:WaitForChild("HumanoidRootPart")
	humanoidRootPart.Anchored = true
	featuredAnimationPackRenderTile.ViewportFrame.WorldModel:ClearAllChildren()
	humanoidModelFromDescription.Parent = featuredAnimationPackRenderTile.ViewportFrame.WorldModel
	local currentCamera = featuredAnimationPackRenderTile.ViewportFrame.CurrentCamera
		or Instance.new("Camera", featuredAnimationPackRenderTile.ViewportFrame)
	featuredAnimationPackRenderTile.ViewportFrame.CurrentCamera = currentCamera
	local v4 = humanoidRootPart.CFrame * CFrame.fromEulerAngles(0, math.rad(v3.CamRotation or 0), 0)
	local position = (v4 + v4.lookVector * 5 + v4.rightVector * 1).Position
	local v5 = humanoidRootPart.Position + humanoidRootPart.CFrame.rightVector * (v3.CamOffsetX or 0)
	currentCamera.CameraType = Enum.CameraType.Scriptable
	currentCamera.CFrame = CFrame.lookAt(position, v5)
	task.defer(function()
		local animate = humanoidModelFromDescription:WaitForChild("Animate")
		local idle = animate:WaitForChild("idle")
		local run = animate:WaitForChild("run")
		local animation1 = idle:FindFirstChild("Animation1") or idle:FindFirstChildOfClass("Animation")
		local animation = run:FindFirstChildOfClass("Animation")
		local track = humanoidModelFromDescription.Humanoid.Animator:LoadAnimation(animation1)
		track.Looped = true
		track.Priority = Enum.AnimationPriority.Action
		local track2 = humanoidModelFromDescription.Humanoid.Animator:LoadAnimation(animation)
		track2.Looped = true
		track2.Priority = Enum.AnimationPriority.Action
		local count = 0
		local total = 5
		local RunService = game:GetService("RunService")
		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
			total += dt

			if total >= 5 then
				total = 0
				count += 1

				if count % 2 == 0 then
					track:Play()
					track2:Stop()
				else
					track2:Play()
					track:Stop()
				end
			end
		end)
		table.insert(v2, heartbeatConnection)
		humanoidModelFromDescription.Destroying:Once(function()
			heartbeatConnection:Disconnect()
		end)
	end)
	return humanoidModelFromDescription
end

local categories = catalog:WaitForChild("Categories")
local animations = categories:WaitForChild("Main"):WaitForChild("Animations")
local featured = categories:WaitForChild("Main"):WaitForChild("Featured")

local function UpdateVisibility()
	local v3 = string.gsub(searchBox.Text, "%s", "") == ""
	local visible = animations and animations.SelectedLine.Visible or featured and featured.SelectedLine.Visible
	local v4 = (uiListLayout:GetAttribute("ItemsPerRow") or 0) > 4
	featuredAnimationPackRenderTile.Visible = #batchItemDetails2 > 0 and v3 and visible and v4
end

searchBox.FocusLost:Connect(function()
	UpdateVisibility()
end)
animations.SelectedLine:GetPropertyChangedSignal("Visible"):Connect(UpdateVisibility)
featured.SelectedLine:GetPropertyChangedSignal("Visible"):Connect(UpdateVisibility)
uiListLayout:GetAttributeChangedSignal("ItemsPerRow"):Connect(UpdateVisibility)
local v3 = 0
featuredAnimationPackRenderTile:GetPropertyChangedSignal("Visible"):Connect(function()
	if featuredAnimationPackRenderTile.Visible and #batchItemDetails2 > 0 then
		v3 = math.random(1, #batchItemDetails2)
		DisplayAnimationPack(batchItemDetails2[v3])
	end
end)
nextNode.Activated:Connect(function()
	if #batchItemDetails2 == 0 then
		return
	end

	v3 = v3 % #batchItemDetails2 + 1
	DisplayAnimationPack(batchItemDetails2[v3])
end)
UpdateVisibility()