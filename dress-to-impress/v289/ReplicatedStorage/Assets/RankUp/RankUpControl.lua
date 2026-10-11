local Lighting = game:GetService("Lighting")
game:GetService("ReplicatedStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
game:GetService("UserInputService")
local Registry = require(ReplicatedStorage.Content.Item.Registry)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local Spring = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
local Rank = script:WaitForChild("Rank")
local Reward = script:WaitForChild("Reward")
local Sparkle = script:WaitForChild("Sparkle")
local RankUp = script.Parent:WaitForChild("RankUp")
local Sunburst = RankUp:WaitForChild("Sunburst")
local Backdrop = RankUp:WaitForChild("Backdrop")
local Content = RankUp:WaitForChild("Content")
local Stars = Content:WaitForChild("Stars")
local Banner = Content:WaitForChild("Banner")
local RankNameShadowTextLabel = Banner:WaitForChild("RankNameShadowTextLabel")
local TitleGlow = Content:WaitForChild("TitleGlow")
local RankUpTextLabel = Content:WaitForChild("RankUpTextLabel")
local ClickToContinueTextLabel = Content:WaitForChild("ClickToContinueTextLabel")
local reward = script.Parent:WaitForChild("Reward")
local backdrop = reward:WaitForChild("Backdrop")
local sunburst = reward:WaitForChild("Sunburst")
local content = reward:WaitForChild("Content")
local titleGlow = content:WaitForChild("TitleGlow")
local NewItemTextLabel = content:WaitForChild("NewItemTextLabel")
content:WaitForChild("CircleSparkles")
content:WaitForChild("StarsSparkles")
local ItemBackGlow = content:WaitForChild("ItemBackGlow")
local Render = content:WaitForChild("Render")
local clickToContinueTextLabel = content:WaitForChild("ClickToContinueTextLabel")
local rankUp = script:WaitForChild("RankUp")
local NewItem = script:WaitForChild("NewItem")
local blurEffect = Instance.new("BlurEffect")
blurEffect.Parent = script
local tweenInfo = TweenInfo.new(0.5)
local tweenInfo2 = TweenInfo.new(15, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
local mouseButton1ClickConnection = nil
local v = nil
local v2 = nil
local v3 = {
	["Nail Design"] = "rbxassetid://140010573565735",
	["Diar Bag"] = "rbxassetid://18482949451",
	["Trend Setter Skirt"] = "rbxassetid://11648237415",
	TBD1 = "rbxassetid://12725219641",
	TBD2 = "rbxassetid://12424515827"
}

local function sparkleEffect(parent, p, duration, p2)
	for _ = 1, p2 do
		local clone = Sparkle:Clone()
		clone.Position = UDim2.fromScale(math.random(5, 1000) / 1000, math.random(5, 1000) / 1000)
		clone.Size = UDim2.fromScale(p, p)
		clone.Parent = parent
		task.defer(function()
			Spring.target(clone.UIScale, 0.4, 3, { Scale = 1 })
			task.wait(1)
			Spring.target(clone.UIScale, 0.4, 3, { Scale = 0 })
			task.wait(0.15)
			clone:Destroy()
		end)
		task.wait(duration)
	end
end

local function setupSunburst(sunburst2)
	if v then
		v:Cancel()
		v:Destroy()
	end

	if v2 then
		v2:Cancel()
		v2:Destroy()
	end

	v = TweenService:Create(sunburst2, tweenInfo2, { Rotation = 180 })
	v2 = TweenService:Create(sunburst2, tweenInfo2, { Rotation = 360 })
	v.Completed:Connect(function()
		v2:Play()
	end)
	v2.Completed:Connect(function()
		sunburst2.Rotation = 0
		v:Play()
	end)
	sunburst2.Rotation = 0
	v:Play()
end

local function cameraToggle(flag: boolean) -- 3 equivalent calls inferred from this helper
	if flag then
		blurEffect.Size = 24
		blurEffect.Parent = Lighting
		TweenService:Create(workspace.CurrentCamera, tweenInfo, { FieldOfView = 50 }):Play()
	else
		blurEffect.Parent = script
		TweenService:Create(workspace.CurrentCamera, tweenInfo, { FieldOfView = 70 }):Play()
	end
end

local function disconnectConnection() -- 2 equivalent calls inferred from this helper
	if mouseButton1ClickConnection then
		mouseButton1ClickConnection:Disconnect()
		mouseButton1ClickConnection = nil
	end
end

local function prizeUnlockedMenu()
	if string.find(Reward.Value, "Money") then
		Render.Image = "rbxassetid://17116066249"
		Render.PrizeName.Text = Reward.Value
		Render.PrizeName.TextLabel.Text = Reward.Value
	else
		local v4 = Registry:Get(Reward.Value)

		if v4 then
			Render.Image = typeof(v4.Render) == "table" and v4.Render[1] or v4.Render
		else
			Render.Image = v3[Reward.Value] == nil and "" or v3[Reward.Value] or ""
		end
	end

	reward.Visible = true
	setupSunburst(sunburst)
	backdrop.ImageTransparency = 0
	task.wait(0.05)
	Spring.target(titleGlow, 0.75, 3, { AnchorPoint = Vector2.new(0.5, 0.5), ImageTransparency = 0 })
	Spring.target(NewItemTextLabel, 1, 5, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		TextTransparency = 0
	})
	Spring.target(NewItemTextLabel.UIStroke, 1, 4, { Transparency = 0 })
	Spring.target(NewItemTextLabel.TextLabel, 1, 4, { TextTransparency = 0 })
	Spring.target(NewItemTextLabel.TextLabel.UIStroke, 1, 4, { Transparency = 0 })
	task.wait(0.35)
	Spring.target(Render, 0.65, 3, { ImageTransparency = 0 })
	Spring.target(ItemBackGlow.UIScale, 0.25, 3.25, { Scale = 1 })
	Spring.target(Render.PrizeName.UIScale, 0.3, 2, { Scale = 1 })
	NewItem:Play()
	task.wait(0.175)
	Spring.target(sunburst.UIScale, 0.6, 3, { Scale = 1 })
	task.wait(0.05)
	task.defer(function()
		sparkleEffect(Render, 0.125, 0.125, 50)
	end)
	task.wait(2.5)
	clickToContinueTextLabel.Visible = true
	disconnectConnection() -- inferred equivalent call
	mouseButton1ClickConnection = clickToContinueTextLabel.Button.MouseButton1Click:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		mouseButton1ClickConnection:Disconnect()
		reward.Visible = false
		cameraToggle(false) -- inferred equivalent call
		script.Parent:Destroy()
	end)
end

local function rankUpMenu()
	RankNameShadowTextLabel.Text = Rank.Value
	RankNameShadowTextLabel.TextLabel.Text = Rank.Value
	cameraToggle(true) -- inferred equivalent call
	RankUp.Visible = true
	setupSunburst(Sunburst)
	TweenService:Create(Backdrop, tweenInfo, { ImageTransparency = 0 }):Play()
	task.wait(0.075)
	Spring.target(TitleGlow, 0.3, 3, { AnchorPoint = Vector2.new(0.5, 0.5), ImageTransparency = 0 })
	rankUp:Play()
	Spring.target(RankUpTextLabel, 0.6, 4, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		TextTransparency = 0
	})
	Spring.target(RankUpTextLabel.UIStroke, 0.6, 4, { Transparency = 0 })
	Spring.target(RankUpTextLabel.TextLabel, 0.6, 4, { TextTransparency = 0 })
	Spring.target(RankUpTextLabel.TextLabel.UIStroke, 0.6, 4, { Transparency = 0 })
	task.wait(0.05)
	Spring.target(Sunburst.UIScale, 0.3, 3, { Scale = 1 })
	task.defer(function()
		for i = 1, 3 do
			local star = Stars[tostring(i)]
			Spring.target(star, 0.35, 3, {
				Position = star:GetAttribute("finalPos"),
				ImageTransparency = 0
			})
			task.wait(0.1)
		end
	end)
	Spring.target(Banner.UIScale, 0.6, 4, { Scale = 1 })
	task.wait(0.05)
	Spring.target(RankNameShadowTextLabel, 0.75, 4, {
		Position = RankNameShadowTextLabel:GetAttribute("finalPos"),
		TextTransparency = 0
	})
	Spring.target(RankNameShadowTextLabel.UIStroke, 0.75, 4, { Transparency = 0 })
	Spring.target(RankNameShadowTextLabel.TextLabel, 0.75, 4, { TextTransparency = 0 })
	Spring.target(RankNameShadowTextLabel.TextLabel.UIStroke, 0.75, 4, { Transparency = 0 })
	task.wait(0.05)
	task.defer(function()
		sparkleEffect(RankNameShadowTextLabel, 0.5, 0.1, 35)
	end)
	task.wait(2)
	ClickToContinueTextLabel.Visible = true
	disconnectConnection() -- inferred equivalent call
	mouseButton1ClickConnection = ClickToContinueTextLabel.Button.MouseButton1Click:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		mouseButton1ClickConnection:Disconnect()
		RankUp.Visible = false

		if Reward.Value ~= "" then
			prizeUnlockedMenu()
			return
		end

		cameraToggle(false) -- inferred equivalent call
		script.Parent:Destroy()
	end)
end

rankUpMenu()