local OutfitLoaderHandler = {}
local LocalPlayer = game.Players.LocalPlayer
local VisibilityHandler = require(script.Parent.VisibilityHandler)
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local AvatarEditorService = game:GetService("AvatarEditorService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local main = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("OutfitLoaderV2"):WaitForChild("Main")
local outfitLoader = main:WaitForChild("OutfitLoader")
local outfitsList = outfitLoader:WaitForChild("OutfitsList")
local topRow = outfitLoader:WaitForChild("TopRow")
main.Visible = false
local connections = {}
local visibleChangedConnection = nil

function OutfitLoaderHandler:DisplayOutfit(p: number, p2: string, value: string, flag: boolean)
	local clone = outfitsList.UIListLayout.OutfitButton:Clone()
	clone.OutfitImage.ImageLabel.Image = `rbxthumb://type={p2}&id={p}&w=420&h=420`
	clone.OutfitName.Text = `{value or "Unnamed Outfit"}`
	clone:AddTag(script:GetFullName())
	clone.LayoutOrder = #outfitsList:GetChildren()
	clone.Parent = outfitsList
	clone.MouseEnter:Connect(function()
		TweenService:Create(
			clone.OutfitImage.ImageLabel,
			TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Size = UDim2.fromScale(1.3, 1.3) }
		):Play()
	end)
	clone.MouseLeave:Connect(function()
		TweenService:Create(
			clone.OutfitImage.ImageLabel,
			TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Size = UDim2.fromScale(1, 1) }
		):Play()
	end)
	clone.Activated:Connect(function()
		if p2 == "Avatar" then
			game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "MorphIntoPlayer",
				UserId = p
			})
		else
			local outfitDetails = AvatarEditorService:GetOutfitDetails(p)
			local rigType = Enum.HumanoidRigType[outfitDetails.PlayerAvatarType or "R15"]
			game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "EquipOutfitId",
				OutfitId = p,
				RigType = rigType
			})
		end

		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Outfit equipped", 2)
		Analytics.Log("OutfitLoaded", {
			Source = p2 == "Avatar" and "RobloxAvatar" or "RobloxOutfit"
		})
	end)

	local function InspectOutfit()
		game.ReplicatedStorage.Events.ClientInspectHumanoidDescription:Fire({
			HumanoidDescription = p2 == "Avatar" and game.Players:GetHumanoidDescriptionFromUserId(p) or game.Players:GetHumanoidDescriptionFromOutfitId(p),
			Title = value or "Unnamed Outfit"
		})
	end

	clone.MouseButton2Click:Connect(InspectOutfit)
	clone.TouchLongPress:Connect(InspectOutfit)

	if flag then
		local configOptions = clone.OutfitImage.ConfigOptions
		local configure = clone.OutfitImage.Configure
		configure.Visible = true
		clone:SetAttribute("ConfigsVisible", false)
		clone:GetAttributeChangedSignal("ConfigsVisible"):Connect(function()
			if clone:GetAttribute("ConfigsVisible") then
				configOptions.Position = UDim2.new(1.5, 0, 0.5, 0)
				configOptions.Visible = true
				configOptions:TweenPosition(
					UDim2.new(0.5, 0, 0.5, 0),
					Enum.EasingDirection.Out,
					Enum.EasingStyle.Back,
					0.35,
					true
				)
				TweenService:Create(configure, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
					AnchorPoint = Vector2.new(1, 1)
				}):Play()
			else
				configOptions:TweenPosition(
					UDim2.new(0.5, 0, 1.5, 0),
					Enum.EasingDirection.Out,
					Enum.EasingStyle.Quint,
					0.35,
					true
				)
				TweenService:Create(configure, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
					AnchorPoint = Vector2.new(1, 0)
				}):Play()
			end
		end)
		configure.Activated:Connect(function()
			clone:SetAttribute("ConfigsVisible", not clone:GetAttribute("ConfigsVisible"))
		end)
		configOptions.Rename.Visible = p2 == "Outfit"
		configOptions.Rename.Activated:Connect(function()
			clone:SetAttribute("ConfigsVisible", false)
			AvatarEditorService:PromptRenameOutfit(p)

			if AvatarEditorService.PromptRenameOutfitCompleted:Wait() == Enum.AvatarPromptResult.Success then
				local outfitDetails = AvatarEditorService:GetOutfitDetails(p)
				clone.OutfitName.Text = outfitDetails.Name
			end
		end)
		configOptions.Update.Activated:Connect(function()
			clone:SetAttribute("ConfigsVisible", false)

			if p2 == "Avatar" then
				AvatarEditorService:PromptSaveAvatar(
					LocalPlayer.Character.Humanoid:GetAppliedDescription(),
					LocalPlayer.Character.Humanoid.RigType
				)
				local _, _ = AvatarEditorService.PromptSaveAvatarCompleted:Wait()
			elseif p2 == "Outfit" then
				AvatarEditorService:PromptUpdateOutfit(
					p,
					LocalPlayer.Character.Humanoid:GetAppliedDescription(),
					LocalPlayer.Character.Humanoid.RigType
				)
				AvatarEditorService.PromptUpdateOutfitCompleted:Wait()
			end
		end)
		configOptions.Delete.Visible = p2 == "Outfit"
		configOptions.Delete.Activated:Connect(function()
			clone:SetAttribute("ConfigsVisible", false)
			AvatarEditorService:PromptDeleteOutfit(p)

			if AvatarEditorService.PromptDeleteOutfitCompleted:Wait() == Enum.AvatarPromptResult.Success then
				clone:Destroy()
			end
		end)
		configOptions.Cancel.Activated:Connect(function()
			clone:SetAttribute("ConfigsVisible", false)
		end)
		return clone
	else
		clone.OutfitImage.Configure:Destroy()
		clone.OutfitImage.ConfigOptions:Destroy()
		return clone
	end
end

function OutfitLoaderHandler:LoadOutfits(p: string, result: number?)
	OutfitLoaderHandler:Clear()

	if result == nil then
		local success
		success, result = pcall(function()
			return game.Players:GetUserIdFromNameAsync(p)
		end)

		if not success then
			topRow.ProfilePicture.Image = ""
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Invalid username")
		end
	end

	topRow.ProfilePicture.Image = `rbxthumb://type=AvatarHeadShot&id={result}&w=150&h=150`

	if result == LocalPlayer.UserId then
		task.delay(0.05, function()
			AvatarEditorService:PromptAllowInventoryReadAccess()
		end)

		if AvatarEditorService.PromptAllowInventoryReadAccessCompleted:Wait() ~= Enum.AvatarPromptResult.Success then
			VisibilityHandler:ToggleVisibility(false)
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Inventory read permissions were denied.")
		end

		visibleChangedConnection:Disconnect()
		OutfitLoaderHandler:DisplayOutfit(result, "Avatar", "Current Avatar", true)
		local success, result2 = pcall(function()
			return AvatarEditorService:GetOutfits(Enum.OutfitSource.Created, Enum.OutfitType.Avatar)
		end)

		if not success then
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Failed to load outfits. Please try again.")
		end

		local function AppendOutfits(currentPage)
			for _, item in pairs(currentPage) do
				OutfitLoaderHandler:DisplayOutfit(item.Id, "Outfit", item.Name, true)
			end
		end

		AppendOutfits(result2:GetCurrentPage())

		if not result2.IsFinished then
			local v = true
			table.insert(connections, outfitsList:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				if
					v
					and math.round(outfitsList.CanvasPosition.Y + outfitsList.AbsoluteSize.Y + 2) >= outfitsList.UIListLayout.AbsoluteContentSize.Y
				then
					v = false
					result2:AdvanceToNextPageAsync()
					AppendOutfits(result2:GetCurrentPage())

					if not result2.IsFinished then
						task.wait(0.5)
						v = true
					end
				end
			end))
		end
	else
		OutfitLoaderHandler:DisplayOutfit(result, "Avatar", "Current Avatar", false)
		local count = 0
		local v = true

		local function LoadNextPageOfOutfits()
			if not v then
				return
			end

			v = false
			local v2 = game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "GetOutfitsFromUserId",
				UserId = result,
				PageNumber = count + 1
			})
			warn("Outfits [Page " .. count + 1 .. "]:", v2)

			if not (v2 and v2.data) then
				return
			end

			for _, v3 in pairs(v2.data) do
				OutfitLoaderHandler:DisplayOutfit(v3.id, "Outfit", v3.name, false)
			end

			count += 1

			if #v2.data > 0 then
				task.wait(0.5)
				v = true
			else
				print("Reached end of outfit pages for user:", result)
			end
		end

		LoadNextPageOfOutfits()
		table.insert(connections, outfitsList:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if
				v
				and math.round(outfitsList.CanvasPosition.Y + outfitsList.AbsoluteSize.Y + 2) >= outfitsList.UIListLayout.AbsoluteContentSize.Y
			then
				LoadNextPageOfOutfits()
			end
		end))
	end
end

function OutfitLoaderHandler:Clear()
	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	table.clear(connections)

	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v:Destroy()
	end
end

local text = topRow.SearchBox.Text
topRow.SearchBox.Focused:Connect(function()
	text = topRow.SearchBox.Text
end)
topRow.SearchBox.FocusLost:Connect(function()
	if topRow.SearchBox.Text ~= text then
		OutfitLoaderHandler:LoadOutfits(topRow.SearchBox.Text)
	end
end)
visibleChangedConnection = main:GetPropertyChangedSignal("Visible"):Connect(function()
	if main.Visible then
		OutfitLoaderHandler:LoadOutfits(LocalPlayer.Name, LocalPlayer.UserId)
	end
end)
return OutfitLoaderHandler