local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local VFXUtil_Version2 = require(ReplicatedStorage.Utilities.VFXUtil_Version2)
return {
	CreateBubble = function(p, cframe: CFrame, size: Vector3, transparency: number, vector: Vector3, duration: number)
		local clone = ReplicatedStorage.Assets.FunAdmin:WaitForChild("Mesh"):Clone()
		clone.CFrame = cframe
		clone.Anchored = true
		clone.CanCollide = false
		clone.Massless = true
		clone.Parent = p or workspace
		clone.Material = Enum.Material.Glass
		clone.Size = size
		clone.Transparency = transparency
		local highlight = Instance.new("Highlight")
		highlight.Enabled = false
		highlight.Parent = clone
		VFXUtil_Version2:addDebris(clone, duration)
		VFXUtil_Version2:cleanTween((TweenService:Create(
			clone,
			TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
			{ Transparency = 1, Size = vector }
		))):Play()
	end
}