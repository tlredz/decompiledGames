local LocalPlayer = game.Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local buttons = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons")
local tweenInfo = TweenInfo.new(0.75, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local v = {
	buttons:WaitForChild("BottomLeft"),
	buttons:WaitForChild("BottomRight"),
	buttons:WaitForChild("BottomCentre")
}
local count = 0
local tweens = {}

local function IsTouchInput() -- 2 equivalent calls inferred from this helper
	return UserInputService.TouchEnabled and not UserInputService.MouseEnabled
		or UserInputService:GetLastInputType() == Enum.UserInputType.Touch
end

local function TweenLabel(instance, textTransparency: number)
	if tweens[instance] then
		tweens[instance]:Cancel()
	end

	local tween = TweenService:Create(instance.HoverTextLabel, tweenInfo, {
		TextTransparency = textTransparency
	})
	tweens[instance] = tween
	tween:Play()
end

local function HideLabel(instance) -- 3 equivalent calls inferred from this helper
	CollectionService:RemoveTag(instance, "BottomButtonLabelShown")
	TweenLabel(instance, 1)
end

local function HideAllLabelsExcept(p)
	for _, v2 in pairs(CollectionService:GetTagged("BottomButtonLabelShown")) do
		if v2 ~= p then
			HideLabel(v2) -- inferred equivalent call
		end
	end
end

local function ShowLabel(button)
	HideAllLabelsExcept(button)
	CollectionService:AddTag(button, "BottomButtonLabelShown")
	button.HoverTextLabel.Visible = true
	TweenLabel(button, 0)
	count += 1

	if IsTouchInput() then -- inferred equivalent call
		local v2 = count
		task.delay(4, function()
			if count == v2 and CollectionService:HasTag(button, "BottomButtonLabelShown") then
				HideLabel(button) -- inferred equivalent call
			end
		end)
	end
end

local function IsBottomButton(button) -- 2 equivalent calls inferred from this helper
	for _, v2 in pairs(v) do
		if button.Parent == v2 then
			return true
		end
	end

	return false
end

local function SetupBottomButton(button)
	local hoverTextLabel = button:IsA("GuiButton") and button:FindFirstChild("HoverTextLabel")

	if not hoverTextLabel then
		return
	end

	button.MouseEnter:Connect(function()
		ShowLabel(button)
	end)
	button.MouseLeave:Connect(function()
		if IsTouchInput() then -- inferred equivalent call
			return
		end

		HideLabel(button) -- inferred equivalent call
	end)
	hoverTextLabel.Visible = false
	hoverTextLabel.TextTransparency = 1
	hoverTextLabel.TextStrokeTransparency = 1
end

local function SetupOtherButton(button)
	if button:IsA("GuiButton") and not IsBottomButton(button) then -- inferred equivalent call
		button.MouseEnter:Connect(function()
			HideAllLabelsExcept(nil)
		end)
	end
end

for _, v2 in pairs(v) do
	for _, child in pairs(v2:GetChildren()) do
		SetupBottomButton(child)
	end

	v2.ChildAdded:Connect(SetupBottomButton)
end

for _, button in pairs(buttons:GetDescendants()) do
	if not button:IsA("GuiButton") or IsBottomButton(button) then -- inferred equivalent call
		continue
	end

	button.MouseEnter:Connect(function()
		HideAllLabelsExcept(nil)
	end)
end

buttons.DescendantAdded:Connect(SetupOtherButton)
game.ReplicatedStorage.Events.ClientToggleUIVisible.Event:Connect(function(flag: boolean)
	if flag then
		return
	end

	for _, instance in pairs(CollectionService:GetTagged("BottomButtonLabelShown")) do
		CollectionService:RemoveTag(instance, "BottomButtonLabelShown")

		if tweens[instance] then
			tweens[instance]:Cancel()
		end

		instance.HoverTextLabel.TextTransparency = 1
	end
end)