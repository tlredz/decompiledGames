local EmotesAndPosesModuleScript = { Connections = {} }
local photoshootStudio = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PhotoshootStudio")
local scriptTemplates = photoshootStudio:WaitForChild("ScriptTemplates")
local PhotoshootStudioMain = require(script.Parent.Parent.PhotoshootStudioMain)
require(game.ReplicatedStorage.CatalogModule)
require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local AvatarEditorService = game:GetService("AvatarEditorService")
local CollectionService = game:GetService("CollectionService")
game:GetService("TweenService")
local emotesAndAnimPacks = photoshootStudio:WaitForChild("Holder"):WaitForChild("OptionFrames"):WaitForChild("EmotesAndAnimPacks")
local resultsList = emotesAndAnimPacks:WaitForChild("ResultsList")

local function UpdateTileHighlights()
	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		local selectedStroke = v:FindFirstChild("SelectedStroke")

		if selectedStroke then
			selectedStroke.Enabled = v:GetAttribute("ItemId") == PhotoshootStudioMain.SelectedAnimationItemId
		end
	end
end

PhotoshootStudioMain.AnimationChanged.Event:Connect(UpdateTileHighlights)

local function ToggleAnimation(id: number, fn) -- 2 equivalent calls inferred from this helper
	if PhotoshootStudioMain.SelectedAnimationItemId == id then
		PhotoshootStudioMain:StopAnimation()
		return
	end

	local v = fn()

	if v then
		PhotoshootStudioMain:PlayAnimation(v, id)
	end
end

local v = ""

function SelectCategory(p)
	v = p

	for _, button in pairs(emotesAndAnimPacks.CategorySelection:GetChildren()) do
		if not button:IsA("GuiButton") then
			continue
		end

		local visible = button.Name == p
		button.SelectedLine.Visible = visible
		button.FontFace = Font.new(
			button.FontFace.Family,
			visible and Enum.FontWeight.SemiBold or Enum.FontWeight.Regular,
			button.FontFace.Style
		)
	end

	emotesAndAnimPacks.SearchBox.Text = ""
	emotesAndAnimPacks.SearchBox.PlaceholderText = `Search for {p == "Anim Packs" and "a pack..." or "an emote..."}`
	LoadSearchResults()
end

for _, button in pairs(emotesAndAnimPacks.CategorySelection:GetChildren()) do
	if not button:IsA("GuiButton") then
		continue
	end

	local v2 = button
	button.Activated:Connect(function()
		SelectCategory(v2.Name)
	end)
end

function SetupOptionsFrameToggling(instance)
	local clone = scriptTemplates.OptionsFrame:Clone()
	clone.Parent = instance.ItemImage
	instance:SetAttribute("OptionsOpen", false)
	instance:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
		if not instance:GetAttribute("OptionsOpen") then
			instance.ItemImage.OptionsFrame:TweenPosition(
				UDim2.new(0.5, 0, 1.5, 0),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quint,
				0.35,
				true
			)
			return
		end

		instance.ItemImage.OptionsFrame.Position = UDim2.new(1.5, 0, 0.5, 0)
		instance.ItemImage.OptionsFrame:TweenPosition(
			UDim2.new(0.5, 0, 0.5, 0),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Back,
			0.35,
			true
		)
	end)
	instance.Activated:Connect(function()
		instance:SetAttribute("OptionsOpen", not instance:GetAttribute("OptionsOpen"))

		if instance:GetAttribute("OptionsOpen") then
			for _, child in pairs(resultsList:GetChildren()) do
				if child ~= instance and child:GetAttribute("OptionsOpen") then
					child:SetAttribute("OptionsOpen", false)
				end
			end
		end
	end)
end

local function GetAnimationFromAnimateScript(p, childName)
	local humanoidModelFromDescription = game.Players:CreateHumanoidModelFromDescription(
		p,
		Enum.HumanoidRigType.R15,
		Enum.AssetTypeVerification.Always
	)
	local animation = humanoidModelFromDescription:FindFirstChild("Animate"):FindFirstChild(childName):FindFirstChildOfClass("Animation")
	animation.Parent = script
	humanoidModelFromDescription:Destroy()
	return animation
end

function DisplayItem(data)
	local clone = scriptTemplates.EmotesListItem:Clone()
	clone:SetAttribute("ItemId", data.Id)
	clone.ItemName.Text = data.Name
	clone.ItemImage.Image = `rbxthumb://type={data.ItemType == "Bundle" and "BundleThumbnail" or data.ItemType}&id={data.Id}&w=150&h=150`
	clone.ItemImage.ViewDetails.Activated:Connect(function()
		game.ReplicatedStorage.Events.ClientViewItemDetails:Fire(data.Id, Enum.AvatarItemType:FromName(data.ItemType))
	end)
	clone.SecondaryActivated:Connect(function()
		game.ReplicatedStorage.Events.ClientViewItemDetails:Fire(data.Id, Enum.AvatarItemType.Asset)
	end)

	if data.AssetType == "EmoteAnimation" then
		clone.Activated:Connect(function()
			local function fn()
				return game.ReplicatedStorage.InsertedAnimations:FindFirstChild(data.Id)
					or game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
						Action = "InsertEmoteAnimation",
						Id = data.Id
					})
			end

			ToggleAnimation(data.Id, fn) -- inferred equivalent call
		end)
	elseif data.BundleType == "Animations" then
		clone.Activated:Connect(function()
			local success, result = pcall(function()
				for _, bundledItem in pairs(data.BundledItems) do
					if bundledItem.AssetType == Enum.AssetType.IdleAnimation.Name then
						return bundledItem.Id
					end
				end
			end)

			if success and result then
				local function fn()
					return game.ReplicatedStorage.InsertedAnimations:FindFirstChild(result)
						or game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
							Action = "InsertEmoteAnimation",
							Id = result
						})
				end

				ToggleAnimation(data.Id, fn) -- inferred equivalent call
			else
				warn("Get AnimPack Animation Success:", success, "Response:", result)
			end
		end)
	end

	CollectionService:AddTag(clone, script:GetFullName())
	clone.Parent = resultsList
end

function LoadSearchResults()
	emotesAndAnimPacks.LoadingOverlay.Visible = true
	Clear()
	local catalogSearchParams = CatalogSearchParams.new()
	catalogSearchParams.SearchKeyword = emotesAndAnimPacks.SearchBox.Text or ""
	catalogSearchParams.AssetTypes = v ~= "Emotes" and {} or { Enum.AvatarAssetType.EmoteAnimation } or {}
	catalogSearchParams.BundleTypes = v ~= "Anim Packs" and {} or { Enum.BundleType.Animations } or {}
	catalogSearchParams.IncludeOffSale = true
	local catalog = AvatarEditorService:SearchCatalog(catalogSearchParams)

	local function LoadCurrentPage()
		for _, v2 in pairs(catalog:GetCurrentPage()) do
			DisplayItem(v2)
		end

		UpdateTileHighlights()
	end

	LoadCurrentPage()
	local v2 = true
	table.insert(
		EmotesAndPosesModuleScript.Connections,
		resultsList:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if
				math.round(resultsList.CanvasPosition.Y + resultsList.AbsoluteSize.Y) == math.round(resultsList.AbsoluteCanvasSize.Y)
				and v2
				and not catalog.IsFinished
			then
				v2 = false
				pcall(function()
					catalog:AdvanceToNextPageAsync()
					LoadCurrentPage()
				end)
				task.wait(0.25)
				v2 = true
			end
		end)
	)
	emotesAndAnimPacks.LoadingOverlay.Visible = false
end

function Clear()
	for _, connection in pairs(EmotesAndPosesModuleScript.Connections) do
		connection:Disconnect()
	end

	table.clear(EmotesAndPosesModuleScript.Connections)

	for _, v2 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v2:Destroy()
	end
end

emotesAndAnimPacks:GetPropertyChangedSignal("Visible"):Once(function()
	SelectCategory("Emotes")
end)
emotesAndAnimPacks.SearchBox.FocusLost:Connect(LoadSearchResults)
return EmotesAndPosesModuleScript