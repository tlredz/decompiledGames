local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Component = require(ReplicatedStorage.Packages.Component)
local VFXUtil = require(ReplicatedStorage.Utilities.VFXUtil)
local PhysicsUtil = require(ReplicatedStorage.Utilities.PhysicsUtil)
local Maid = require(ReplicatedStorage.Utilities.Maid)
require(ReplicatedStorage.Utilities.CinematicCameraFocus)
require(ReplicatedStorage.Utilities.GetRemoteEvent)
local random = Random.new(os.time())
local LocalPlayer = Players.LocalPlayer
local glindaPop = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("VFX"):WaitForChild("GlindaPop")
local v = Component.new({
	Tag = "GlindaBubble",
	Ancestors = { workspace },
	Extensions = {}
})

function v:Reset()
	TweenService:Create(self.Bubble, TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = self.StartSize,
		Transparency = self.StartTransparency
	}):Play()
	task.wait(0.65)
	self.Popped = false
end

function v:Pop()
	self.Popped = true
	self.PopSFX:Play()
	local size = self.StartSize * 1.75
	TweenService:Create(self.Bubble, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Size = size,
		Transparency = 1
	}):Play()
	VFXUtil:EmitAll(self.Bubble)
	task.delay(40, function()
		if not (self.Bubble and self.Bubble.Parent) then
			return
		end

		self.Bubble.Size = Vector3.new(0.1)
		self:Reset()
	end);
	(nil):FireServer(self.Instance.Name)
end

function v:Construct()
	self.Bubble = self.Instance:WaitForChild("Icosphere")
	self.Popped = false
	self.Maid = Maid.new()
	self.OffSetNumber = random:NextNumber(-1000, 1000)
	self.StartTransparency = self.Bubble.Transparency
	self.StartSize = self.Bubble.Size

	for _, child in ipairs(glindaPop:GetChildren()) do
		local clone = child:Clone()
		clone.Parent = self.Bubble
	end

	VFXUtil:ScaleEmitter(self.Bubble, self.StartSize.X / 10)
	self.PopSFX = Instance.new("Sound")
	self.PopSFX.SoundId = "rbxassetid://100501361304673"
	self.PopSFX.Volume = 0.5
	self.PopSFX.Parent = self.Bubble
	self.Bubble.Touched:Connect(function(otherPart)
		local playerFromCharacter = Players:GetPlayerFromCharacter(otherPart.Parent)

		if not playerFromCharacter or playerFromCharacter ~= LocalPlayer or self.Popped then
			return
		end

		self:Pop()
		local character = LocalPlayer.Character

		if not character then
			return
		end

		PhysicsUtil:Knockback(
			character,
			(otherPart.Parent.PrimaryPart.Position - self.Bubble.Position).Unit * createVector(1, 0, 1) + createVector(0, 0.5, 0),
			85
		)
	end)
	task.delay(self.OffSetNumber / 300 + random:NextNumber(10, 750) / 100, function()
		TweenService:Create(
			self.Bubble,
			TweenInfo.new(35 / self.StartSize.X, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{
				Position = self.Bubble.Position + createVector(0, 10, 0)
			}
		):Play()
	end)
	self.Bones = {}
	self.BoneOffsets = {}

	for _, bone in ipairs(self.Bubble:GetDescendants()) do
		if bone:IsA("Bone") then
			table.insert(self.Bones, bone)
		end
	end

	for _, bone in ipairs(self.Bones) do
		self.BoneOffsets[bone] = math.random() * 3.141592653589793 * 2
	end
end

function v.CleanUp(_) end

function v.Start(data)
	data.Maid:GiveTask(RunService.Heartbeat:Connect(function(_)
		local character = LocalPlayer.Character

		if not character then
			return
		end

		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

		if
			not humanoidRootPart
			or (humanoidRootPart.Position - data.Bubble.Position).Magnitude > (LocalPlayer:GetAttribute("RenderRadius") or 50) / 1.5
		then
			return
		end

		local v2 = 0.06 * ((data.Bubble.Size.X + data.Bubble.Size.Y + data.Bubble.Size.Z) / 3)
		local v3 = tick() + data.OffSetNumber

		for i, bone in ipairs(data.Bones) do
			local v4 = data.BoneOffsets[bone] + v3 * 2.5
			local v5 = math.sin(v4 + i * 0.3) * v2 * 0.4
			local v6 = math.sin(v4 * 0.8 + i * 0.5) * v2 * 1.1
			local v7 = math.cos(v4 + i * 0.4) * v2 * 0.4
			bone.Transform = CFrame.new(v5, v6, v7)
		end

		if data.Popped then
			return
		end

		local v4 = math.sin(v3 * 1) * 0.1 + 1
		data.Bubble.Size = data.Bubble.Size:Lerp(data.StartSize * v4, 0.5)
	end))
end

function v.Destroy(p)
	p.Maid:DoCleaning()
end

return v