game:GetService("ProximityPromptService")
game:GetService("CollectionService")
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local AccessoryHandler = ReplicatedStorage.Assets.UI.Legacy.AccessoryHandler
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local accessoryHandler = PlayerGui:WaitForChild("AccessoryHandler")
local TextLabel = AccessoryHandler:WaitForChild("TextLabel")
local Highlight = AccessoryHandler:WaitForChild("Highlight")
local CultureFrames = PlayerGui:WaitForChild("CultureFrames")
local TagHandler = require(ReplicatedStorage.Utilities.TagHandler)
local CultureInfo = require(script:WaitForChild("CultureInfo"))
local v = nil
local v2 = {
	Pink = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 114, 241) },
	Red = { Color3.fromRGB(255, 51, 54), Color3.fromRGB(143, 0, 2) }
}

local function pullCard(cultureName)
	if v and v == cultureName then
		return
	end

	_G.Sounds.Pop:Play()
	v = cultureName
	local frame = CultureInfo.Frames[cultureName]
	local desc = CultureInfo.Descs[cultureName]
	CultureFrames.ImageLabel.Image = frame
	CultureFrames.ImageLabel.ScrollingFrame.TextLabel.Text = desc
	UDim2.new(0, 0, 2, 0)
	local textSize = TextService:GetTextSize(
		desc,
		math.ceil(CultureFrames.ImageLabel.ScrollingFrame.AbsoluteWindowSize.Y / 8),
		Enum.Font.FredokaOne,
		Vector2.new(
			CultureFrames.ImageLabel.ScrollingFrame.AbsoluteWindowSize.X,
			CultureFrames.ImageLabel.ScrollingFrame.AbsoluteWindowSize.Y * 20
		)
	)
	local udim = UDim2.new(0, 0, textSize.Y / CultureFrames.ImageLabel.ScrollingFrame.AbsoluteWindowSize.Y * 0.66, 0)
	CultureFrames.ImageLabel.ScrollingFrame.CanvasSize = udim
	local cultureBlur = game.Lighting:FindFirstChild("CultureBlur") or Instance.new("BlurEffect")
	cultureBlur.Name = "CultureBlur"
	cultureBlur.Parent = game.Lighting
	CultureFrames.ImageLabel.Position = UDim2.new(0.5, 0, -0.5, 0)
	CultureFrames.ImageLabel.ScrollingFrame.CanvasPosition = Vector2.new(0, 0)
	CultureFrames.ImageLabel.Visible = true
	TweenService:Create(CultureFrames.ImageLabel, TweenInfo.new(0.4), {
		Position = UDim2.new(0.5, 0, 0.5, 0)
	}):Play()
	TweenService:Create(cultureBlur, TweenInfo.new(0.2), { Size = 20 }):Play()
end

local function onMouseHoverEnter(parent, text, p)
	Highlight.Parent = parent
	Highlight.OutlineTransparency = 0
	Highlight.Enabled = true
	TextLabel.Parent = accessoryHandler
	TextLabel.Text = text
	TextLabel.TextColor3 = v2[p][1]
	TextLabel.UIStroke.Color = v2[p][2]
	TextLabel.Position = UDim2.fromOffset(UserInputService:GetMouseLocation().X, UserInputService:GetMouseLocation().Y)
	local RunService = game:GetService("RunService")
	Con = RunService.Heartbeat:Connect(function()
		TextLabel.Position = UDim2.fromOffset(
			UserInputService:GetMouseLocation().X,
			UserInputService:GetMouseLocation().Y
		)
	end)
end

local function onMouseHoverLeave() -- 1 equivalent call inferred from this helper
	if Con and typeof(Con) == "RBXScriptConnection" then
		Con:Disconnect()
	end

	Highlight.Enabled = false
	TextLabel.Parent = AccessoryHandler
	Highlight.Parent = AccessoryHandler
end

local v3 = {}
TagHandler:Add("ClickableFlag", function(parent)
	if v3[parent] then
		return
	end

	v3[parent] = {}
	local clickDetector = Instance.new("ClickDetector")
	clickDetector.CursorIcon = "none"
	clickDetector.Parent = parent
	local cultureName = parent:GetAttribute("CultureName")
	clickDetector.MouseClick:Connect(function()
		pullCard(cultureName)
	end)
	clickDetector.MouseHoverEnter:Connect(function()
		onMouseHoverEnter(parent, "View Card", "Pink")
	end)
	clickDetector.MouseHoverLeave:Connect(function()
		onMouseHoverLeave() -- inferred equivalent call
	end)
	v3[parent].clickDetector = clickDetector
end)
TagHandler:Clean("ClickableFlag", function(p)
	local v4 = v3[p]

	if not v4 then
		return
	end

	v4.clickDetector:Destroy()
	v3[p] = nil
end)

local function closeScale(scale)
	local uiScale = CultureFrames.ImageLabel.Close:FindFirstChild("UIScale") or Instance.new("UIScale")
	uiScale.Parent = CultureFrames.ImageLabel.Close
	TweenService:Create(uiScale, TweenInfo.new(0.3), { Scale = scale }):Play()
end

CultureFrames:WaitForChild("ImageLabel"):WaitForChild("Close").Activated:Connect(function()
	local cultureBlur = game.Lighting:FindFirstChild("CultureBlur")

	if cultureBlur then
		TweenService:Create(cultureBlur, TweenInfo.new(0.2), { Size = 0 }):Play()
	end

	_G.Sounds.Click:Play()
	TweenService:Create(CultureFrames.ImageLabel, TweenInfo.new(0.4), {
		Position = UDim2.new(0.5, 0, -0.5, 0)
	}):Play()
	v = nil
end)
CultureFrames.ImageLabel.Close.MouseEnter:Connect(function()
	closeScale(1.1)
end)
CultureFrames.ImageLabel.Close.MouseLeave:Connect(function()
	closeScale(1)
end)