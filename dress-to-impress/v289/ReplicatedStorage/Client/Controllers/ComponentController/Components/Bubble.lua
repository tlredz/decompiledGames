local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Component = require(ReplicatedStorage.Packages.Component)
local VFXUtil = require(ReplicatedStorage.Utilities.VFXUtil)
local random = Random.new(os.time())
local LocalPlayer = Players.LocalPlayer
local pop = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("VFX"):WaitForChild("Pop")
local v = Component.new({
	Tag = "Bubble",
	Ancestors = { workspace },
	Extensions = {}
})
local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://124274504117297"
sound.Parent = workspace

function v:Reset()
	TweenService:Create(
		self.Bubble.BillboardGui,
		TweenInfo.new(0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ Size = UDim2.fromScale(8, 8) }
	):Play()
	TweenService:Create(
		self.Bubble.BillboardGui.ImageLabel,
		TweenInfo.new(0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ ImageTransparency = 0 }
	):Play()
	local tween = TweenService:Create(
		self.Bubble,
		TweenInfo.new(0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ Size = createVector(12, 6, 12) }
	)
	tween:Play()
	tween.Completed:Wait()
	self.Popped = false
end

function v:Pop()
	self.Popped = true
	self.PopSFX:Play()
	TweenService:Create(
		self.Bubble.BillboardGui,
		TweenInfo.new(0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ Size = UDim2.fromScale(20, 20) }
	):Play()
	TweenService:Create(
		self.Bubble.BillboardGui.ImageLabel,
		TweenInfo.new(0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ ImageTransparency = 1 }
	):Play()
	TweenService:Create(self.Bubble, TweenInfo.new(0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Size = createVector(0.1, 0.1, 0.1)
	}):Play()
	VFXUtil:EmitAll(self.Instance)
	task.delay(5, function()
		self:Reset()
	end)
end

function v:Construct()
	self.Bubble = self.Instance
	self.Popped = false

	for _, child in ipairs(pop:GetChildren()) do
		local clone = child:Clone()
		clone.Parent = self.Instance
	end

	self.PopSFX = Instance.new("Sound")
	self.PopSFX.SoundId = "rbxassetid://100501361304673"
	self.PopSFX.Volume = 0.5
	self.PopSFX.Parent = self.Bubble
	local flag = false
	self.Bubble.Touched:Connect(function(otherPart)
		local playerFromCharacter = Players:GetPlayerFromCharacter(otherPart.Parent)

		if playerFromCharacter and playerFromCharacter == LocalPlayer then
			if flag then
				return
			end

			self:Pop()
			flag = true
			local character = LocalPlayer.Character

			if not character then
				return
			end

			local humanoid = character:FindFirstChild("Humanoid")
			humanoid.JumpPower = 75
			humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
			sound:Play()
			task.wait(0.2)
			humanoid.JumpPower = 43
			flag = false
		end
	end)
	task.delay(random:NextNumber(10, 750) / 100, function()
		TweenService:Create(
			self.Bubble,
			TweenInfo.new(5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{
				Position = self.Bubble.Position + createVector(0, 10, 0)
			}
		):Play()
	end)
end

function v.CleanUp(_) end

function v.Start(_) end

function v:Destroy()
	self._janitor:Destroy()
end

return v