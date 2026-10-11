local AdService = game:GetService("AdService")
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
game:GetService("TextChatService")
local WidgetControl = script:WaitForChild("WidgetControl")
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local TransactionController = require(ReplicatedStorage.Client.Controllers.TransactionController)
local Registry = require(ReplicatedStorage.Content.Marketplace.Gamepass.Registry)
local Spring = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
local LastInput = require(ReplicatedStorage.LocalModules.LastInput)
local Reward = require(ReplicatedStorage.Content.Reward)
require(ReplicatedStorage.Content.Types)
local WidgetFilters = require(ReplicatedStorage.Content:WaitForChild("WidgetFilters"))
require(ReplicatedStorage.Content.Statistic.Registry)
local TweenController = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("TweenController"))
local UTCTimer = require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("UTCTimer"))
local Registry2 = require(ReplicatedStorage.Content.Statistic.Registry)
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local PhotoMode = require(WidgetControl:WaitForChild("PhotoMode"))
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local HidePlayers = require(ReplicatedStorage.LocalModules.HidePlayers)
local RewardController = require(ReplicatedStorage.Client.Controllers.RewardController)
require(ReplicatedStorage.Client.Controllers.SettingsController)
local TutorialController = require(ReplicatedStorage.Client.Controllers.TutorialController)
local Player = require(ReplicatedStorage.Utilities.Player)
local ShowdownSpecialRoundConfig = require(ReplicatedStorage.Content.ShowdownSpecialRoundConfig)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local StringFormat = require(ReplicatedStorage.Utilities.StringFormat)
local DuosMenu = require(WidgetControl:WaitForChild("DuosMenu"))
local LocalPlayer = Players.LocalPlayer
require(ReplicatedStorage.Content.Place)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local PlayerScripts = LocalPlayer:WaitForChild("PlayerScripts")
require(PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local CurrentCamera = workspace.CurrentCamera
local Assets = ReplicatedStorage.Assets
local StatisticReward = Assets.UI.Templates.Round.StatisticReward
local hud = PlayerGui:WaitForChild("HUD")
local Countdown = PlayerGui:WaitForChild("Countdown")
local DailyLogins = PlayerGui:WaitForChild("DailyLogins")
local header = hud:WaitForChild("Header")
local left = hud:WaitForChild("Left")
hud:WaitForChild("Right")
local menuButtons = hud:WaitForChild("MenuButtons")
local buttonList = hud:WaitForChild("ButtonList")
hud:WaitForChild("Stats")
header:WaitForChild("Timer"):WaitForChild("Background"):WaitForChild("TimerTextLabel"):WaitForChild("TextLabel")
local customTheme = header:WaitForChild("CustomTheme")
header:WaitForChild("HeaderTextLabel"):WaitForChild("TextLabel")
local speedSlider = hud:WaitForChild("Speed Slider")
local themeDescription = hud:WaitForChild("ThemeDescription")
local vote = hud:WaitForChild("Vote")
local Widgets = PlayerGui:WaitForChild("Widgets")
local Settings = Widgets:WaitForChild("Settings")
local frame = PlayerGui:WaitForChild("Codes"):WaitForChild("Frame")
local Emotes = Widgets:WaitForChild("Emotes")
local Effects = Widgets:WaitForChild("Effects")
local Achievements = Widgets:WaitForChild("Achievements")
local WearingBar = Widgets:WaitForChild("WearingBar")
local Ranks = Widgets:WaitForChild("Ranks")
local serverHolder = PlayerGui:WaitForChild("ServerTypes"):WaitForChild("ServerHolder")
local ExtraTime = Widgets:WaitForChild("ExtraTime")
Widgets:WaitForChild("CopyOutfit")
local PickTheme = Widgets:WaitForChild("PickTheme")
Widgets:WaitForChild("Duos")
local calendar = Widgets:WaitForChild("Advent"):WaitForChild("Calendar")
local seasonalPass = PlayerGui:WaitForChild("SeasonPass"):WaitForChild("SeasonalPass")
local RefundPrompt = Widgets:WaitForChild("RefundPrompt")
local fashionShow = ReplicatedStorage:WaitForChild("Fashion Show")
PlayerGui:WaitForChild("Color Window")
local Shop = PlayerGui:WaitForChild("Shop")
local winnersLeaderboard = PlayerGui:WaitForChild("Widgets"):WaitForChild("WinnersLeaderboard")
fashionShow:WaitForChild("Settings"):WaitForChild("Camera")
fashionShow:WaitForChild("Settings"):WaitForChild("Control")
local remoteEvent = GetRemoteEvent("VotingEvent")
local remoteEvent2 = GetRemoteEvent("321Start")
local remoteEvent3 = GetRemoteEvent("DisplayWinnersLeaderboard")
local remoteEvent4 = GetRemoteEvent("RunFasterRemote")
local remoteFunction = GetRemoteFunction("IsVIPServer")
local remoteEvent5 = GetRemoteEvent("ForcePoseStop")
local remoteEvent6 = GetRemoteEvent("RewardAd")
local remoteEvent7 = GetRemoteEvent("NotifyRefund")
local remoteEvent8 = GetRemoteEvent("XPRefund")
local remoteEvent9 = GetRemoteEvent("CatDecision")
local remoteEvent10 = GetRemoteEvent("ToggleCatUI")
local v = Registry:Get("Run Faster")
local adPrompt = hud:WaitForChild("AdPrompt")
local voteSound = hud:WaitForChild("VoteSound")
local v2 = nil
task.spawn(function()
	v2 = DataController:WaitForMyReplica()
end)
local visible2 = false
local flag = false
local visible3 = false
local serverType = nil
local buttonsByName = {}
local v3 = {
	AdventCalendar = function()
		if calendar:GetAttribute("Active") then
			WidgetHandler.closeUI(calendar)
			calendar:SetAttribute("Active", false)
		else
			WidgetHandler.openUI(calendar)
			calendar:SetAttribute("Active", true)
		end
	end,
	SeasonalPass = function()
		if seasonalPass:GetAttribute("Active") then
			WidgetHandler.closeUI(seasonalPass)
			seasonalPass:SetAttribute("Active", false)
		else
			WidgetHandler.openUI(seasonalPass)
			seasonalPass:SetAttribute("Active", true)
		end
	end,
	Settings = function()
		Settings:SetAttribute("Active", not Settings:GetAttribute("Active"))

		if Settings:GetAttribute("Active") then
			WidgetHandler.openUI(Settings)
		else
			WidgetHandler.closeUI(Settings)
		end
	end,
	Gamepasses = function()
		Shop:WaitForChild("Background"):SetAttribute(
			"Active",
			not Shop:WaitForChild("Background"):GetAttribute("Active")
		)

		if Shop:WaitForChild("Background"):GetAttribute("Active") then
			WidgetHandler.openUI(Shop:WaitForChild("Background"))
		else
			WidgetHandler.closeUI(Shop:WaitForChild("Background"))
		end
	end,
	Codes = function()
		frame:SetAttribute("Active", not frame:GetAttribute("Active"))

		if frame:GetAttribute("Active") then
			WidgetHandler.openUI(frame)
		else
			WidgetHandler.closeUI(frame)
		end
	end,
	Emotes = function()
		Emotes:SetAttribute("Active", not Emotes:GetAttribute("Active"))

		if Emotes:GetAttribute("Active") then
			WidgetHandler.openUI(Emotes)
		else
			WidgetHandler.closeUI(Emotes)
		end
	end,
	Effects = function()
		Effects:SetAttribute("Active", not Effects:GetAttribute("Active"))

		if Effects:GetAttribute("Active") then
			WidgetHandler.openUI(Effects)
		else
			WidgetHandler.closeUI(Effects)
		end
	end,
	Wearing = function()
		WearingBar:SetAttribute("Active", not WearingBar:GetAttribute("Active"))

		if not WearingBar:GetAttribute("Active") then
			WidgetHandler.closeUI(WearingBar)
			return
		end

		WidgetHandler.openUI(WearingBar)
		TutorialController:Advance(7)
	end,
	Achievements = function()
		if LocalPlayer:GetAttribute("CAT") then
			NotificationController:Notify("MEOW!")
			Achievements:SetAttribute("Active", false)
			WidgetHandler.closeUI(Achievements)
		else
			Achievements:SetAttribute("Active", not Achievements:GetAttribute("Active"))

			if Achievements:GetAttribute("Active") then
				WidgetHandler.openUI(Achievements)
			else
				WidgetHandler.closeUI(Achievements)
			end
		end
	end,
	Money = function() end,
	Stars = function()
		Ranks:SetAttribute("Active", not Ranks:GetAttribute("Active"))

		if Ranks:GetAttribute("Active") then
			WidgetHandler.openUI(Ranks)
		else
			WidgetHandler.closeUI(Ranks)
		end
	end,
	Duos = function()
		DuosMenu.Toggle()
	end,
	PhotoMode = function()
		PhotoMode.Toggle()
	end,
	Extra = function()
		serverHolder:SetAttribute("Active", not serverHolder:GetAttribute("Active"))

		if serverHolder:GetAttribute("Active") then
			WidgetHandler.openUI(serverHolder)
		else
			WidgetHandler.closeUI(serverHolder)
		end
	end,
	StyleShowdown = function()
		serverHolder:SetAttribute("Active", not serverHolder:GetAttribute("Active"))

		if serverHolder:GetAttribute("Active") then
			WidgetHandler.openUI(serverHolder)
		else
			WidgetHandler.closeUI(serverHolder)
		end
	end,
	["Run Faster"] = function()
		if not v2 then
			return
		end

		if TransactionController:OwnsGamepass(v.GamepassId) or not (getTimeLeft() <= 0) then
			visible2 = not visible2
			speedSlider.Visible = visible2
		elseif workspace:GetAttribute("ServerType") ~= "Freeplay" then
			TransactionController:PromptPurchase(v.GamepassId, Enum.InfoType.GamePass)
		elseif checkForAds() then
			WidgetHandler.openUI(adPrompt)
		else
			TransactionController:PromptPurchase(v.GamepassId, Enum.InfoType.GamePass)
		end
	end,
	["Theme Hint"] = function()
		themeDescription.Visible = not themeDescription.Visible
	end,
	CloseThemeDesc = function()
		themeDescription.Visible = false
		themeDescription.CloseThemeDesc.UIScale.Scale = 1
	end,
	["Extra Time"] = function()
		ExtraTime:SetAttribute("Active", not ExtraTime:GetAttribute("Active"))

		if ExtraTime:GetAttribute("Active") then
			WidgetHandler.openUI(ExtraTime)
		else
			WidgetHandler.closeUI(ExtraTime)
		end
	end,
	["Pick Theme"] = function()
		PickTheme:SetAttribute("Active", not PickTheme:GetAttribute("Active"))

		if PickTheme:GetAttribute("Active") then
			WidgetHandler.openUI(PickTheme)
		else
			WidgetHandler.closeUI(PickTheme)
		end
	end,
	ReportTheme = function()
		WidgetHandler.toggleUI(PlayerGui.Widgets.ReportTheme)
	end,
	Dislike = function()
		WidgetHandler.toggleUI(PlayerGui.Widgets.Feedback)
	end,
	OpenButtonList = function()
		visible3 = not visible3
		hud.ButtonList.Visible = visible3
		local openButtonList = hud:FindFirstChild("OpenButtonList", true)
		openButtonList.Label.Text = visible3 and "Close Menu" or "Open Menu"
	end,
	DailyLogins = function()
		DailyLogins.Days:SetAttribute("Active", not DailyLogins.Days:GetAttribute("Active"))

		if DailyLogins.Days:GetAttribute("Active") then
			WidgetHandler.openUI(DailyLogins.Days)
		else
			WidgetHandler.closeUI(DailyLogins.Days)
		end
	end,
	ControlPanel = function()
		local controlPanel = PlayerGui.Widgets.ControlPanel
		controlPanel:SetAttribute("Active", not controlPanel:GetAttribute("Active"))

		if controlPanel:GetAttribute("Active") then
			WidgetHandler.openUI(controlPanel)
		else
			WidgetHandler.closeUI(controlPanel)
		end
	end
}
local v4 = { "TopButtonsLeft", "TopButtonsRight", "Header" }
TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
TweenInfo.new(5)
local flag2 = false
local name = 1
local v5 = {
	Enum.AdAvailabilityResult.PlayerIneligible,
	Enum.AdAvailabilityResult.DeviceIneligible,
	Enum.AdAvailabilityResult.PublisherIneligible,
	Enum.AdAvailabilityResult.ExperienceIneligible
}

local function isIneligible(adAvailabilityResult) -- 1 equivalent call inferred from this helper
	for _, v6 in ipairs(v5) do
		if adAvailabilityResult == v6 then
			return true
		end
	end

	return false
end

function checkForAds()
	local success, result = pcall(function()
		return AdService:GetAdAvailabilityNowAsync(Enum.AdFormat.RewardedVideo)
	end)

	if success and result.AdAvailabilityResult == Enum.AdAvailabilityResult.IsAvailable then
		warn("should be good!")
		warn(workspace:GetServerTimeNow() - v2.Data.AdCooldown)
		return not (workspace:GetServerTimeNow() - v2.Data.AdCooldown < 120)
	elseif isIneligible(result.AdAvailabilityResult) then -- inferred equivalent call
		return false
	end
end

function getTimeLeft()
	if v2 then
		return 120 - (workspace:GetServerTimeNow() - v2.Data.AdCooldown)
	end

	return 0
end

WidgetHandler.register(adPrompt, adPrompt:WaitForChild("Close"), {
	start = UDim2.fromScale(0.5, -0.5),
	open = UDim2.fromScale(0.5, 0.5)
})
adPrompt.Gamepass.MouseButton1Click:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	TransactionController:PromptPurchase(v.GamepassId, Enum.InfoType.GamePass)
end)
adPrompt.WatchAd.MouseButton1Click:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	remoteEvent6:FireServer("WalkFaster")
	WidgetHandler.closeUI(adPrompt)
end)
WidgetHandler.register(RefundPrompt, RefundPrompt:WaitForChild("Close"), {
	start = UDim2.fromScale(0.5, -0.5),
	open = UDim2.fromScale(0.5, 0.5)
})
remoteEvent7.OnClientEvent:Connect(function(p: string, p2: number)
	RefundPrompt.TextLabel.Text = "You recieved a $" .. p2 .. " refund for the " .. p .. "!"
	WidgetHandler.openUI(RefundPrompt)
end)
remoteEvent8.OnClientEvent:Connect(function(p: number)
	RefundPrompt.TextLabel.Text = "You received +" .. p .. " XP for your highest daily login streak!"
	WidgetHandler.openUI(RefundPrompt)
end)
remoteEvent10.OnClientEvent:Connect(function(visible: boolean)
	hud.PutDownCat.Visible = visible
end)
hud.PutDownCat.Activated:Connect(function()
	hud.PutDownCat.Visible = false
	remoteEvent9:FireServer(nil, "Dropped")
end)

local function handleServerTypes()
	local function update()
		serverType = workspace:GetAttribute("ServerType")

		if serverType == "Freeplay" then
			for _, child in hud:GetChildren() do
				if table.find(v4, child.Name) then
					child.Visible = false
				end
			end
		end
	end

	update()
	workspace:GetAttributeChangedSignal("ServerType"):Connect(update)
end

local function initButtons()
	for _, button in hud:GetDescendants() do
		if not button:IsA("GuiButton") or button:IsDescendantOf(vote) then
			continue
		end

		if WidgetFilters[serverType] and table.find(WidgetFilters[serverType].buttons, button.Name) then
			button.Visible = false
			button:GetAttribute("Disabled")
		else
			buttonsByName[button.Name] = button

			if not button:GetAttribute("ignoreAnimation") then
				local v6

				if v3[button.Name] ~= nil then
					v6 = v3[button.Name]
				end

				if button.Name == "Achievements" then
					if
						remoteFunction:InvokeServer()
						and not RunService:IsStudio()
						and workspace:GetAttribute("ServerType") ~= "Showdown"
					then
						ButtonHandler(button, function()
							NotificationController:Notify("Achievements are not available in Private servers!", 5)
						end, true)
					else
						ButtonHandler(button, v6)
					end
				else
					ButtonHandler(button, v6)
				end
			end
		end
	end

	for _, child in buttonList:GetChildren() do
		if not (WidgetFilters[serverType] and table.find(WidgetFilters[serverType].buttons, child.Name)) then
			continue
		end

		print(child)
		child:SetAttribute("Disabled", true)
		child.Visible = false
	end
end

local function initSpeedControl()
	local control = ReplicatedStorage:WaitForChild("Fashion Show"):WaitForChild("Settings"):WaitForChild("Control")
	local v6 = nil
	local walkFastDisabled = ReplicatedStorage:GetAttribute("WalkFastDisabled")

	local function setByScale(p: number)
		local v7 = p or speedSlider.Dragger.Position.X.Scale
		speedSlider.Dragger.Position = UDim2.fromScale(v7, 0.5)
		speedSlider.Percentage.Text = math.round(v7 * 100) .. "%"
		speedSlider.BG.Size = UDim2.fromScale(v7, 0.5)
		local v8 = (v7 - 0.5) * 2 * 15 + 15
		local v9 = math.floor(v8) == v8 and v8 or math.ceil(v8 * 2) / 2
		local v10 = v7 <= 0.01 and 0 or v9
		v6 = v10
		local humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

		if humanoid:GetAttribute("STUNNED") then
			return
		end

		local speedMod = ReplicatedStorage:GetAttribute("SpeedMod")

		if speedMod then
			v10 = math.clamp(v10 * speedMod, 0, 50)
		end

		local forcedWalkSpeed = ReplicatedStorage:GetAttribute("ForcedWalkSpeed") or v10

		if not LocalPlayer:GetAttribute("CAT") then
			humanoid.WalkSpeed = forcedWalkSpeed
		end
	end

	local scale = nil
	ReplicatedStorage:GetAttributeChangedSignal("WalkFastDisabled"):Connect(function()
		walkFastDisabled = ReplicatedStorage:GetAttribute("WalkFastDisabled")

		if walkFastDisabled then
			scale = speedSlider.Dragger.Position.X.Scale
			setByScale(0.5)
		elseif scale then
			setByScale(scale)
			scale = nil
		end
	end)
	ReplicatedStorage:GetAttributeChangedSignal("SpeedMod"):Connect(setByScale)
	ReplicatedStorage:GetAttributeChangedSignal("ForcedWalkSpeed"):Connect(setByScale)

	local function updateDragger(p: number, _: number) -- 1 equivalent call inferred from this helper
		local guiInset, _ = GuiService:GetGuiInset()
		local v7 = math.clamp(
			math.floor(p - speedSlider.AbsolutePosition.X - guiInset.X) / speedSlider.AbsoluteSize.X,
			0,
			1
		)

		if walkFastDisabled then
			return
		end

		setByScale(v7)
	end

	speedSlider.MouseButton1Up:Connect(function()
		flag = false

		if walkFastDisabled then
			return
		end

		if LocalPlayer:GetAttribute("RunSpeed") ~= v6 then
			remoteEvent4:FireServer(v6)
		end
	end)
	speedSlider.MouseLeave:Connect(function()
		flag = false

		if walkFastDisabled then
			return
		end

		if LocalPlayer:GetAttribute("RunSpeed") ~= v6 then
			remoteEvent4:FireServer(v6)
		end
	end)
	speedSlider.MouseButton1Down:Connect(function(p: number, _: number)
		flag = true
		updateDragger(p) -- inferred equivalent call
	end)
	speedSlider.MouseMoved:Connect(function(p: number, _: number)
		if flag then
			local guiInset, _ = GuiService:GetGuiInset()
			local v7 = math.clamp(
				math.floor(p - speedSlider.AbsolutePosition.X - guiInset.X) / speedSlider.AbsoluteSize.X,
				0,
				1
			)

			if walkFastDisabled then
				return
			else
				setByScale(v7)
			end
		end
	end)
	menuButtons["Run Faster"].Visible = control.Value == "Enable"

	if control.Value == "Disable" then
		speedSlider.Visible = false
	end

	control:GetPropertyChangedSignal("Value"):Connect(function()
		menuButtons["Run Faster"].Visible = control.Value == "Enable"

		if control.Value == "Disable" then
			speedSlider.Visible = false
		end
	end)
	task.spawn(function()
		local v7 = DataController:WaitForMyReplica()

		if not TransactionController:OwnsGamepass(v.GamepassId) then
			return
		end

		local runFastSetting = v7.Data.Settings.RunFastSetting

		if runFastSetting then
			setByScale(runFastSetting)
		end
	end)
	Player.ObserveCharacter(function(p, instance)
		if p ~= LocalPlayer or LocalPlayer:GetAttribute("InDressingBooth") then
			return
		end

		local humanoid = instance:WaitForChild("Humanoid")

		if humanoid and not LocalPlayer:GetAttribute("CAT") then
			humanoid.WalkSpeed = v6 or humanoid.WalkSpeed
		end
	end)
end

local function initCountdown()
	local _321Countdown = hud:WaitForChild("321Countdown")
	local holder = Countdown:WaitForChild("Holder")
	local label = holder:WaitForChild("Label")
	local v6 = nil
	local v7 = { "3", "2", "1", "GO!" }

	local function showTxt(text: string)
		local clone = label:Clone()
		clone.Text = text
		clone.TextLabel.Text = text
		clone.Parent = holder
		Spring.target(clone, 0.75, 3, { Position = UDim2.fromScale(0.5, 0.5), TextTransparency = 0 })
		Spring.target(clone.UIStroke, 0.75, 3, { Transparency = 0 })
		Spring.target(clone.TextLabel, 0.75, 3, { TextTransparency = 0 })
		Spring.target(clone.TextLabel.UIStroke, 0.75, 3, { Transparency = 0 })
		v6 = clone
	end

	local function hideTxt(instance)
		Spring.target(instance, 0.75, 3, {
			Position = UDim2.fromScale(1.5, 0.5),
			TextTransparency = 1
		})
		Spring.target(instance.UIStroke, 0.75, 3, { Transparency = 1 })
		Spring.target(instance.TextLabel, 0.75, 3, { TextTransparency = 1 })
		Spring.target(instance.TextLabel.UIStroke, 0.75, 3, { Transparency = 1 })
		task.delay(1, function()
			instance:Destroy()
		end)
	end

	remoteEvent2.OnClientEvent:Connect(function()
		holder.Visible = true
		_321Countdown:Play()

		for _, v8 in v7 do
			if v6 then
				hideTxt(v6)
			end

			showTxt(v8)
			task.wait(1)
		end

		hideTxt(v6)
		task.wait(1)
		holder.Visible = false
		v6:Destroy()
		v6 = nil
	end)
end

local function initThemeDesc() end

local function initVoting()
	local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
	local tweenInfo2 = TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

	local function voteEffect(parent)
		local clone = Assets.UI.Legacy.HUD.StarBurst:Clone()
		clone.Rotation = math.random(1, 360)
		clone.Parent = parent

		for i = 1, 4 do
			local v6 = clone[tostring(i)]
			local tween = TweenService:Create(v6, tweenInfo, { Rotation = 180 })
			local tween2 = TweenService:Create(v6, tweenInfo, { Rotation = 360 })
			tween.Completed:Connect(function()
				tween2:Play()
			end)
			tween2.Completed:Connect(function()
				v6.Rotation = 0
				tween:Play()
			end)
			tween:Play()
			Spring.target(v6.UIScale, 0.3, 3, {
				Scale = math.random(50, 100) / 100
			})
			task.delay(0.4, function()
				Spring.target(v6.UIScale, 0.5, 3, { Scale = 0 })
			end)
		end

		TweenService:Create(clone.UIScale, tweenInfo2, { Scale = 1.15 }):Play()
		task.delay(1.5, function()
			clone:Destroy()
		end)
	end

	remoteEvent.OnClientEvent:Connect(function(p: string, list)
		if p == "Start" then
			if list[1] == LocalPlayer or list[2] == LocalPlayer then
				return
			end

			name = 1
			vote.Folder.TextLabel.Text = ""
			vote.Visible = true

			for _, button in vote:GetChildren() do
				if not button:IsA("GuiButton") then
					continue
				end

				button.ImageTransparency = button.Name == "1" and 1 or 0.5
				button.Colored.ImageTransparency = button.Name == "1" and 0 or 1
			end

			local tween = TweenService:Create(
				vote,
				TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				{ Position = UDim2.fromScale(0.5, 0.863) }
			)
			tween.Completed:Connect(function()
				tween:Destroy()
			end)
			tween:Play()
		else
			remoteEvent:FireServer(name)
			local tween = TweenService:Create(
				vote,
				TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				{ Position = UDim2.fromScale(0.5, 1.13) }
			)
			tween.Completed:Connect(function()
				tween:Destroy()
			end)
			tween:Play()
		end
	end)
	GetRemoteEvent("UpdateWalkingContestants").OnClientEvent:Connect(function(items)
		local v6 = false

		for _, item in items do
			if item ~= LocalPlayer then
				continue
			end

			v6 = true
			break
		end

		local squishGui = PlayerGui:FindFirstChild("SquishGui")

		if squishGui then
			squishGui.Enabled = v6 == true
		end
	end)
	GetRemoteEvent("ToggleShowSquishy").OnClientEvent:Connect(function(enabled)
		local squishGui = PlayerGui:FindFirstChild("SquishGui")

		if squishGui then
			squishGui.Enabled = enabled
		end
	end)

	for _, button in vote:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		TweenController.ButtonTween_Size(button, UDim2.fromScale(0.19, 0.8), UDim2.fromScale(0.19, 0.995))
		local parent = button
		ButtonHandler(button, function()
			if flag2 then
				return
			end

			voteSound:Play()
			voteEffect(parent)
			flag2 = true
			name = tonumber(parent.Name)

			for _, button2 in vote:GetChildren() do
				if not button2:IsA("GuiButton") then
					continue
				end

				if tonumber(button2.Name) <= tonumber(parent.Name) then
					local v6 = button2
					coroutine.wrap(function()
						Spring.target(v6.Colored, 1, 1.25, { ImageTransparency = 0 })
						task.wait(0.125)
						Spring.target(v6, 1, 1.25, { ImageTransparency = 0 })
					end)()
				else
					local v6 = button2
					coroutine.wrap(function()
						Spring.target(v6, 1, 1.25, { ImageTransparency = 0.5 })
						Spring.target(v6.Colored, 1, 1.25, { ImageTransparency = 1 })
					end)()
				end
			end

			task.wait(0.15)
			flag2 = false
		end, true)
	end

	vote:GetPropertyChangedSignal("Position"):Connect(function()
		if vote.Position == UDim2.fromScale(0.5, 1.13) then
			vote.Visible = false
		end
	end)
end

local function initThemeHint()
	local function descChanged() -- 1 equivalent call inferred from this helper
		local themeDescription2 = ReplicatedStorage:GetAttribute("ThemeDescription")
		buttonsByName["Theme Hint"].Visible = themeDescription2 ~= nil

		if themeDescription2 then
			themeDescription.Label.Text = themeDescription2
		else
			themeDescription.Visible = false
		end
	end

	descChanged() -- inferred equivalent call
	ReplicatedStorage:GetAttributeChangedSignal("ThemeDescription"):Connect(descChanged)
end

local v6 = false

local function initFeedback()
	local function reflectButtonVisibility(p)
		if v6 == false then
			buttonsByName.Dislike.Visible = false
			return
		end

		local theme = ReplicatedStorage:GetAttribute("Theme")

		if not theme then
			buttonsByName.Dislike.Visible = false
			return
		end

		if theme and theme == p then
			buttonsByName.Dislike.Visible = false
			return
		end

		local myReplica = DataController:GetMyReplica()
		local flags

		if myReplica then
			flags = myReplica.Data.Flags
		end

		if flags and not flags["ThemeFeedback_" .. theme] then
			buttonsByName.Dislike.Visible = ReplicatedStorage:GetAttribute("InRound") ~= nil
		else
			buttonsByName.Dislike.Visible = false
		end
	end

	reflectButtonVisibility()
	ReplicatedStorage:GetAttributeChangedSignal("InRound"):Connect(reflectButtonVisibility)
	ReplicatedStorage:GetAttributeChangedSignal("Theme"):Connect(reflectButtonVisibility)
	GetRemoteEvent("GaveFeedback").OnClientEvent:Connect(function(p)
		NotificationController:Notify(`Submitted feedback for the theme: {p}`)
		reflectButtonVisibility(p)
	end)
	GetRemoteEvent("CanGiveFeedback").OnClientEvent:Once(function()
		print("can give feedback!")
		v6 = true
		reflectButtonVisibility()
	end)
end

local function initThemeReport()
	local function reflectButtonVisibility() -- 1 equivalent call inferred from this helper
		local customTheme2 = ReplicatedStorage:GetAttribute("CustomTheme")
		local reportTheme = buttonsByName.ReportTheme
		local inRound = ReplicatedStorage:GetAttribute("InRound")

		if inRound then
			if customTheme2 == "" then
				inRound = false
			else
				inRound = customTheme2 ~= nil
			end
		end

		reportTheme.Visible = inRound
	end

	reflectButtonVisibility() -- inferred equivalent call
	ReplicatedStorage:GetAttributeChangedSignal("CustomTheme"):Connect(reflectButtonVisibility)
	ReplicatedStorage:GetAttributeChangedSignal("CustomThemeCreator"):Connect(function()
		local customThemeCreator = ReplicatedStorage:GetAttribute("CustomThemeCreator")

		if not customThemeCreator then
			customTheme.Visible = false
			return
		end

		customTheme.Text = `By @{customThemeCreator}`
		customTheme.Visible = true
	end)
	ReplicatedStorage:GetAttributeChangedSignal("InRound"):Connect(reflectButtonVisibility)
end

local function initLeaderboard()
	WidgetHandler.register(winnersLeaderboard, winnersLeaderboard:WaitForChild("Close"), {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})
	remoteEvent3.OnClientEvent:Connect(function(list, p, _)
		for _, image in winnersLeaderboard:WaitForChild("ScrollingFrame"):GetChildren() do
			if image:IsA("ImageLabel") then
				image.Visible = false
			end
		end

		local count = 0
		local v7 = {}

		while not (#list <= count or count >= 13) do
			count += 1
			local v8 = list[count]
			local v9 = p[count]

			if v8 then
				local _mode = v8.Mode
				local v10 = {}

				for _, player in v8.Players do
					table.insert(v10, player.Name)
				end

				if #v8.Players == 0 then
					table.insert(v10, "Player Left")
				end

				local joined = table.concat(v10, " and ")
				local v11 = winnersLeaderboard:WaitForChild("ScrollingFrame")[tostring(count)]
				v11.PlayerName.Text = joined

				for _, frame2 in v11.Rewards:GetChildren() do
					if frame2:IsA("Frame") then
						frame2:Destroy()
					end
				end

				if v9 then
					for _, v12 in v9 do
						if v12.Type == Reward.Type.Statistic then
							local v13 = Registry2:Get(v12.StatisticName)

							if v13 and v13.Metadata and v13.Metadata.ShowInWinnersRewards then
								local clone = StatisticReward:Clone()
								clone.StatisticText.Text = `+{v12.Increment}`
								clone.StatisticIcon.Image = Reward.getIcon(v12)
								clone.Visible = true
								clone.Parent = v11.Rewards
							end
						elseif v12.Type == Reward.Type.SeasonalExperience then
							local clone = StatisticReward:Clone()
							clone.StatisticText.Text = `+{v12.Increment}`
							clone.StatisticIcon.Image = Reward.getIcon(v12)
							clone.Visible = true
							clone.Parent = v11.Rewards
						elseif v12.Type == Reward.Type.Item and table.find(v10, LocalPlayer.Name) then
							table.insert(v7, v12)
						end
					end
				end

				v11.Visible = true
			else
				task.wait(1)
			end
		end

		WidgetHandler.openUI(winnersLeaderboard)
		task.defer(function()
			WidgetHandler.getWidget(winnersLeaderboard)

			while winnersLeaderboard:GetAttribute("Active") do
				task.wait(1)
			end

			local myReplica = DataController:GetMyReplica()

			if myReplica and not myReplica.Data.Flags.CompletedRound then
				local function callback() end
			end
		end)

		if #v7 > 0 then
			RewardController:DisplayRewards(v7)
		end
	end)
end

local wearingBar = PlayerGui.Widgets.WearingBar
local Bar = wearingBar.Bar
local GridLayout = Bar.GridLayout

local function reflectCanvasSize()
	local v7 = GridLayout.AbsoluteContentSize.Y + 10 + Bar.UIPadding.PaddingTop.Offset
	Bar.CanvasSize = UDim2.fromOffset(0, v7)
end

reflectCanvasSize()
GridLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(reflectCanvasSize)

local function initControllerSupport()
	local function toggleWearingGui(_, p, _)
		if p ~= Enum.UserInputState.Begin then
			return
		end

		WidgetHandler.toggleUI(wearingBar)
	end

	game.ContextActionService:BindAction("ToggleWearingWindow", toggleWearingGui, false, Enum.KeyCode.ButtonR1)

	local function toggleShop(_, p, _)
		if p ~= Enum.UserInputState.Begin then
			return
		end

		WidgetHandler.toggleUI(PlayerGui.Shop.Window)
	end

	game.ContextActionService:BindAction("ToggleShopWindow", toggleShop, false, Enum.KeyCode.ButtonY)

	local function toggleEmotesWindow(_, p, _)
		if p ~= Enum.UserInputState.Begin then
			return
		end

		WidgetHandler.toggleUI(PlayerGui.Widgets.Emotes)
	end

	game.ContextActionService:BindAction("ToggleEmotesWindow", toggleEmotesWindow, false, Enum.KeyCode.ButtonL1)

	local function toggleSettingsWindow(_, p, _)
		if p ~= Enum.UserInputState.Begin then
			return
		end

		WidgetHandler.toggleUI(PlayerGui.Widgets.Settings)
	end

	game.ContextActionService:BindAction("ToggleSettingsWindow", toggleSettingsWindow, false, Enum.KeyCode.DPadDown)

	local function toggleCodesGui(_, p, _)
		if p ~= Enum.UserInputState.Begin then
			return
		end

		WidgetHandler.toggleUI(PlayerGui.Codes.Frame)
	end

	game.ContextActionService:BindAction("ToggleCodesWindow", toggleCodesGui, false, Enum.KeyCode.DPadRight)

	local function toggleAchievementsWindow(_, p, _)
		if p ~= Enum.UserInputState.Begin then
			return
		end

		WidgetHandler.toggleUI(PlayerGui.Widgets.Achievements)
	end

	game.ContextActionService:BindAction(
		"ToggleAchievementsWindow",
		toggleAchievementsWindow,
		false,
		Enum.KeyCode.DPadLeft
	)

	local function toggleBaddiePassWindow(_, p, _)
		if p ~= Enum.UserInputState.Begin then
			return
		end

		WidgetHandler.toggleUI(PlayerGui.Widgets.SeasonalPass)
	end

	game.ContextActionService:BindAction("ToggleBaddiePassWindow", toggleBaddiePassWindow, false, Enum.KeyCode.DPadUp)
	local v7 = {}
	local v8 = { PlayerGui["Color Window"] }
	game.UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if input.KeyCode == Enum.KeyCode.ButtonB and not gameProcessed then
			for _, v9 in v7 do
				v9.Visible = false
			end

			for _, v9 in v8 do
				v9.Enabled = false
			end
		end
	end)
	local v9 = {
		PlayerGui.DressingBooths.Frame,
		PlayerGui.IWT.HairChairs.Frame,
		PlayerGui.IWT.TanningBooths.Frame,
		PlayerGui.IWT.LanaNails.Designs,
		PlayerGui.IWT.MakeupChairs.Classic
	}

	local function reflectCosmeticLabelVisibility()
		if LastInput:Get() == "Touch" then
			hud.CosmeticExitLabel.Visible = false
			return
		end

		local visible = false

		for _, v10 in v9 do
			if not v10.Visible then
				continue
			end

			visible = true
			break
		end

		hud.CosmeticExitLabel.Visible = visible
	end

	for _, v10 in v9 do
		v10:GetPropertyChangedSignal("Visible"):Connect(reflectCosmeticLabelVisibility)
	end

	LastInput.Changed:Connect(reflectCosmeticLabelVisibility)
end

local topButtonsRight = hud.TopButtonsRight
local topButtonsLeft = hud.TopButtonsLeft

local function screenOrientationChanged()
	local v7 = CurrentCamera.ViewportSize.X > CurrentCamera.ViewportSize.Y

	if v7 then
		topButtonsRight.Position = UDim2.fromScale(0.55, 0.12)
		topButtonsLeft.Position = UDim2.fromScale(0.45, 0.12)
	else
		topButtonsRight.Position = UDim2.fromScale(0.6, 0.12)
		topButtonsLeft.Position = UDim2.fromScale(0.4, 0.12)
	end

	if v7 then
		wearingBar.AnchorPoint = Vector2.new(0, 0.5)
		wearingBar.Position = UDim2.fromScale(0.1, 0.5)
		wearingBar.Size = UDim2.fromScale(0.588, 0.675)
	else
		wearingBar.AnchorPoint = Vector2.new(0.5, 0.5)
		wearingBar.Position = UDim2.fromScale(0.5, 0.5)
		wearingBar.Size = UDim2.fromScale(0.9, 0.525)
	end
end

screenOrientationChanged()
CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(screenOrientationChanged)

local function initFreeplayRunway()
	local PlayerModule = require(LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
	local controls = PlayerModule:GetControls()
	local settings = fashionShow.Settings
	local freeplayRunway = Widgets.FreeplayRunway
	local name2 = "Normal"
	local remoteEvent11 = GetRemoteEvent("WalkRunway")

	local function updateSelected()
		for _, frame2 in freeplayRunway.Runways:GetChildren() do
			if frame2:IsA("Frame") then
				frame2.Button.Checkmark.Visible = name2 == frame2.Name
			end
		end
	end

	local function toggleCamera(flag3: boolean, p: number, p2, cframe: CFrame?) -- 1 equivalent call inferred from this helper
		settings.Camera._CameraType.Value = flag3 and "Scriptable" or "Custom"
		settings.Camera.FieldOfView.Value = p
		settings.Camera.Target.Value = p2

		if cframe then
			settings.Camera._CFrame.Value = cframe
		end

		settings.Camera.Value += 1
	end

	local function movePlayer(p)
		local v7 = false
		local humanoid = LocalPlayer.Character.Humanoid
		local moveToFinishedConnection = nil
		moveToFinishedConnection = LocalPlayer.Character.Humanoid.MoveToFinished:Connect(function()
			v7 = true
			moveToFinishedConnection:Disconnect()
			moveToFinishedConnection = nil
		end)
		LocalPlayer.Character.Humanoid:MoveTo(p.CFrame.Position)
		task.defer(function()
			while not v7 and humanoid and humanoid.Parent and humanoid.WalkToPoint == p do
				humanoid:MoveTo(p.CFrame.Position)
				task.wait(3)
			end
		end)
	end

	WidgetHandler.register(freeplayRunway, freeplayRunway.Close, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5)
	})
	buttonList.Runway.Runway.Activated:Connect(function()
		if LocalPlayer:GetAttribute("OnRunway") then
			NotificationController:Notify("You're already on the runway!")
		else
			WidgetHandler.openUI(freeplayRunway)
		end
	end)
	local flag3 = false
	local pivot = nil
	local walkSpeed = 0

	for _, frame2 in freeplayRunway.Runways:GetChildren() do
		if not frame2:IsA("Frame") then
			continue
		end

		local v7 = frame2
		ButtonHandler(frame2.Button, function()
			name2 = v7.Name
			updateSelected()
		end)
	end

	ButtonHandler(freeplayRunway.Confirm, function()
		remoteEvent5:FireServer()
		remoteEvent11:FireServer(name2)

		if name2 == "Mayhem" then
			workspace:SetAttribute("LightingType", "RedGG")
		elseif name2 == "GardenOfEden" then
			workspace:SetAttribute("LightingType", "GOERunway")
		elseif name2 == "GnarlyRunway" then
			workspace:SetAttribute("LightingType", "Gnarly")
		elseif name2 == "GabrielaRunway" then
			workspace:SetAttribute("LightingType", "Lobby")
		end

		WidgetHandler.closeUI(freeplayRunway)
	end)
	ButtonHandler(hud.LeaveRunway, function()
		flag3 = true
		hud.LeaveRunway.Visible = false
	end)
	remoteEvent11.OnClientEvent:Connect(function()
		HidePlayers:AutoHidePlayers("FreeplayRunway", { LocalPlayer })
		controls:Enable(false)
		pivot = LocalPlayer.Character:GetPivot()
		walkSpeed = LocalPlayer.Character.Humanoid.WalkSpeed
		LocalPlayer.Character.Humanoid.WalkSpeed = 12
		PlayerGui.RUNWAY.Parent = workspace
		Instance.new("Model", workspace.ActiveClones)
		ReplicatedStorage.InterfaceEvents.Fade:Fire(true, true)
		task.delay(2.5, function()
			ReplicatedStorage.InterfaceEvents.Fade:Fire(false)
		end)
		task.wait(1)
		local camera1 = workspace.Locators.Runway.Camera1
		settings.Camera._CameraType.Value = "Scriptable"
		settings.Camera.FieldOfView.Value = 60
		settings.Camera.Target.Value = camera1
		settings.Camera.Value += 1
		task.wait(1.5)
		settings.Control.Value = "Disable"
		LocalPlayer.Character:PivotTo(workspace.Locators.Runway.Spawn.CFrame)
		movePlayer(workspace.Locators.Runway.Goal)
		task.wait(2)
		local character = LocalPlayer.Character
		settings.Camera._CameraType.Value = "Scriptable"
		settings.Camera.FieldOfView.Value = 45
		settings.Camera.Target.Value = character
		settings.Camera.Value += 1
		task.wait(3.5)
		toggleCamera(true, 60, nil, workspace.Locators.Runway.Camera3.CFrame) -- inferred equivalent call
		hud.LeaveRunway.Visible = true

		repeat
			task.wait()
		until flag3

		flag3 = false
		movePlayer(workspace.Locators.Runway.End)
		task.wait(1.5)
		ReplicatedStorage.InterfaceEvents.Fade:Fire(true)
		task.wait(1)
		remoteEvent11:FireServer()
		LocalPlayer.Character.Humanoid.WalkSpeed = walkSpeed
		LocalPlayer.Character:PivotTo(pivot)
		settings.Control.Value = "Enable"
		settings.Camera._CameraType.Value = "Custom"
		settings.Camera.FieldOfView.Value = 70
		settings.Camera.Target.Value = nil
		settings.Camera.Value += 1
		controls:Enable(true)
		workspace:SetAttribute("LightingType", "Lobby")
		workspace.ActiveClones:ClearAllChildren()
		workspace.RUNWAY:Destroy()

		if v2.Data.Settings.HidePlayers ~= "HideAll" then
			HidePlayers:StopAutoHidingPlayers("FreeplayRunway")
		end
	end)
end

local specialRoundTimer = hud:WaitForChild("SpecialRoundTimer")
local countdownText = specialRoundTimer:WaitForChild("CountdownText")

local function formatTime(p) -- 1 equivalent call inferred from this helper
	local v7 = math.floor(p / 3600)
	local v8 = math.floor(p % 3600 / 60)
	local v9 = p % 60
	return string.format("%02d:%02d:%02d", v7, v8, v9)
end

local function onSpecialRoundUpdate()
	local specialRound = ReplicatedStorage:GetAttribute("SpecialRound")

	if workspace:GetServerTimeNow() > 1755345600 then
		specialRoundTimer.Visible = false
	elseif specialRound then
		countdownText.Text = "NEXT ROUND!"
	else
		task.spawn(function()
			local uTCTimer = UTCTimer()

			if uTCTimer < 0 then
				specialRoundTimer.Visible = false
				return
			end

			local serverTimeNow = workspace:GetServerTimeNow()
			local v7 = serverTimeNow + uTCTimer

			if serverTimeNow < v7 then
				repeat
					local serverTimeNow2 = workspace:GetServerTimeNow()
					countdownText.Text = formatTime(math.clamp(v7 - serverTimeNow2, 0, 10980)) -- inferred equivalent call

					if workspace:GetServerTimeNow() > 1755345600 then
						specialRoundTimer.Visible = false
						return
					end

					task.wait(1)
				until v7 < serverTimeNow2 or ReplicatedStorage:GetAttribute("SpecialRound")
			end

			if workspace:GetServerTimeNow() > 1755345600 then
				specialRoundTimer.Visible = false
			else
				countdownText.Text = "NEXT ROUND!"
			end
		end)
	end
end

local function SetupSignals() end

local function InitLobbySign()
	local function SetupClick(instance)
		local clickDetector = instance:WaitForChild("ClickDetector")
		local settings = instance:WaitForChild("Button"):WaitForChild("Settings")
		clickDetector.MouseHoverEnter:Connect(function()
			TweenService:Create(settings.UIScale, TweenInfo.new(0.35), { Scale = 1.15 }):Play()
		end)
		clickDetector.MouseHoverLeave:Connect(function()
			TweenService:Create(settings.UIScale, TweenInfo.new(0.35), { Scale = 1 }):Play()
		end)
		clickDetector.MouseClick:Connect(function(p)
			if p ~= LocalPlayer then
				return
			end

			Settings:SetAttribute("Active", not Settings:GetAttribute("Active"))

			if Settings:GetAttribute("Active") then
				WidgetHandler.openUI(Settings)
			else
				WidgetHandler.closeUI(Settings)
			end

			Sound.byName("Click")({ Parent = workspace })
		end)
		warn("Loaded ", instance)
	end

	for _, v7 in ipairs(CollectionService:GetTagged("SettingClickerPart")) do
		SetupClick(v7)
	end

	CollectionService:GetInstanceAddedSignal("SettingClickerPart"):Connect(SetupClick)
end

repeat
	task.wait()
until workspace:GetAttribute("ServerType")

task.spawn(handleServerTypes)
initButtons()
task.spawn(initSpeedControl)
task.spawn(initCountdown)
task.spawn(initVoting)
task.spawn(initThemeHint)
task.spawn(initThemeReport)
task.spawn(initLeaderboard)
task.spawn(initControllerSupport)
task.spawn(initFeedback)

if serverType == "Freeplay" then
	initFreeplayRunway()
else
	buttonList.Runway:Destroy()
	hud.LeaveRunway:Destroy()

	if serverType == "Regular" then
		local function handleRound()
			specialRoundTimer.Visible = workspace:GetAttribute("RoundType") == nil

			if workspace:GetServerTimeNow() > 1755345600 then
				specialRoundTimer.Visible = false
			end
		end

		workspace:GetAttributeChangedSignal("RoundType"):Connect(handleRound)
		handleRound()
		InitLobbySign()
	elseif serverType == "Showdown" then
		local function handleRound()
			local v7 = ShowdownSpecialRoundConfig[workspace:GetAttribute("RoundType")]
			local hideRunButton

			if v7 and v7.HideRunButton then
				hideRunButton = v7.HideRunButton
			else
				hideRunButton = false
			end

			menuButtons["Run Faster"].Parent.Visible = not hideRunButton

			if hideRunButton then
				speedSlider.Visible = false
			end
		end

		workspace:GetAttributeChangedSignal("RoundType"):Connect(handleRound)
		handleRound()
		local eliminationMode = PlayerGui:WaitForChild("EliminationMode")

		if eliminationMode then
			local init = eliminationMode:WaitForChild("Init")
			init.Enabled = true
		end

		left.Bar.Codes:Destroy()
	end
end

task.spawn(function()
	while task.wait(1) and not TransactionController:OwnsGamepass(v.GamepassId) do
		local timeLeft = getTimeLeft()

		if timeLeft > 0 then
			menuButtons["Run Faster"].TimeLeft.Text = StringFormat:SecondsToTime(timeLeft)
		else
			menuButtons["Run Faster"].TimeLeft.Text = ""
			speedSlider.Visible = false
			local humanoid = LocalPlayer.Character:WaitForChild("Humanoid")
			humanoid.WalkSpeed = 14.5
		end
	end
end)