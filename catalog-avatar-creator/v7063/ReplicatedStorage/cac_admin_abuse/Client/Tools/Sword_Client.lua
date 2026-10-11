local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
require("@Packages/Janitor")
local module = require("@Assets")
local module2 = require("@SFXManager")
local swordFighting = module.CommandAnimations.SwordFighting
local v = {
	Icons = {
		Aim = "rbxasset://textures/GunCursor.png",
		Reload = "rbxasset://textures/GunWaitCursor.png"
	}
}

local function updateIcon(p) -- 2 equivalent calls inferred from this helper
	p.mouse.Icon = p.inst.Enabled and v.Icons.Aim or v.Icons.Reload
end

local function setupAnimations(state)
	local parent = state.inst.Parent

	if not (parent and parent:IsA("Model")) then
		return
	end

	local humanoid = parent:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")

	if not (humanoid and animator) then
		return
	end

	state.humanoid = humanoid
	state.animator = animator
	local r6 = humanoid.RigType == Enum.HumanoidRigType.R6 and swordFighting.R6 or swordFighting.R15
	state.runTrack = animator:LoadAnimation(r6.Run)
	state.slashTrack = animator:LoadAnimation(r6.Slash)

	if state.slashTrack then
		state.slashTrack.Priority = Enum.AnimationPriority.Action4
	end
end

local function playSlash(p) -- 1 equivalent call inferred from this helper
	if not p.slashTrack then
		return
	end

	p.slashTrack:Play()
end

return {
	ToolAdded = function(instance, maid)
		local v2 = {
			inst = instance,
			mouse = Players.LocalPlayer:GetMouse(),
			humanoid = nil,
			animator = nil
		}
		maid:Add(instance.Equipped:Connect(function()
			setupAnimations(v2)
			updateIcon(v2) -- inferred equivalent call
			module2:Play("SwordFightingUnsheathe" .. math.random(1, 3), {
				Parent = instance:FindFirstChild("Handle")
			})

			if v2.humanoid and v2.runTrack then
				maid:Add(v2.humanoid.Running:Connect(function(p: number)
					if p > 0 then
						if not v2.runTrack.IsPlaying then
							v2.runTrack:Play()
						end
					elseif v2.runTrack.IsPlaying then
						v2.runTrack:Stop()
					end
				end), nil, "RunConnection")
			end
		end))
		maid:Add(instance.Unequipped:Connect(function()
			v2.mouse.Icon = ""
			maid:Remove("RunConnection")

			if v2.runTrack and v2.runTrack.IsPlaying then
				v2.runTrack:Stop()
			end
		end))
		maid:Add(instance.Changed:Connect(function(p: string)
			local parent = v2.inst.Parent

			if not (parent and parent:IsA("Model")) then
				return
			end

			if p == "Enabled" then
				updateIcon(v2) -- inferred equivalent call
			end
		end))
		maid:Add(instance.Activated:Connect(function()
			playSlash(v2) -- inferred equivalent call
			module2:Play("SwordFightingSwingHeavy" .. math.random(1, 4), {
				Parent = instance:FindFirstChild("Handle")
			})
		end))
		maid:Add(function()
			v2.mouse.Icon = ""
		end)
	end
}