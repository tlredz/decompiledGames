local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Whitelist = require(script.Whitelist)
local v = {
	Name = true,
	TextScaled = true,
	ZIndexBehavior = true,
	DisplayOrder = true,
	Position = true,
	Size = true,
	BackgroundTransparency = true,
	TextTransparency = true,
	TextStrokeTransparency = true,
	TextColor3 = true,
	TextStrokeColor3 = true,
	Parent = true,
	Text = true,
	AnchorPoint = true,
	Enabled = true,
	ResetOnSpawn = true,
	Rotation = true,
	ZIndex = true,
	ClipsDescendants = true,
	Visible = true,
	LayoutOrder = true,
	Active = true
}

local function IsWhitelisted(p)
	if table.find(Whitelist.Players, p) then
		return true
	end

	for k, list in pairs(Whitelist.Groups) do
		if table.find(list, LocalPlayer:GetRankInGroup(k)) then
			return true
		end
	end
end

local name = LocalPlayer.Name
local UserId = LocalPlayer.UserId

if LocalPlayer:GetRankInGroup(17264167) > 244 and LocalPlayer.Name ~= "Pandalones_TV" then
	print("is whjitelisted!!!")
	return
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NameOverlay"
screenGui.DisplayOrder = 1000000000
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.ResetOnSpawn = false
local frame = Instance.new("Frame")
frame.Name = "Container"
frame.Size = UDim2.new(1, 0, 1, 36)
frame.Position = UDim2.new(0, 0, 0, -36)
frame.BackgroundTransparency = 1
frame.Rotation = 45
frame.Parent = screenGui

for i = 0, 23 do
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "TextObject"
	textLabel.TextScaled = true
	textLabel.TextColor3 = Color3.new(0, 0, 0)
	textLabel.TextTransparency = 0.8
	textLabel.TextStrokeTransparency = 0.985
	textLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
	textLabel.Text = string.rep(LocalPlayer.Name .. "   ", i % 2 + 20)
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.new(4, 0, 1 / 24, 0)
	textLabel.Position = UDim2.new(-1.5, 0, i / 24, 0)
	textLabel.Parent = frame
end

local function viewportChanged()
	local viewportSize = workspace.Camera.ViewportSize

	if viewportSize.X > viewportSize.Y then
		frame.SizeConstraint = Enum.SizeConstraint.RelativeXX
	else
		frame.SizeConstraint = Enum.SizeConstraint.RelativeYY
	end
end

workspace.Camera:GetPropertyChangedSignal("ViewportSize"):connect(viewportChanged)

local function checkProperty(_, p) -- 3 equivalent calls inferred from this helper
	local _ = v[p]
end

local function install(playerGui)
	screenGui.Parent = playerGui
	screenGui.Changed:connect(function(...)
		checkProperty(nil, ...) -- inferred equivalent call
	end)
	screenGui.ChildRemoved:connect(function() end)
	screenGui.ChildAdded:connect(function() end)
	screenGui.AncestryChanged:connect(function() end)
	frame.Changed:connect(function(...)
		checkProperty(nil, ...) -- inferred equivalent call
	end)
	frame.ChildRemoved:connect(function() end)
	frame.ChildAdded:connect(function() end)

	for _, descendant in pairs(frame:GetDescendants()) do
		descendant.Changed:connect(function(...)
			checkProperty(nil, ...) -- inferred equivalent call
		end)
		descendant.ChildRemoved:connect(function() end)
		descendant.ChildAdded:connect(function() end)
	end

	game.DescendantRemoving:connect(function(p)
		local _ = p == screenGui
	end)
end

install(LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui"))