local createVector = vector.create
local LocalPlayer = game.Players.LocalPlayer
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local EmoteHandler = require(game.ReplicatedStorage.CatalogModule.EmoteHandler)
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local Assets = game.ReplicatedStorage:WaitForChild("Assets")
local viewPlayer = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ViewPlayer")
local scriptTemplates = viewPlayer:WaitForChild("ScriptTemplates")
local main = viewPlayer:WaitForChild("Main")
local exit = main:WaitForChild("Exit")
local menu = main:WaitForChild("Menu")
local scrollingFrame = menu:WaitForChild("ScrollingFrame")
local likes = menu:WaitForChild("Likes")
local sendLike = likes:WaitForChild("SendLike")
local connections = {}
local v = nil
local fn

local function GetReportSubmissionForm() -- 2 equivalent calls inferred from this helper
	local reportSubmissionForm = main:FindFirstChild("ReportSubmissionForm")
		or menu:FindFirstChild("ReportSubmissionForm")

	if reportSubmissionForm and reportSubmissionForm:IsA("Frame") then
		return reportSubmissionForm
	end

	return nil
end

local function Clear()
	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	connections = {}

	for _, v2 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v2:Destroy()
	end

	local reportSubmissionForm = GetReportSubmissionForm() -- inferred equivalent call

	if reportSubmissionForm then
		reportSubmissionForm.Visible = false
	end

	v = nil
end

local function SubmitPlayerReport(target, category: string, additionalInfo: string?)
	fn(false)

	if game.ReplicatedStorage.Events.ClientPromptYesNoInput:Invoke({
		PromptText = [[
Are you sure you would like to send this report?

⚠ Sending false reports can get you banned.]]
	}) then
		local v2 = game.ReplicatedStorage.Events.PlayerReportSystemRemoteFunction:InvokeServer({
			Action = "ReportPlayer",
			Target = target,
			Category = category,
			AdditionalInfo = additionalInfo
		})

		if v2 and v2.Message then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(`{v2.Success and "<font color=\"#00ff00\">[Success]: </font>" or "<font color=\"#ff0000\">[Error]: </font>"}` .. v2.Message)
		end
	else
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Your report has been cancelled.")
	end
end

local function SetupReportSubmissionForm(player)
	local reportSubmissionForm = GetReportSubmissionForm() -- inferred equivalent call

	if not reportSubmissionForm then
		return false
	end

	local categoryDropdown = reportSubmissionForm:FindFirstChild("CategoryDropdown")
	local additionalInfo = reportSubmissionForm:FindFirstChild("AdditionalInfo")
	local characterCount = reportSubmissionForm:FindFirstChild("CharacterCount")
	local cancel = reportSubmissionForm:FindFirstChild("Cancel")
	local submit = reportSubmissionForm:FindFirstChild("Submit")

	if not (categoryDropdown and additionalInfo and additionalInfo:IsA("TextBox") and characterCount and characterCount:IsA("TextLabel") and cancel and cancel:IsA("TextButton") and submit and submit:IsA("TextButton")) then
		return false
	end

	if not categoryDropdown:IsA("GuiObject") then
		return false
	end

	categoryDropdown:SetAttribute("Value", nil)
	categoryDropdown:SetAttribute("DropdownOpen", false)
	additionalInfo.Text = ""
	characterCount.Text = "0/255"
	reportSubmissionForm.Visible = true
	table.insert(connections, additionalInfo:GetPropertyChangedSignal("Text"):Connect(function()
		if #additionalInfo.Text > 255 then
			additionalInfo.Text = string.sub(additionalInfo.Text, 1, 255)
		end

		characterCount.Text = tostring(utf8.len(additionalInfo.Text) or #additionalInfo.Text) .. "/255"
	end))
	table.insert(connections, cancel.Activated:Connect(function()
		reportSubmissionForm.Visible = false
		categoryDropdown:SetAttribute("DropdownOpen", false)
		fn(false)
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Your report has been cancelled.")
	end))
	table.insert(connections, submit.Activated:Connect(function()
		local value = categoryDropdown:GetAttribute("Value")

		if type(value) ~= "string" or value == "" or value == "__Placeholder" then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Please select a report category.")
			return
		end

		reportSubmissionForm.Visible = false
		categoryDropdown:SetAttribute("DropdownOpen", false)
		SubmitPlayerReport(player, value, additionalInfo.Text)
	end))
	return true
end

local function CanViewOutfitOf(player)
	local whoCanViewMyOutfit = player:GetAttribute("WhoCanViewMyOutfit") or "[Not Loaded]"
	local v2 = not workspace:GetAttribute("OutfitContestPrivateServer")

	if not v2 then
		return v2
	end

	if player == LocalPlayer or whoCanViewMyOutfit == "Everyone" then
		return true
	else
		v2 = whoCanViewMyOutfit == "Friends" and LocalPlayer:IsFriendsWith(player.UserId)

		if not v2 then
			return false
		end
	end

	return v2
end

local function HeartLikeAnimation()
	math.randomseed(math.random())
	local clone = scriptTemplates.LikeAnimImage:Clone()
	clone.Size = UDim2.fromOffset(sendLike.AbsoluteSize.X, sendLike.AbsoluteSize.Y)
	clone.AnchorPoint = Vector2.new(0.5, 0.5)
	clone.Position = UDim2.fromOffset(
		sendLike.AbsolutePosition.X + sendLike.AbsoluteSize.X / 2,
		sendLike.AbsolutePosition.Y + sendLike.AbsoluteSize.Y / 2
	)
	CollectionService:AddTag(clone, script:GetFullName())
	clone.Parent = viewPlayer
	TweenService:Create(clone, TweenInfo.new(0.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, true, 0), {
		Size = UDim2.fromOffset(sendLike.AbsoluteSize.X * 2.5, sendLike.AbsoluteSize.Y * 2.5),
		ImageColor3 = Color3.fromRGB(255, 255, 255)
	}):Play()
	task.wait(0.7)

	for _ = 1, 12 do
		local clone2 = scriptTemplates.LikeAnimImage:Clone()
		clone2.Position = UDim2.fromOffset(sendLike.AbsolutePosition.X, sendLike.AbsolutePosition.Y)
		clone2.Size = UDim2.fromOffset(sendLike.AbsoluteSize.X, sendLike.AbsoluteSize.Y)
		clone2.ImageTransparency = 1
		CollectionService:AddTag(clone2, script:GetFullName())
		clone2.Parent = viewPlayer
		TweenService:Create(clone2, TweenInfo.new(0.35), { ImageTransparency = 0 }):Play()
		TweenService:Create(clone2, TweenInfo.new(1.75), {
			Position = clone2.Position + UDim2.fromOffset(
				clone2.AbsoluteSize.X * math.random(-20, 20) / 10,
				-clone2.AbsoluteSize.Y * 7
			)
		}):Play()
		task.delay(0.75, function()
			TweenService:Create(clone2, TweenInfo.new(1), { ImageTransparency = 1 }):Play()
		end)
		task.wait(0.2)
	end
end

local function AnimateUIGradient(profileThemeUIGradient, p: string)
	if profileThemeUIGradient:GetAttribute("AnimationHasBeenSetUp") then
		return
	end

	profileThemeUIGradient:SetAttribute("AnimationHasBeenSetUp", true)
	local v2 = nil

	if p == "Rotation" then
		profileThemeUIGradient.Rotation = 0
		v2 = TweenService:Create(
			profileThemeUIGradient,
			TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
			{ Rotation = 360 }
		)
	elseif p == "Movement" then
		profileThemeUIGradient.Offset = Vector2.new(-0.05, 0)
		profileThemeUIGradient.Rotation = 25
		v2 = TweenService:Create(
			profileThemeUIGradient,
			TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, 0),
			{ Offset = Vector2.new(0.05, 0), Rotation = -25 }
		)
	end

	profileThemeUIGradient:GetPropertyChangedSignal("Enabled"):Connect(function()
		if profileThemeUIGradient.Enabled then
			v2:Play()
		else
			v2:Pause()
		end
	end)

	if profileThemeUIGradient.Enabled then
		v2:Play()
	end
end

function ViewPlayer(player, flag: boolean?)
	if not ((game.ReplicatedStorage.Events.ClientGetUIVisibility:Invoke() or main.Visible or flag) and v ~= player) then
		return
	end

	v = player
	local appliedDescription = player.Character.Humanoid:GetAppliedDescription()

	if _G.DisableTShirts then
		appliedDescription.GraphicTShirt = 0
	end

	local rigType = player.Character.Humanoid.RigType
	local likes2 = player:GetAttribute("Likes") or 0
	menu.TopBar.PlayerImage.Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"
	menu.TopBar.PlayerName.Text = player.DisplayName == player.Name and "@" .. player.Name
		or player.DisplayName .. " (@" .. player.Name .. ")"
	local cacRainbowUIGradient = nil

	if
		player:GetAttribute("SupporterSubscription")
		and player:GetAttribute("SubscriptionRainbowProfileFrameEnabled")
	then
		cacRainbowUIGradient = Assets.UIGradients.CACRainbowUIGradient
	elseif player:GetAttribute("OwnsWalmartDiscoveredPass") then
		cacRainbowUIGradient = Assets.UIGradients.UACGoldUIGradient
	end

	main.UIStroke.Enabled = cacRainbowUIGradient ~= nil

	for _, uiGradient in pairs(main:GetDescendants()) do
		if not (uiGradient:IsA("UIGradient") and uiGradient.Name == "ProfileThemeUIGradient") then
			continue
		end

		uiGradient.Enabled = cacRainbowUIGradient ~= nil

		if uiGradient.Enabled then
			uiGradient.Color = cacRainbowUIGradient.Color
		end
	end

	AnimateUIGradient(main.UIStroke.ProfileThemeUIGradient, "Rotation")

	for _, button in pairs(scrollingFrame:GetChildren()) do
		if button:IsA("GuiButton") and button:FindFirstChild("ProfileThemeUIGradient") then
			AnimateUIGradient(button.ProfileThemeUIGradient, "Movement")
		end
	end

	fn(true)
	task.defer(function()
		local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(appliedDescription, rigType)
		draggableVPFNPC:SetAttribute("ZoomingEnabled", false)
		draggableVPFNPC:SetAttribute("CameraOffsettingDisabled", true)
		draggableVPFNPC:SetAttribute("Zoom", 60)
		draggableVPFNPC:SetAttribute("CameraOffset", createVector(-0.1, 0.8, -0.1))
		CollectionService:AddTag(draggableVPFNPC, script:GetFullName())
		draggableVPFNPC.Parent = menu.AvatarPreview
	end)
	task.defer(function()
		scrollingFrame.FriendUser.Text = LocalPlayer:IsFriendsWith(player.UserId) and "Unfriend" or "Add Friend"
	end)
	table.insert(connections, scrollingFrame.FriendUser.Activated:Connect(function()
		StarterGui:SetCore(
			scrollingFrame.FriendUser.Text == "Add Friend" and "PromptSendFriendRequest" or "PromptUnfriend",
			player
		)
	end))
	table.insert(connections, scrollingFrame.ViewOutfit.Activated:Connect(function()
		if CanViewOutfitOf(player) then
			fn(false)
			game.ReplicatedStorage.Events.ClientInspectHumanoidDescription:Fire({
				HumanoidDescription = appliedDescription,
				Title = "@" .. player.Name .. "'s Outfit"
			})
		else
			if not LocalPlayer:GetAttribute("Moderator") then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("You do not have permission to view " .. player.DisplayName .. "'s outfit.")
				return
			end

			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ffaa00\">[Warning]:</font> " .. player.DisplayName .. " hasn't allowed outfit viewing, but as a moderator you can view it (not wear it).")
			fn(false)
			game.ReplicatedStorage.Events.ClientInspectHumanoidDescription:Fire({
				HumanoidDescription = appliedDescription,
				Title = "@" .. player.Name .. "'s Outfit",
				DisableWearButton = true
			})
		end
	end))
	table.insert(connections, scrollingFrame.WearOutfit.Activated:Connect(function()
		if not CanViewOutfitOf(player) then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("You do not have permission to wear " .. player.DisplayName .. "'s outfit.")
			return
		end

		fn(false)
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "CreateAndWearHumanoidDescription",
			Properties = CatalogModule:ToDictionary(appliedDescription),
			RigType = rigType
		})
	end))
	table.insert(connections, scrollingFrame.TransferRobux.Activated:Connect(function()
		fn(false)

		if LocalPlayer.HasRobloxSubscription then
			game.ReplicatedStorage.Events.OpenRobuxTransferUI:Fire(player)
			return
		end

		local MarketplaceService = game:GetService("MarketplaceService")
		MarketplaceService:PromptRobloxSubscriptionPurchase(LocalPlayer)
	end))
	scrollingFrame.KickPlayer.Visible = false
	scrollingFrame.KickPlayer.Visible = game.ReplicatedStorage.Events.GetIsVIPServer:InvokeServer() == LocalPlayer.UserId

	if scrollingFrame.KickPlayer.Visible then
		table.insert(connections, scrollingFrame.KickPlayer.Activated:Connect(function()
			game.ReplicatedStorage.Events.VIPServerOwnerRemoteEvent:FireServer({
				Action = "KickPlayer",
				TargetPlayer = player
			})
		end))
	end

	scrollingFrame.SyncEmote.Visible = EmoteHandler:CanSyncWithPlayer(player)

	if scrollingFrame.SyncEmote.Visible then
		table.insert(connections, scrollingFrame.SyncEmote.Activated:Connect(function()
			fn(false)

			if not EmoteHandler:SyncEmote(player) then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(player.DisplayName .. " is no longer playing an emote.")
			end
		end))
	end

	table.insert(connections, scrollingFrame.HideUser.Activated:Connect(function()
		fn(false)
		local HiddenPlayersService = require(game.ReplicatedStorage.Modules.HiddenPlayersService)
		ModalPrompt.Prompt({
			Title = "Hide character?",
			Text = "Are you sure you would like to hide " .. player.DisplayName .. "'s character?",
			Buttons = {
				{ Text = "Cancel" },
				{
					Text = "Hide",
					OnClick = function()
						HiddenPlayersService:HideCharacter(player)
						game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Successfully hidden " .. player.DisplayName .. "'s Character!")
					end
				}
			}
		})
	end))
	table.insert(connections, scrollingFrame.BlockUser.Activated:Connect(function()
		StarterGui:SetCore("PromptBlockPlayer", player)
	end))
	scrollingFrame.ModerateUser.Visible = LocalPlayer:GetAttribute("Moderator")

	if scrollingFrame.ModerateUser.Visible then
		table.insert(connections, scrollingFrame.ModerateUser.Activated:Once(function()
			fn(false)
			game.ReplicatedStorage.Events.ClientOpenModPanel:Fire(player.Name)
		end))
	end

	table.insert(connections, scrollingFrame.ReportOutfit.Activated:Connect(function()
		if SetupReportSubmissionForm(player) then
			return
		end

		fn(false)
		local additionalInfo = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
			PromptText = "Report Outfit",
			PlaceholderText = "Enter a reason for your report..",
			AllowEmptyText = true,
			MaxCharacters = 255,
			FootnoteText = "⚠️ False reporting players may lead to consequences.",
			FootnoteTextColor = Color3.fromRGB(255, 50, 50),
			FrameSize = UDim2.fromScale(0.4, 0.4),
			FramePosition = UDim2.fromScale(0.5, 0.5),
			PromptTextLabelSize = UDim2.fromScale(0.8, 0.15),
			TextBoxSize = UDim2.fromScale(0.74, 0.7),
			TextBoxUICornerRadius = UDim.new(0.1, 0)
		})

		if additionalInfo then
			SubmitPlayerReport(player, "Other", additionalInfo)
		end
	end))
	sendLike.Image = sendLike:GetAttribute("UnlikedImage")
	likes.LikeCount.Text = NumbersUtil:addComas(likes2)
	table.insert(connections, sendLike.Activated:Once(function()
		likes.LikeCount.Text = NumbersUtil:addComas(likes2 + 1)
		sendLike.Image = sendLike:GetAttribute("LikedImage")
		task.defer(HeartLikeAnimation)
		game.ReplicatedStorage.Events.LikeOutfit:FireServer(player)
	end))
end

local visible = false

fn = function(flag: boolean?)
	if flag == nil then
		visible = not visible
	else
		visible = flag
	end

	main.Visible = visible
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(not visible)
	Clear()
end

exit.Activated:Connect(function()
	main.Visible = false
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
	Clear()
end)
game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if p ~= viewPlayer and visible then
		fn(false)
	end
end)

local function OnPlayerAdded(player) -- 1 equivalent call inferred from this helper
	local function OnCharacterAdded(character)
		local clickDetector = Instance.new("ClickDetector")
		clickDetector.Name = "ViewPlayer"
		clickDetector.MaxActivationDistance = LocalPlayer:GetAttribute("Moderator") and 99999 or 256
		clickDetector.CursorIcon = " "
		CollectionService:AddTag(clickDetector, script:GetFullName() .. ":ClickDetector")
		clickDetector.MouseClick:Connect(function()
			ViewPlayer(player)
		end)
		clickDetector.Parent = character
	end

	player.CharacterAdded:Connect(OnCharacterAdded)

	if player.Character then
		OnCharacterAdded(player.Character)
	end
end

game.Players.PlayerAdded:Connect(OnPlayerAdded)

for _, v2 in pairs(game.Players:GetPlayers()) do
	if v2 ~= LocalPlayer then
		OnPlayerAdded(v2) -- inferred equivalent call
	end
end

if not LocalPlayer:GetAttribute("Moderator") then
	LocalPlayer:GetAttributeChangedSignal("Moderator"):Once(function()
		for _, v2 in pairs(CollectionService:GetTags(script:GetFullName() .. ":ClickDetector")) do
			v2.MaxActivationDistance = LocalPlayer:GetAttribute("Moderator") and 99999 or 256
		end
	end)
end

game.TextChatService.ChatCommands.Self.Triggered:Connect(function(_, _: string)
	ViewPlayer(LocalPlayer)
end)
game.ReplicatedStorage.Events.ClientViewPlayer.Event:Connect(function(p, flag: boolean?)
	ViewPlayer(p, flag)
end)