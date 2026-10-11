local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Money = ReplicatedStorage.Assets.UI.Templates.Shop.Money
local v = {
	Money = { "rbxassetid://72018334554051", "rbxassetid://17116160495" },
	Taiyaki = { "rbxassetid://133267111812834", "rbxassetid://121570143517093" }
}
local random = Random.new()
return function(parent, p: number, p2: string)
	local lastTime = os.clock()

	while os.clock() - lastTime <= p do
		local clone = Money:Clone()
		local number = random:NextNumber(0, 1)
		local number2 = random:NextNumber(0.065, 0.1)
		clone.Image = v[p2][random:NextInteger(1, 2)]
		clone.Position = UDim2.fromScale(number, -0.15)
		clone.Rotation = random:NextInteger(-360, 360)
		clone.Size = UDim2.fromScale(number2, number2)
		clone.Parent = parent
		local tween = TweenService:Create(clone, TweenInfo.new(random:NextNumber(2, 2.5), Enum.EasingStyle.Linear), {
			Position = UDim2.fromScale(number + random:NextNumber(-0.1, 0.1), 1.1),
			Rotation = clone.Rotation + random:NextInteger(-360, 360)
		})
		tween.Completed:Connect(function()
			clone:Destroy()
			tween:Destroy()
		end)
		tween:Play()
		task.wait(random:NextNumber(0, 0.03))
	end
end