local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local OnboardingConfig = require(ReplicatedStorage.Shared.OnboardingConfig)
local Goals = require(script.Goals)
local Spotlight = require(script.Spotlight)
local Arrow = require(script.Arrow)
local Hint = require(script.Hint)
local TrainingGuide = require(script.TrainingGuide)
local PersonalFind = require(script.Parent.Digging.PersonalFind)
local TravelFacing = require(script.Parent.Digging.TravelFacing)
local Audio = require(script.Parent.Audio)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local onboardingRemotes = ReplicatedStorage:WaitForChild("OnboardingRemotes")
		PersonalFind.start(onboardingRemotes)
		local runtimeMap = workspace:WaitForChild("RuntimeMap")
		local screenGui = Instance.new("ScreenGui")
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		screenGui.Name = "Tutorial"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 20
		screenGui.Parent = playerGui
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = "Instruction"
		textLabel.BackgroundTransparency = 1
		textLabel.TextScaled = true
		local vector = Vector2.new(0.5, 0)
		local udim = UDim2.fromScale(0.5, 0.12)
		local udim2 = UDim2.fromScale(0.76, 0.055)
		textLabel.AnchorPoint = vector
		textLabel.Position = udim
		textLabel.Size = udim2
		local fredokaOne = Enum.Font.FredokaOne
		local color = Color3.new(1, 1, 1)
		textLabel.Font = fredokaOne
		textLabel.TextColor3 = color
		textLabel.Text = ""
		textLabel.Parent = screenGui
		local uiStroke = Instance.new("UIStroke")
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		uiStroke.Thickness = 0.065
		uiStroke.Parent = textLabel
		local v = Arrow.new()
		local v2 = Hint.new(screenGui)
		local v3 = nil
		local v4 = nil
		local v5 = nil
		local v6 = nil
		local v7 = nil
		local v8 = nil
		local v9 = 0
		local v10 = 0
		local v11 = {}

		local function clearSpot() -- 5 equivalent calls inferred from this helper
			if v3 then
				v3.destroy()
			end

			v3 = nil
			v4 = nil
			v5 = nil
		end

		local total = 0
		RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total < 0.1 then
				return
			end

			total = 0

			if localPlayer:GetAttribute("WatchSpectating") then
				clearSpot() -- inferred equivalent call
				v.set(nil)
				v2.set(nil)
				textLabel.Text = ""
			else
				local tutorialStage = localPlayer:GetAttribute("TutorialStage")
				local tutorialRunId = localPlayer:GetAttribute("TutorialRunId")
				local character = localPlayer.Character
				local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")

				if humanoidRootPart then
					if humanoid then
						if humanoid.Health > 0 then
							humanoid = character:GetAttribute("SpawnPlaced")
						else
							humanoid = false
						end
					end
				else
					humanoid = humanoidRootPart
				end

				if
					humanoid
					and tutorialStage
					and tutorialRunId
					and v7 ~= tutorialRunId
					and localPlayer:GetAttribute("CurrenciesReady")
				then
					v11 = {}
					v7 = tutorialRunId
					onboardingRemotes.Ready:FireServer()
				end

				if tutorialStage ~= v6 then
					if v6 == "Egg" and tutorialStage == "Plant" then
						v10 = os.clock() + OnboardingConfig.FirstEggCelebrationSeconds
					end

					if v6 and tutorialStage == "Done" then
						v9 = os.clock() + 8
						Audio.play("Unlock")
					end

					v6 = tutorialStage
					clearSpot() -- inferred equivalent call
				end

				if humanoid and tutorialStage and not GuiService.MenuIsOpen then
					if tutorialStage == "Done" then
						local v12 = TrainingGuide.get(localPlayer)
						clearSpot() -- inferred equivalent call
						v.set(v12 and v12.Position)
						v2.set(v12)
						local parent = textLabel
						local text

						if v12 then
							text = v12.Text
						else
							text = os.clock() < v9 and "You're ready! Dig deeper for rarer animals." or ""
						end

						parent.Text = text
						return
					else
						if v8 ~= character then
							v8 = character

							if tutorialStage == "Egg" then
								TravelFacing.face(runtimeMap:GetAttribute("DigSiteDestination"))
							end
						end

						if tutorialStage ~= "Plant" or not (os.clock() < v10) then
							local v12 = Goals.get(tutorialStage, runtimeMap, humanoidRootPart)

							if v12 then
								if v12.Button ~= v4 or v12.Text ~= v5 then
									clearSpot() -- inferred equivalent call

									if v12.Button then
										local button = v12.Button
										local text = v12.Text
										v4 = button
										v5 = text
										v3 = Spotlight.show(localPlayer.PlayerGui, v12.Button, v12.Text)
									end
								end

								textLabel.Text = v12.Button and "" or v12.Text
								v2.set(v12)
								local set = v.set
								local v13

								if not v12.Button then
									v13 = v12.Position
								end

								set(v13)
								local formatted = `{tutorialStage}/{v12.Signal}`
								local tutorialVersion = localPlayer:GetAttribute("TutorialVersion") or 0

								if
									v12.Signal
									and not v11[formatted]
									and tutorialVersion >= 2
									and tutorialVersion <= OnboardingConfig.Version
								then
									v11[formatted] = true
									onboardingRemotes.GuideShown:FireServer(tutorialRunId, v12.Signal)
								end

								return
							end
						end
					end
				end

				clearSpot() -- inferred equivalent call
				v.set(nil)
				v2.set(nil)
				textLabel.Text = ""
			end
		end)
	end
}