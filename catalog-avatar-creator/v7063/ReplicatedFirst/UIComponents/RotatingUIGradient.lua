local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

function SetupRotatingUIGradient(instance)
	instance.Rotation = 0
	TweenService:Create(
		instance,
		TweenInfo.new(
			instance:GetAttribute("RotationTime") or 15,
			Enum.EasingStyle.Linear,
			Enum.EasingDirection.Out,
			-1
		),
		{ Rotation = 360 }
	):Play()
end

CollectionService:GetInstanceAddedSignal("RotatingUIGradient"):Connect(SetupRotatingUIGradient)

for _, v in pairs(CollectionService:GetTagged("RotatingUIGradient")) do
	SetupRotatingUIGradient(v)
end