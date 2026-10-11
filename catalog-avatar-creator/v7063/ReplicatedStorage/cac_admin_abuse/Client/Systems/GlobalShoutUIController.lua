local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@SFXManager")
local rbxassetfontsfamiliesComicNeueAngularjson = Font.new(
	"rbxasset://fonts/families/ComicNeueAngular.json",
	Enum.FontWeight.Bold
)
local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad)
local PlayerGui = Players.LocalPlayer.PlayerGui

local function createGlobalShoutUI()
	local screenGui = Instance.new("ScreenGui")
	screenGui.ResetOnSpawn = false
	screenGui.Name = "GlobalShoutUI"
	screenGui.DisplayOrder = 99999
	local frame = Instance.new("Frame")
	frame.Name = "Container"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundTransparency = 1
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(0.75, 0.75)
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = frame
	frame.Parent = screenGui
	screenGui.Parent = PlayerGui
	return screenGui
end

local function MessageLabel(instance)
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 0.05)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.Text = instance.Text
	textLabel.FontFace = rbxassetfontsfamiliesComicNeueAngularjson
	textLabel.RichText = true
	textLabel.TextScaled = true
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.TextTransparency = 1
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Transparency = 1
	uiStroke.Parent = textLabel
	textLabel.Parent = frame
	frame.Parent = instance.Parent
	TweenService:Create(textLabel, tweenInfo, { TextTransparency = 0 }):Play()
	TweenService:Create(uiStroke, tweenInfo, { Transparency = 0 }):Play()
	task.delay(instance.Lifetime, function()
		local tween = TweenService:Create(textLabel, tweenInfo, {
			Position = UDim2.fromScale(0, -0.25),
			TextTransparency = 1
		})
		tween.Completed:Once(function()
			frame:Destroy()
		end)
		TweenService:Create(uiStroke, tweenInfo, { Transparency = 1 }):Play()
		tween:Play()
	end)
end

local GlobalShoutUIController = { _interface = createGlobalShoutUI() }

function GlobalShoutUIController.DisplayMessage(_, text: string, value: number?)
	module:Play("GlobalShoutNotification")
	MessageLabel({
		Parent = GlobalShoutUIController._interface:FindFirstChild("Container"),
		Text = text,
		Lifetime = value or 10
	})
end

function GlobalShoutUIController.Init(_) end

function GlobalShoutUIController.Start(_) end

return GlobalShoutUIController