local buttons = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons")
local scriptTemplates = buttons:WaitForChild("ScriptTemplates")
local TweenService = game:GetService("TweenService")
local v = {
	buttons.TopCentre,
	buttons.Left,
	buttons.Right,
	buttons.BottomLeft,
	buttons.BottomCentre,
	buttons.BottomRight
}
table.insert(v, buttons.TopBar)
table.insert(v, buttons.TopBarAlignedRight)
local tweenInfo = TweenInfo.new(0.3)
local tweenInfo2 = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local tweenInfo3 = TweenInfo.new(0.35, Enum.EasingStyle.Quint)
local v2 = {}

local function HideHoverStroke(p, p2)
	local v3 = v2[p]

	if not v3 then
		return
	end

	v2[p] = nil
	local tween = TweenService:Create(v3, p2 or tweenInfo, { Transparency = 1 })
	tween:Play()
	tween.Completed:Once(function(p3)
		if p3 == Enum.PlaybackState.Completed then
			v3:Destroy()
		end
	end)
end

local function SetupHoverStroke(button, borderStrokePosition, callback)
	local transparency = borderStrokePosition == Enum.BorderStrokePosition.Inner and 0 or 0.5
	button.MouseEnter:Connect(function()
		if callback and not callback() then
			return
		end

		local uiStroke = button:FindFirstChildOfClass("UIStroke") or scriptTemplates.HoverUIStroke:Clone()

		if uiStroke and uiStroke.Name ~= "HoverUIStroke" then
			return
		end

		uiStroke.Thickness = math.round(math.min(buttons.AbsoluteSize.X, buttons.AbsoluteSize.Y) * 0.003)

		if borderStrokePosition then
			uiStroke.BorderStrokePosition = borderStrokePosition
		end

		uiStroke.Transparency = 1
		uiStroke.Parent = button
		v2[button] = uiStroke
		TweenService:Create(uiStroke, tweenInfo, { Transparency = transparency }):Play()
	end)
	button.MouseLeave:Connect(function()
		HideHoverStroke(button)
	end)
end

for _, v3 in pairs(v) do
	for _, button in pairs(v3:GetChildren()) do
		if not button:IsA("GuiButton") or button:IsA("ImageButton") then
			continue
		end

		SetupHoverStroke(button)
	end
end

local dropdownMenu = buttons.TopBar:WaitForChild("DropdownMenu")
local list = dropdownMenu:WaitForChild("List"):WaitForChild("List")

local function IsDropdownOpen() -- 1 equivalent call inferred from this helper
	return dropdownMenu:GetAttribute("DropdownOpen") == true
end

for _, button in pairs(list:GetChildren()) do
	if not button:IsA("GuiButton") or button:IsA("ImageButton") then
		continue
	end

	SetupHoverStroke(button, Enum.BorderStrokePosition.Inner, IsDropdownOpen)
end

dropdownMenu:GetAttributeChangedSignal("DropdownOpen"):Connect(function()
	if IsDropdownOpen() then -- inferred equivalent call
		return
	end

	for _, button in pairs(list:GetChildren()) do
		if button:IsA("GuiButton") then
			HideHoverStroke(button, tweenInfo3)
		end
	end
end)
game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("ClientToggleUIVisible").Event:Connect(function(flag: boolean)
	if flag then
		return
	end

	for k in pairs(v2) do
		HideHoverStroke(k, tweenInfo2)
	end
end)