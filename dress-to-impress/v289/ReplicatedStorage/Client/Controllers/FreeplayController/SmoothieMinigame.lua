local createVector = vector.create
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Controllers = ReplicatedStorage.Client.Controllers
local Utilities = ReplicatedStorage.Utilities
local Packages = ReplicatedStorage.Packages
local LocalModules = ReplicatedStorage.LocalModules
local DataController = require(Controllers.DataController)
local NotificationController = require(Controllers.NotificationController)
local InterfaceController = require(Controllers.InterfaceController)
require(Packages.Janitor)
local Fusion = require(Packages.Fusion)
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local GetRemoteFunction = require(Utilities.GetRemoteFunction)
local Player = require(Utilities.Player)
local KyleUtil = require(Utilities.KyleUtil)
local UTCTimer = require(Utilities.UTCTimer)
require(LocalModules.ConfettiEffect)
local WidgetHandler = require(LocalModules.WidgetHandler)
local Spring = require(LocalModules.Spring)
local Hydrate = Fusion.Hydrate
local Computed = Fusion.Computed
local OnEvent = Fusion.OnEvent
local LocalPlayer = Players.LocalPlayer
local character = LocalPlayer.Character or LocalPlayer.CharacterAdded
local humanoid = character:WaitForChild("Humanoid", 30)
local smoothieMinigame = Player.GetPlayerGui():WaitForChild("SmoothieMinigame")
local sfx = smoothieMinigame:WaitForChild("Sfx")
local countdown = smoothieMinigame:WaitForChild("Countdown")
local label = countdown:WaitForChild("Label")
local track = nil
local track2 = nil
local v = nil
local smoothieMinigame2 = ReplicatedStorage:WaitForChild("Assets").SmoothieMinigame
local fruits = smoothieMinigame2.Fruits
local minigame = smoothieMinigame2.Minigame
local trigger = minigame.Trigger
local customers = minigame.Customers
local stations = minigame.Stations
local SmoothieMinigame = {
	Name = "SmoothieController",
	_activeMinigame = Fusion.Value(false),
	_viewingResults = Fusion.Value(false),
	_startTimestamp = Fusion.Value(0),
	_holdingTray = Fusion.Value(false),
	_holdingDrink = Fusion.Value(false),
	_inCountdown = Fusion.Value(false),
	_holdingFruits = {}
}
local v2 = {
	Begin = GetRemoteEvent("SmoothieMinigameBegin"),
	Finished = GetRemoteEvent("SmoothieMinigameEnd"),
	SpawnNPC = GetRemoteEvent("SpawnSmoothieNPC"),
	SubmitOrder = GetRemoteFunction("SubmitSmoothie"),
	Countdown = GetRemoteEvent("SmoothieMinigameCountdown"),
	ToggleColorMode = GetRemoteEvent("ToggleColorBlind")
}
local tweenInfo = TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
local v3 = nil
local v4 = { "3", "2", "1", "GO!" }
local v5 = {
	Man = CFrame.new(-0.073, -0.082, 0.095) * CFrame.Angles(-1.5707963267948966, 0, 0),
	Woman = CFrame.new(-0.032, -0.072, 0.065) * CFrame.Angles(-1.5707963267948966, 0, 0)
}
local v6 = {
	Watermelon = {
		Color = Color3.fromRGB(255, 89, 89),
		Icon = "rbxassetid://91171569528240",
		Index = 1
	},
	Orange = {
		Color = Color3.fromRGB(255, 127, 15),
		Icon = "rbxassetid://122513521153486",
		Index = 2
	},
	Lemon = {
		Color = Color3.fromRGB(255, 227, 114),
		Icon = "rbxassetid://136973501099453",
		Index = 3
	},
	Lime = {
		Color = Color3.fromRGB(119, 255, 28),
		Icon = "rbxassetid://134780250141686",
		Index = 4
	},
	Mango = {
		Color = Color3.fromRGB(255, 156, 57),
		Icon = "rbxassetid://124038364504164",
		Index = 5
	}
}
local clones = {}
local clones2 = {}

local function populateOrder(folder)
	local clone = smoothieMinigame2.NPCOrder:Clone()
	local example = clone:FindFirstChild("Example", true)
	clone.Parent = folder.PrimaryPart

	for i = 1, 2 do
		local attribute = folder:GetAttribute("Fruit" .. i)
		local clone2 = example:Clone()
		clone2.Icon.Image = v6[attribute].Icon
		clone2.Number.Text = v6[attribute].Index
		clone2.Number.Label.Text = v6[attribute].Index
		clone2.Number.Visible = LocalPlayer:GetAttribute("ColorBlind") or false
		clone2.Visible = true
		clone2.Parent = example.Parent
	end
end

local function compareOrders(holdingFruits, p) -- 2 equivalent calls inferred from this helper
	for k, item in pairs(holdingFruits) do
		if p[k] ~= item then
			return false
		end
	end

	return true
end

local function highlightCustomers()
	for _, child in minigame.Customers:GetChildren() do
		if child:GetAttribute("Served") then
			continue
		end

		local v7 = { child:GetAttribute("Fruit1"), child:GetAttribute("Fruit2") }
		local v8 = { child:GetAttribute("Fruit2"), child:GetAttribute("Fruit1") }

		if
			not compareOrders(SmoothieMinigame._holdingFruits, v7) -- inferred equivalent call
			and not compareOrders(SmoothieMinigame._holdingFruits, v8) -- inferred equivalent call
		then
			continue
		end

		local clone = smoothieMinigame2.MatchedOrder:Clone()
		clone.Parent = child
		table.insert(clones, clone)
		local clone2 = smoothieMinigame2.CustomerArrow:Clone()
		clone2.Parent = character.PrimaryPart
		clone2.Attachment0 = minigame.Seats[child.Name].BeamAtt
		clone2.Attachment1 = character.PrimaryPart.RootRigAttachment
		table.insert(clones2, clone2)
	end
end

local function isUserUsingController() -- 2 equivalent calls inferred from this helper
	return UserInputService:GetLastInputType().Name:find("Gamepad") ~= nil
end

local function showTxt(text: string)
	local clone = label:Clone()
	clone.Text = text
	clone.TextLabel.Text = text
	clone.Parent = countdown
	Spring.target(clone, 0.75, 3, { Position = UDim2.fromScale(0.5, 0.5), TextTransparency = 0 })
	Spring.target(clone.UIStroke, 0.75, 3, { Transparency = 0 })
	Spring.target(clone.TextLabel, 0.75, 3, { TextTransparency = 0 })
	Spring.target(clone.TextLabel.UIStroke, 0.75, 3, { Transparency = 0 })
	v3 = clone
end

local function hideTxt(instance)
	Spring.target(instance, 0.75, 3, { Position = UDim2.fromScale(1.5, 0.5), TextTransparency = 1 })
	Spring.target(instance.UIStroke, 0.75, 3, { Transparency = 1 })
	Spring.target(instance.TextLabel, 0.75, 3, { TextTransparency = 1 })
	Spring.target(instance.TextLabel.UIStroke, 0.75, 3, { Transparency = 1 })
	task.delay(1, function()
		instance:Destroy()
	end)
end

local function updateColorBlindSign() -- 2 equivalent calls inferred from this helper
	local v7 = LocalPlayer:GetAttribute("ColorBlind") and "On" or "Off"
	minigame.ColorBlindMode.Sign.SurfaceGui.Frame.Status.Text = "Toggled: " .. v7
end

function SmoothieMinigame.Init(_)
	v = DataController:WaitForMyReplica()
	minigame.Parent = workspace
	SmoothieMinigame:SetupUI()
	SmoothieMinigame:SetupInfo()
	SmoothieMinigame:SetupBlenders()
	SmoothieMinigame:SetupFruits()
	SmoothieMinigame:SetupCustomerStations()
	Hydrate(trigger.Prompt)({
		Enabled = Computed(function()
			return not SmoothieMinigame._activeMinigame:get()
		end),
		[OnEvent("Triggered")] = function()
			v2.Begin:FireServer()

			if
				90 - (workspace:GetServerTimeNow() - v.Data.DrinksMinigame.LastPlayed) > 0
				or v.Data.DrinksMinigame.PlayedToday >= 7
				or SmoothieMinigame._activeMinigame:get()
			then
				return
			end

			if track ~= nil then
				track:Destroy()
				track = nil
			end

			if track2 ~= nil then
				track2:Destroy()
				track2 = nil
			end

			track = character.Humanoid:LoadAnimation(smoothieMinigame2.Animations[character.Gender.Value])
			track2 = character.Humanoid:LoadAnimation(smoothieMinigame2.Animations["Drink" .. character.Gender.Value])
		end
	})
	local flag = false
	Hydrate(minigame.ColorBlindMode.Att.Prompt)({
		[OnEvent("Triggered")] = function()
			if flag then
				return
			end

			flag = true
			v2.ToggleColorMode:FireServer()
			task.delay(0.5, function()
				flag = false
			end)
		end
	})
	v2.SpawnNPC.OnClientEvent:Connect(function(folder)
		local humanoid2 = folder:FindFirstChildOfClass("Humanoid")
		local child = minigame.Seats:FindFirstChild(folder.Name)
		local clone = smoothieMinigame2.Animate:Clone()
		clone.Parent = folder
		clone.Enabled = true
		folder:PivotTo(minigame:WaitForChild("Spawn"):GetPivot())

		for _, descendant in folder:GetDescendants() do
			if not (descendant:IsA("BasePart") and descendant ~= folder.PrimaryPart or descendant:IsA("Decal")) then
				continue
			end

			descendant:SetAttribute("OriginalTransparency", descendant.Transparency)
			descendant.Transparency = 1
		end

		task.wait(0.5)

		if not SmoothieMinigame._activeMinigame:get() then
			return
		end

		folder.Parent = minigame.Customers

		for _, descendant in folder:GetDescendants() do
			if not (descendant:IsA("BasePart") and descendant ~= folder.PrimaryPart or descendant:IsA("Decal")) then
				continue
			end

			Spring.target(descendant, 1, 1.75, {
				Transparency = descendant:GetAttribute("OriginalTransparency")
			})
		end

		while task.wait() and SmoothieMinigame._activeMinigame:get() do
			local vector = Vector3.new(child.Position.X, 0, child.Position.Z)
			local position = folder.PrimaryPart.Position
			local vector2 = Vector3.new(position.X, 0, position.Z)

			if (vector - vector2).Magnitude <= 1 then
				humanoid2:Move(createVector(0, 0, 0))
				break
			else
				humanoid2:Move((vector - vector2).Unit, false)
			end
		end

		folder.PrimaryPart.Anchored = true
		folder:PivotTo(child:GetPivot())
		folder:SetAttribute("Sitting", true)
		humanoid2.Animator:LoadAnimation(smoothieMinigame2.Animations.NPCSit):Play()
		populateOrder(folder)
	end)
	v2.Finished.OnClientEvent:Connect(function(p)
		SmoothieMinigame._activeMinigame:set(false)
		SmoothieMinigame._viewingResults:set(true)
		SmoothieMinigame._holdingTray:set(false)
		SmoothieMinigame._holdingDrink:set(false)
		SmoothieMinigame._holdingFruits = {}
		track:Stop()
		track2:Stop()

		for _, v7 in clones do
			v7:Destroy()
		end

		for _, v7 in clones2 do
			v7:Destroy()
		end

		clones = {}
		clones2 = {}

		if character:FindFirstChild("Tray") then
			character.Tray:Destroy()
		end

		if character:FindFirstChild("Smoothie") then
			character.Smoothie:Destroy()
		end

		local items = smoothieMinigame.Results.Background.Holder.Frame.Items
		items.Score.Label.Text = "Score: " .. p.CurrentScore .. "/" .. p.TotalCustomers
		items.Currency.Label.Text = "Flowers gained: " .. math.ceil(p.CurrentScore * 3)
		WidgetHandler.openUI(smoothieMinigame.Results)
	end)
	v2.Countdown.OnClientEvent:Connect(function()
		SmoothieMinigame._inCountdown:set(true)
		countdown.Visible = true
		sfx.Countdown:Play()

		for _, v7 in v4 do
			if v3 then
				hideTxt(v3)
			end

			showTxt(v7)
			task.wait(1)

			if v7 ~= "1" then
				continue
			end

			SmoothieMinigame._inCountdown:set(false)
			SmoothieMinigame._activeMinigame:set(true)
			SmoothieMinigame._startTimestamp:set(workspace:GetServerTimeNow())
		end

		hideTxt(v3)
		task.wait(1)
		countdown.Visible = false
		v3:Destroy()
		v3 = nil
	end)
	updateColorBlindSign() -- inferred equivalent call
	LocalPlayer:GetAttributeChangedSignal("ColorBlind"):Connect(function()
		for _, label2 in CollectionService:GetTagged("ColorBlindVisual") do
			if label2:IsA("TextLabel") then
				label2.Visible = LocalPlayer:GetAttribute("ColorBlind") or false
			end
		end

		updateColorBlindSign() -- inferred equivalent call
	end)
	LocalPlayer.CharacterAdded:Connect(function(character2)
		character = character2
		humanoid = character2:WaitForChild("Humanoid", 30)
	end)
end

function SmoothieMinigame:SetupUI()
	local uiScale = smoothieMinigame.HoldingItem.Drop.UIScale
	Hydrate(smoothieMinigame)({
		Enabled = Computed(function()
			return SmoothieMinigame._inCountdown:get()
				or SmoothieMinigame._activeMinigame:get()
				or SmoothieMinigame._viewingResults:get()
		end)
	})
	Hydrate(smoothieMinigame.Header)({
		Visible = Computed(function()
			return not SmoothieMinigame._inCountdown:get() and SmoothieMinigame._activeMinigame:get()
		end)
	})
	Hydrate(smoothieMinigame.Header.Timer.Background.TimerTextLabel)({
		Text = Computed(function()
			if not SmoothieMinigame._activeMinigame:get() then
				return ""
			end

			local v7 = math.max(180 - (InterfaceController.CurrentTimestamp:get() - SmoothieMinigame._startTimestamp:get()))
			return KyleUtil.convertToMS(v7)
		end)
	})
	Hydrate(smoothieMinigame.Header.Timer.Background.TimerTextLabel.TextLabel)({
		Text = Computed(function()
			if not SmoothieMinigame._activeMinigame:get() then
				return ""
			end

			local v7 = math.max(180 - (InterfaceController.CurrentTimestamp:get() - SmoothieMinigame._startTimestamp:get()))
			return KyleUtil.convertToMS(v7)
		end)
	})
	Hydrate(smoothieMinigame.HoldingItem)({
		Visible = Computed(function()
			return SmoothieMinigame._activeMinigame:get()
				and (SmoothieMinigame._holdingDrink:get() or SmoothieMinigame._holdingTray:get())
		end)
	})
	local value = Fusion.Value(false)
	Hydrate(smoothieMinigame.HoldingItem.Drop)({
		[OnEvent("MouseEnter")] = function()
			value:set(true)
			Spring.target(uiScale, 0.4, 3.5, { Scale = 1.1 })
		end,
		[OnEvent("MouseLeave")] = function()
			value:set(false)
			Spring.target(uiScale, 0.4, 3.5, { Scale = 1 })
		end,
		[OnEvent("MouseButton1Down")] = function()
			Spring.target(uiScale, 0.4, 3.5, { Scale = 0.9 })
		end,
		[OnEvent("MouseButton1Up")] = function()
			Spring.target(uiScale, 0.4, 3.5, {
				Scale = value:get() and 1.1 or 1
			})

			if value:get() then
				if #SmoothieMinigame._holdingFruits > 0 then
					SmoothieMinigame._holdingFruits = {}
				end

				if character:FindFirstChild("Smoothie") then
					character.Smoothie:Destroy()
				end

				SmoothieMinigame:UpdateTray()
				track:Stop()
				track2:Stop()
				SmoothieMinigame._holdingDrink:set(false)
			end
		end
	})
	WidgetHandler.register(smoothieMinigame.Results, smoothieMinigame.Results.Background.Close, {
		start = UDim2.fromScale(0.5, -1.5),
		open = UDim2.fromScale(0.5, 0.5)
	})
end

function SmoothieMinigame:SetupInfo()
	local canvas = trigger:WaitForChild("Info"):WaitForChild("Canvas")

	local function updateGamesLeft() -- 1 equivalent call inferred from this helper
		canvas.GamesLeft.Text = 7 - v.Data.DrinksMinigame.PlayedToday .. "/" .. 7
	end

	task.spawn(function()
		while task.wait(1) do
			canvas.Timer.Text = UTCTimer:GetTimeUntilNextDay(true)
			updateGamesLeft() -- inferred equivalent call
		end
	end)
end

function SmoothieMinigame:SetupBlenders()
	for _, child in stations:GetChildren() do
		local prompt = child:FindFirstChild("Prompt", true)

		if not prompt then
			continue
		end

		local sfx2 = child:FindFirstChild("Sfx", true)
		local blenderSpin = child.Ingredients.BlenderSpin
		local v7 = {
			Size = child.Ingredients.Drink.Size,
			Pos = child.Ingredients.Drink.Position,
			SpinPivot = child.Ingredients.BlenderSpin:GetPivot(),
			FullDrink = createVector(0.286, 0.847, 0.289)
		}
		local v8 = {}
		local value = Fusion.Value(false)
		local value2 = Fusion.Value(false)
		local tween = TweenService:Create(child.Ingredients.Drink, tweenInfo, {
			Size = v7.FullDrink,
			Position = v7.Pos + createVector(0, 0.4, 0)
		})
		local tween2 = TweenService:Create(child.Ingredients.Drink.Top, tweenInfo, {
			Position = createVector(0, 0.418, 0)
		})
		local tween3 = TweenService:Create(child.Ingredients.Drink.Bottom, tweenInfo, {
			Position = createVector(0, 0.4, 0)
		})
		local v9 = child

		local function toggleVFX(enabled: boolean, color: Color3?)
			for _, effect in v9.Ingredients:GetDescendants() do
				if not (effect:IsA("Beam") or effect:IsA("ParticleEmitter")) then
					continue
				end

				effect.Enabled = enabled

				if color ~= nil then
					effect.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, color),
						ColorSequenceKeypoint.new(1, color)
					})
				end
			end
		end

		local v10 = child

		local function collectDrink()
			value2:set(false)
			SmoothieMinigame._holdingDrink:set(true)
			SmoothieMinigame._holdingFruits = table.clone(v8)
			table.clear(v8)
			v10.Ingredients.Drink.Transparency = 1
			v10.Ingredients.Drink.Size = v7.Size
			v10.Ingredients.Drink.Position = v7.Pos
			local clone = smoothieMinigame2.Smoothie:Clone()
			clone.Liquid.Color = v6[SmoothieMinigame._holdingFruits[1]].Color
			clone.Parent = character
			local weld = Instance.new("Weld")
			weld.Part0 = character.LeftHand
			weld.Part1 = clone.PrimaryPart
			weld.Name = "HandWeld"
			weld.Parent = clone.PrimaryPart
			clone.Parent = character
			weld.C1 = v5[character.Gender.Value]
			clone:ScaleTo(0.75)
			track2:Play()
			highlightCustomers()
		end

		local v11 = child

		local function blend()
			value:set(true)
			sfx2:Play()
			local color = v6[v8[1]].Color
			blenderSpin.Liquid.Color = color
			blenderSpin.Liquid.Transparency = 0
			v11.Cup.Transparency = 0.6
			task.spawn(function()
				while value:get() do
					blenderSpin:PivotTo(blenderSpin:GetPivot() * CFrame.new(0, 0, 0.0025))
					task.wait(0.01)
					v11.Spin:PivotTo(v11.Spin:GetPivot() * CFrame.Angles(0, -0.17453292519943295, 0))
					blenderSpin:PivotTo(blenderSpin:GetPivot() * CFrame.Angles(0, 0, -0.17453292519943295))
					task.wait()
				end
			end)
			task.wait(0.1)

			if not SmoothieMinigame._activeMinigame:get() then
				return
			end

			toggleVFX(true, color)
			task.wait(1)

			if not SmoothieMinigame._activeMinigame:get() then
				return
			end

			v11.Ingredients.Drink.Color = color
			v11.Ingredients.Drink.Transparency = 0
			tween:Play()
			tween2:Play()
			tween3:Play()
			task.wait(5)
			sfx2:Stop()

			if not SmoothieMinigame._activeMinigame:get() then
				return
			end

			for _, effect in v11.Ingredients:GetDescendants() do
				if effect:IsA("Beam") or effect:IsA("ParticleEmitter") then
					effect.Enabled = false
				end
			end

			value:set(false)
			value2:set(true)
			blenderSpin.Liquid.Transparency = 1
			blenderSpin:PivotTo(v7.SpinPivot)
		end

		local v12 = child
		Hydrate(prompt)({
			Enabled = Computed(function()
				if SmoothieMinigame._activeMinigame:get() then
					return SmoothieMinigame._activeMinigame:get() and not value:get()
				end

				table.clear(v8)
				value:set(false)
				value2:set(false)

				for _, effect in v12.Ingredients:GetDescendants() do
					if effect:IsA("Beam") or effect:IsA("ParticleEmitter") then
						effect.Enabled = false
					end
				end

				tween:Cancel()
				tween2:Cancel()
				tween3:Cancel()
				blenderSpin.Liquid.Transparency = 1
				blenderSpin:PivotTo(v7.SpinPivot)
				v12.Ingredients.Drink.Transparency = 1
				v12.Ingredients.Drink.Size = v7.Size
				v12.Ingredients.Drink.Position = v7.Pos

				if sfx2 then
					sfx2:Stop()
				end

				return SmoothieMinigame._activeMinigame:get() and not value:get()
			end),
			[OnEvent("Triggered")] = function()
				if not SmoothieMinigame._activeMinigame:get() then
					return
				end

				if value:get() then
					NotificationController:Notify("Blender in use")
				elseif value2:get() then
					if SmoothieMinigame._holdingDrink:get() then
						NotificationController:Notify("Already holding a drink!")
					elseif #SmoothieMinigame._holdingFruits > 0 then
						NotificationController:Notify("Already holding fruit!")
					else
						collectDrink()
					end
				else
					if SmoothieMinigame._holdingDrink:get() then
						NotificationController:Notify("Already holding a drink!")
						return
					end

					if #SmoothieMinigame._holdingFruits <= 0 then
						NotificationController:Notify("No fruits to blend")
						return
					end

					for i = 2 - #v8, 1, -1 do
						table.insert(v8, SmoothieMinigame._holdingFruits[i])
						table.remove(SmoothieMinigame._holdingFruits, i)
					end

					SmoothieMinigame:UpdateTray()

					if #v8 == 2 then
						blend()
					end
				end
			end
		})
	end
end

function SmoothieMinigame:SetupFruits()
	for _, child in minigame.Fruit:GetChildren() do
		local click = child:FindFirstChild("Click")

		if not click then
			continue
		end

		local hydrate = Hydrate(click)
		local v7 = {
			MaxActivationDistance = Computed(function()
				if SmoothieMinigame._activeMinigame:get() then
					return 40
				end

				return 0
			end)
		}
		local v8 = child

		v7[OnEvent("MouseClick")] = function()
			if not SmoothieMinigame._activeMinigame:get() then
				return
			end

			if #SmoothieMinigame._holdingFruits >= 2 then
				NotificationController:Notify("Tray is full!")
				return
			end

			table.insert(SmoothieMinigame._holdingFruits, v8.Name)
			SmoothieMinigame:UpdateTray()
		end

		hydrate(v7)
		local consolePrompt = child.PrimaryPart:FindFirstChild("ConsolePrompt")

		if not consolePrompt then
			continue
		end

		local hydrate2 = Hydrate(consolePrompt)
		local v9 = {
			Enabled = Computed(function()
				InterfaceController.CurrentTimestamp:get()
				return SmoothieMinigame._activeMinigame:get() and isUserUsingController() -- inferred equivalent call
			end)
		}
		local v10 = child

		v9[OnEvent("Triggered")] = function()
			if not (SmoothieMinigame._activeMinigame:get() and isUserUsingController()) then -- inferred equivalent call
				return
			end

			if #SmoothieMinigame._holdingFruits >= 2 then
				NotificationController:Notify("Tray is full!")
				return
			end

			table.insert(SmoothieMinigame._holdingFruits, v10.Name)
			SmoothieMinigame:UpdateTray()
		end

		hydrate2(v9)
		local colorBlindHelp = child:FindFirstChild("ColorBlindHelp")

		if colorBlindHelp then
			Hydrate(colorBlindHelp.Canvas)({
				Enabled = Computed(function()
					InterfaceController.CurrentTimestamp:get()
					return SmoothieMinigame._activeMinigame:get() and LocalPlayer:GetAttribute("ColorBlind")
				end)
			})
		end
	end
end

function SmoothieMinigame:SetupCustomerStations()
	local function fadeNPC(folder)
		if folder:GetAttribute("Fading") then
			return
		end

		folder:SetAttribute("Fading", true)

		for _, descendant in folder:GetDescendants() do
			if not (descendant:IsA("BasePart") and descendant ~= folder.PrimaryPart or descendant:IsA("Decal")) then
				continue
			end

			Spring.target(descendant, 1, 3.5, { Transparency = 1 })
		end
	end

	for _, child in minigame.Seats:GetChildren() do
		local flag = false
		local prompt = child:FindFirstChild("Prompt")

		if not prompt then
			continue
		end

		local hydrate = Hydrate(prompt)
		local v7 = child
		local v8 = {
			Enabled = Computed(function()
				local child2 = minigame.Customers:FindFirstChild(v7.Name)
				local v8 = child2 and child2:GetAttribute("Sitting") and not child2:GetAttribute("Served") and true
					or false

				if not SmoothieMinigame._activeMinigame:get() and child2 then
					if child2:FindFirstChild("NPCOrder", true) then
						child2:FindFirstChild("NPCOrder", true):Destroy()
					end

					fadeNPC(child2)
				end

				return SmoothieMinigame._activeMinigame:get() and SmoothieMinigame._holdingDrink:get() and v8
			end)
		}
		local v9 = child

		v8[OnEvent("Triggered")] = function()
			if flag then
				return
			end

			flag = true
			prompt.Enabled = false

			for _, v10 in clones do
				v10:Destroy()
			end

			for _, v10 in clones2 do
				v10:Destroy()
			end

			clones = {}
			clones2 = {}
			local child2 = minigame.Customers:FindFirstChild(v9.Name)

			if not child2 or child2:GetAttribute("Served") then
				return
			end

			child2:SetAttribute("Served", true)
			local clone = table.clone(SmoothieMinigame._holdingFruits)
			SmoothieMinigame._holdingDrink:set(false)
			SmoothieMinigame._holdingFruits = {}

			if character:FindFirstChild("Smoothie") then
				character.Smoothie:Destroy()
			end

			track2:Stop()
			local v10 = v2.SubmitOrder:InvokeServer(tonumber(v9.Name), clone)

			if child2:FindFirstChild("NPCOrder", true) then
				child2:FindFirstChild("NPCOrder", true):Destroy()
			end

			local v11 = v10 and "Correct" or "Wrong"
			sfx[v11]:Play()
			local clone2 = smoothieMinigame2.VFX[v11]:Clone()

			for _, child3 in clone2:GetChildren() do
				child3.Parent = child2.PrimaryPart

				if child3:IsA("ParticleEmitter") then
					child3:Emit(child3:GetAttribute("EmitCount"))
				elseif child3:IsA("Attachment") then
					for _, emitter in child3:GetDescendants() do
						if emitter:IsA("ParticleEmitter") then
							emitter:Emit(emitter:GetAttribute("EmitCount"))
						end
					end
				end

				Debris:AddItem(child3, 2)
			end

			clone2:Destroy()
			task.wait(1)
			fadeNPC(child2)
			task.wait(0.5)
			flag = false
		end

		hydrate(v8)
	end
end

function SmoothieMinigame:UpdateTray()
	local tray = character:FindFirstChild("Tray")
	SmoothieMinigame._holdingTray:set(#SmoothieMinigame._holdingFruits > 0)

	if #SmoothieMinigame._holdingFruits <= 0 then
		if tray then
			tray:Destroy()
		end

		track:Stop()
	else
		if not tray then
			tray = smoothieMinigame2.Tray:Clone()
			tray:PivotTo(character.LeftHand.CFrame * CFrame.Angles(0, -1.5707963267948966, 0) * CFrame.new(0, 0.05, -0.05))
			tray.Main.Anchored = false
			local weldConstraint = Instance.new("WeldConstraint")
			weldConstraint.Part0 = character.LeftHand
			weldConstraint.Part1 = tray.Main
			weldConstraint.Parent = tray.Main
			tray.Parent = character
			track:Play()
		end

		for i = 1, 2 do
			local child = tray.Fruits:FindFirstChild((tostring(i)))
			child.Visual:ClearAllChildren()

			if not SmoothieMinigame._holdingFruits[i] then
				continue
			end

			local child2 = fruits:FindFirstChild(SmoothieMinigame._holdingFruits[i])

			if not child2 then
				continue
			end

			local clone = child2:Clone()
			clone:PivotTo(child:GetPivot())
			local weldConstraint = Instance.new("WeldConstraint")
			local part

			if clone:IsA("Model") then
				part = clone.PrimaryPart or clone
			else
				part = clone
			end

			weldConstraint.Part0 = part
			weldConstraint.Part1 = child
			weldConstraint.Parent = clone
			clone.Parent = child.Visual
		end
	end
end

return SmoothieMinigame