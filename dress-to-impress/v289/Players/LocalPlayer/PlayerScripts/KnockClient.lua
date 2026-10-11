local createVector = vector.create

repeat
	task.wait()
until workspace:GetAttribute("ServerType")

if workspace:GetAttribute("ServerType") == "Freeplay" then
	local CollectionService = game:GetService("CollectionService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local RunService = game:GetService("RunService")
	local SoundService = game:GetService("SoundService")
	local Lighting = game:GetService("Lighting")
	local random = Random.new()
	local Players = game:GetService("Players")
	game:GetService("Debris")
	local localPlayer = Players.LocalPlayer
	local doorSounds = ReplicatedStorage.Assets.TrickOrTreat.DoorSounds
	local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
	require(ReplicatedStorage.Utilities.TweenItemOnCurve)
	require(ReplicatedStorage.Content.Types)
	require(ReplicatedStorage.Utilities.RunwayEffectUtils)
	require(ReplicatedStorage.Utilities.GetRemoteEvent)
	local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
	local remoteFunction = GetRemoteFunction("DoorRequest")
	local remoteFunction2 = GetRemoteFunction("GetOsTime")
	local v = DataController:WaitForMyReplica()

	local function PlaySFX(instance, parent) -- 7 equivalent calls inferred from this helper
		local clone = instance:Clone()
		clone.PlayOnRemove = true
		clone.Parent = parent
		clone:Destroy()
	end

	if not Lighting:GetAttribute("OGExposure") then
		Lighting:SetAttribute("OGExposure", Lighting.ExposureCompensation)
	end

	local v2 = {
		LibraryMonster = "rbxassetid://111212523711626",
		Raven = "rbxassetid://101658568694409"
	}
	local v3 = {}
	local v4 = {}

	for _, child in pairs(ReplicatedStorage.Assets.TrickOrTreat:GetChildren()) do
		if not v2[child.Name] then
			continue
		end

		local animation = Instance.new("Animation")
		animation.AnimationId = v2[child.Name]
		local clone = child:Clone()
		clone.Parent = workspace
		local track = clone.AnimationController.Animator:LoadAnimation(animation)
		clone.Parent = nil
		table.insert(v3, { monster = clone, track = track })
	end

	local v5 = nil
	local blackoutGui = localPlayer.PlayerGui:WaitForChild("BlackoutGui")

	local function ActivateJumpscare(light)
		v5 = true

		if localPlayer:GetAttribute("HideJumpscares") then
			TweenService:Create(blackoutGui.Frame, TweenInfo.new(0.05), {
				BackgroundTransparency = 1
			}):Play()
			task.wait(1)
			TweenService:Create(blackoutGui.Frame, TweenInfo.new(1), { BackgroundTransparency = 1 }):Play()
			v5 = false
		else
			local clone = ReplicatedStorage.Assets.TrickOrTreat.Blackbox:Clone()
			local currentCamera = workspace.CurrentCamera
			local v6 = v3[random:NextInteger(1, #v3)]
			local monster = v6.monster
			local track = v6.track
			monster.Parent = workspace
			clone.Parent = workspace
			local screenGuis = {}

			for _, screenGui in pairs(localPlayer.PlayerGui:GetChildren()) do
				if not (screenGui:IsA("ScreenGui") and screenGui ~= blackoutGui) then
					continue
				end

				screenGui:SetAttribute("PrevEnabled", screenGui.Enabled)
				screenGui.Enabled = false
				table.insert(screenGuis, screenGui)
			end

			currentCamera.CameraType = Enum.CameraType.Scriptable

			if light then
				local position = light.Position
				local cframe = CFrame.new(position, position + currentCamera.CFrame.LookVector * 0.9)
				TweenService:Create(currentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					CFrame = cframe
				}):Play()
				TweenService:Create(
					blackoutGui.Frame,
					TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{ BackgroundTransparency = 0 }
				):Play()
				task.wait(0.5)
			else
				blackoutGui.Frame.BackgroundTransparency = 0
			end

			task.wait(0.2)
			track:Play(0)
			blackoutGui.Frame.BackgroundTransparency = 1
			Lighting.ExposureCompensation = Lighting:GetAttribute("OGExposure") or 0.17
			local monsterJumpscare = ReplicatedStorage["Monster Jumpscare"]
			SoundService.Halloween.Jumpscare:Play()
			local hapticEffect = nil
			task.spawn(function()
				hapticEffect = Instance.new("HapticEffect")
				hapticEffect.Looped = true
				hapticEffect.Type = Enum.HapticEffectType.GameplayExplosion
				hapticEffect.Radius = 1
				hapticEffect.Position = createVector(0, 0, 0)
				hapticEffect.Parent = workspace
				hapticEffect:Play()
			end)
			tick()

			for i = 1, 60 do
				currentCamera.CFrame = monsterJumpscare.Frames[i].Value
				currentCamera.FieldOfView = monsterJumpscare.FOV[i].Value
				task.wait(1 / 60)
			end

			if hapticEffect then
				hapticEffect:Stop()
				hapticEffect:Destroy()
			end

			clone.Parent = nil
			monster.Parent = nil
			v5 = false

			for _, v7 in pairs(screenGuis) do
				v7.Enabled = v7:GetAttribute("PrevEnabled")
				v7:SetAttribute("PrevEnabled", nil)
			end

			currentCamera.CameraType = Enum.CameraType.Custom
			currentCamera.CFrame = localPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 5, 7.5)
			currentCamera.FieldOfView = 70
			Lighting.ExposureCompensation = Lighting:GetAttribute("OGExposure") or 0.17
		end
	end

	local function isAbleToUse(doorIndex: number) -- 5 equivalent calls inferred from this helper
		return remoteFunction2:InvokeServer() - v.Data.TrickOrTreatCooldowns[doorIndex] >= 900
	end

	local function formatCountdown(p: number) -- 1 equivalent call inferred from this helper
		local v6 = math.floor(p / 60)
		local v7 = p % 60
		return string.format("%02dm %02ds", v6, v7)
	end

	local function Setup(instance)
		if not instance then
			return
		end

		CollectionService:RemoveTag(instance, "Door")
		local clone = instance:Clone()
		clone.Parent = instance.Parent
		task.wait()
		instance:Destroy()
		local doorIndex = clone:GetAttribute("DoorIndex")
		local ableToUse = isAbleToUse(doorIndex) -- inferred equivalent call
		local proximityPrompt = Instance.new("ProximityPrompt")
		proximityPrompt.Style = Enum.ProximityPromptStyle.Custom
		proximityPrompt.ActionText = "Interact"
		proximityPrompt.MaxActivationDistance = 5
		proximityPrompt.RequiresLineOfSight = false
		proximityPrompt.HoldDuration = 0.5
		proximityPrompt:SetAttribute("Theme", "Default")
		proximityPrompt.Parent = clone.PrimaryPart or clone:FindFirstChild("Main")

		if proximityPrompt.Parent == nil then
			warn("failed on door " .. clone:GetFullName())
		else
			local pivot = clone:GetPivot()
			local rotation = clone:GetAttribute("Rotation") or 90
			local v6 = clone:GetPivot() * CFrame.Angles(0, math.rad(rotation), 0)
			local flag = false
			local numberValue = Instance.new("NumberValue")
			numberValue.Value = 0
			local tween = TweenService:Create(
				numberValue,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{ Value = 1 }
			)
			local tween2 = TweenService:Create(
				numberValue,
				TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{ Value = 0 }
			)
			numberValue:GetPropertyChangedSignal("Value"):Connect(function()
				clone:PivotTo((pivot:Lerp(v6, numberValue.Value)))
			end)

			local function LightSwitch(p)
				PlaySFX(doorSounds.LightSwitch, proximityPrompt.Parent) -- inferred equivalent call

				for _, descendant in pairs(clone.Parent:GetDescendants()) do
					if not CollectionService:HasTag(descendant, "DoorLight") then
						continue
					end

					if not descendant:GetAttribute("OGColor") then
						descendant:SetAttribute("OGColor", descendant.Color)
					end

					local color

					if p then
						color = descendant:GetAttribute("OGColor")
					else
						color = Color3.fromRGB(0, 0, 0)
					end

					descendant.Color = color
				end
			end

			proximityPrompt.Triggered:Connect(function()
				if not isAbleToUse(doorIndex) then -- inferred equivalent call
					return
				end

				local v7, v8 = remoteFunction:InvokeServer(doorIndex)

				if v7 ~= nil then
					ableToUse = false
					flag = true
					proximityPrompt.Enabled = false
					PlaySFX( -- inferred equivalent call
						doorSounds.Knocks:GetChildren()[random:NextInteger(1, #doorSounds.Knocks:GetChildren())],
						proximityPrompt.Parent
					)
					task.wait(1.66)

					if v7 == "Trick" then
						LightSwitch(false)
						local volume = SoundService.Music.Volume
						TweenService:Create(
							Lighting,
							TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
							{ ExposureCompensation = -3 }
						):Play()
						TweenService:Create(
							SoundService.Music,
							TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
							{ Volume = 0 }
						):Play()

						if clone:FindFirstChild("DoorKnob") then
							task.wait(0.33)
							PlaySFX(doorSounds.DoorRattle, proximityPrompt.Parent) -- inferred equivalent call
							local doorKnob = clone.DoorKnob
							local rotation2 = doorKnob.Rotation
							local total = 0
							local renderSteppedConnection = nil
							renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
								total += dt

								if total > 1.1 then
									renderSteppedConnection:Disconnect()
									TweenService:Create(doorKnob, TweenInfo.new(0.2), {
										Orientation = rotation2
									}):Play()
								else
									local v9 = math.sin(total * 3.141592653589793 * 5) * 5
									doorKnob.Orientation = rotation2 + Vector3.new(0, 0, v9)
								end
							end)
							task.wait(1.32)
						end

						if random:NextInteger(1, 2) == 1 then
							PlaySFX(doorSounds.DoorOpen, proximityPrompt.Parent) -- inferred equivalent call
							tween:Play()
							task.wait(1.1)
							ActivateJumpscare(clone.Parent.Frame.Light)
							task.wait(1)
							PlaySFX(doorSounds.DoorClose, proximityPrompt.Parent) -- inferred equivalent call
							tween2:Play()
						end

						task.wait(1)
						TweenService:Create(
							Lighting,
							TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
							{
								ExposureCompensation = Lighting:GetAttribute("OGExposure") or 0.1
							}
						):Play()
						TweenService:Create(
							SoundService.Music,
							TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
							{ Volume = volume }
						):Play()
					else
						PlaySFX(doorSounds.DoorOpen, proximityPrompt.Parent) -- inferred equivalent call
						tween:Play()
						task.wait(0.5)
						local Candy = require(doorSounds.Candy)
						Candy(clone.Parent.cand, v8)
						task.wait(2.5)
						PlaySFX(doorSounds.DoorClose, proximityPrompt.Parent) -- inferred equivalent call
						tween2:Play()
						flag = false
					end

					task.wait(1.1)
					flag = false
				end
			end)
			task.spawn(function()
				while task.wait(0.25) do
					proximityPrompt.Enabled = isAbleToUse(doorIndex) -- inferred equivalent call

					if not clone.Parent:FindFirstChild("Countdown") then
						continue
					end

					local canvas = clone.Parent.Countdown.Canvas

					if flag then
						canvas.Enabled = false
					else
						canvas.Enabled = not isAbleToUse(doorIndex) -- inferred equivalent call
					end

					if isAbleToUse(clone:GetAttribute("DoorIndex")) then -- inferred equivalent call
						if ableToUse ~= true then
							ableToUse = true
							LightSwitch(true)
						end
					else
						local v7 = 900 - (remoteFunction2:InvokeServer() - v.Data.TrickOrTreatCooldowns[doorIndex])
						local label = canvas.Label
						label.Text = formatCountdown(v7) -- inferred equivalent call
					end
				end
			end)
		end
	end

	for _, v6 in pairs(CollectionService:GetTagged("Door")) do
		Setup(v6)
	end

	CollectionService:GetInstanceAddedSignal("Door"):Connect(function(p)
		Setup(p)
	end)

	for _, obj in CollectionService:GetTagged("Hover") do
		if not v4[obj] then
			v4[obj] = { originalCFrame = obj.CFrame, obj = obj }
		end
	end

	RunService.Heartbeat:Connect(function()
		if #CollectionService:GetTagged("CandyCollect") <= 0 or not localPlayer.Character then
			return
		end

		for _, v6 in CollectionService:GetTagged("CandyCollect") do
			if not ((localPlayer.Character:GetPivot().Position - v6.Position).Magnitude < 5) then
				continue
			end

			CollectionService:RemoveTag(v6, "CandyCollect")
			v6.Anchored = true
			TweenService:Create(v6, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
				CFrame = localPlayer.Character:GetPivot()
			}):Play()
			task.wait(0.2)
			local clone = doorSounds.CandyHit:Clone()
			clone:PivotTo(v6.CFrame)
			clone.Parent = workspace

			for _, emitter in pairs(clone:GetDescendants()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				emitter.Texture = v6:GetAttribute("Decal") or emitter.Texture
				emitter:Emit(emitter:GetAttribute("EmitCount") or 4)
			end

			v6:Destroy()
			task.delay(1.33, function()
				if clone then
					clone:Destroy()
				end
			end)
		end
	end)
	RunService.RenderStepped:Connect(function(_: number)
		for _, v6 in pairs(v4) do
			local v7 = tick() + 0.1
			v6.obj.CFrame = v6.originalCFrame * CFrame.new((Vector3.new(0, math.sin(v7 * 1.25), 0))) * CFrame.Angles(
				math.rad(math.sin(v7 * 2) * -5),
				0,
				(math.rad(math.sin(v7 * 3) * 2))
			)
		end
	end)
end