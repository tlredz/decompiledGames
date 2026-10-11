local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
game:GetService("PhysicsService")
require(ReplicatedStorage.Utilities.TweenItemOnCurve)
require(ReplicatedStorage.Content.Types)
local RunwayEffectUtils = require(ReplicatedStorage.Utilities.RunwayEffectUtils)
local DoorSounds = ReplicatedStorage.Assets.TrickOrTreat.DoorSounds
local RunwayEffects = ReplicatedStorage.Assets.RunwayEffects
local random = Random.new()
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.FilterDescendantsInstances = {}
local _ = {
	"rbxassetid://79816191953629",
	"rbxassetid://95154819623766",
	"rbxassetid://113345142395653",
	"rbxassetid://111178110209882"
}
return function(p, childName: string)
	if not p then
		return
	end

	local folder = Instance.new("Folder")
	folder.Name = "DebrisCatcher"
	folder.Parent = workspace.Debris
	task.delay(10, function()
		folder:Destroy()
	end)
	local _currentCamera = workspace.CurrentCamera
	local character = Players.LocalPlayer.Character

	if not character then
		return
	end

	if not DoorSounds.Candies:FindFirstChild(childName) then
		warn("No model visual for the treat \"" .. childName .. "\"")
		return
	end

	for _ = 1, 15 do
		if not character.Parent then
			continue
		end

		local v = p.CFrame * CFrame.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), 0)
		local clone = DoorSounds.Candies[childName]:Clone()
		clone.Parent = folder
		clone.PrimaryPart.CollisionGroup = "Player"
		clone:ScaleTo(random:NextNumber(1, 2))
		clone:PivotTo(v * CFrame.Angles(
			math.rad((random:NextNumber(-360, 360))),
			math.rad((random:NextNumber(-360, 360))),
			(math.rad((random:NextNumber(-360, 360))))
		))
		clone.PrimaryPart.Anchored = false
		clone.PrimaryPart.throw:Play()
		RunwayEffectUtils:addVelocity(
			clone.PrimaryPart,
			(character.PrimaryPart.CFrame.Position + Vector3.new(
				random:NextNumber(-1, 1),
				random:NextNumber(-1, 1),
				random:NextNumber(-1, 1)
			) - v.Position).Unit,
			14.5,
			0.5
		)
		RunwayEffectUtils:detectHit(clone.PrimaryPart, raycastParams, function(folder2, _, p2)
			if not p2 then
				folder2:Destroy()
				return
			end

			folder2.CanCollide = true
			folder2.Embers1.Enabled = false
			folder2.Embers2.Enabled = false
			task.wait(1)
			TweenService:Create(
				folder2,
				TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{
					CFrame = folder2.CFrame * CFrame.new(0, 0.2, 0)
				}
			):Play()
			folder2:SetAttribute("Decal", clone.PrimaryPart.Decal.Texture)
			CollectionService:AddTag(folder2, "CandyCollect")
			task.delay(3, function()
				for _, decal in pairs(folder2:GetDescendants()) do
					if decal:IsA("Decal") then
						TweenService:Create(decal, TweenInfo.new(5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
							Transparency = 1
						}):Play()
					end
				end

				RunwayEffectUtils:addDebris(clone, 6)
			end)
		end)
		task.wait(0.05)
	end
end