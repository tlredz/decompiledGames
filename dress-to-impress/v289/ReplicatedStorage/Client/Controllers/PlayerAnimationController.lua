local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local QuickAnimator = require(ReplicatedStorage.Utilities.QuickAnimator)
local LocalPlayer = Players.LocalPlayer
local PlayerAnimationController = { Name = "PlayerAnimatorController" }
local v = nil
local v2 = nil
local v3 = {
	Dig = 114575570581849,
	PickUp = 121663433485623,
	Place = 79904236068064,
	Wish = 119749421552171,
	CoinToss = 104278642963935,
	AppleBobbing = 90572174826375,
	Throw = 135577978700165,
	Stunned = 91232078125243,
	Smash = 137206974059855
}

function PlayerAnimationController:_ReloadCharacter(p)
	if p then
		v2 = p

		if v then
			v:Destroy()
			v = nil
			PlayerAnimationController:LoadAnimations()
		end
	end
end

local walkSpeed = nil
local jumpPower = nil

function PlayerAnimationController.FreezeCharacter(_, flag: boolean)
	if not v2 then
		warn("NO CHARCTER ")
		return
	end

	local humanoid = v2:FindFirstChildOfClass("Humanoid")

	if flag and humanoid then
		walkSpeed = humanoid.WalkSpeed
		humanoid.WalkSpeed = 0
		jumpPower = humanoid.JumpPower
		humanoid.JumpPower = 0
	elseif walkSpeed and jumpPower and humanoid then
		humanoid.WalkSpeed = walkSpeed
		humanoid.JumpPower = jumpPower
		jumpPower = nil
		jumpPower = nil
	end
end

function PlayerAnimationController.GetAnimator(_)
	if not v then
		PlayerAnimationController:LoadAnimations()
	end

	return v
end

function PlayerAnimationController:Play(p: string)
	if v then
		v:Play(p)
		return
	end

	PlayerAnimationController:LoadAnimations()
	v:Play(p)
end

function PlayerAnimationController:Stop(p: string)
	if v then
		v:Stop(p)
	end
end

function PlayerAnimationController:LoadAnimations()
	if not v2 then
		PlayerAnimationController:_ReloadCharacter(LocalPlayer.Character)
	end

	if not v then
		v = QuickAnimator.new(v2, v3)
		local v4 = v

		for _, v5 in ipairs(v4:GetTrackTable()) do
			v5.Priority = Enum.AnimationPriority.Action4
		end
	end
end

function PlayerAnimationController.Init(_)
	if LocalPlayer.Character then
		PlayerAnimationController:_ReloadCharacter(LocalPlayer.Character)
	end

	LocalPlayer.CharacterAdded:Connect(function(character)
		PlayerAnimationController:_ReloadCharacter(character)
	end)
end

return PlayerAnimationController