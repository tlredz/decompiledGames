local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local Spring = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
local header = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HUD"):WaitForChild("Header")
local background = header:WaitForChild("Timer"):WaitForChild("Background")
local timerTextLabel = background:WaitForChild("TimerTextLabel")
local textLabel = timerTextLabel:WaitForChild("TextLabel")
local customTheme = header:WaitForChild("CustomTheme")
local headerTextLabel = header:WaitForChild("HeaderTextLabel")
local textLabel2 = headerTextLabel:WaitForChild("TextLabel")
local fashionShow = ReplicatedStorage:WaitForChild("Fashion Show")
local status = fashionShow:WaitForChild("Status")
local hideHeader = fashionShow:WaitForChild("HideHeader")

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
		headerTextLabel.Text = status.Value
		textLabel2.Text = status.Value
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
		if workspace:GetAttribute("ServerType") == "Freeplay" then
			return
		end

		if status.Animate.Value then
			tweenHeader()
			return
		end

		headerTextLabel.Text = status.Value
		textLabel2.Text = status.Value
		headerTextLabel.TextTransparency = 0
		headerTextLabel.Position = UDim2.fromScale(0.5, 0.5)
		headerTextLabel.UIStroke.Transparency = 0
		textLabel2.TextTransparency = 0
		textLabel2.UIStroke.Transparency = 0

		for _, child in textLabel2.Sparkles:GetChildren() do
			child.ImageTransparency = 0.1
		end
	end

	local v = { "MERMAIDS!!" }

	local function updateCustomTheme()
		if ReplicatedStorage:GetAttribute("InRound") then
			customTheme.Text = ReplicatedStorage:GetAttribute("CustomThemeCreator") == nil and ""
				or "By @" .. ReplicatedStorage:GetAttribute("CustomThemeCreator")
				or ""
			customTheme.Visible = ReplicatedStorage:GetAttribute("CustomThemeCreator") ~= nil
		end

		local roundType = workspace:GetAttribute("RoundType")

		if not roundType then
			return
		end

		if
			workspace:GetAttribute("InRound")
			and roundType ~= nil
			and roundType ~= ""
			and not table.find(v, roundType)
		then
			customTheme.Text = "Challenge: " .. workspace:GetAttribute("RoundType")
			customTheme.Visible = roundType ~= "" and roundType ~= "Normal"

			if customTheme.Text == "Challenge: Limited Items" then
				customTheme.Visible = false
				task.wait(2)
				customTheme.Text = "Challenge: Limited Items (" .. (ReplicatedStorage:GetAttribute("ItemLimit") or 7) .. ")"
				customTheme.Visible = true
			end

			if roundType == "Technical Difficulties" then
				customTheme.Visible = false
				task.wait(5)
				customTheme.Visible = true
			end
		else
			customTheme.Visible = false
		end

		local bottomText = workspace:GetAttribute("BottomText")

		if bottomText ~= nil then
			customTheme.Text = bottomText
		end
	end

	updateHeader()
	status:GetPropertyChangedSignal("Value"):Connect(updateHeader)
	updateCustomTheme()
	workspace:GetAttributeChangedSignal("InRound"):Connect(updateCustomTheme)
	workspace:GetAttributeChangedSignal("RoundType"):Connect(updateCustomTheme)
	workspace:GetAttributeChangedSignal("BottomText"):Connect(updateCustomTheme)
	ReplicatedStorage:GetAttributeChangedSignal("CustomThemeCreator"):Connect(updateCustomTheme)
	header.Visible = not hideHeader.Value
	hideHeader:GetPropertyChangedSignal("Value"):Connect(function()
		header.Visible = not hideHeader.Value
	end)
end

local function initTimer()
	local function updateTimer()
		local timeLeft = ReplicatedStorage:GetAttribute("TimeLeft")

		if not timeLeft then
			return
		end

		local v = (timeLeft - timeLeft % 60) / 60
		local v2 = timeLeft - v * 60
		local v3 = v - (v - v % 60) / 60 * 60
		local text = string.format("%02i", v3) .. ":" .. string.format("%02i", v2)
		timerTextLabel.Text = text
		textLabel.Text = text
		Spring.target(background, 0.5, 2, {
			Position = UDim2.fromScale(0.5, timeLeft > 0 and -1.73 or -2.777)
		})
	end

	background.Position = UDim2.fromScale(0.5, -2.777)
	updateTimer()
	ReplicatedStorage:GetAttributeChangedSignal("TimeLeft"):Connect(updateTimer)
end

task.spawn(initHeader)
initTimer()