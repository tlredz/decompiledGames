local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local Spring = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
local boutiqueMinigameHud = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("BoutiqueMinigameHud")
local header = boutiqueMinigameHud:WaitForChild("Header")
local background = header:WaitForChild("Timer"):WaitForChild("Background")
local timerTextLabel = background:WaitForChild("TimerTextLabel")
local textLabel = timerTextLabel:WaitForChild("TextLabel")
local headerTextLabel = header:WaitForChild("HeaderTextLabel")
local textLabel2 = headerTextLabel:WaitForChild("TextLabel")
local Status = ReplicatedStorage.Assets.BoutiqueMinigame.Status
local TimeLeft = ReplicatedStorage.Assets.BoutiqueMinigame.TimeLeft

local function initHeader()
	local function resetHeader()
		Spring.target(headerTextLabel, 1, 1000, {
			TextTransparency = 1,
			Position = UDim2.fromScale(0.5, -0.3)
		})
		Spring.target(headerTextLabel.UIStroke, 1, 1000, { Transparency = 1 })
		Spring.target(textLabel2, 1, 1000, { TextTransparency = 1 })
		Spring.target(textLabel2.UIStroke, 1, 1000, { Transparency = 1 })

		for _, child in textLabel2.Sparkles:GetChildren() do
			Spring.target(child, 1, 100, { ImageTransparency = 1 })
		end
	end

	local function tweenHeader()
		resetHeader()
		task.wait(0.05)
		headerTextLabel.Text = Status.Value
		textLabel2.Text = Status.Value
		Spring.target(headerTextLabel, 1, 2, {
			TextTransparency = 0,
			Position = UDim2.fromScale(0.5, 0.5)
		})
		Spring.target(headerTextLabel.UIStroke, 1, 2, { Transparency = 0 })
		Spring.target(textLabel2, 1, 2, { TextTransparency = 0 })
		Spring.target(textLabel2.UIStroke, 1, 2, { Transparency = 0 })

		for _, child in textLabel2.Sparkles:GetChildren() do
			Spring.target(child, 0.75, 1.5, { ImageTransparency = 0.1 })
		end
	end

	local function updateHeader()
		if boutiqueMinigameHud.Enabled == true then
			tweenHeader()
			return
		end

		headerTextLabel.Text = Status.Value
		textLabel2.Text = Status.Value
		headerTextLabel.TextTransparency = 0
		headerTextLabel.Position = UDim2.fromScale(0.5, 0.5)
		headerTextLabel.UIStroke.Transparency = 0
		textLabel2.TextTransparency = 0
		textLabel2.UIStroke.Transparency = 0

		for _, child in textLabel2.Sparkles:GetChildren() do
			child.ImageTransparency = 0.1
		end
	end

	updateHeader()
	Status:GetPropertyChangedSignal("Value"):Connect(updateHeader)
end

local function initTimer()
	local function updateTimer()
		local text = TimeLeft.Value
		timerTextLabel.Text = text
		textLabel.Text = text
		Spring.target(background, 0.5, 2, {
			Position = UDim2.fromScale(0.5, text == "" and -2.777 or -1.73)
		})
	end

	background.Position = UDim2.fromScale(0.5, -2.777)
	updateTimer()
	TimeLeft.Changed:Connect(updateTimer)
end

task.spawn(initHeader)

local function updateTimer()
	local text = TimeLeft.Value
	timerTextLabel.Text = text
	textLabel.Text = text
	Spring.target(background, 0.5, 2, {
		Position = UDim2.fromScale(0.5, text == "" and -2.777 or -1.73)
	})
end

background.Position = UDim2.fromScale(0.5, -2.777)
updateTimer()
TimeLeft.Changed:Connect(updateTimer)