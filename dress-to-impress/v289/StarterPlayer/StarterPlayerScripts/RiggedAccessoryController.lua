local CollectionService = game:GetService("CollectionService")

local function Animate(animationController)
	if not animationController:IsA("AnimationController") then
		warn("Script is not attached to an AnimationController")
		return
	end

	local animation = animationController:WaitForChild("Animation", 5)

	if not animation then
		warn("No Animation instance found under the AnimationController")
		return
	end

	local track = animationController:LoadAnimation(animation)
	track:Play()

	if animationController:GetAttribute("Speed") then
		track:AdjustSpeed(animationController:GetAttribute("Speed"))
	end
end

for _, v in pairs(CollectionService:GetTagged("RiggedAccessoryController")) do
	Animate(v)
end

CollectionService:GetInstanceAddedSignal("RiggedAccessoryController"):Connect(function(p)
	Animate(p)
end)