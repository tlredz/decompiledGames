local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Sine)

function TweenObject(p, p2, p3)
	TweenService:Create(p, p3 or tweenInfo, p2):Play()
end

local function MarkStageCompleted(child)
	local number = child:WaitForChild("Number")
	number.Visible = false
	child.UIStroke.Enabled = false
	child.Checkmark.ImageTransparency = 0
	child.Label.TextColor3 = Color3.fromRGB(85, 255, 127)
	child.BackgroundColor3 = Color3.fromRGB(85, 255, 127)
end

local function MarkStageInProgress(child)
	local number = child:WaitForChild("Number")
	number.Visible = true
	child.UIStroke.Thickness = math.clamp(child.AbsoluteSize.Y / 4, 2, 4)
	child.UIStroke.Enabled = true
	child.Checkmark.ImageTransparency = 1
	child.Label.TextColor3 = Color3.fromRGB(255, 255, 255)
	child.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
end

local function MarkStageUndone(child)
	local number = child:WaitForChild("Number")
	number.Visible = true
	child.UIStroke.Enabled = false
	child.Checkmark.ImageTransparency = 1
	child.Label.TextColor3 = Color3.fromRGB(150, 150, 150)
	child.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
end

function SetupProgressBar(instance)
	local function UpdateBarDisplay()
		local stage = instance:GetAttribute("Stage")

		if stage == nil or tonumber(stage) == nil then
			return
		end

		for _, child in pairs(instance:WaitForChild("Stages"):GetChildren()) do
			if tonumber(child.Name) == stage then
				MarkStageInProgress(child)
				TweenObject(instance.Bar.Fill, {
					Size = UDim2.fromScale(child.Position.X.Scale, 1)
				})
			elseif tonumber(child.Name) < stage then
				MarkStageCompleted(child)
			else
				MarkStageUndone(child)
			end
		end
	end

	instance:GetAttributeChangedSignal("Stage"):Connect(UpdateBarDisplay)
	UpdateBarDisplay()
end

CollectionService:GetInstanceAddedSignal(script.Name):Connect(SetupProgressBar)

for _, v in pairs(CollectionService:GetTagged(script.Name)) do
	SetupProgressBar(v)
end