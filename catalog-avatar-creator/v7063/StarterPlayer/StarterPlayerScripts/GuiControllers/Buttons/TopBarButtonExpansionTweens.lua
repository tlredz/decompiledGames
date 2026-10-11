local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local buttons = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons")
local v = { buttons:WaitForChild("TopBar"), buttons:WaitForChild("TopBarAlignedRight") }
local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function IsTouchInput() -- 1 equivalent call inferred from this helper
	return UserInputService.TouchEnabled and not UserInputService.MouseEnabled
		or UserInputService:GetLastInputType() == Enum.UserInputType.Touch
end

local function Collapse(instance)
	CollectionService:RemoveTag(instance, "TopbarButtonExpanded")
	local offset = instance.Size.Y.Offset
	TweenService:Create(instance, tweenInfo, {
		Size = UDim2.fromOffset(offset, offset)
	}):Play()
	TweenService:Create(instance.HoverTextLabel, tweenInfo, { TextTransparency = 1 }):Play()
end

local function CollapseAllExcept(p)
	for _, v2 in pairs(CollectionService:GetTagged("TopbarButtonExpanded")) do
		if v2 ~= p then
			Collapse(v2)
		end
	end
end

local function Expand(button)
	CollapseAllExcept(button)
	CollectionService:AddTag(button, "TopbarButtonExpanded")
	local offset = button.Size.Y.Offset
	TweenService:Create(button, tweenInfo, {
		Size = UDim2.fromOffset(offset * 3, offset)
	}):Play()
	TweenService:Create(button.HoverTextLabel, tweenInfo, { TextTransparency = 0 }):Play()
end

local function IsInTopbar(button) -- 2 equivalent calls inferred from this helper
	for _, ancestor in pairs(v) do
		if button:IsDescendantOf(ancestor) then
			return true
		end
	end

	return false
end

local function SetupTopbarButton(button)
	if button:IsA("GuiButton") and button:FindFirstChild("HoverTextLabel") then
		button.MouseEnter:Connect(function()
			Expand(button)
		end)
		button.MouseLeave:Connect(function()
			if IsTouchInput() then -- inferred equivalent call
				return
			end

			Collapse(button)
		end)
	end
end

local function SetupNonTopbarButton(button)
	if button:IsA("GuiButton") and not IsInTopbar(button) then -- inferred equivalent call
		button.MouseEnter:Connect(function()
			CollapseAllExcept(nil)
		end)
	end
end

for _, v2 in pairs(v) do
	for _, child in pairs(v2:GetChildren()) do
		SetupTopbarButton(child)
	end

	v2.ChildAdded:Connect(SetupTopbarButton)
end

for _, button in pairs(buttons:GetDescendants()) do
	if not button:IsA("GuiButton") or IsInTopbar(button) then -- inferred equivalent call
		continue
	end

	button.MouseEnter:Connect(function()
		CollapseAllExcept(nil)
	end)
end

buttons.DescendantAdded:Connect(SetupNonTopbarButton)
game.ReplicatedStorage.Events.ClientToggleUIVisible.Event:Connect(function(flag: boolean)
	if not flag then
		CollapseAllExcept(nil)
	end
end)