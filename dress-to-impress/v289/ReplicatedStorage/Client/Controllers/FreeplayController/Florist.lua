local createVector = vector.create
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Sound = require(ReplicatedStorage.Utilities.Sound)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local ModelUtil = require(ReplicatedStorage.Utilities.ModelUtil)
local HidePlayers = require(ReplicatedStorage.LocalModules.HidePlayers)
require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("StringFormat"))
local UTCTimer = require(ReplicatedStorage.Utilities.UTCTimer)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local images = require(ReplicatedStorage.Assets.Florist.images)
local remoteFunction = GetRemoteFunction("startFloristGame")
local remoteEvent = GetRemoteEvent("endFloristGame")
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local florist = PlayerGui:WaitForChild("Florist")
local settings = PlayerGui:WaitForChild("Widgets"):WaitForChild("Settings")
local random = Random.new()

local function getRandomItem(list) -- 4 equivalent calls inferred from this helper
	return list[math.random(1, #list)]
end

local function createHighlight()
	local highlight = Instance.new("Highlight")
	highlight.FillColor = Color3.fromRGB(255, 255, 255)
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.FillTransparency = 1
	highlight.OutlineTransparency = 1
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Enabled = false
	highlight:SetAttribute("on", false)
	return highlight, {
		fadeIn = function()
			highlight.FillTransparency = 1
			highlight.OutlineTransparency = 1
			TweenService:Create(highlight, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				FillTransparency = 0.7,
				OutlineTransparency = 0.35
			}):Play()

			if not highlight:GetAttribute("on") then
				highlight.Enabled = true
				highlight:SetAttribute("on", true)
			end
		end,
		fadeOut = function()
			TweenService:Create(highlight, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				FillTransparency = 1,
				OutlineTransparency = 1
			}):Play()
			highlight:SetAttribute("on", false)
			task.delay(0.2, function()
				if not highlight:GetAttribute("on") then
					highlight.Enabled = false
				end
			end)
		end
	}
end

local function bounceUI(instance, size, p)
	if instance:GetAttribute("Animating") then
		return
	end

	instance:SetAttribute("Animating", true)
	local udim = UDim2.new(size.X.Scale * p, size.X.Offset * p, size.Y.Scale * p, size.Y.Offset * p)
	instance.Size = size
	local tween = TweenService:Create(instance, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = udim
	})
	local tween2 = TweenService:Create(instance, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Size = size
	})
	tween.Completed:Once(function()
		tween2:Play()
	end)
	tween2.Completed:Once(function()
		instance:SetAttribute("Animating", false)
	end)
	tween:Play()
end

local function playSound(p, value)
	local clone = ReplicatedStorage.Assets.Florist.Sounds[p]:Clone()
	clone.Parent = SoundService
	local pitchShiftSoundEffect = Instance.new("PitchShiftSoundEffect")
	pitchShiftSoundEffect.Parent = clone
	pitchShiftSoundEffect.Octave = value or 1
	clone:Play()
	task.delay(10, function()
		clone:Destroy()
	end)
end

local function createParticle(p, cframe, p2)
	local clone = ReplicatedStorage.Assets.Florist.Particles[p]:Clone()
	clone.CFrame = cframe
	clone.Parent = workspace
	task.delay(10, function()
		clone:Destroy()
	end)

	if p2 == "emit" then
		for _, emitter in pairs(clone:GetDescendants()) do
			if emitter:IsA("ParticleEmitter") then
				emitter:Emit(emitter:GetAttribute("EmitCount"))
			end
		end
	elseif p2 == "enable" then
		for _, emitter in pairs(clone:GetDescendants()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = true
			end
		end
	end

	return clone, function()
		for _, emitter in pairs(clone:GetDescendants()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = false
			end
		end
	end
end

local v = {
	defaultStartTime = 21,
	minimumTime = 2,
	uiAnimateOrder = { "flower", "paper", "ribbon", "cards" },
	shakeLoops = 125,
	shakeMaxOffset = 0.085,
	shakeDuration = 1.2
}
local Florist = {
	inGame = false,
	cooldown = false,
	_togglePrompts = nil,
	_inCustomise = false,
	_isChoosingItem = false,
	_isDelivering = false,
	_didPrep = false,
	createSelectionOfClass = function(self, p, p2, items, callback, callback2)
		if p.activeClassSelections[p2] then
			return
		end

		p.activeClassSelections[p2] = {}
		local v2 = nil

		for k, item in pairs(items) do
			local boundingBox, v3 = item:GetBoundingBox()
			local part = Instance.new("Part")
			part.CanCollide = false
			part.Transparency = 1
			part.Size = v3 * 1.2
			part.CFrame = boundingBox
			part.Parent = workspace
			local weld = Instance.new("Weld")
			weld.Part0 = item.PrimaryPart
			weld.Part1 = part
			weld.Parent = part
			local highlight, v4 = createHighlight()
			highlight.Parent = item
			table.insert(p.highlights, highlight)
			local clickDetector = Instance.new("ClickDetector")
			clickDetector.MaxActivationDistance = 100000
			clickDetector.Parent = part
			local mouseHoverEnterConnection = clickDetector.MouseHoverEnter:Connect(function()
				v4.fadeIn()
			end)
			local v5 = k
			local mouseHoverLeaveConnection = clickDetector.MouseHoverLeave:Connect(function()
				if v2 == v5 then
					return
				end

				v4.fadeOut()
			end)
			local v6 = k
			local mouseClickConnection = clickDetector.MouseClick:Connect(function()
				if v2 == v6 then
					return
				end

				if v2 then
					local v7 = p.activeClassSelections[p2][v2]
					v7.cancelItem(v2, v7.item)
				end

				v2 = v6
				p.activeClassSelections[p2][v6].selected = true
				callback(v6, items[v6])
				p.activeClassSelections[p2][v2].hitbox.Size = createVector(0, 0, 0)
				v4.fadeIn()
			end)
			p.activeClassSelections[p2][k] = {
				item = item,
				hitbox = part,
				interact = { mouseClickConnection, mouseHoverEnterConnection, mouseHoverLeaveConnection },
				highlight = { highlight, v4 },
				cancelItem = function(p3, instance)
					callback2(p3, instance)
					p.activeClassSelections[p2][v2].selected = false
					local _, v7 = instance:GetBoundingBox()
					p.activeClassSelections[p2][v2].hitbox.Size = v7 * 1.2
					p.activeClassSelections[p2][v2].highlight[2].fadeOut()
					v2 = false
				end,
				selected = false
			}

			if not item.PrimaryPart:GetAttribute("CF") then
				item.PrimaryPart:SetAttribute("CF", item.PrimaryPart.CFrame)
			end
		end
	end
}

function Florist:cleanGame(p)
	for _, activeClassSelection in pairs(p.activeClassSelections) do
		for k, v2 in pairs(activeClassSelection) do
			if v2.selected then
				v2.cancelItem(k, v2.item)
				v2.selected = false
			end

			for _, connection in pairs(v2.interact) do
				connection:Disconnect()
			end

			v2.hitbox:Destroy()
		end
	end
end

function Florist:advance(state)
	if not Florist:evaluateGame(state) then
		playSound("NotCorrect")
		return
	end

	state.advance += 1
	state.startTime = v.minimumTime + (v.defaultStartTime - v.minimumTime) * math.exp(-0.2 * state.advance)
	state.timeLeft = state.startTime

	for _, activeClassSelection in pairs(state.activeClassSelections) do
		for k, v2 in pairs(activeClassSelection) do
			if v2.selected then
				v2.cancelItem(k, v2.item)
			end
		end
	end

	local flower = state.paper:FindFirstChild("flower")

	if flower then
		flower:Destroy()
	end

	state.paper.Paper.SurfaceAppearance.Color = Color3.fromRGB(234, 213, 207)
	state.paper.Ribbon.Color = Color3.fromRGB(31, 31, 31)
	state.paper.Sticker.Decal.Texture = ""
	local stats, reqs = Florist:createStats()
	state.selected = stats
	state.reqs = reqs
	Florist:casttoUI(state)
	Florist:advanceEffect(state)
end

function Florist:evaluateGame(p)
	for k, v2 in pairs(p.selected) do
		if p.reqs[k] ~= v2 then
			return false
		end
	end

	return true
end

function Florist:createStats()
	return { flower = "none", cards = "none", paper = "none", ribbon = "none" }, {
		flower = getRandomItem({ "Roses", "Lily", "Daisy", "Blue", "Purple" }), -- inferred equivalent call
		cards = getRandomItem({ "Kiss", "XOXO", "HappyValentinesDay" }), -- inferred equivalent call
		paper = getRandomItem({ "Brown", "Pink", "White", "Lavender", "Green" }), -- inferred equivalent call
		ribbon = getRandomItem({ "Pink", "White", "Red", "Gold", "Blue" }) -- inferred equivalent call
	}
end

function Florist:updateBouquet(parent)
	local highlight, v2 = createHighlight()
	highlight.Parent = parent
	v2.fadeIn()
	local reduceMotion = LocalPlayer:GetAttribute("ReduceMotion")
	task.delay(reduceMotion and 0.5 or 0.2, function()
		v2.fadeOut()
		task.wait(reduceMotion and 0.5 or 0.2)
		highlight:Destroy()
	end)

	if LocalPlayer:GetAttribute("ReduceMotion") then
		return
	end

	createParticle("Update", parent:GetPivot(), "emit")
end

function Florist:advanceEffect(data)
	local particle, v2 = createParticle("Confetti", CFrame.new(), "enable")
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		particle.CFrame = CurrentCamera.CFrame * CFrame.new(0, 0.65, -0.9)
	end)
	local reduceMotion = LocalPlayer:GetAttribute("ReduceMotion")
	task.delay(reduceMotion and 0.5 or 1, function()
		v2()
		task.delay(2, function()
			renderSteppedConnection:Disconnect()
		end)
	end)
	local shakeMaxOffset = v.shakeMaxOffset

	if not reduceMotion then
		task.spawn(function()
			for _ = 1, v.shakeLoops do
				CurrentCamera.CFrame = data.stand.Camera.CFrame * CFrame.new(
					random:NextNumber(-shakeMaxOffset, shakeMaxOffset),
					random:NextNumber(-shakeMaxOffset, shakeMaxOffset),
					random:NextNumber(-shakeMaxOffset, shakeMaxOffset)
				)
				shakeMaxOffset -= v.shakeMaxOffset / v.shakeLoops
				task.wait(v.shakeDuration / v.shakeLoops)

				if data.state ~= "running" then
					break
				end
			end

			if data.state == "running" and Florist.inGame then
				CurrentCamera.CFrame = data.stand.Camera.CFrame
			end
		end)
		TweenService:Create(Lighting, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true), {
			ExposureCompensation = 1.3
		}):Play()
	end

	playSound("Advance", 1 + data.advance / 40)
	playSound("Advance2", 1)
	playSound("Collect", 1)
	playSound("Falling", 1)
end

function Florist:casttoUI(data)
	for _, image in pairs(florist.Order.Order:GetChildren()) do
		if image:IsA("ImageLabel") then
			image.Icon.Image = ""
		end
	end

	bounceUI(florist.Order, UDim2.new(0.494, 0, 0.217, 0), 1.1)
	task.spawn(function()
		for i = 1, #v.uiAnimateOrder do
			local image = florist.Order.Order:FindFirstChild(v.uiAnimateOrder[i])

			if not (image:IsA("ImageLabel") and data.state == "running") then
				continue
			end

			local image2 = images[image.Name][data.reqs[image.Name]]
			image.Icon.Image = image2
			bounceUI(image, UDim2.new(0.236, 0, 0.877, 0), 1.3)
			playSound("ItemListed", i / 20 + 1)
			task.wait(0.1)
		end
	end)
	local text = "Order " .. string.format("%03d", data.advance)
	florist.Order.Title.Text = text
	florist.Order.Title.TextLabel.Text = text
end

function Florist:createGameInst()
	local stats, reqs = Florist:createStats()
	local v2 = {
		activeClassSelections = {},
		selected = stats,
		reqs = reqs,
		startTime = v.defaultStartTime
	}
	v2.timeLeft = v2.startTime
	v2.advance = 1
	return v2
end

function Florist:createSelections(instance)
	local childrenByName = {}

	for _, child in pairs(instance:GetChildren()) do
		childrenByName[child.Name] = child
	end

	return childrenByName
end

function Florist:endGame(state)
	state.continue:Disconnect()
	state.leave:Disconnect()
	Florist:cleanGame(state)
	state.paper:Destroy()
	florist.Done.Visible = false
	florist.Leave.Visible = false
	florist.Order.Visible = false
	CurrentCamera.CameraType = Enum.CameraType.Custom
	state.state = "ended"
	Florist.inGame = false
	Florist.cooldown = true
	state.stand.default.Prompt.Activate.Enabled = true
	remoteEvent:FireServer(state.advance)
	HidePlayers:StopAutoHidingPlayers("Florist")

	for _, highlight in pairs(state.highlights) do
		highlight:Destroy()
	end

	local flower = state.paper:FindFirstChild("flower")

	if flower then
		flower:Destroy()
	end

	task.delay(0.65, function()
		Florist.cooldown = false
	end)
end

function Florist:startGame(instance)
	if Florist.inGame or Florist.cooldown then
		return
	end

	local v2, v3 = remoteFunction:InvokeServer()

	if not v2 then
		NotificationController:Notify("Next round of orders in: " .. v3, 4)
		return
	end

	local gameInst = Florist:createGameInst()
	gameInst.stand = instance
	gameInst.state = "running"
	Florist.inGame = true
	Florist.currentGameInst = gameInst
	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	CurrentCamera.CFrame = instance:WaitForChild("Camera").CFrame
	gameInst.stand.default.Prompt.Activate.Enabled = false
	local clone = ReplicatedStorage.Assets.Florist.Paper:Clone()
	clone.Parent = instance
	clone:PivotTo(instance:WaitForChild("PaperCF").CFrame)
	HidePlayers:AutoHidePlayers("Florist", { LocalPlayer })
	LocalPlayer.Character:PivotTo(ReplicatedStorage.MinigamePos.CFrame)
	gameInst.paper = clone
	gameInst.highlights = {}
	Florist:createSelectionOfClass(
		gameInst,
		"Flowers",
		Florist:createSelections(instance.Flowers),
		function(flower, instance2)
			ModelUtil:TweenModel(
				instance2,
				instance2.PrimaryPart:GetAttribute("CF") * CFrame.new(0, 0, 0.3),
				TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			)
			gameInst.selected.flower = flower
			local flower2 = clone:FindFirstChild("flower")

			if flower2 then
				flower2:Destroy()
			end

			local clone2 = ReplicatedStorage.Assets.Florist.Flowers[flower]:Clone()
			clone2.Name = "flower"
			clone2.Parent = clone
			clone2:PivotTo(clone.Flowers1CF.CFrame)
			playSound("Flower")
			Florist:updateBouquet(gameInst.paper)
		end,
		function(_, instance2)
			ModelUtil:TweenModel(
				instance2,
				instance2.PrimaryPart:GetAttribute("CF"),
				TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			)
		end
	)
	Florist:createSelectionOfClass(
		gameInst,
		"Cards",
		Florist:createSelections(instance.Cards),
		function(cards, instance2)
			TweenService:Create(
				instance2.PrimaryPart,
				TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{
					CFrame = instance2.PrimaryPart:GetAttribute("CF") * CFrame.new(0, 0.3, 0)
				}
			):Play()
			gameInst.selected.cards = cards
			playSound("Cards")
			gameInst.paper.Sticker.Decal.Texture = images.cards[cards]
			Florist:updateBouquet(gameInst.paper)
		end,
		function(_, instance2)
			TweenService:Create(
				instance2.PrimaryPart,
				TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{
					CFrame = instance2.PrimaryPart:GetAttribute("CF")
				}
			):Play()
		end
	)
	Florist:createSelectionOfClass(
		gameInst,
		"Paper",
		Florist:createSelections(instance.PaperSelect),
		function(paper, instance2)
			TweenService:Create(
				instance2.PrimaryPart,
				TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{
					CFrame = instance2.PrimaryPart:GetAttribute("CF") * CFrame.new(0, 0, -0.3)
				}
			):Play()
			gameInst.selected.paper = paper
			clone.Paper.SurfaceAppearance.Color = instance2.PrimaryPart.Color
			playSound("Paper")
			Florist:updateBouquet(gameInst.paper)
		end,
		function(_, instance2)
			TweenService:Create(
				instance2.PrimaryPart,
				TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{
					CFrame = instance2.PrimaryPart:GetAttribute("CF")
				}
			):Play()
		end
	)
	local highlight, v4 = createHighlight()
	table.insert(gameInst.highlights, highlight)
	Florist:createSelectionOfClass(
		gameInst,
		"Ribbon",
		Florist:createSelections(instance.RibbonsSelect),
		function(ribbon, parent)
			highlight.Parent = parent
			highlight.Enabled = true
			v4.fadeIn()
			TweenService:Create(
				parent.Click.Ribbon,
				TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ CFrame = parent.Click.Down.CFrame, Size = parent.Click.Down.Size }
			):Play()
			gameInst.selected.ribbon = ribbon
			clone.Ribbon.Color = parent.Click.Ribbon.Color
			playSound("Ribbon")
			Florist:updateBouquet(gameInst.paper)
		end,
		function(_, p)
			TweenService:Create(p.Click.Ribbon, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				CFrame = p.Click.Up.CFrame,
				Size = p.Click.Up.Size
			}):Play()
			highlight.Enabled = false
		end
	)
	local flag = false
	gameInst.continue = florist.Done.MouseButton1Click:Connect(function()
		bounceUI(florist.Done, UDim2.new(0.161, 0, 0.147, 0), 1.3)
		Florist:advance(gameInst)
	end)
	gameInst.leave = florist.Leave.MouseButton1Click:Connect(function()
		bounceUI(florist.Done, UDim2.new(0.161, 0, 0.147, 0), 1.3)
		flag = true
	end)
	florist.Enabled = true
	florist.Done.Visible = true
	florist.Leave.Visible = true
	florist.Order.Visible = true
	Florist:casttoUI(gameInst)

	while gameInst.timeLeft > 0 do
		gameInst.timeLeft -= 0.1
		florist.Order.Timer.Remaining:TweenSize(
			UDim2.new(1 / gameInst.startTime * gameInst.timeLeft, 0, 1, 0),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Linear,
			0.1
		)

		if flag then
			break
		else
			task.wait(0.1)
		end
	end

	Florist:endGame(gameInst)
end

function Florist:LoadSign(instance)
	local settingsClickPart = instance:WaitForChild("SettingsClickPart")
	local clickDetector = settingsClickPart:WaitForChild("ClickDetector")
	local highlight = settingsClickPart:WaitForChild("SettingsImage"):WaitForChild("Highlight")
	clickDetector.MouseHoverEnter:Connect(function()
		highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	end)
	clickDetector.MouseHoverLeave:Connect(function()
		highlight.OutlineColor = Color3.fromRGB(0, 0, 0)
	end)
	clickDetector.MouseClick:Connect(function(p)
		if p ~= LocalPlayer then
			return
		end

		settings:SetAttribute("Active", not settings:GetAttribute("Active"))

		if settings:GetAttribute("Active") then
			WidgetHandler.openUI(settings)
			settings.SettingList.CanvasPosition = Vector2.new(0, 1000)
		else
			WidgetHandler.closeUI(settings)
		end

		Sound.byName("Click")({ Parent = workspace })
	end)
end

function Florist:LoadTimer(instance)
	local ui = instance:WaitForChild("UI")
	local time = ui:WaitForChild("BillboardGui"):WaitForChild("Time")
	task.spawn(function()
		while task.wait(1) and instance and instance.Parent do
			time.Text = "Refresh in: " .. UTCTimer:GetTimeUntilNextDay(true)
		end
	end)
	local v2 = DataController:WaitForMyReplica()
	local title = ui:WaitForChild("BillboardGui"):WaitForChild("Title")

	local function SetTitle(madeToday)
		if madeToday >= 5 then
			title.TextColor3 = Color3.fromRGB(235, 0, 0)
			title.UIStroke.Color = Color3.fromRGB(255, 255, 255)
			title.Text = "Out of stock!"
		else
			title.TextColor3 = Color3.fromRGB(255, 255, 255)
			title.UIStroke.Color = Color3.fromRGB(255, 126, 244)
			title.Text = "Orders Available: " .. 5 - madeToday
		end
	end

	v2:ListenToChange({ "FlowerInfo", "MadeToday" }, SetTitle)
	SetTitle(v2.Data.FlowerInfo.MadeToday or 0)
end

function Florist:CreateBooth(instance)
	local activate = instance:WaitForChild("default"):WaitForChild("Prompt"):WaitForChild("Activate")
	local triggeredConnection = activate.Triggered:Connect(function(player)
		if player ~= LocalPlayer then
			return
		end

		Florist:startGame(instance)
	end)
	activate.AncestryChanged:Connect(function()
		if not activate:IsDescendantOf(workspace) then
			triggeredConnection:Disconnect()
		end
	end)
end

function Florist.Init(_)
	local function prep()
		if Florist._didPrep or Florist._isDelivering then
			return
		end

		Florist._didPrep = true
		workspace:WaitForChild("Freeplay"):WaitForChild("Minigame"):WaitForChild("Stands")
		Florist._togglePrompts = {}
		CollectionService:GetInstanceAddedSignal("FlowerStand"):Connect(function(p)
			Florist:CreateBooth(p)
		end)

		for _, v2 in ipairs(CollectionService:GetTagged("FlowerStand")) do
			local v3 = v2
			task.spawn(function()
				Florist:CreateBooth(v3)
			end)
		end

		CollectionService:GetInstanceAddedSignal("SettingSign"):Connect(function(p)
			Florist:LoadSign(p)
			Florist:LoadTimer(p)
		end)

		for _, v2 in ipairs(CollectionService:GetTagged("SettingSign")) do
			local v3 = v2
			task.spawn(function()
				Florist:LoadSign(v3)
				Florist:LoadTimer(v3)
			end)
		end
	end

	if workspace:GetAttribute("ServerType") and workspace:GetAttribute("ServerType") == "Freeplay" then
		task.spawn(prep)
	end

	workspace:GetAttributeChangedSignal("ServerType"):Connect(function()
		if workspace:GetAttribute("ServerType") == "Freeplay" then
			task.spawn(prep)
		end
	end)
end

return Florist