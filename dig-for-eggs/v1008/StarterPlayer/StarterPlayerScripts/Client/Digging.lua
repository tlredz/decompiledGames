local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local DigConfig = require(ReplicatedStorage.Shared.DigConfig)
local DigStats = require(ReplicatedStorage.Shared.DigStats)
local AdminAbuseEligibility = require(ReplicatedStorage.Shared.AdminAbuseEligibility)
local Targeting = require(script.Targeting)
local Effects = require(script.Effects)
local Animations = require(script.Animations)
local Controls = require(script.Controls)
local HoldToDig = require(script.HoldToDig)
local MobileDigButton = require(script.MobileDigButton)
local AssistedTargeting = require(script.AssistedTargeting)
local BlockHealth = require(script.BlockHealth)
local ControllerCrosshair = require(script.ControllerCrosshair)
local FindVisuals = require(script.FindVisuals)
local Menu = require(script.Parent.UI.Menu)
local Audio = require(script.Parent.Audio)
local Equipment = require(ReplicatedStorage.Shared.Equipment)
local PersonalFind = require(script.PersonalFind)
local GuideTargets = require(script.Parent.UI.GuideTargets)
local TravelFacing = require(script.TravelFacing)
local DepthZones = require(script.DepthZones)
local MiningInput = require(script.MiningInput)
local MiningAim = require(script.MiningAim)
local MiningSwing = require(script.MiningSwing)
local LocalPlayer = Players.LocalPlayer
local flag = false
local v = nil
local v2 = nil
local Digging = {
	returnHome = function()
		if not v or Menu.isAnyOpen() then
			return
		end

		if v2 then
			v2.cancel()
		end

		v:FireServer("Home")
	end
}
local shovel = Equipment.shovel

function Digging.start()
	if flag then
		return
	end

	flag = true
	local diggingRemotes = ReplicatedStorage:WaitForChild("DiggingRemotes")
	local dig = diggingRemotes:WaitForChild("Dig")
	local effect = diggingRemotes:WaitForChild("Effect")
	local surface = diggingRemotes:WaitForChild("Surface")
	v = surface
	local folder = Instance.new("Folder")
	folder.Name = "LocalDigEffects"
	folder.Parent = workspace
	local now = -1e999
	local v3 = -1e999
	local instance = nil
	local v4 = AssistedTargeting.new()
	local v5 = nil
	local v6 = MiningInput.new(diggingRemotes:WaitForChild("Mining"), function(p, p2, p3, p4)
		return MiningAim.sample(p, p2, p3, p4, function()
			local v6 = v5 and v5:Available(shovel(LocalPlayer.Character))
			local v7

			if v6 then
				v7 = v4:Get()
			end

			return v7, v6
		end)
	end, MiningSwing.new(), Animations.stopDrill)
	local v7 = BlockHealth.new(LocalPlayer:WaitForChild("PlayerGui"))
	local v8 = ControllerCrosshair.new(LocalPlayer.PlayerGui)
	local v9 = DepthZones.new(LocalPlayer.PlayerGui)
	FindVisuals.start()
	local MineTimer = require(script.MineTimer)
	task.spawn(MineTimer.start, LocalPlayer.PlayerGui)

	local function dig2(p, p2, p3, p4, p5, p6)
		if LocalPlayer:GetAttribute("AfkTraining") or Menu.isAnyOpen() or GuideTargets.isFocused() then
			v6:stop()
			return
		end

		local v10 = shovel(LocalPlayer.Character)
		local cooldown = DigStats.cooldown(LocalPlayer)
		local v11 = nil

		if v10 and v10.Enabled then
			local v12
			v12, v11 = v6:update(v10, p, p2, p3, p5, p6)

			if v12 then
				local now2 = os.clock()
				local instance2 = v11 and v11.Instance
				now = now2
				instance = instance2
				return true
			end
		else
			v6:stop()
		end

		if not v10 or not v10.Enabled or os.clock() - now < cooldown then
			return
		end

		local v12 = nil

		if not v11 then
			if p5 then
				if v5 and v5:Available(v10) then
					v11 = v4:Get()
				else
					return
				end
			elseif p3 then
				v11 = Targeting.confirm(p3, true)
			else
				v11, v12 = Targeting.get(p, p2, true)
			end
		end

		if not v11 then
			return
		end

		if v11.Instance:GetAttribute("MineBoundary") then
			now = os.clock()
			instance = nil

			if now - v3 >= 3 then
				v3 = now
				Animations.swing(v10, DigConfig.Cooldown)
				Audio.play("BoundaryHit", { Position = v11.Position })
				v7:Notify("Mine boundary • Cannot dig")
			end
		else
			instance = v11.Instance
			now = os.clock()
			Animations.swing(v10, cooldown)

			if v10:GetAttribute("ToolKind") ~= "Drill" then
				Audio.play("Swing")
			end

			if not PersonalFind.mine(v11) then
				if p5 then
					local v13 = v11.Instance:GetAttribute("FindKind") and "Find" or "Down"
					dig:FireServer(
						v11.Position,
						v11.Normal,
						p4 and v13 == "Down" and createVector(0, -1, 0) or nil,
						v13
					)
				else
					local position = v11.Position
					local normal = v11.Normal

					if not p4 then
						v12 = nil
					end

					dig:FireServer(position, normal, v12)
				end
			end
		end

		return true
	end

	local v10 = HoldToDig.new(function()
		if LocalPlayer:GetAttribute("AfkTraining") or Menu.isAnyOpen() or GuideTargets.isFocused() then
			return nil
		end

		return shovel(LocalPlayer.Character)
	end, dig2, function()
		v6:stop()
	end)
	v2 = v10
	v5 = MobileDigButton.new(LocalPlayer.PlayerGui, v10, function()
		v4:Reset()
	end)
	LocalPlayer:GetAttributeChangedSignal("AfkTraining"):Connect(function()
		if LocalPlayer:GetAttribute("AfkTraining") then
			v10.cancel()
		end
	end)
	local v11 = Controls.new(function(p)
		if Menu.isAnyOpen() or p == "Surface" and not Targeting.isUnderground() then
			return
		end

		v10.cancel()
		surface:FireServer(p)
	end)
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			v10.begin(input, false)
			return
		end

		local v12 = input.UserInputType == Enum.UserInputType.Touch and Targeting.get(false, input.Position, true)

		if v12 then
			v10.begin(input, false, v12)
		end
	end)
	ContextActionService:BindAction("DigAHoleControls", function(_, p, p2)
		if p == Enum.UserInputState.End or p == Enum.UserInputState.Cancel then
			v10.stop(p2)
		end

		local v12 = shovel(LocalPlayer.Character)

		if p2.KeyCode ~= Enum.KeyCode.ButtonR2 then
			v12 = false
		end

		if not v12 then
			return Enum.ContextActionResult.Pass
		end

		if p == Enum.UserInputState.Begin then
			v10.begin(p2, true)
		end

		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.ButtonR2)
	local total = 0
	RunService:BindToRenderStep("DigAHoleTargetHud", Enum.RenderPriority.Camera.Value + 1, function(p)
		v5:Update(shovel(LocalPlayer.Character))
		v10.update()
		local v12 = shovel(LocalPlayer.Character)
		local v13 = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		local v14 = v13 and not Menu.isAnyOpen() and v12 and Targeting.get()
		v8:Update(v14, v12)
		total += p

		if total < 1 / 30 then
			return
		end

		total = 0

		if not v13 then
			v14 = not Menu.isAnyOpen() and v12 and Targeting.get()
		end

		local instance2 = v14 and v14.Instance

		if
			not Menu.isAnyOpen()
			and UserInputService.PreferredInput == Enum.PreferredInput.Touch
			and os.clock() - now < 1
		then
			instance2 = instance
		end

		v7:Update(instance2)
		local depth = Targeting.depth()
		local v15

		if depth == nil then
			v15 = false
		else
			v15 = DigConfig.UndergroundUiDepth < depth
		end

		local character = LocalPlayer.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local position = humanoidRootPart and humanoid and humanoid.Health > 0 and humanoidRootPart.Position or nil
		local tutorialStage = LocalPlayer:GetAttribute("TutorialStage")
		local v16

		if position then
			v16 = depth
		end

		v9(v16, (not tutorialStage or tutorialStage == "Done") and not (Menu.isAnyOpen() or GuideTargets.isFocused()))
		v11(position and (v15 and "Surface" or "DigSite") or nil, depth)
	end)
	surface.OnClientEvent:Connect(function(p, p2)
		if p == "DigSite" or p == "Surface" or p == "Sell" then
			TravelFacing.face(p2)
		end

		Audio.play("Teleport")
	end)
	effect.OnClientEvent:Connect(function(p, p2, p3, p4, p5, p6, p7, p8, p9, p10)
		if p10 and not AdminAbuseEligibility.allowed(LocalPlayer) then
			return
		end

		if p7 == "InventoryFull" then
			v7:Notify("That item stack is full")
			Audio.play("Error")
		else
			if p5 then
				FindVisuals.refresh()
			end

			Audio.impact(p2, p5, p9 or p6 and "Artifact" or nil, p8, p)
			Effects.burst(folder, p2, p3, p4, p5)
		end
	end)
end

return Digging