local LocalPlayer = game.Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local catalogGuiRemote = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("CatalogGuiRemote")
local topLeft = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI"):WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Catalog"):WaitForChild("TopLeft")
local searchBox = topLeft:WaitForChild("SearchBox")
local uiCorner = searchBox:FindFirstChildOfClass("UICorner")
local uiPadding = searchBox:FindFirstChildOfClass("UIPadding")
local uiStroke = searchBox:FindFirstChildOfClass("UIStroke")
local color = Color3.fromRGB(145, 145, 145)
local bottomLeftRadius = uiCorner and uiCorner.BottomLeftRadius
local bottomRightRadius = uiCorner and uiCorner.BottomRightRadius
local zIndex = topLeft.ZIndex
local v = {}
local flag = false
local count = 0
local v2 = {}
local v3 = {}
local frame = Instance.new("Frame")
frame.Name = "SearchSuggestions"
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.Visible = false
frame.BackgroundColor3 = searchBox.BackgroundColor3
frame.BackgroundTransparency = searchBox.BackgroundTransparency
local uiCorner2 = Instance.new("UICorner")
uiCorner2.TopLeftRadius = UDim.new(0, 0)
uiCorner2.TopRightRadius = UDim.new(0, 0)
uiCorner2.Parent = frame
local uiListLayout = Instance.new("UIListLayout")
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.FillDirection = Enum.FillDirection.Vertical
uiListLayout.Parent = frame
local clone = uiStroke and uiStroke:Clone()

if clone then
	clone.Parent = frame
end

frame.Parent = searchBox

local function Normalise(text: string)
	local v4 = string.gsub(text, "^%s+", "")
	local v5 = string.gsub(v4, "%s+$", "")
	local v6 = string.gsub(v5, "%s+", " ")
	return string.lower(v6)
end

local function UpdateLayout()
	local scale = uiPadding and uiPadding.PaddingLeft.Scale or 0
	local scale2 = uiPadding and uiPadding.PaddingRight.Scale or 0
	local v4 = 1 - scale - scale2
	frame.Position = UDim2.fromScale(-scale / v4, 1)
	frame.Size = UDim2.fromScale(1 / v4, #v3 * 0.8)
	local absoluteSize = searchBox.AbsoluteSize
	local v5 = bottomLeftRadius or UDim.new(0, 0)
	local v6 = v5.Scale * math.min(absoluteSize.X, absoluteSize.Y) + v5.Offset
	local v7 = absoluteSize.Y * 0.8
	local v8 = math.min(absoluteSize.X, v7 * #v3)
	local udim = UDim.new(not (v8 > 0) and 0 or v6 / v8 or 0, 0)
	local udim2 = UDim.new(v7 > 0 and v6 / v7 or 0, 0)
	uiCorner2.BottomLeftRadius = udim
	uiCorner2.BottomRightRadius = udim

	for k, v9 in v3 do
		local v10 = k == #v3
		v9.Size = UDim2.fromScale(1, 1 / #v3)
		local uiCorner3 = v9:FindFirstChildOfClass("UICorner")
		uiCorner3.BottomLeftRadius = v10 and udim2 or UDim.new(0, 0)
		uiCorner3.BottomRightRadius = v10 and udim2 or UDim.new(0, 0)
		v9.Divider.Visible = not v10
	end
end

local function SetOpen(visible: boolean) -- 1 equivalent call inferred from this helper
	if visible then
		frame.BackgroundColor3 = searchBox.BackgroundColor3
		frame.BackgroundTransparency = searchBox.BackgroundTransparency

		if clone then
			clone.Color = uiStroke.Color
			clone.Thickness = uiStroke.Thickness
			clone.Transparency = uiStroke.Transparency
			clone.Enabled = uiStroke.Enabled
		end

		UpdateLayout()
	end

	frame.Visible = visible
	topLeft.ZIndex = visible and 25 or zIndex

	if uiCorner then
		uiCorner.BottomLeftRadius = visible and UDim.new(0, 0) or bottomLeftRadius
		uiCorner.BottomRightRadius = visible and UDim.new(0, 0) or bottomRightRadius
	end
end

local function CreateRow(layoutOrder: number)
	local textButton = Instance.new("TextButton")
	textButton.Name = "Suggestion"
	textButton.LayoutOrder = layoutOrder
	textButton.AutoButtonColor = false
	textButton.BorderSizePixel = 0
	textButton.BackgroundColor3 = Color3.new(1, 1, 1)
	textButton.BackgroundTransparency = 1
	textButton.Text = ""
	local frame2 = Instance.new("Frame")
	frame2.Name = "Content"
	frame2.BackgroundTransparency = 1
	frame2.Size = UDim2.fromScale(1, 1)
	frame2.Parent = textButton
	local uiPadding2 = Instance.new("UIPadding")
	uiPadding2.PaddingLeft = UDim.new(0.05, 0)
	uiPadding2.PaddingRight = UDim.new(0.05, 0)
	uiPadding2.Parent = frame2
	local uiListLayout2 = Instance.new("UIListLayout")
	uiListLayout2.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout2.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout2.Padding = UDim.new(0.03, 0)
	uiListLayout2.Parent = frame2
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "Icon"
	imageLabel.LayoutOrder = 1
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxassetid://112277191875220"
	imageLabel.ImageColor3 = color
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.Size = UDim2.fromScale(0.5, 0.5)
	imageLabel.Parent = frame2
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
	uiAspectRatioConstraint.Parent = imageLabel
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "Label"
	textLabel.LayoutOrder = 2
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.fromScale(0, 0.56)
	textLabel.FontFace = Font.new(searchBox.FontFace.Family, Enum.FontWeight.Regular)
	textLabel.TextColor3 = searchBox.TextColor3
	textLabel.TextScaled = true
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextTruncate = Enum.TextTruncate.AtEnd
	textLabel.Text = ""
	textLabel.Parent = frame2
	local uiFlexItem = Instance.new("UIFlexItem")
	uiFlexItem.FlexMode = Enum.UIFlexMode.Fill
	uiFlexItem.Parent = textLabel
	local frame3 = Instance.new("Frame")
	frame3.Name = "Divider"
	frame3.BorderSizePixel = 0
	frame3.BackgroundColor3 = Color3.new(1, 1, 1)
	frame3.BackgroundTransparency = 0.92
	frame3.AnchorPoint = Vector2.new(0, 1)
	frame3.Position = UDim2.fromScale(0, 1)
	frame3.Size = UDim2.new(1, 0, 0, 1)
	frame3.Parent = textButton
	local uiCorner3 = Instance.new("UICorner")
	uiCorner3.TopLeftRadius = UDim.new(0, 0)
	uiCorner3.TopRightRadius = UDim.new(0, 0)
	uiCorner3.Parent = textButton
	textButton.MouseEnter:Connect(function()
		textButton.BackgroundTransparency = 0.9
	end)
	textButton.MouseLeave:Connect(function()
		textButton.BackgroundTransparency = 1
	end)
	textButton.Parent = frame
	return textButton
end

local function ShowSuggestions(list)
	v2 = table.move(list, 1, math.min(6, #list), 1, {})

	for k, text in v2 do
		local v4 = v3[k] or CreateRow(k)
		v3[k] = v4
		v4.Content.Label.Text = text
		v4.BackgroundTransparency = 1
	end

	for i = #v3, #v2 + 1, -1 do
		v3[i]:Destroy()
		v3[i] = nil
	end

	SetOpen(#v2 > 0 and searchBox:IsFocused())
end

local function SuggestionUnderPointer()
	if not frame.Visible then
		return nil
	end

	local v4 = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()

	for k, v5 in v3 do
		local absolutePosition = v5.AbsolutePosition
		local absoluteSize = v5.AbsoluteSize

		if
			v4.X >= absolutePosition.X
			and v4.X <= absolutePosition.X + absoluteSize.X
			and v4.Y >= absolutePosition.Y
			and v4.Y <= absolutePosition.Y + absoluteSize.Y
		then
			return v2[k]
		end
	end

	return nil
end

local function RequestSuggestions()
	if flag then
		return
	end

	count += 1
	local v4 = count
	local prefix = Normalise(searchBox.Text)

	if prefix == "" then
		ShowSuggestions({})
	elseif v[prefix] then
		ShowSuggestions(v[prefix])
	else
		task.delay(0.25, function()
			if v4 ~= count then
				return
			end

			local success, result = pcall(function()
				return catalogGuiRemote:InvokeServer({
					Action = "GetAutocompleteSuggestions",
					Prefix = prefix,
					Limit = 6
				})
			end)

			if success and result == false then
				flag = true
				ShowSuggestions({})
			else
				if not success or typeof(result) ~= "table" then
					return
				end

				v[prefix] = result

				if v4 == count then
					ShowSuggestions(result)
				end
			end
		end)
	end
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	if searchBox:IsFocused() then
		RequestSuggestions()
	end
end)
searchBox.Focused:Connect(RequestSuggestions)
searchBox.FocusLost:Connect(function(flag2: boolean)
	count += 1
	local text = not flag2 and SuggestionUnderPointer()
	SetOpen(false) -- inferred equivalent call

	if text then
		searchBox.Text = text
	end
end)
searchBox:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateLayout)