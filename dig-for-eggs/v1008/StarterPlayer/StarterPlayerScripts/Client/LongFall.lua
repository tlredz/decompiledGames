local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LongFallAnimationConfig = require(ReplicatedStorage.Shared.LongFallAnimationConfig)
local Gate = require(script.Gate)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local Equipment = require(ReplicatedStorage2.Shared.Equipment)
local DrillVisuals = require(script.Parent.Digging.DrillVisuals)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local localPlayer = Players.LocalPlayer
		local character = nil
		local v = nil
		local animation = nil
		local v2 = nil
		local v3 = 0
		local v4 = 0
		local v5 = nil
		local v6 = nil

		local function stop() -- 3 equivalent calls inferred from this helper
			if v and v.IsPlaying then
				v:Stop(LongFallAnimationConfig.FadeOut)
			end
		end

		local function clear() -- 4 equivalent calls inferred from this helper
			stop() -- inferred equivalent call

			if v then
				v:Destroy()
			end

			if animation then
				animation:Destroy()
			end

			v = nil
			animation = nil
			v2 = nil
			v3 = 0
			v4 = 0
			v5 = nil
			v6 = nil
		end

		localPlayer.CharacterRemoving:Connect(function()
			clear() -- inferred equivalent call
			character = nil
		end)
		RunService.Heartbeat:Connect(function(dt)
			if localPlayer.Character ~= character then
				clear() -- inferred equivalent call
				character = localPlayer.Character
			end

			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

			if humanoid and humanoidRootPart then
				local assemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity
				local position = humanoidRootPart.Position
				local v7

				if v5 == nil then
					v7 = false
				else
					v7 = (position - v5 - v6 * dt).Magnitude > 32
				end

				v5 = position
				v6 = assemblyLinearVelocity
				local v8

				if humanoid.Health > 0 and humanoid.RigType == Enum.HumanoidRigType.R15 then
					v8 = not (DrillVisuals.isActive(Equipment.shovel(character)) or humanoidRootPart.Anchored or humanoid.SeatPart)

					if v8 then
						if
							humanoid:GetState() == Enum.HumanoidStateType.Freefall
							and humanoid.FloorMaterial == Enum.Material.Air
						then
							v8 = assemblyLinearVelocity.Y < -LongFallAnimationConfig.MinDownSpeed
						else
							v8 = false
						end
					end
				else
					v8 = false
				end

				local v9, v10 = Gate.step(v3, dt, v8, v7, LongFallAnimationConfig.Delay)
				v3 = v9

				if v10 then
					local animator = humanoid:FindFirstChildOfClass("Animator")

					if animator then
						if v and v2 ~= animator then
							clear() -- inferred equivalent call
						else
							if not v then
								if os.clock() < v4 then
									return
								end

								v4 = os.clock() + 5
								animation = Instance.new("Animation")
								local v11 = animation
								local v12 = animation
								local animationId = LongFallAnimationConfig.AnimationId
								v11.Name = "LongFallFlail"
								v12.AnimationId = animationId
								local success, result = pcall(function()
									return animator:LoadAnimation(animation)
								end)

								if success then
									v = result
									v2 = animator
									local v13 = v
									v.Priority = Enum.AnimationPriority.Action2
									v13.Looped = true
								else
									animation:Destroy()
									animation = nil
									warn("Could not load long-fall animation: " .. tostring(result))
									return
								end
							end

							if not v.IsPlaying then
								v:Play(LongFallAnimationConfig.FadeIn)
							end
						end
					else
						stop() -- inferred equivalent call
					end
				else
					stop() -- inferred equivalent call
				end
			else
				clear() -- inferred equivalent call
			end
		end)
	end
}