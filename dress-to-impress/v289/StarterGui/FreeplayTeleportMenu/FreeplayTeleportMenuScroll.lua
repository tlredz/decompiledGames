local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local FreeplayTeleportMenu = PlayerGui:WaitForChild("FreeplayTeleportMenu")
local LocationInfo = require(FreeplayTeleportMenu:WaitForChild("LocationInfo"))
local Sound = require(ReplicatedStorage.Utilities.Sound)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local scrollingFrame = FreeplayTeleportMenu:WaitForChild("Frame"):WaitForChild("Holder"):WaitForChild("ScrollingFrame")
local Close = FreeplayTeleportMenu.Frame:WaitForChild("Close")
local frame = scrollingFrame:WaitForChild("Frame")
local example = frame:WaitForChild("Example")
local uiListLayout = frame:WaitForChild("UIListLayout")
local freeplayTeleportMenu = PlayerGui:WaitForChild("Topbar"):WaitForChild("List"):WaitForChild("FreeplayTeleportMenu")

if not workspace:GetAttribute("ServerType") then
	workspace:GetAttributeChangedSignal("ServerType"):Wait()
end

if workspace:GetAttribute("ServerType") ~= "Freeplay" then
	return
end

for k, v in LocationInfo do
	local clone = example:Clone()
	clone.Name = k
	clone.LayoutOrder = v.index
	clone.ImageLabel.Title.Text = v.name
	clone.ImageLabel.Title.TextLabel.Text = v.name
	clone.ImageLabel.Image = v.image
	clone.Visible = true
	clone.Parent = frame
	local imageButton = clone.ImageLabel.ImageButton

	local function leave() -- 1 equivalent call inferred from this helper
		TweenService:Create(imageButton.UIScale, TweenInfo.new(0.2), { Scale = 1 }):Play()
	end

	imageButton.MouseEnter:Connect(function()
		TweenService:Create(imageButton.UIScale, TweenInfo.new(0.2), { Scale = 1.1 }):Play()
	end)
	imageButton.MouseLeave:Connect(leave)
	local v2 = k
	imageButton.Activated:Connect(function()
		if LocalPlayer:GetAttribute("CAT") then
			return
		end

		Sound.byName("Pop")({ Parent = workspace })
		leave() -- inferred equivalent call
		FreeplayTeleportMenu.Enabled = false
		GetRemoteEvent("FreeplayTeleportFromUI"):FireServer(v2)
	end)
end

local function getElements()
	local guiObjects = {}

	for _, guiObject in frame:GetChildren() do
		if guiObject:IsA("GuiObject") and guiObject.Name ~= "Example" then
			table.insert(guiObjects, guiObject)
		end
	end

	return guiObjects
end

local elements = getElements()
math.round(#elements / 2)
local layoutOrder = 1

local function updSize()
	local x = uiListLayout.AbsoluteContentSize.X
	local x2 = elements[1].AbsoluteSize.X
	local _ = elements[1].AbsolutePosition.X
	frame.Size = UDim2.new(0, x + x2 + x2 * 0.3, 1, 0)
	scrollingFrame.CanvasSize = UDim2.new(0, x + x2 + x2 * 0.3, 0, 0)
	local v = x2 * (layoutOrder - 1)
	local _ = v - scrollingFrame.AbsoluteCanvasSize.X / 2
	scrollingFrame.CanvasPosition = Vector2.new(v, 0)
end

updSize()
uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updSize)

local function updPosition()
	local x = scrollingFrame.AbsoluteSize.X
	local v = x - x * 0.33
	local v2 = { distance = 10000, element = nil }

	for _, element in getElements() do
		local distance = math.abs(element.AbsolutePosition.X + element.AbsoluteSize.X / 2 - (scrollingFrame.AbsolutePosition.X + scrollingFrame.AbsoluteSize.X / 2))

		if distance < v2.distance then
			v2.distance = distance
			v2.element = element
		end

		local v3 = math.min(1, distance / v)
		element.ImageLabel.UIScale.Scale = 1.1 - v3 * 0.6
		element.ImageLabel.Position = UDim2.new(0.5, 0, -(v3 * 0.05) + 0.45, 0)
	end

	local v3 = math.min(1, v2.distance / v)
	FreeplayTeleportMenu.Frame.Holder.Pin.Position = UDim2.new(0.5, 0, 0.075 - v3 * 0.15, 0)
	layoutOrder = v2.element.LayoutOrder
end

updPosition()
scrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(updPosition)
Close.MouseEnter:Connect(function()
	TweenService:Create(Close.UIScale, TweenInfo.new(0.2), { Scale = 1.1 }):Play()
end)

local function leaveClose() -- 1 equivalent call inferred from this helper
	TweenService:Create(Close.UIScale, TweenInfo.new(0.2), { Scale = 1 }):Play()
end

Close.MouseLeave:Connect(leaveClose)
Close.Activated:Connect(function()
	Sound.byName("Pop")({ Parent = workspace })
	leaveClose() -- inferred equivalent call
	FreeplayTeleportMenu.Enabled = false
end)
local v = {}

local function initPrompt(p)
	if v[p] then
		return
	end

	v[p] = true
	p.Triggered:Connect(function(_)
		if FreeplayTeleportMenu.Enabled == true then
			return
		end

		FreeplayTeleportMenu.Frame.Position = UDim2.new(0.5, 0, 0.6, 0)
		FreeplayTeleportMenu.Enabled = true
		TweenService:Create(FreeplayTeleportMenu.Frame, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
			Position = UDim2.new(0.5, 0, 0.5, 0)
		}):Play()
	end)
end

for _, v2 in CollectionService:GetTagged("TeleportPointPrompt") do
	if v[v2] then
		continue
	end

	v[v2] = true
	v2.Triggered:Connect(function(_)
		if FreeplayTeleportMenu.Enabled == true then
			return
		end

		FreeplayTeleportMenu.Frame.Position = UDim2.new(0.5, 0, 0.6, 0)
		FreeplayTeleportMenu.Enabled = true
		TweenService:Create(FreeplayTeleportMenu.Frame, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
			Position = UDim2.new(0.5, 0, 0.5, 0)
		}):Play()
	end)
end

CollectionService:GetInstanceAddedSignal("TeleportPointPrompt"):Connect(initPrompt)
freeplayTeleportMenu.Visible = true
freeplayTeleportMenu.MouseEnter:Connect(function()
	TweenService:Create(freeplayTeleportMenu, TweenInfo.new(0.2), {
		ImageColor3 = Color3.fromRGB(225, 225, 225)
	}):Play()
end)
freeplayTeleportMenu.MouseLeave:Connect(function()
	TweenService:Create(freeplayTeleportMenu, TweenInfo.new(0.2), {
		ImageColor3 = Color3.fromRGB(255, 255, 255)
	}):Play()
end)
freeplayTeleportMenu.Activated:Connect(function()
	if FreeplayTeleportMenu.Enabled == true then
		return
	end

	Sound.byName("Pop")({ Parent = workspace })
	FreeplayTeleportMenu.Frame.Position = UDim2.new(0.5, 0, 0.6, 0)
	FreeplayTeleportMenu.Enabled = true
	TweenService:Create(FreeplayTeleportMenu.Frame, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
		Position = UDim2.new(0.5, 0, 0.5, 0)
	}):Play()
end)