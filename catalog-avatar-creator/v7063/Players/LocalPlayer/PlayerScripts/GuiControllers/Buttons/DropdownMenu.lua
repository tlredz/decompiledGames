local Buttons = game.Players.LocalPlayer.PlayerGui:WaitForChild("Buttons")
local dropdownMenu = Buttons:WaitForChild("TopBar"):WaitForChild("DropdownMenu")
local list = dropdownMenu:WaitForChild("List")
local list2 = list:WaitForChild("List")
local scrollbarGhost = list:FindFirstChild("ScrollbarGhost")
local uiListLayout = list2:WaitForChild("UIListLayout")
local Workspace = game:GetService("Workspace")
list.AutomaticSize = Enum.AutomaticSize.None
list2.AutomaticSize = Enum.AutomaticSize.None
list2.AutomaticCanvasSize = Enum.AutomaticSize.None
list2.ScrollingDirection = Enum.ScrollingDirection.Y
list2.ClipsDescendants = true

local function UpdateListHeight()
	local currentCamera = Workspace.CurrentCamera

	if not currentCamera then
		return
	end

	local listViewportHeightReserve = dropdownMenu:GetAttribute("ListViewportHeightReserve")
	local v = typeof(listViewportHeightReserve) ~= "number" and 0 or math.max(0, listViewportHeightReserve)
	local v2 = math.max(0, currentCamera.ViewportSize.Y - v)
	local v3 = math.min(uiListLayout.AbsoluteContentSize.Y, v2)

	for _, v4 in { list, list2 } do
		local size = v4.Size
		local udim = UDim2.new(size.X.Scale, size.X.Offset, 0, v3)

		if size ~= udim then
			v4.Size = udim
		end
	end
end

local viewportSizeChangedConnection = nil

local function WatchCamera() -- 1 equivalent call inferred from this helper
	if viewportSizeChangedConnection then
		viewportSizeChangedConnection:Disconnect()
		viewportSizeChangedConnection = nil
	end

	local currentCamera = Workspace.CurrentCamera

	if currentCamera then
		viewportSizeChangedConnection = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateListHeight)
	end

	UpdateListHeight()
end

Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(WatchCamera)
uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateListHeight)
dropdownMenu:GetAttributeChangedSignal("ListViewportHeightReserve"):Connect(UpdateListHeight)
WatchCamera() -- inferred equivalent call
local TweenService = game:GetService("TweenService")
local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quint)
local v = false
local count = 0
local flag = false
local v2 = {}

local function GetAuthoredTransparency(uiStroke) -- 3 equivalent calls inferred from this helper
	local transparency = v2[uiStroke]

	if transparency ~= nil then
		return transparency
	end

	if uiStroke:IsA("UIStroke") then
		transparency = uiStroke.Transparency
	else
		transparency = uiStroke.BackgroundTransparency
	end

	v2[uiStroke] = transparency
	return transparency
end

local function IsFadedStroke(uiStroke) -- 4 equivalent calls inferred from this helper
	return uiStroke:IsA("UIStroke") and uiStroke.Name ~= "HoverUIStroke"
end

local function TweenStroke(descendant, flag2: boolean) -- 1 equivalent call inferred from this helper
	local transparency

	if flag2 then
		transparency = GetAuthoredTransparency(descendant) or 1 -- inferred equivalent call
	else
		transparency = 1
	end

	TweenService:Create(descendant, tweenInfo, { Transparency = transparency }):Play()
end

local function TweenScrollbarGhost(flag2: boolean)
	if not scrollbarGhost then
		return
	end

	local backgroundTransparency

	if flag2 then
		backgroundTransparency = GetAuthoredTransparency(scrollbarGhost) or 1 -- inferred equivalent call
	else
		backgroundTransparency = 1
	end

	TweenService:Create(scrollbarGhost, tweenInfo, {
		BackgroundTransparency = backgroundTransparency
	}):Play()

	for _, descendant in pairs(scrollbarGhost:GetDescendants()) do
		if IsFadedStroke(descendant) then -- inferred equivalent call
			TweenStroke(descendant, flag2) -- inferred equivalent call
		end
	end
end

local function TweenGradientTransparency(descendant, p: number)
	local v3 = descendant:FindFirstChild("TransparencyValue")

	if not v3 then
		v3 = Instance.new("NumberValue", descendant)
		v3.Name = "TransparencyValue"
		v3.Value = descendant.Transparency.Keypoints[1].Value
		v3:GetPropertyChangedSignal("Value"):Connect(function()
			descendant.Transparency = NumberSequence.new(v3.Value)
		end)
	end

	TweenService:Create(v3, tweenInfo, { Value = p }):Play()
end

local function ToggleDropdown(flag2: boolean)
	count += 1
	local v3 = count
	v = flag2
	dropdownMenu:SetAttribute("DropdownOpen", v)

	if v then
		local StarterGui = game:GetService("StarterGui")
		StarterGui:SetCore("ChatActive", false)
		list.Visible = true
		local StarterGui2 = game:GetService("StarterGui")
		StarterGui2:SetCore("ChatActive", false)
		flag = false

		if Buttons.TopCentre.Visible then
			local x = 1e999

			for _, button in pairs(Buttons.TopCentre:GetChildren()) do
				if button:IsA("GuiButton") and button.Visible and button.AbsolutePosition.X < x then
					x = button.AbsolutePosition.X
				end
			end

			Buttons.TopCentre.Visible = list.AbsolutePosition.X + list.AbsoluteSize.X + 10 < x

			if not Buttons.TopCentre.Visible then
				flag = true
			end
		end
	elseif flag then
		Buttons.TopCentre.Visible = true
		flag = false
	end

	TweenScrollbarGhost(v)
	local buttons = {}

	for _, button in pairs(list2:GetChildren()) do
		if button:IsA("GuiButton") and button.Visible then
			table.insert(buttons, button)
		end
	end

	table.sort(buttons, function(a, b)
		return a.AbsolutePosition.Y < b.AbsolutePosition.Y
	end)

	for _, folder in pairs(buttons) do
		TweenService:Create(folder, tweenInfo, {
			BackgroundTransparency = v and dropdownMenu.BackgroundTransparency or 1
		}):Play()

		for _, descendant in pairs(folder:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				TweenService:Create(descendant, tweenInfo, {
					ImageTransparency = v and 0 or 1
				}):Play()
			elseif descendant:IsA("TextLabel") then
				TweenService:Create(descendant, tweenInfo, {
					TextTransparency = v and 0 or 1
				}):Play()
			elseif descendant:IsA("UIGradient") then
				TweenGradientTransparency(descendant, v and 0 or 1)
			elseif IsFadedStroke(descendant) then -- inferred equivalent call
				local transparency

				if v then
					transparency = GetAuthoredTransparency(descendant) or 1 -- inferred equivalent call
				else
					transparency = 1
				end

				TweenService:Create(descendant, tweenInfo, { Transparency = transparency }):Play()
			end
		end

		task.wait(0.015)
	end

	task.wait(tweenInfo.Time)

	if count == v3 and flag2 == false then
		list.Visible = false
	end
end

dropdownMenu.Activated:Connect(function()
	ToggleDropdown(not v)
end)
dropdownMenu:GetPropertyChangedSignal("Visible"):Connect(function()
	if not dropdownMenu.Visible then
		ToggleDropdown(false)
	end
end)

for _, button in pairs(list2:GetChildren()) do
	if button:IsA("GuiButton") then
		button.Activated:Connect(function()
			ToggleDropdown(false)
		end)
	end
end

list.Visible = false
dropdownMenu:SetAttribute("DropdownOpen", false)

if scrollbarGhost then
	if v2[scrollbarGhost] == nil then
		local v3

		if scrollbarGhost:IsA("UIStroke") then
			v3 = scrollbarGhost.Transparency
		else
			v3 = scrollbarGhost.BackgroundTransparency
		end

		v2[scrollbarGhost] = v3
	end

	scrollbarGhost.BackgroundTransparency = 1

	for _, uiStroke in pairs(scrollbarGhost:GetDescendants()) do
		if not IsFadedStroke(uiStroke) then -- inferred equivalent call
			continue
		end

		if v2[uiStroke] == nil then
			local v3

			if uiStroke:IsA("UIStroke") then
				v3 = uiStroke.Transparency
			else
				v3 = uiStroke.BackgroundTransparency
			end

			v2[uiStroke] = v3
		end

		uiStroke.Transparency = 1
	end
end

for _, descendant in pairs(list2:GetDescendants()) do
	if descendant:IsA("GuiButton") then
		descendant.BackgroundTransparency = 1
	elseif descendant:IsA("TextLabel") then
		descendant.TextTransparency = 1
	elseif descendant:IsA("ImageLabel") then
		descendant.ImageTransparency = 1
	elseif descendant:IsA("UIGradient") then
		descendant.Transparency = NumberSequence.new(1)
	elseif IsFadedStroke(descendant) then -- inferred equivalent call
		if v2[descendant] == nil then
			local v3

			if descendant:IsA("UIStroke") then
				v3 = descendant.Transparency
			else
				v3 = descendant.BackgroundTransparency
			end

			v2[descendant] = v3
		end

		descendant.Transparency = 1
	end
end