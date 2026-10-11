local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
game:GetService("TweenService")
local Component = require(ReplicatedStorage.Packages.Component)
local VFXUtil = require(ReplicatedStorage.Utilities.VFXUtil)
require(ReplicatedStorage.Utilities.PhysicsUtil)
require(ReplicatedStorage.Utilities.GetRemoteEvent)
Random.new(os.time())
local LocalPlayer = Players.LocalPlayer
local essencePop = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("VFX"):WaitForChild("EssencePop")
local v = Component.new({
	Tag = "MagicEssense",
	Ancestors = { workspace },
	Extensions = {}
})

function v:Reset()
	for _, child in ipairs(self.Essense:GetChildren()) do
		if child.Name ~= "Emit" then
			VFXUtil:ToggleEnable(child, true)
		end
	end

	self.Popped = false
end

function v:Pop()
	self.Popped = true
	self.PopSFX:Play()
	VFXUtil:ToggleEnable(self.Essense, false)
	VFXUtil:EmitAll(self.Essense.Emit)
	task.delay(75, function()
		if not (self.Essense and self.Essense.Parent) then
			return
		end

		self:Reset()
	end);
	(nil):FireServer(self.Instance.Name)
end

function v:Construct()
	self.Essense = self.Instance
	self.Popped = false
	self.PopSFX = Instance.new("Sound")
	self.PopSFX.SoundId = "rbxassetid://92326097800098"
	self.PopSFX.Volume = 0.5
	self.PopSFX.Parent = self.Essense

	for _, child in ipairs(essencePop:GetChildren()) do
		local clone = child:Clone()
		clone.Parent = self.Essense
	end

	self.Essense:SetAttribute("FloatPower", 0.5 + math.random(-20, 20) / 100)
	self.Essense:AddTag("Floater")
	self.Essense.Touched:Connect(function(otherPart)
		local playerFromCharacter = Players:GetPlayerFromCharacter(otherPart.Parent)

		if not playerFromCharacter or playerFromCharacter ~= LocalPlayer or self.Popped then
			return
		end

		self:Pop()
		local character = LocalPlayer.Character

		if not character then
			return
		end

		character:FindFirstChild("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
	end)
end

function v.CleanUp(_) end

function v.Destroy(p)
	p.Maid:DoCleaning()
end

return v