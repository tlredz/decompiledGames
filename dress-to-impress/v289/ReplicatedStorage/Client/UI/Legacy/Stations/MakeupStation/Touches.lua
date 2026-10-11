local Touches = {}
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local v = {}
local v2 = {}
local v3 = nil
local v4 = 0
local LocalPlayer = Players.LocalPlayer
local equippedTouches = LocalPlayer.PlayerGui.IWT:WaitForChild("MakeupChairs"):WaitForChild("Custom"):WaitForChild("EquippedTouches")
local CustomMakeup = require(ReplicatedStorage:WaitForChild("Content"):WaitForChild("CustomMakeup"))
local Makeup = ReplicatedStorage.Assets.UI.Templates.Stations.Makeup
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local remoteEvent = GetRemoteEvent("CustomTouchesReorder")
local remoteEvent2 = GetRemoteEvent("CustomMakeup")
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local PickerController = require(ReplicatedStorage.Client.Controllers.PickerController)

local function getButtons()
	local children = equippedTouches:GetChildren()
	table.sort(children, function(a, b)
		return (a:GetAttribute("OrderIndex") or 1e999) < (b:GetAttribute("OrderIndex") or 1e999)
	end)
	return children
end

local function idxOf(list, p) -- 2 equivalent calls inferred from this helper
	for i, v5 in ipairs(list) do
		if v5 == p then
			return i
		end
	end
end

local function mouseXScale() -- 2 equivalent calls inferred from this helper
	return (UserInputService:GetMouseLocation().X - equippedTouches.AbsolutePosition.X) / equippedTouches.AbsoluteSize.X
end

local function makeSlots(p)
	local v5 = 0.5 - 0.165 * (p - 1) / 2
	local result = {}

	for i = 1, p do
		result[i] = v5 + (i - 1) * 0.165
	end

	return result
end

local function tweenUIScale(instance, scale)
	local uiScale = instance:FindFirstChildOfClass("UIScale")

	if uiScale then
		TweenService:Create(uiScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Scale = scale
		}):Play()
	end
end

local function setToSlot(p, p2, p3)
	local udim = UDim2.fromScale(v2[p2], 0.5)

	if p3 then
		TweenService:Create(p, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = udim
		}):Play()
	else
		p.Position = udim
	end
end

local function SetButtonZIndex(folder, flag: boolean)
	local zIndex = flag and 1000 or 1
	local v5 = 1

	for _, guiObject in ipairs(folder:GetDescendants()) do
		if not guiObject:IsA("GuiObject") then
			continue
		end

		guiObject.ZIndex = zIndex + v5
		v5 += 1
	end

	folder.ZIndex = zIndex
end

local function layoutOthers(p)
	for i, v5 in ipairs(v) do
		if v5 == v3 then
			continue
		end

		setToSlot(v5, i, p)
		SetButtonZIndex(v5, false)
	end
end

local function nearestSlotIndex(p)
	local v5 = 1e999
	local v6 = 1

	for i, v7 in ipairs(v2) do
		local v8 = math.abs(p - v7)

		if not (v8 < v5) then
			continue
		end

		v6 = i
		v5 = v8
	end

	return v6
end

local function setAllScales(scale) -- 2 equivalent calls inferred from this helper
	for _, v5 in ipairs(v) do
		tweenUIScale(v5, scale)
	end
end

local function saveOrder()
	local makeupIndexes = {}

	for i, v5 in ipairs(v) do
		v5:SetAttribute("OrderIndex", i)
		v5.Order.Text = tostring(i)
		makeupIndexes[i] = v5:GetAttribute("MakeupIndex")
	end

	remoteEvent:FireServer(makeupIndexes)
end

local maid = Janitor.new()

local function stopDrag()
	if not v3 then
		return
	end

	local i = idxOf(v, v3) -- inferred equivalent call
	setToSlot(v3, i, true)
	setAllScales(1) -- inferred equivalent call
	SetButtonZIndex(v3, false)
	v4 = 0
	local orderIndex = v3:GetAttribute("OrderIndex")
	local currentColor = PickerController.currentColor
	maid:Cleanup()
	saveOrder()
	local orderIndex2 = v3:GetAttribute("OrderIndex")
	PickerController:NewTarget(nil, nil, { "Touches", v3:GetAttribute("MakeupIndex"), orderIndex2 }, nil, true)

	if orderIndex ~= orderIndex2 then
		PickerController:ApplyColor(currentColor, true)
	end

	v3 = nil
end

local function startDrag(state, input)
	if v3 or #v <= 1 then
		return
	end

	v3 = state
	SetButtonZIndex(state, true)

	for _, v5 in ipairs(v) do
		if v5 == state then
			tweenUIScale(v5, 1.1)
		else
			tweenUIScale(v5, 0.95)
		end
	end

	local v5 = state.AbsolutePosition.X + state.AbsoluteSize.X / 2
	v4 = (input.Position.X - v5) / equippedTouches.AbsoluteSize.X
	maid:Cleanup()
	maid:Add(RunService.RenderStepped:Connect(function()
		local v6 = math.clamp(mouseXScale() - v4, v2[1], v2[#v2]) -- inferred equivalent call
		state.Position = UDim2.fromScale(v6, 0.5)
		local v7 = nearestSlotIndex(v6)
		local i = idxOf(v, state) -- inferred equivalent call

		if v7 and i and v7 ~= i then
			table.remove(v, i)
			table.insert(v, v7, state)
			layoutOthers(true)
		end
	end), "Disconnect")
	maid:Add(input.Changed:Connect(function(p)
		if p == "UserInputState" and input.UserInputState == Enum.UserInputState.End then
			stopDrag()
		end
	end), "Disconnect")
end

local v5 = {}

local function reflow()
	local children = equippedTouches:GetChildren()
	table.sort(children, function(a, b)
		return (a:GetAttribute("OrderIndex") or 1e999) < (b:GetAttribute("OrderIndex") or 1e999)
	end)
	v = children
	local count = #v
	v2 = makeSlots(math.max(1, count))

	if count == 1 then
		v[1].Position = UDim2.fromScale(0.5, 0.5)
		setAllScales(1) -- inferred equivalent call

		if v3 then
			stopDrag()
		end
	else
		layoutOthers()

		for _, v6 in ipairs(v) do
			local maid2 = v5[v6]
			v6.Active = true
			local v7 = v6
			maid2:Add(v6.InputBegan:Connect(function(input)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					startDrag(v7, input)
				end
			end), "Disconnect")
		end
	end
end

function Touches.RefreshEquippedTouches()
	if not equippedTouches.Visible then
		return
	end

	for _, guiObject in equippedTouches:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	for i = 1, 10 do
		local attribute = LocalPlayer.Character.Head:GetAttribute("Feature_Touches" .. i)

		if not attribute then
			continue
		end

		local touch = CustomMakeup.Features.Touches[attribute]

		if not touch then
			continue
		end

		local clone = Makeup.EquippedTouchesTemplate:Clone()
		local maid2 = Janitor.new()
		v5[clone] = maid2
		local content = touch.Content
		local v6 = type(content) == "string" and { content } or content

		for j, image in ipairs(v6) do
			local imageLabel = Instance.new("ImageLabel", clone)
			imageLabel.Size = UDim2.fromScale(0.9, 0.9)
			imageLabel.Position = UDim2.fromScale(0.5, 0.5)
			imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
			imageLabel.BackgroundTransparency = 1
			imageLabel.Image = image
			imageLabel.ZIndex = j
		end

		clone.LayoutOrder = i
		clone.Order.Text = i
		clone:SetAttribute("OrderIndex", i)
		clone:SetAttribute("MakeupIndex", attribute)
		maid2:Add(clone.MouseButton1Down:Connect(function()
			PickerController:NewTarget(nil, nil, {
				"Touches",
				clone:GetAttribute("MakeupIndex"),
				clone:GetAttribute("OrderIndex")
			})
		end), "Disconnect")
		maid2:Add(clone.Unequip.Activated:Connect(function()
			warn("Activated")
			remoteEvent2:FireServer("Touches", nil, clone:GetAttribute("OrderIndex"))
			PickerController:CloseMenu()
		end), "Disconnect")
		clone.Parent = equippedTouches
		clone.Destroying:Connect(function()
			v5[clone]:Cleanup()
			v5[clone] = nil
		end)
	end

	reflow()
end

function Touches.CountTouches()
	local count = 0

	for i = 1, 6 do
		if LocalPlayer.Character.Head:GetAttribute("Feature_Touches" .. i) then
			count += 1
		end
	end

	return count
end

function Touches.IsTouchEquipped(p)
	for i = 1, 6 do
		if LocalPlayer.Character.Head:GetAttribute("Feature_Touches" .. i) == p then
			return i
		end
	end
end

function Touches.GetNextTouchNumber()
	return Touches.CountTouches() + 1
end

function Touches.init()
	reflow()
	equippedTouches:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		reflow()

		if v3 then
			local v6 = math.clamp(mouseXScale() - v4, v2[1], v2[#v2]) -- inferred equivalent call
			v3.Position = UDim2.fromScale(v6, 0.5)
		end
	end)
	equippedTouches.ChildRemoved:Connect(function(child)
		if v3 == child then
			stopDrag()
		end
	end)
end

return Touches