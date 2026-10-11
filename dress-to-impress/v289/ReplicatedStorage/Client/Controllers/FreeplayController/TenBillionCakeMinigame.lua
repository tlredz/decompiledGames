local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
game:GetService("RunService")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
local Utilities = ReplicatedStorage.Utilities
local Controllers = ReplicatedStorage.Client.Controllers
local DataController = require(Controllers.DataController)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Spring = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
require(ReplicatedStorage.Utilities.QuickAnimator)
require(ReplicatedStorage.Utilities.BhristtBezier)
local VFXUtil_Version2 = require(ReplicatedStorage.Utilities.VFXUtil_Version2)
require(ReplicatedStorage.LocalModules.ConfettiEffect)
local NotificationController = require(Controllers.NotificationController)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local GetRemoteFunction = require(Utilities.GetRemoteFunction)
local Assets = ReplicatedStorage:WaitForChild("Assets")
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local CurrentCamera = workspace.CurrentCamera
local remoteFunction = GetRemoteFunction("StartGameCakeMinigame")
local remoteEvent = GetRemoteEvent("EndGameCakeMinigame")
local remoteEvent2 = GetRemoteEvent("SetTimerCakeMinigame")
local remoteFunction2 = GetRemoteFunction("ToggleGameCakeMinigame")
local remoteFunction3 = GetRemoteFunction("CollectIngredient")
game:GetService("TextChatService")
local random = Random.new()
local TenBillionCakeMinigame = {
	Name = "CakeEventController",
	configs = {
		ingredientTypes = { "Flour", "Butter", "Eggs", "Sugar", "Milk" },
		pipingColor = {
			Piping1 = Color3.fromRGB(255, 255, 255),
			Piping2 = Color3.fromRGB(255, 219, 226),
			Piping3 = Color3.fromRGB(255, 255, 255)
		}
	}
}

local function typeWrite(p, value)
	for i = 1, #value do
		p.Text = string.sub(value, 1, i)
		task.wait(0.01)
	end
end

local function emit(folder)
	for _, emitter in pairs(folder:GetDescendants()) do
		if emitter:IsA("ParticleEmitter") then
			emitter:Emit(emitter:GetAttribute("EmitCount"))
		end
	end
end

local function TweenCamera(tweenInfo, instance)
	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	return (TweenService:Create(CurrentCamera, tweenInfo, {
		CFrame = instance.CFrame,
		FieldOfView = instance:GetAttribute("FOV") or CurrentCamera.FieldOfView
	}))
end

local function enableModel(folder, enabled: boolean)
	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			if not descendant:GetAttribute("ogT") then
				descendant:SetAttribute("ogT", descendant.Transparency)
			end

			descendant.Transparency = not enabled and 1 or descendant:GetAttribute("ogT") or 0
		elseif descendant:IsA("PointLight") then
			descendant.Enabled = enabled
		end
	end
end

local function loadModelAnimations(animator, instance, tracksByName)
	local lastTime = tick()

	for _, animation in instance:GetChildren() do
		tracksByName[animation.Name] = animator:LoadAnimation(animation)

		repeat
			task.wait()
		until tracksByName[animation.Name].Length > 0
	end

	print("loaded asset " .. instance.Name .. "in: " .. tick() - lastTime .. " seconds.")
end

local function createClickDetector(part)
	local clickDetector = Instance.new("ClickDetector")
	clickDetector.Parent = part
	local parts = {}

	if part:IsA("BasePart") and not part.CanQuery then
		part.CanQuery = true
		table.insert(parts, part)
	else
		for _, part2 in part:GetChildren() do
			if
				not part2:IsA("BasePart")
				or not (part2.Transparency == 0 or part2:GetAttribute("ignoreTransparencyForCanQuery"))
				or part2.CanQuery
			then
				continue
			end

			part2.CanQuery = true
			table.insert(parts, part2)
		end
	end

	clickDetector.Destroying:Once(function()
		for _, v in parts do
			v.CanQuery = false
		end
	end)
	return clickDetector
end

local function getSpamBarAction(fn)
	local v

	if UserInputService.TouchEnabled and UserInputService.KeyboardEnabled then
		v = "mobile"
	elseif UserInputService.KeyboardEnabled and UserInputService.MouseEnabled then
		v = "computer"
	elseif UserInputService.GamepadEnabled then
		v = "console"
	else
		v = GuiService:IsTenFootInterface() and "console"
	end

	local maid = Janitor.new()
	maid:Add(UserInputService.InputBegan:Connect(function(input)
		if
			input.KeyCode == Enum.KeyCode.Space
			or input.KeyCode == Enum.KeyCode.ButtonA
			or input.UserInputType == Enum.UserInputType.Touch
		then
			fn()
		end
	end), "Disconnect")
	local gameAssets = TenBillionCakeMinigame.gameAssets

	if gameAssets then
		maid:Add(gameAssets.cakeMakingUI.SpamButton.MouseButton1Click:Connect(function()
			fn()
		end), "Disconnect")
	end

	return v, function()
		maid:Destroy()
	end
end

local function formatTime(p) -- 2 equivalent calls inferred from this helper
	local v = math.floor(p / 60)
	local v2 = p % 60
	return string.format("%02d:%02d", v, v2)
end

local function createParticle(cake, cake2, pivot: CFrame) -- 1 equivalent call inferred from this helper
	local clone = cake:Clone()
	clone.Parent = cake2
	clone.CFrame = pivot
	return clone
end

local function playSFX(instance)
	if instance:IsA("Sound") then
		local clone = instance:Clone()
		clone.Parent = workspace
		clone:Play()
		VFXUtil_Version2:addDebris(clone, 4)
	elseif instance:IsA("Folder") then
		local clone = instance:GetChildren()[math.random(1, #instance:GetChildren())]:Clone()
		clone.Parent = workspace
		clone:Play()
		VFXUtil_Version2:addDebris(clone, 4)
	end
end

local function toggleMovement(flag: boolean)
	local character = LocalPlayer.Character

	if not character then
		return
	end

	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

	if not humanoidRootPart then
		return
	end

	if humanoidRootPart and TenBillionCakeMinigame.table and not flag then
		humanoidRootPart:PivotTo(TenBillionCakeMinigame.table.Table.RigPosition.WorldCFrame)
	end

	humanoidRootPart.Anchored = not flag

	for _, part in character:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		if not (flag or part:GetAttribute("ogT")) then
			part:SetAttribute("ogT", part.Transparency)
		end

		part.Transparency = not flag and 1 or part:GetAttribute("ogT") or 1
	end
end

local Legacy = ReplicatedStorage.Assets.UI.Legacy
local RegTransitionSparkle = Legacy:WaitForChild("RegTransitionSparkle")

local function sparkleEffect(logo, p, duration, p2)
	if p2 > 0 then
		for _ = 1, p2 do
			local clone = RegTransitionSparkle:Clone()
			clone.Position = UDim2.fromScale(math.random(5, 1000) / 1000, math.random(5, 1000) / 1000)
			clone.Rotation = math.random(-180, 180)
			clone.Size = UDim2.fromScale(0, 0)
			clone.Parent = logo
			task.defer(function()
				Spring.target(clone, 0.4, 3, { Size = UDim2.fromScale(p, p) })
				task.wait(1)
				Spring.target(clone, 0.4, 3, { Size = UDim2.fromScale(0, 0) })
				task.wait(0.15)
				clone:Destroy()
			end)
			task.wait(duration)
		end
	elseif sparkleEnabled then
		while sparkleEnabled do
			local clone = RegTransitionSparkle:Clone()
			clone.Position = UDim2.fromScale(math.random(5, 1000) / 1000, math.random(5, 1000) / 1000)
			clone.Rotation = math.random(-180, 180)
			clone.Size = UDim2.fromScale(0, 0)
			clone.Parent = logo
			task.defer(function()
				Spring.target(clone, 0.4, 3, { Size = UDim2.fromScale(p, p) })
				task.wait(1)
				Spring.target(clone, 0.4, 3, { Size = UDim2.fromScale(0, 0) })
				task.wait(0.15)
				clone:Destroy()
			end)
			task.wait(duration)
		end
	end
end

TenBillionCakeMinigame.steps = {
	baking = {
		{
			title = "this is step 1",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets
				print("step 1")
				local tweenCamera = TweenCamera(
					TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.butter.butter0
				)
				tweenCamera:Play()
				tweenCamera.Completed:Once(function()
					task.wait(0.35)
					TweenCamera(
						TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						TenBillionCakeMinigame.table.CameraLocations.butter.butter1
					):Play()
					enableModel(gameAssets.knife, true)
					gameAssets.animations.knife.KnifeIdle:Play()
					local v = VFXUtil_Version2:highlight(false)
					v:setParent(gameAssets.knife.KnifeMesh)
					v:setColor(Color3.fromRGB(255, 255, 255))
					v.highlight.FillTransparency = 1
					v.highlight.OutlineTransparency = 1

					local function ping() -- 1 equivalent call inferred from this helper
						local v2 = true
						task.spawn(function()
							while v2 or gameAssets.knife and gameAssets.knife.Parent do
								v:ping(TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), {
									FillTransparency = 0.75,
									OutlineTransparency = 0.4
								})
								task.wait(0.8)
							end
						end)
						return function()
							v2 = false
						end
					end

					task.wait(0.5)

					local function moveCube(p)
						local v2 = gameAssets.butter.Butter[p]
						gameAssets.butter.Butter.ButterRoot[p]:Destroy()
						v2.Anchored = true
						TweenService:Create(v2, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
							CFrame = gameAssets.butter.Butter[p .. "_CutLocation"].CFrame
						}):Play()
					end

					local function cutStage(p)
						local v2 = ping() -- inferred equivalent call
						local clickDetector = createClickDetector(gameAssets.knife.KnifeHandle)
						TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Connect(function()
							clickDetector:Destroy()
							v2()
							gameAssets.animations.knife.KnifeCut:Play()
							task.wait(0.8)
							playSFX(Assets.TenBillionEvent.SFX.Chop)

							if p < 3 then
								moveCube(p)
							else
								moveCube(p)
								moveCube(p + 1)
								task.wait(0.5)
								TenBillionCakeMinigame:Advance(1, 2)
							end

							if p < 3 then
								local tween = TweenService:Create(
									gameAssets.knife.Root,
									TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
									{
										CFrame = gameAssets.butter.Butter.ButterRootLocations[p + 1].CFrame
									}
								)
								tween:Play()
								tween.Completed:Once(function()
									cutStage(p + 1)
								end)
								TweenCamera(
									TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
									TenBillionCakeMinigame.table.CameraLocations.butter["butter" .. p + 1]
								):Play()
							end
						end), "Disconnect")
					end

					cutStage(1)
				end)
				task.delay(0.4, function()
					task.delay(0.1, function()
						enableModel(gameAssets.butter, true)
					end)
					gameAssets.animations.butter.ButterOpen:Play()
					gameAssets.animations.butter.ButterOpen:AdjustSpeed(0.7)
				end)
				TenBillionCakeMinigame.cache:Add(function()
					gameAssets.removeItem("knife")
				end)
			end
		},
		{
			title = "this is step 2",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets
				VFXUtil_Version2:tweenItem(
					"CFrameValue",
					gameAssets.butter:GetPivot(),
					TenBillionCakeMinigame.table.ObjectLocations.ButterPosition2.CFrame,
					TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					function(cframe)
						gameAssets.butter:PivotTo(cframe)
					end
				)
				TweenCamera(
					TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.butter_mix.butter_mix0
				):Play()
				task.wait(0.4)
				task.delay(0.1, function()
					enableModel(gameAssets.bowl, true)
				end)
				gameAssets.animations.bowl.BowlOpen:Play()
				gameAssets.animations.bowl.BowlOpen:AdjustSpeed(0.6)
				task.wait(0.75)
				local model = Instance.new("Model")
				model.Name = "Butter"
				model.Parent = gameAssets.bowl.Items
				local count = 0

				local function addButterToBowl(instance)
					local position = instance.Position
					local v = instance.Position:Lerp(
						gameAssets.bowl.MixingBowl.ButterDropOff[instance.Name].WorldPosition,
						0.5
					) + createVector(0, 2, 0)
					local v2 = gameAssets.bowl.MixingBowl.ButterDropOff[instance.Name]
					local number = random:NextNumber(1.5, 2.5)
					VFXUtil_Version2:tweenItem(
						"NumberValue",
						0,
						1,
						TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						function(p)
							local returnQuad = VFXUtil_Version2:returnQuad(position, v, v2.WorldPosition, p)
							local v3

							if p > 0.7 then
								if not instance:GetAttribute("tweeningRotationFrom") then
									instance:SetAttribute("tweeningRotationFrom", instance.CFrame.Rotation)
								end

								local v4 = (p - 0.7) / 0.30000000000000004 * 1
								v3 = instance:GetAttribute("tweeningRotationFrom"):Lerp(v2.WorldCFrame.Rotation, v4)
							else
								v3 = instance.CFrame.Rotation * CFrame.Angles(
									math.rad(number),
									math.rad(number),
									(math.rad(number))
								)
							end

							instance.CFrame = CFrame.new(returnQuad) * v3

							if not instance:GetAttribute("ogSize") then
								instance:SetAttribute("ogSize", instance.Size)
								instance:SetAttribute("goalSize", instance.Size / 1.5)
							end

							instance.Size = instance:GetAttribute("ogSize"):Lerp(instance:GetAttribute("goalSize"), p)
						end
					).Completed:Once(function()
						local weldConstraint = Instance.new("WeldConstraint")
						weldConstraint.Parent = instance
						weldConstraint.Part0 = gameAssets.bowl.Items.ItemsRoot
						weldConstraint.Part1 = instance
						instance.Anchored = false
						count += 1
						playSFX(Assets.TenBillionEvent.SFX.ButterCombine)
					end)
					instance.Parent = model
					playSFX(Assets.TenBillionEvent.SFX.Whoosh)
				end

				local function ping(object) -- 1 equivalent call inferred from this helper
					local flag = true
					task.spawn(function()
						while flag do
							object:ping(
								TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
								{ FillTransparency = 0.5, OutlineTransparency = 0 }
							)
							task.wait(0.8)
						end
					end)
					return function()
						flag = false
						object:destroy()
					end
				end

				for i = 1, 4 do
					local v = gameAssets.butter.Butter[i]
					local v2 = VFXUtil_Version2:highlight(false)
					v2:setParent(v)
					v2:setColor(Color3.fromRGB(255, 255, 255))
					v2.highlight.FillTransparency = 1
					v2.highlight.OutlineTransparency = 1
					local v3 = nil
					task.delay(i * 0.2, function()
						if v3 then
							return
						end

						v3 = ping(v2) -- inferred equivalent call
					end)
					local clickDetector = createClickDetector(v)
					TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Connect(function()
						if v3 then
							v3()
						else
							v3 = true
						end

						clickDetector:Destroy()
						addButterToBowl(v)
					end), "Disconnect")
				end

				repeat
					task.wait()
				until count >= 4

				TenBillionCakeMinigame:Advance(2, 3)
			end
		},
		{
			title = "this is step 3",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets
				TweenCamera(
					TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.sugar.sugar0
				):Play()
				TenBillionCakeMinigame.cache:Add(VFXUtil_Version2:tweenItem(
					"CFrameValue",
					TenBillionCakeMinigame.table.ObjectLocations.ButterPosition2.CFrame,
					TenBillionCakeMinigame.table.ObjectLocations.ButterPosition3.CFrame,
					TweenInfo.new(1.75, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					function(cframe)
						gameAssets.butter:PivotTo(cframe)
					end
				).Completed:Once(function()
					gameAssets.removeItem("butter")
				end))
				task.delay(0.1, function()
					enableModel(gameAssets.sugar, true)
				end)
				gameAssets.animations.sugar.SugarOpen:Play()
				gameAssets.animations.sugar.SugarOpen:AdjustSpeed(0.8)

				local function ping(object) -- 2 equivalent calls inferred from this helper
					local flag = true
					task.spawn(function()
						while flag do
							object:ping(
								TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
								{ FillTransparency = 0.75, OutlineTransparency = 0.4 }
							)
							task.wait(0.8)
						end
					end)
					return function()
						flag = false
						object:destroy()
					end
				end

				local function takeScoop(flag: boolean, color: Color3, concrete)
					TweenService:Create(
						gameAssets.scoop.ScoopContent,
						TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{
							Size = flag and gameAssets.scoop.ScoopFull.Size or gameAssets.scoop.ScoopEmpty.Size
						}
					):Play()
					TweenService:Create(
						gameAssets.scoop.Scoop.ScoopContent,
						TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{
							C0 = flag and gameAssets.scoop.Scoop.ScoopFull.C0 or gameAssets.scoop.Scoop.ScoopEmpty.C0
						}
					):Play()
					gameAssets.scoop.ScoopContent.Color = color
					gameAssets.scoop.ScoopContent.Material = concrete
				end

				local fn
				local count = 0

				local function fn2()
					gameAssets.animations.scoop.ScooperIdle:Stop()
					gameAssets.animations.scoop.ScooperScoop_Sugar:Play()
					TenBillionCakeMinigame.cache:Add(gameAssets.animations.scoop.ScooperScoop_Sugar:GetMarkerReachedSignal("Scoop"):Once(function()
						takeScoop(true, Color3.fromRGB(255, 255, 255), Enum.Material.Concrete)
						playSFX(Assets.TenBillionEvent.SFX.ScoopPowder)
					end))
					task.wait(1)
					gameAssets.animations.scoop.ScooperIdle:Play()
					local cframe = TenBillionCakeMinigame.table.ObjectLocations.ScooperPosition1.CFrame
					local cframe2 = TenBillionCakeMinigame.table.ObjectLocations.ScooperPosition2.CFrame
					TenBillionCakeMinigame.cache:Add(
						VFXUtil_Version2:tweenItem(
							"CFrameValue",
							cframe,
							cframe2,
							TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
							function(cframe3)
								gameAssets.scoop:PivotTo(cframe3)
							end
						).Completed:Connect(function()
							local v = VFXUtil_Version2:highlight(false)
							v:setParent(gameAssets.scoop)
							v:setColor(Color3.fromRGB(255, 255, 255))
							v.highlight.FillTransparency = 1
							v.highlight.OutlineTransparency = 1
							local v2 = ping(v) -- inferred equivalent call
							local clickDetector = createClickDetector(gameAssets.scoop)
							TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Connect(function()
								v2()
								clickDetector:Destroy()
								gameAssets.animations.scoop.ScooperIdle:Stop()
								gameAssets.animations.scoop.ScooperDrop:Play()
								task.delay(0.2, function()
									takeScoop(false, Color3.fromRGB(255, 255, 255), Enum.Material.Concrete)
									playSFX(Assets.TenBillionEvent.SFX.PlacePowder)
									local v3 = gameAssets.bowl.Items.Sugar[count]
									local c0 = v3.weld.C0
									local size = v3.Size
									v3.Size = createVector(0, 0, 0)
									v3.weld.C0 = v3.weld:GetAttribute("bottom")
									TweenService:Create(
										v3.weld,
										TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
										{ C0 = c0 }
									):Play()
									TweenService:Create(
										v3,
										TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
										{ Size = size }
									):Play()
									v3.Transparency = 0
								end)
								task.wait(1)
								gameAssets.animations.scoop.ScooperIdle:Play()
								count += 1

								if count >= 2 then
									TenBillionCakeMinigame:Advance(3, 4)
									enableModel(gameAssets.scoop, false)
									gameAssets.animations.scoop.ScooperIdle:Stop()
									gameAssets.removeItem("sugar")
								else
									TenBillionCakeMinigame.cache:Add(
										VFXUtil_Version2:tweenItem(
											"CFrameValue",
											cframe2,
											cframe,
											TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
											function(cframe3)
												gameAssets.scoop:PivotTo(cframe3)
											end
										).Completed:Once(function()
											fn()
										end),
										"Disconnect"
									)
									TweenCamera(
										TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
										TenBillionCakeMinigame.table.CameraLocations.sugar.sugar0
									):Play()
								end
							end))
						end),
						"Disconnect"
					)
					TweenCamera(
						TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						TenBillionCakeMinigame.table.CameraLocations.sugar.sugar1
					):Play()
				end

				fn = function()
					gameAssets.animations.scoop.ScooperIdle:Play()
					gameAssets.scoop:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.ScooperPosition1.CFrame)
					task.wait(0.1)
					enableModel(gameAssets.scoop, true)
					local v = VFXUtil_Version2:highlight(false)
					v:setParent(gameAssets.scoop)
					v:setColor(Color3.fromRGB(255, 255, 255))
					v.highlight.FillTransparency = 1
					v.highlight.OutlineTransparency = 1
					local v2 = ping(v) -- inferred equivalent call
					local clickDetector = createClickDetector(gameAssets.scoop)
					TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Connect(function()
						v2()
						clickDetector:Destroy()
						fn2()
					end), "Disconnect")
				end

				task.delay(0.15, function()
					fn()
				end)
			end
		},
		{
			title = "this is step 4",
			init = function(p)
				local gameAssets = TenBillionCakeMinigame.gameAssets

				local function ping()
					if gameAssets.whisk:FindFirstChild("Highlight") then
						gameAssets.whisk:FindFirstChild("Highlight"):Destroy()
					end

					local v = VFXUtil_Version2:highlight(false)
					v:setParent(gameAssets.whisk)
					v:setColor(Color3.fromRGB(255, 255, 255))
					v.highlight.FillTransparency = 1
					v.highlight.OutlineTransparency = 1
					v:ping(TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						FillTransparency = 0.4,
						OutlineTransparency = 0.8
					})
					task.delay(0.05, function()
						v:ping(TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
							FillTransparency = 1,
							OutlineTransparency = 1
						})
						v:destroy(0.1)
					end)
				end

				local function whisk()
					task.delay(0.1, function()
						enableModel(gameAssets.whisk, true)
					end)
					gameAssets.whisk:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.BowlPosition2.CFrame * CFrame.new(0, -0.125, 0))
					gameAssets.animations.whisk.Whisk:Play()
					gameAssets.animations.whisk.Whisk:AdjustSpeed(0)
					local spamButton = gameAssets.cakeMakingUI.SpamButton
					local size = spamButton.Size
					spamButton.Visible = true
					local v = 0
					local v2 = 0

					local function updateProgressBar(p2)
						local lerped = spamButton.Progress:GetAttribute("startSize"):Lerp(
							spamButton.Progress:GetAttribute("goalSize"),
							(math.clamp(v2 / 100, 0, 1))
						)

						if not p2 then
							spamButton.Progress.Size = lerped
							return
						end

						TweenService:Create(
							spamButton.Progress,
							TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
							{ Size = lerped }
						):Play()
						task.delay(0.4, function()
							if v2 >= 100 then
								spamButton.Visible = false
							end
						end)
						local tweenInfo = TweenInfo.new(0.075, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
						TweenService:Create(spamButton, tweenInfo, {
							Size = UDim2.new(size.X.Scale * 1.15, 0, size.Y.Scale * 1.15, 0)
						}):Play()
						local _fieldOfView = CurrentCamera.FieldOfView

						if not Players.LocalPlayer:GetAttribute("ReduceMotion") then
							TweenService:Create(CurrentCamera, tweenInfo, { FieldOfView = 53 }):Play()
						end

						task.delay(0.075, function()
							TweenService:Create(spamButton, tweenInfo, {
								Size = UDim2.new(size.X.Scale, 0, size.Y.Scale, 0)
							}):Play()

							if not Players.LocalPlayer:GetAttribute("ReduceMotion") then
								TweenService:Create(CurrentCamera, tweenInfo, { FieldOfView = 55 }):Play()
							end
						end)
					end

					local spamBarAction, v3 = getSpamBarAction(function()
						v = math.clamp(v + 50, 0, 100)
						v2 = math.clamp(v2 + 3, 0, 100)
						local v3 = v2 / 100

						if p then
							local color = gameAssets.batter.Batter.Color
							local color2 = Color3.fromRGB(255, 186, 125)

							for _, child in gameAssets.bowl.Items.Flour:GetChildren() do
								if not child.weld:GetAttribute("startedFrom") then
									child.weld:SetAttribute("startedFrom", child.weld.C0)
								end

								if not child:GetAttribute("ogSize") then
									child:SetAttribute("ogSize", child.Size)
								end

								local lerped = child.weld:GetAttribute("startedFrom"):Lerp(
									child.weld:GetAttribute("bottom"),
									v3
								)
								local lerped2 = child:GetAttribute("ogSize"):Lerp(createVector(0, 0, 0), v3)
								child.weld.C0 = lerped
								child.Size = lerped2
							end

							local lerped = color:Lerp(color2, v3)
							gameAssets.batter.Batter.Color = lerped
						else
							for _, child in gameAssets.bowl.Items.Butter:GetChildren() do
								TweenService:Create(child, TweenInfo.new(0.075, Enum.EasingStyle.Linear), {
									Size = child:GetAttribute("goalSize"):Lerp(createVector(0, 0, 0), v3)
								}):Play()
							end

							for _, child in gameAssets.bowl.Items.Sugar:GetChildren() do
								child.Color = Color3.fromRGB(255, 255, 255):Lerp(Color3.fromRGB(255, 241, 138), v3)
							end
						end

						playSFX(Assets.TenBillionEvent.SFX.CakeMixMixing)
						updateProgressBar(true)
						ping()
					end)
					local text

					if spamBarAction == "mobile" then
						text = "TOUCH SCREEN"
					elseif spamBarAction == "computer" then
						text = "SPACE"
					elseif spamBarAction == "console" then
						text = "SPAM A"
					else
						text = "PRESS"
					end

					spamButton.ProgressText.Text = text
					spamButton.ProgressText.ProgressTextShadow.Text = text
					updateProgressBar()
					local count = 0
					task.spawn(function()
						while true do
							local v4 = math.clamp(v / 100, 0, 1)
							gameAssets.animations.whisk.Whisk:AdjustSpeed(v4)

							if p then
								if not gameAssets.animations.batter.Mix.IsPlaying then
									gameAssets.animations.batter.Mix:Play()
								end

								gameAssets.animations.batter.Mix:AdjustSpeed(v4)
							end

							TweenService:Create(
								gameAssets.bowl.MixingBowl.ItemsRoot,
								TweenInfo.new(0.075, Enum.EasingStyle.Linear),
								{
									C1 = gameAssets.bowl.MixingBowl.ItemsRoot.C1 * CFrame.Angles(0, math.rad(v4 * 10), 0)
								}
							):Play()
							v = math.clamp(v - 5, 0, 100)

							if count == 2 then
								spamButton.ProgressText.Text = "[" .. text .. "]"
								spamButton.ProgressText.ProgressTextShadow.Text = "[" .. text .. "]"
								spamButton.ProgressText.Size = UDim2.new(0.91, 0, 0.575, 0)
							elseif count == 4 then
								spamButton.ProgressText.Text = text
								spamButton.ProgressText.ProgressTextShadow.Text = text
								spamButton.ProgressText.Size = UDim2.new(0.908, 0, 0.5, 0)
								count = 0
							end

							if v2 >= 100 then
								break
							end

							count += 1
							task.wait(0.1)
						end

						v3()
						enableModel(gameAssets.whisk, false)
						gameAssets.animations.whisk.Whisk:Stop()

						if not p then
							TenBillionCakeMinigame:Advance(4, 5)
							return
						end

						gameAssets.animations.batter.Mix:Stop()
						TenBillionCakeMinigame:Advance(4, 8)
					end)
				end

				local cframe = TenBillionCakeMinigame.table.ObjectLocations.BowlPosition1.CFrame
				local cframe2 = TenBillionCakeMinigame.table.ObjectLocations.BowlPosition2.CFrame

				if p then
					whisk()
				else
					TenBillionCakeMinigame.cache:Add(
						VFXUtil_Version2:tweenItem(
							"CFrameValue",
							cframe,
							cframe2,
							TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
							function(cframe3)
								gameAssets.bowl:PivotTo(cframe3)
							end
						).Completed:Once(whisk),
						"Disconnect"
					)
				end

				TweenCamera(
					TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.bowl.bowl0
				):Play()
			end
		},
		{
			title = "step 5",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets

				local function ping(object) -- 2 equivalent calls inferred from this helper
					local flag = true
					task.spawn(function()
						while flag do
							object:ping(
								TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
								{ FillTransparency = 0.75, OutlineTransparency = 0.4 }
							)
							task.wait(0.8)
						end
					end)
					return function()
						flag = false
						object:destroy()
					end
				end

				local color = Color3.fromRGB(255, 206, 120)
				local count = 0
				local function egg()
					local egg2 = gameAssets.egg
					enableModel(egg2, false)
					egg2:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.EggPosition1.CFrame)
					gameAssets.animations.egg.EggIdle:Play()
					task.wait(0.1)
					enableModel(egg2, true)

					local function open()
						gameAssets.animations.egg.EggIdle:Play()
						TenBillionCakeMinigame.cache:Add(
							VFXUtil_Version2:tweenItem(
								"CFrameValue",
								TenBillionCakeMinigame.table.ObjectLocations.EggPosition1.CFrame,
								TenBillionCakeMinigame.table.ObjectLocations.EggPosition3.CFrame,
								TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
								function(cframe)
									egg2:PivotTo(cframe)
								end
							).Completed:Once(function()
								local v = VFXUtil_Version2:highlight(false)
								v:setParent(egg2)
								v:setColor(Color3.fromRGB(255, 255, 255))
								v.highlight.FillTransparency = 1
								v.highlight.OutlineTransparency = 1
								local v2 = ping(v) -- inferred equivalent call
								local clickDetector = createClickDetector(egg2)
								TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Connect(function()
									v2()
									clickDetector:Destroy()
									gameAssets.animations.egg.EggIdle:Stop()
									gameAssets.animations.egg.EggCrack:Play()
									gameAssets.egg.Crack.Transparency = 1
									gameAssets.egg.EggTopShell.Transparency = 0
									gameAssets.egg.EggBottomShell.Transparency = 0
									VFXUtil_Version2:emitExisting(gameAssets.egg.Root.EggHatchVFX)
									playSFX(Assets.TenBillionEvent.SFX.EggCrack)
									count += 1
									local flag = false
									task.delay(0.3, function()
										local v3 = count * 0.5
										local color2 = gameAssets.bowl.Items.Sugar["0"].Color
										local lerped = color2:Lerp(color, v3)
										TenBillionCakeMinigame.cache:Add(
											VFXUtil_Version2:tweenItem(
												"NumberValue",
												0,
												1,
												TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
												function(p)
													local lerped2 = TenBillionCakeMinigame.table.ObjectLocations.EggPosition3.CFrame:Lerp(
														TenBillionCakeMinigame.table.ObjectLocations.EggPosition3.CFrame * CFrame.new(0, 3, 0),
														p
													)
													local lerped3 = color2:Lerp(lerped, p)
													egg2:PivotTo(lerped2)

													for _, child in gameAssets.bowl.Items.Sugar:GetChildren() do
														child.Color = lerped3
													end
												end
											).Completed:Once(function()
												flag = true
											end),
											"Disconnect"
										)
									end)

									repeat
										task.wait()
									until flag

									if count >= 2 then
										gameAssets.removeItem("egg")
										TenBillionCakeMinigame:Advance(5, 6)
									else
										gameAssets.animations.egg.EggCrack:Stop()
										enableModel(gameAssets.egg, false)
										egg()
									end
								end), "Disconnect")
							end),
							"Disconnect"
						)
						TweenCamera(
							TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
							TenBillionCakeMinigame.table.CameraLocations.egg.egg1
						):Play()
					end

					local function crack(p)
						gameAssets.animations.egg.EggIdle:Play()
						local v = VFXUtil_Version2:highlight(false)
						v:setParent(egg2)
						v:setColor(Color3.fromRGB(255, 255, 255))
						v.highlight.FillTransparency = 1
						v.highlight.OutlineTransparency = 1
						local v2 = ping(v) -- inferred equivalent call
						local clickDetector = createClickDetector(egg2)
						TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Connect(function()
							v2()
							clickDetector:Destroy()
							gameAssets.animations.egg.EggIdle:Stop()
							TenBillionCakeMinigame.cache:Add(
								VFXUtil_Version2:tweenItem(
									"CFrameValue",
									TenBillionCakeMinigame.table.ObjectLocations.EggPosition1.CFrame,
									TenBillionCakeMinigame.table.ObjectLocations.EggPosition2.CFrame,
									TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
									function(cframe)
										egg2:PivotTo(cframe)
									end
								).Completed:Once(function()
									if p then
										egg2.Egg.Transparency = 1
										egg2.Crack.Transparency = 0
										playSFX(Assets.TenBillionEvent.SFX.LightEggCrack)
									end

									playSFX(Assets.TenBillionEvent.SFX.EggHit)

									if not Players.LocalPlayer:GetAttribute("ReduceMotion") then
										TweenService:Create(
											CurrentCamera,
											TweenInfo.new(0.075, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
											{ FieldOfView = 53 }
										):Play()
									end

									task.delay(0.075, function()
										if not Players.LocalPlayer:GetAttribute("ReduceMotion") then
											TweenService:Create(
												CurrentCamera,
												TweenInfo.new(0.075, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
												{ FieldOfView = 55 }
											):Play()
										end
									end)
									TenBillionCakeMinigame.cache:Add(
										VFXUtil_Version2:tweenItem(
											"CFrameValue",
											TenBillionCakeMinigame.table.ObjectLocations.EggPosition2.CFrame,
											TenBillionCakeMinigame.table.ObjectLocations.EggPosition1.CFrame,
											TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
											function(cframe)
												egg2:PivotTo(cframe)
											end
										).Completed:Once(function()
											if p then
												open()
											else
												crack(true)
											end
										end),
										"Disconnect"
									)
								end),
								"Disconnect"
							)
						end), "Disconnect")
						TweenCamera(
							TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
							TenBillionCakeMinigame.table.CameraLocations.egg.egg0
						):Play()
					end

					crack(false)
				end

				egg()
			end
		},
		{
			title = "this is step 6",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets

				local function ping(object) -- 1 equivalent call inferred from this helper
					local flag = true
					task.spawn(function()
						while flag do
							object:ping(
								TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
								{ FillTransparency = 0.75, OutlineTransparency = 0.4 }
							)
							task.wait(0.8)
						end
					end)
					return function()
						flag = false
						object:destroy()
					end
				end

				gameAssets.animations.milk.Open:Play()
				gameAssets.milk:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.MilkPosition1.CFrame)
				TweenCamera(
					TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.milk.milk0
				):Play()
				task.delay(0.1, function()
					enableModel(gameAssets.milk, true)
				end)
				gameAssets.animations.milk.Idle:Play()
				local v = VFXUtil_Version2:highlight(false)
				v:setParent(gameAssets.milk)
				v:setColor(Color3.fromRGB(255, 255, 255))
				v.highlight.FillTransparency = 1
				v.highlight.OutlineTransparency = 1
				local v2 = ping(v) -- inferred equivalent call
				local clickDetector = createClickDetector(gameAssets.milk)
				TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Connect(function()
					v2()
					clickDetector:Destroy()
					gameAssets.animations.milk.Idle:Stop()
					gameAssets.milk.MilkCAP.Transparency = 1
					TweenCamera(
						TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						TenBillionCakeMinigame.table.CameraLocations.milk.milk1
					):Play()
					TenBillionCakeMinigame.cache:Add(
						VFXUtil_Version2:tweenItem(
							"CFrameValue",
							TenBillionCakeMinigame.table.ObjectLocations.MilkPosition1.CFrame,
							TenBillionCakeMinigame.table.ObjectLocations.MilkPosition2.CFrame,
							TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
							function(cframe)
								gameAssets.milk:PivotTo(cframe)
							end
						).Completed:Once(function()
							gameAssets.milk.MilkStream.Size = createVector(1.736, 0, 0)
							gameAssets.milk.MilkStream.Transparency = 0
							TweenService:Create(
								gameAssets.milk.MilkStream,
								TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
								{
									Size = createVector(1.736, 0.061, 0.061)
								}
							):Play()
							playSFX(Assets.TenBillionEvent.SFX.PourMilk)
							task.delay(0.7, function()
								local size = gameAssets.milk.MilkStream.Size
								local color = gameAssets.bowl.Items.Sugar["0"].Color
								local color2 = Color3.fromRGB(255, 224, 151)
								gameAssets.batter.Batter.Color = color
								TenBillionCakeMinigame.cache:Add(VFXUtil_Version2:tweenItem(
									"NumberValue",
									0,
									1,
									TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
									function(p)
										local lerped = size:Lerp(createVector(1.736, 0, 0), p)
										local lerped2 = color:Lerp(color2, p)
										gameAssets.milk.MilkStream.Size = lerped

										for _, child in gameAssets.bowl.Items.Sugar:GetChildren() do
											child.Color = lerped2
										end

										gameAssets.batter.Batter.Transparency = 1 - p
										gameAssets.batter.Batter.Color = lerped2
									end
								).Completed:Once(function()
									gameAssets.milk.MilkStream.Transparency = 1
									local v3 = CFrame.new(TenBillionCakeMinigame.table.ObjectLocations.MilkPosition2.Position + createVector(0, 3, 0)) * TenBillionCakeMinigame.table.ObjectLocations.MilkPosition2.CFrame.Rotation
									TenBillionCakeMinigame.cache:Add(
										VFXUtil_Version2:tweenItem(
											"NumberValue",
											0,
											1,
											TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
											function(p)
												local lerped = TenBillionCakeMinigame.table.ObjectLocations.MilkPosition2.CFrame:Lerp(
													v3,
													p
												)
												gameAssets.milk:PivotTo(lerped)
											end
										).Completed:Once(function()
											gameAssets.animations.batter.Mix:Stop()
											gameAssets.removeItem("milk")
											TenBillionCakeMinigame:Advance(6, 7)
										end),
										"Disconnect"
									)
								end))
							end)
						end),
						"Disconnect"
					)
				end), "Disconnect")
			end
		},
		{
			title = "this is step 7",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets
				TweenCamera(
					TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.sugar.sugar0
				):Play()
				task.delay(0.1, function()
					enableModel(gameAssets.flour, true)
				end)
				gameAssets.animations.flour.SugarOpen:Play()
				gameAssets.animations.flour.SugarOpen:AdjustSpeed(0.8)

				local function ping(object) -- 2 equivalent calls inferred from this helper
					local flag = true
					task.spawn(function()
						while flag do
							object:ping(
								TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
								{ FillTransparency = 0.75, OutlineTransparency = 0.4 }
							)
							task.wait(0.8)
						end
					end)
					return function()
						flag = false
						object:destroy()
					end
				end

				local function takeScoop(p, color: Color3, mud)
					TweenService:Create(
						gameAssets.scoop.ScoopContent,
						TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{
							Size = p and gameAssets.scoop.ScoopFull.Size or gameAssets.scoop.ScoopEmpty.Size
						}
					):Play()
					TweenService:Create(
						gameAssets.scoop.Scoop.ScoopContent,
						TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{
							C0 = p and gameAssets.scoop.Scoop.ScoopFull.C0 or gameAssets.scoop.Scoop.ScoopEmpty.C0
						}
					):Play()
					gameAssets.scoop.ScoopContent.Color = color
					gameAssets.scoop.ScoopContent.Material = mud
				end

				local fn
				local count = 0

				local function fn2()
					gameAssets.animations.scoop.ScooperIdle:Stop()
					gameAssets.animations.scoop.ScooperScoop_Sugar:Play()
					TenBillionCakeMinigame.cache:Add(gameAssets.animations.scoop.ScooperScoop_Sugar:GetMarkerReachedSignal("Scoop"):Once(function()
						takeScoop(true, Color3.fromRGB(227, 185, 136), Enum.Material.Mud)
						playSFX(Assets.TenBillionEvent.SFX.ScoopPowder)
					end))
					task.wait(1)
					gameAssets.animations.scoop.ScooperIdle:Play()
					local cframe = TenBillionCakeMinigame.table.ObjectLocations.ScooperPosition1.CFrame
					local cframe2 = TenBillionCakeMinigame.table.ObjectLocations.ScooperPosition3.CFrame
					TenBillionCakeMinigame.cache:Add(
						VFXUtil_Version2:tweenItem(
							"CFrameValue",
							cframe,
							cframe2,
							TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
							function(cframe3)
								gameAssets.scoop:PivotTo(cframe3)
							end
						).Completed:Connect(function()
							local v = VFXUtil_Version2:highlight(false)
							v:setParent(gameAssets.scoop)
							v:setColor(Color3.fromRGB(255, 255, 255))
							v.highlight.FillTransparency = 1
							v.highlight.OutlineTransparency = 1
							local v2 = ping(v) -- inferred equivalent call
							local clickDetector = createClickDetector(gameAssets.scoop)
							TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Connect(function()
								v2()
								clickDetector:Destroy()
								gameAssets.animations.scoop.ScooperIdle:Stop()
								gameAssets.animations.scoop.ScooperDrop:Play()
								task.delay(0.2, function()
									takeScoop(false, Color3.fromRGB(227, 185, 136), Enum.Material.Mud)
									playSFX(Assets.TenBillionEvent.SFX.PlacePowder)
									local v3 = gameAssets.bowl.Items.Flour[count]
									local c0 = v3.weld.C0
									local size = v3.Size
									v3.Size = createVector(0, 0, 0)
									v3.weld.C0 = v3.weld:GetAttribute("bottom")
									TweenService:Create(
										v3.weld,
										TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
										{ C0 = c0 }
									):Play()
									TweenService:Create(
										v3,
										TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
										{ Size = size }
									):Play()
									v3.Transparency = 0
								end)
								task.wait(1)
								gameAssets.animations.scoop.ScooperIdle:Play()
								count += 1

								if count >= 2 then
									TenBillionCakeMinigame:Advance(7, 4, true)
									enableModel(gameAssets.scoop, false)
									gameAssets.animations.scoop.ScooperIdle:Stop()
									gameAssets.removeItem("flour")
								else
									TenBillionCakeMinigame.cache:Add(
										VFXUtil_Version2:tweenItem(
											"CFrameValue",
											cframe2,
											cframe,
											TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
											function(cframe3)
												gameAssets.scoop:PivotTo(cframe3)
											end
										).Completed:Once(function()
											fn()
										end),
										"Disconnect"
									)
									TweenCamera(
										TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
										TenBillionCakeMinigame.table.CameraLocations.sugar.sugar0
									):Play()
								end
							end))
						end),
						"Disconnect"
					)
					TweenCamera(
						TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						TenBillionCakeMinigame.table.CameraLocations.sugar.sugar2
					):Play()
				end

				fn = function()
					gameAssets.animations.scoop.ScooperIdle:Play()
					gameAssets.scoop:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.ScooperPosition1.CFrame)
					task.wait(0.1)
					enableModel(gameAssets.scoop, true)
					local v = VFXUtil_Version2:highlight(false)
					v:setParent(gameAssets.scoop)
					v:setColor(Color3.fromRGB(255, 255, 255))
					v.highlight.FillTransparency = 1
					v.highlight.OutlineTransparency = 1
					local v2 = ping(v) -- inferred equivalent call
					local clickDetector = createClickDetector(gameAssets.scoop)
					TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Connect(function()
						v2()
						clickDetector:Destroy()
						fn2()
					end), "Disconnect")
				end

				task.delay(0.15, function()
					fn()
				end)
			end
		},
		{
			title = "this is step 8",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets

				local function ping(object) -- 1 equivalent call inferred from this helper
					local flag = true
					task.spawn(function()
						while flag do
							object:ping(
								TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
								{ FillTransparency = 0.75, OutlineTransparency = 0.4 }
							)
							task.wait(0.8)
						end
					end)
					return function()
						flag = false
						object:destroy()
					end
				end

				local v = VFXUtil_Version2:highlight(false)
				v:setParent(gameAssets.bowl)
				v:setColor(Color3.fromRGB(255, 255, 255))
				v.highlight.FillTransparency = 1
				v.highlight.OutlineTransparency = 1
				local v2 = ping(v) -- inferred equivalent call
				local clickDetector = createClickDetector(gameAssets.bowl)
				TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Connect(function()
					v2()
					clickDetector:Destroy()
					task.delay(0.1, function()
						enableModel(gameAssets.bakingtray, true)
					end)
					gameAssets.animations.bakingtray.Open:Play()
					gameAssets.animations.bakingtray.Open:AdjustSpeed(0.7)
					local cframe = TenBillionCakeMinigame.table.ObjectLocations.BowlPosition3.CFrame
					TenBillionCakeMinigame.cache:Add(
						VFXUtil_Version2:tweenItem(
							"NumberValue",
							0,
							1,
							TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
							function(p)
								local lerped = TenBillionCakeMinigame.table.ObjectLocations.BowlPosition2.CFrame:Lerp(
									cframe,
									p
								)
								gameAssets.bowl:PivotTo(lerped)
							end
						).Completed:Once(function()
							for _, child in gameAssets.bowl.Items.BatterPouring:GetChildren() do
								child.Transparency = 1
								TweenService:Create(
									child,
									TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
									{ Transparency = 0 }
								):Play()
							end

							task.delay(0.2, function()
								TweenService:Create(
									gameAssets.bakingtray.Tray.Batter,
									TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
									{
										C0 = gameAssets.bakingtray.Tray.Batter:GetAttribute("goal")
									}
								):Play()
								TweenService:Create(
									gameAssets.bakingtray.Batter,
									TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
									{ Transparency = 0 }
								):Play()
								TweenService:Create(
									gameAssets.bowl.Items.Batter.Batter,
									TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
									{ Transparency = 1 }
								):Play()

								for _, child in gameAssets.bowl.Items.BatterPouring:GetChildren() do
									TweenService:Create(
										child,
										TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
										{ Transparency = 1 }
									):Play()
								end

								for _, child in gameAssets.bowl.Items.Sugar:GetChildren() do
									child.Transparency = 1
								end

								for _, child in gameAssets.bowl.Items.Flour:GetChildren() do
									child.Transparency = 1
								end

								task.delay(2, function()
									local v3 = CFrame.new(gameAssets.bowl:GetPivot().Position + createVector(0, 3, 0)) * gameAssets.bowl:GetPivot().Rotation
									TenBillionCakeMinigame.cache:Add(
										VFXUtil_Version2:tweenItem(
											"NumberValue",
											0,
											1,
											TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
											function(p)
												local lerped = TenBillionCakeMinigame.table.ObjectLocations.BowlPosition3.CFrame:Lerp(
													v3,
													p
												)
												gameAssets.bowl:PivotTo(lerped)
											end
										).Completed:Once(function()
											TenBillionCakeMinigame:Advance(8, 9)
											gameAssets.removeItem("bowl")
										end),
										"Disconnect"
									)
								end)
							end)
						end),
						"Disconnect"
					)
					TweenCamera(
						TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						TenBillionCakeMinigame.table.CameraLocations.bowl.bowl2
					):Play()
				end), "Disconnect")
				TweenCamera(
					TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.bowl.bowl1
				):Play()
			end
		},
		{
			title = "this is step 9",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets
				task.delay(0.1, function()
					enableModel(gameAssets.oven, true)
				end)
				gameAssets.animations.oven.Bake:Play()
				gameAssets.animations.bakingtray.Bake:Play()
				TenBillionCakeMinigame.cache:Add(gameAssets.animations.oven.Bake.Stopped:Once(function()
					TenBillionCakeMinigame:Advance(9, 10, true, "baking")

					for k, _ in table.clone(gameAssets) do
						gameAssets.removeItem(k)
					end
				end), "Disconnect")
				TweenCamera(
					TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.oven.oven0
				):Play()
			end
		}
	},
	decorating = {
		{
			title = "this is step 1",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets
				task.delay(0.02, function()
					enableModel(gameAssets.oven, true)
					enableModel(gameAssets.caketray, true)

					if TenBillionCakeMinigame.oven then
						TenBillionCakeMinigame.oven:Destroy()
						TenBillionCakeMinigame.oven = nil
					end
				end)
				gameAssets.animations.oven.TakeOut:Play()
				gameAssets.animations.caketray.TakeOut:Play()
				TenBillionCakeMinigame.cache:Add(gameAssets.animations.caketray.TakeOut.Stopped:Once(function()
					gameAssets.removeItem("oven")
					gameAssets.removeItem("caketray")
					enableModel(gameAssets.cake, true)
					TweenCamera(
						TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						TenBillionCakeMinigame.table.CameraLocations.cake.cake0
					):Play()
					TenBillionCakeMinigame:Advance(1, 2)
				end), "Disconnect")
				TweenCamera(
					TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.oven.oven0
				):Play()
			end
		},
		{
			title = "this is step 2",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets
				enableModel(gameAssets.cake, true)

				local function ping(object) -- 1 equivalent call inferred from this helper
					local flag = true
					task.spawn(function()
						while flag do
							object:ping(
								TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
								{ FillTransparency = 0.75, OutlineTransparency = 0.4 }
							)
							task.wait(0.8)
						end
					end)
					return function()
						flag = false
						object:destroy()
					end
				end

				local v = VFXUtil_Version2:highlight(false)
				v:setParent(gameAssets.cake)
				v:setColor(Color3.fromRGB(255, 255, 255))
				v.highlight.FillTransparency = 1
				v.highlight.OutlineTransparency = 1
				local v2 = ping(v) -- inferred equivalent call
				local clickDetector = createClickDetector(gameAssets.cake)
				TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Connect(function()
					v2()
					clickDetector:Destroy()
					TweenService:Create(
						gameAssets.cake.Base.SurfaceAppearance,
						TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{
							Color = gameAssets.cake.Base.SurfaceAppearance:GetAttribute("goalColor")
						}
					):Play()
					playSFX(Assets.TenBillionEvent.SFX.AddIcing)
					task.wait(1)
					TenBillionCakeMinigame:Advance(2, 3)
				end), "Disconnect")
			end
		},
		{
			title = "this is step 3",
			init = function(p)
				local gameAssets = TenBillionCakeMinigame.gameAssets

				local function ping()
					if gameAssets.cake:FindFirstChild("Highlight") then
						gameAssets.cake:FindFirstChild("Highlight"):Destroy()
					end

					local v = VFXUtil_Version2:highlight(false)
					v:setParent(gameAssets.cake)
					v:setColor(Color3.fromRGB(255, 255, 255))
					v.highlight.FillTransparency = 1
					v.highlight.OutlineTransparency = 1
					v:ping(TweenInfo.new(0.02, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						FillTransparency = 0.8,
						OutlineTransparency = 0.8
					})
					task.delay(0.05, function()
						v:ping(TweenInfo.new(0.06, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
							FillTransparency = 1,
							OutlineTransparency = 1
						})
						v:destroy(0.1)
					end)
				end

				enableModel(gameAssets.piping, true)

				local function findWeldFromPart1(folder, child)
					for _, weld in pairs(folder:GetDescendants()) do
						if weld:IsA("Weld") and weld.Part1 == child then
							return weld
						end
					end
				end

				local function pipe(instance)
					local v = #instance:GetChildren() - 1
					local v2 = math.rad(360 / v)
					gameAssets.piping:PivotTo(TenBillionCakeMinigame.table.ObjectLocations[instance.Name].CFrame)
					local spamButton = gameAssets.cakeMakingUI.SpamButton
					local size = spamButton.Size
					local tweenCamera = TweenCamera(
						TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						TenBillionCakeMinigame.table.CameraLocations.piping:FindFirstChild(instance.Name)
					)
					tweenCamera:Play()
					local color = TenBillionCakeMinigame.configs.pipingColor[instance.Name]
					gameAssets.piping.Plastic.PlasticSurfaceAppearance.Color = color

					for _, emitter in gameAssets.piping.Nozzle.VFX:GetChildren() do
						if emitter:IsA("ParticleEmitter") then
							emitter.Color = ColorSequence.new(color)
						end
					end

					TenBillionCakeMinigame.cache:Add(tweenCamera.Completed:Once(function()
						spamButton.Visible = true
						local count = 0

						local function updateProgressBar(p2)
							local lerped = spamButton.Progress:GetAttribute("startSize"):Lerp(
								spamButton.Progress:GetAttribute("goalSize"),
								(math.clamp(1 / v * count, 0, 1))
							)

							if not p2 then
								spamButton.Progress.Size = lerped
								return
							end

							TweenService:Create(
								spamButton.Progress,
								TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
								{ Size = lerped }
							):Play()
							task.delay(0.4, function()
								if v <= count then
									spamButton.Visible = false
								end
							end)
							local tweenInfo = TweenInfo.new(0.075, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
							TweenService:Create(spamButton, tweenInfo, {
								Size = UDim2.new(size.X.Scale * 1.15, 0, size.Y.Scale * 1.15, 0)
							}):Play()
							local _fieldOfView = CurrentCamera.FieldOfView

							if not Players.LocalPlayer:GetAttribute("ReduceMotion") then
								TweenService:Create(CurrentCamera, tweenInfo, { FieldOfView = 53 }):Play()
							end

							task.delay(0.075, function()
								TweenService:Create(spamButton, tweenInfo, {
									Size = UDim2.new(size.X.Scale, 0, size.Y.Scale, 0)
								}):Play()

								if not Players.LocalPlayer:GetAttribute("ReduceMotion") then
									TweenService:Create(CurrentCamera, tweenInfo, {
										FieldOfView = 55
									}):Play()
								end
							end)
						end

						local now = 0
						local spamBarAction, v3 = getSpamBarAction(function()
							if not (tick() - now >= 0.3) then
								return
							end

							now = tick()
							count += 1
							gameAssets.animations.piping.Dip:Play()
							local child = instance:FindFirstChild(count)
							local weldFromPart1 = findWeldFromPart1(instance.Root, child)
							local _c0 = weldFromPart1.C0
							weldFromPart1.C0:Lerp(CFrame.new(), 0.8)
							local size2 = child.Size
							child.Size = createVector(0, 0, 0)
							child.Transparency = 0
							task.delay(0.1, function()
								if gameAssets.piping then
									VFXUtil_Version2:emitExisting(gameAssets.piping.Nozzle.VFX)
								end

								TweenService:Create(
									child,
									TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
									{ Size = size2 }
								):Play()
							end)
							playSFX(Assets.TenBillionEvent.SFX.Icing)
							updateProgressBar(true)
							ping()
						end)
						local text

						if spamBarAction == "mobile" then
							text = "TOUCH SCREEN"
						elseif spamBarAction == "computer" then
							text = "SPACE"
						elseif spamBarAction == "console" then
							text = "SPAM A"
						else
							text = "PRESS"
						end

						spamButton.ProgressText.Text = text
						spamButton.ProgressText.ProgressTextShadow.Text = text
						updateProgressBar()
						local count2 = 0
						task.spawn(function()
							while true do
								if count2 == 20 then
									spamButton.ProgressText.Text = "[" .. text .. "]"
									spamButton.ProgressText.ProgressTextShadow.Text = "[" .. text .. "]"
									spamButton.ProgressText.Size = UDim2.new(0.91, 0, 0.575, 0)
								elseif count2 == 40 then
									spamButton.ProgressText.Text = text
									spamButton.ProgressText.ProgressTextShadow.Text = text
									spamButton.ProgressText.Size = UDim2.new(0.908, 0, 0.5, 0)
									count2 = 0
								end

								if v <= count then
									break
								end

								gameAssets.cake:PivotTo(gameAssets.cake:GetPivot():Lerp(
									TenBillionCakeMinigame.table.ObjectLocations.CakePosition2.CFrame * CFrame.Angles(0, -v2 * count, 0),
									0.04
								))
								count2 += 1
								task.wait(0.01)
							end

							v3()
							gameAssets.cake:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.CakePosition2.CFrame)

							if instance == gameAssets.cake.Piping1 then
								pipe(gameAssets.cake.Piping2)
							elseif instance == gameAssets.cake.Piping2 then
								enableModel(gameAssets.piping, false)
								TenBillionCakeMinigame:Advance(3, 4)
							elseif instance == gameAssets.cake.Piping3 and p then
								gameAssets.removeItem("piping")
								TenBillionCakeMinigame:Advance(5, 6)
							end
						end)
					end), "Disconnect")
				end

				if not p then
					pipe(gameAssets.cake.Piping1)
					return
				end

				gameAssets.piping.Root.Plastic.C0 = gameAssets.piping.Root.Plastic:GetAttribute("PipingBag_TopC0")
				pipe(gameAssets.cake.Piping3)
			end
		},
		{
			title = "this is step 4",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets

				local function ping()
					if gameAssets.cake:FindFirstChild("Highlight") then
						gameAssets.cake:FindFirstChild("Highlight"):Destroy()
					end

					local v = VFXUtil_Version2:highlight(false)
					v:setParent(gameAssets.cake.Puffs)
					v:setColor(Color3.fromRGB(255, 255, 255))
					v.highlight.FillTransparency = 1
					v.highlight.OutlineTransparency = 1
					v:ping(TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						FillTransparency = 0.8,
						OutlineTransparency = 0.9
					})
					task.delay(0.05, function()
						v:ping(TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
							FillTransparency = 1,
							OutlineTransparency = 1
						})
						v:destroy(0.1)
					end)
				end

				local spamButton = gameAssets.cakeMakingUI.SpamButton
				local size = spamButton.Size
				local tweenCamera = TweenCamera(
					TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.cake.cake4
				)
				tweenCamera:Play()
				TenBillionCakeMinigame.cache:Add(tweenCamera.Completed:Once(function()
					spamButton.Visible = true
					local v = #gameAssets.cake.Puffs:GetChildren() - 1
					local v2 = math.rad(360 / v)
					local count = 0

					local function updateProgressBar(p)
						local lerped = spamButton.Progress:GetAttribute("startSize"):Lerp(
							spamButton.Progress:GetAttribute("goalSize"),
							(math.clamp(1 / v * count, 0, 1))
						)

						if not p then
							spamButton.Progress.Size = lerped
							return
						end

						TweenService:Create(
							spamButton.Progress,
							TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
							{ Size = lerped }
						):Play()
						task.delay(0.4, function()
							if v <= count then
								spamButton.Visible = false
							end
						end)
						local tweenInfo = TweenInfo.new(0.075, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
						TweenService:Create(spamButton, tweenInfo, {
							Size = UDim2.new(size.X.Scale * 1.15, 0, size.Y.Scale * 1.15, 0)
						}):Play()
						local _fieldOfView = CurrentCamera.FieldOfView

						if not Players.LocalPlayer:GetAttribute("ReduceMotion") then
							TweenService:Create(CurrentCamera, tweenInfo, { FieldOfView = 53 }):Play()
						end

						task.delay(0.075, function()
							TweenService:Create(spamButton, tweenInfo, {
								Size = UDim2.new(size.X.Scale, 0, size.Y.Scale, 0)
							}):Play()

							if not Players.LocalPlayer:GetAttribute("ReduceMotion") then
								TweenService:Create(CurrentCamera, tweenInfo, { FieldOfView = 55 }):Play()
							end
						end)
					end

					local function findWeldFromPart1(folder, p)
						for _, weld in pairs(folder:GetDescendants()) do
							if weld:IsA("Weld") and weld.Part1 == p then
								return weld
							end
						end
					end

					for _, part in gameAssets.cake.Puffs:GetChildren() do
						if not part:IsA("MeshPart") then
							continue
						end

						local weldFromPart1 = findWeldFromPart1(gameAssets.cake.Puffs.Root, part)
						weldFromPart1:SetAttribute("goal", weldFromPart1.C0)
						weldFromPart1:SetAttribute("from", CFrame.new(weldFromPart1.C0.Position * 1.25))
						weldFromPart1.C0 = weldFromPart1:GetAttribute("from")
						part.Transparency = 0
					end

					local now = 0
					local spamBarAction, v3 = getSpamBarAction(function()
						if not (tick() - now >= 0.3) then
							return
						end

						now = tick()
						count += 1
						local child = gameAssets.cake.Puffs:FindFirstChild(count)
						local weldFromPart1 = findWeldFromPart1(gameAssets.cake.Puffs.Root, child)
						weldFromPart1.C0 = weldFromPart1:GetAttribute("from")
						local _c0 = weldFromPart1.C0
						local _size = child.Size
						TweenService:Create(
							weldFromPart1,
							TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
							{
								C0 = weldFromPart1:GetAttribute("goal")
							}
						):Play()
						playSFX(Assets.TenBillionEvent.SFX.PuffsPlace)
						updateProgressBar(true)
						ping()
					end)
					local text

					if spamBarAction == "mobile" then
						text = "TOUCH SCREEN"
					elseif spamBarAction == "computer" then
						text = "SPACE"
					elseif spamBarAction == "console" then
						text = "SPAM A"
					else
						text = "PRESS"
					end

					spamButton.ProgressText.Text = text
					spamButton.ProgressText.ProgressTextShadow.Text = text
					updateProgressBar()
					local count2 = 0
					task.spawn(function()
						while true do
							if count2 == 20 then
								spamButton.ProgressText.Text = "[" .. text .. "]"
								spamButton.ProgressText.ProgressTextShadow.Text = "[" .. text .. "]"
								spamButton.ProgressText.Size = UDim2.new(0.91, 0, 0.575, 0)
							elseif count2 == 40 then
								spamButton.ProgressText.Text = text
								spamButton.ProgressText.ProgressTextShadow.Text = text
								spamButton.ProgressText.Size = UDim2.new(0.908, 0, 0.5, 0)
								count2 = 0
							end

							if v <= count then
								break
							end

							gameAssets.cake:PivotTo(gameAssets.cake:GetPivot():Lerp(
								TenBillionCakeMinigame.table.ObjectLocations.CakePosition2.CFrame * CFrame.Angles(0, -v2 * count, 0),
								0.04
							))
							count2 += 1
							task.wait(0.01)
						end

						v3()
						gameAssets.cake:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.CakePosition2.CFrame)
						TenBillionCakeMinigame:Advance(4, 5)
					end)
				end), "Disconnect")
			end
		},
		{
			title = "this is step 5",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets

				local function ping(object) -- 1 equivalent call inferred from this helper
					local flag = true
					task.spawn(function()
						while flag do
							object:ping(
								TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
								{ FillTransparency = 0.5, OutlineTransparency = 0.2 }
							)
							task.wait(0.8)
						end
					end)
					return function()
						flag = false
						object:destroy()
					end
				end

				local _size = gameAssets.cakeMakingUI.SpamButton.Size
				TweenCamera(
					TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.cake.cake6
				):Play()

				local function addComponentToCake(parent, p, c0, c0_2, fn)
					local clickDetector = createClickDetector(parent)
					local v = VFXUtil_Version2:highlight(false)
					v:setParent(parent)
					v:setColor(Color3.fromRGB(255, 255, 255))
					v.highlight.FillTransparency = 1
					v.highlight.OutlineTransparency = 1
					local v2 = ping(v) -- inferred equivalent call
					parent.Transparency = 0
					p.C0 = c0
					TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Once(function()
						clickDetector:Destroy()
						v2()
						TweenService:Create(p, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
							C0 = c0_2
						}):Play()
						playSFX(Assets.TenBillionEvent.SFX.AddElement)
						fn()
					end), "Disconnect")
				end

				addComponentToCake(
					gameAssets.cake.Ribbon1,
					gameAssets.cake.Base.Ribbon1,
					gameAssets.cake.Base.Ribbon1.C0 * CFrame.new(0, 0.5, 0),
					gameAssets.cake.Base.Ribbon1.C0,
					function()
						task.wait(1)
						addComponentToCake(
							gameAssets.cake.Ribbon2,
							gameAssets.cake.Base.Ribbon2,
							gameAssets.cake.Base.Ribbon2.C0 * CFrame.new(0, 0.5, 0),
							gameAssets.cake.Base.Ribbon2.C0,
							function()
								task.wait(1)
								addComponentToCake(
									gameAssets.cake.RibbonTopper,
									gameAssets.cake.Base.RibbonTopper,
									gameAssets.cake.Base.RibbonTopper.C0 * CFrame.new(0, 0.4, 0),
									gameAssets.cake.Base.RibbonTopper.C0,
									function()
										task.wait(0.4)
										TenBillionCakeMinigame:Advance(5, 3, true)
									end
								)
							end
						)
					end
				)
			end
		},
		{
			title = "this is step 6",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets

				local function ping(object) -- 1 equivalent call inferred from this helper
					local flag = true
					task.spawn(function()
						while flag do
							object:ping(
								TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
								{ FillTransparency = 0.75, OutlineTransparency = 0.4 }
							)
							task.wait(0.8)
						end
					end)
					return function()
						flag = false
						object:destroy()
					end
				end

				local v = VFXUtil_Version2:highlight(false)
				v:setParent(gameAssets.cake)
				v:setColor(Color3.fromRGB(255, 255, 255))
				v.highlight.FillTransparency = 1
				v.highlight.OutlineTransparency = 1
				local v2 = ping(v) -- inferred equivalent call
				local clickDetector = createClickDetector(gameAssets.cake)
				TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Connect(function()
					v2()
					clickDetector:Destroy()
					TweenService:Create(
						gameAssets.cake.Glitter,
						TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ Transparency = 0 }
					):Play()
					playSFX(Assets.TenBillionEvent.SFX.AddSparkles)
					TenBillionCakeMinigame:Advance(6, 7)
				end), "Disconnect")
				TweenCamera(
					TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.cake.cake0
				):Play()
			end
		},
		{
			title = "this is step 7",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets
				local v = #gameAssets.cake.Flowers:GetChildren() - 1
				local spamButton = gameAssets.cakeMakingUI.SpamButton
				local size = spamButton.Size
				local tweenCamera = TweenCamera(
					TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.cake.cake9
				)
				tweenCamera:Play()
				TenBillionCakeMinigame.cache:Add(tweenCamera.Completed:Once(function()
					spamButton.Visible = true
					local count = 0

					local function updateProgressBar(p)
						local lerped = spamButton.Progress:GetAttribute("startSize"):Lerp(
							spamButton.Progress:GetAttribute("goalSize"),
							(math.clamp(1 / v * count, 0, 1))
						)

						if not p then
							spamButton.Progress.Size = lerped
							return
						end

						TweenService:Create(
							spamButton.Progress,
							TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
							{ Size = lerped }
						):Play()
						task.delay(0.4, function()
							if v <= count then
								spamButton.Visible = false
							end
						end)
						local tweenInfo = TweenInfo.new(0.075, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
						TweenService:Create(spamButton, tweenInfo, {
							Size = UDim2.new(size.X.Scale * 1.15, 0, size.Y.Scale * 1.15, 0)
						}):Play()
						local _fieldOfView = CurrentCamera.FieldOfView

						if not Players.LocalPlayer:GetAttribute("ReduceMotion") then
							TweenService:Create(CurrentCamera, tweenInfo, { FieldOfView = 53 }):Play()
						end

						task.delay(0.075, function()
							TweenService:Create(spamButton, tweenInfo, {
								Size = UDim2.new(size.X.Scale, 0, size.Y.Scale, 0)
							}):Play()

							if not Players.LocalPlayer:GetAttribute("ReduceMotion") then
								TweenService:Create(CurrentCamera, tweenInfo, { FieldOfView = 55 }):Play()
							end
						end)
					end

					local spamBarAction, v2 = getSpamBarAction(function()
						count += 1
						local child = gameAssets.cake.Flowers:FindFirstChild(count)
						child.Transparency = 0
						local size2 = child.Size
						child.Size = createVector(0, 0, 0)
						TweenService:Create(
							child,
							TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
							{ Size = size2 }
						):Play()
						playSFX(Assets.TenBillionEvent.SFX.AddFlower)
						updateProgressBar(true)
					end)
					local text

					if spamBarAction == "mobile" then
						text = "TOUCH SCREEN"
					elseif spamBarAction == "computer" then
						text = "SPACE"
					elseif spamBarAction == "console" then
						text = "SPAM A"
					else
						text = "PRESS"
					end

					spamButton.ProgressText.Text = text
					spamButton.ProgressText.ProgressTextShadow.Text = text
					updateProgressBar()
					local count2 = 0
					task.spawn(function()
						while true do
							if count2 == 20 then
								spamButton.ProgressText.Text = "[" .. text .. "]"
								spamButton.ProgressText.ProgressTextShadow.Text = "[" .. text .. "]"
								spamButton.ProgressText.Size = UDim2.new(0.91, 0, 0.575, 0)
							elseif count2 == 40 then
								spamButton.ProgressText.Text = text
								spamButton.ProgressText.ProgressTextShadow.Text = text
								spamButton.ProgressText.Size = UDim2.new(0.908, 0, 0.5, 0)
								count2 = 0
							end

							if v <= count then
								break
							end

							count2 += 1
							task.wait(0.01)
						end

						v2()
						TenBillionCakeMinigame:Advance(7, 8)
					end)
				end), "Disconnect")
			end
		},
		{
			title = "this is step 8",
			init = function()
				local gameAssets = TenBillionCakeMinigame.gameAssets

				local function ping(object) -- 1 equivalent call inferred from this helper
					local flag = true
					task.spawn(function()
						while flag do
							object:ping(
								TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
								{ FillTransparency = 0.5, OutlineTransparency = 0.2 }
							)
							task.wait(0.8)
						end
					end)
					return function()
						flag = false
						object:destroy()
					end
				end

				local function victoryPing()
					if gameAssets.cake:FindFirstChild("Highlight") then
						gameAssets.cake:FindFirstChild("Highlight"):Destroy()
					end

					local v = VFXUtil_Version2:highlight(false)
					v:setParent(gameAssets.cake)
					v:setColor(Color3.fromRGB(255, 255, 255))
					v.highlight.FillTransparency = 1
					v.highlight.OutlineTransparency = 1
					v:ping(TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						FillTransparency = 0.1,
						OutlineTransparency = 0.7
					})
					task.delay(0.2, function()
						v:ping(TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
							FillTransparency = 1,
							OutlineTransparency = 1
						})
						v:destroy(0.1)
					end)
				end

				local v = VFXUtil_Version2:highlight(false)
				v:setParent(gameAssets.cake)
				v:setColor(Color3.fromRGB(255, 255, 255))
				v.highlight.FillTransparency = 1
				v.highlight.OutlineTransparency = 1
				local v2 = ping(v) -- inferred equivalent call
				local clickDetector = createClickDetector(gameAssets.cake)
				TenBillionCakeMinigame.cache:Add(clickDetector.MouseClick:Connect(function()
					v2()
					clickDetector:Destroy()
					local c0 = gameAssets.cake.Base.Graphic.C0
					gameAssets.cake.Base.Graphic.C0 *= CFrame.new(0, 0.2, 0)
					gameAssets.cake.Graphic.Decal.Transparency = 0
					TweenService:Create(
						gameAssets.cake.Base.Graphic,
						TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ C0 = c0 }
					):Play()
					playSFX(Assets.TenBillionEvent.SFX.AddSticker)
					task.delay(1, function()
						local particle = createParticle( -- inferred equivalent call
							Assets.TenBillionEvent.VFX.Cake,
							gameAssets.cake,
							gameAssets.cake:GetPivot()
						)
						VFXUtil_Version2:emitExisting(particle)
						VFXUtil_Version2:addDebris(particle, 3)
						victoryPing()
						TenBillionCakeMinigame:Advance(8, 9, true, "decorating")
					end)
				end), "Disconnect")
				TweenCamera(
					TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					TenBillionCakeMinigame.table.CameraLocations.cake.cake7
				):Play()
			end
		}
	}
}

function TenBillionCakeMinigame:Advance(p, p2, ...)
	TenBillionCakeMinigame.cache:Cleanup()

	if
		#TenBillionCakeMinigame.steps[TenBillionCakeMinigame.gameType] <= p
		and not TenBillionCakeMinigame.steps[TenBillionCakeMinigame.gameType][p2]
	then
		TenBillionCakeMinigame:EndGame(...)
	else
		TenBillionCakeMinigame.steps[TenBillionCakeMinigame.gameType][p2].init(...)
	end
end

function TenBillionCakeMinigame:EndGame(flag: boolean, p: string)
	if TenBillionCakeMinigame.cache then
		TenBillionCakeMinigame.cache:Destroy()
		TenBillionCakeMinigame.cache = nil
	end

	TenBillionCakeMinigame.inGame = nil
	TenBillionCakeMinigame.gameType = nil
	remoteEvent:FireServer(flag, p)
	TenBillionCakeMinigame.togglePrompt(not flag)
	toggleMovement(true)
	TenBillionCakeMinigame:toggleUI(false)

	if p == "baking" then
		TenBillionCakeMinigame:DemoOven(true)
	end

	CurrentCamera.CameraType = Enum.CameraType.Custom
	CurrentCamera.FieldOfView = 70
	print("end game")
end

function TenBillionCakeMinigame:GetAssets(p)
	local v = {}
	local v2 = false
	v.animations = {}
	TenBillionCakeMinigame.loadingScreen.load()
	task.spawn(function()
		if p == "baking" then
			v.animations.butter = {}
			v.animations.knife = {}
			v.animations.bowl = {}
			v.animations.sugar = {}
			v.animations.scoop = {}
			v.animations.whisk = {}
			v.animations.egg = {}
			v.animations.milk = {}
			v.animations.batter = {}
			v.animations.flour = {}
			v.animations.bakingtray = {}
			v.animations.oven = {}
			v.butter = Assets.TenBillionEvent.ButterTray:Clone()
			v.butter.Parent = TenBillionCakeMinigame.table.Objects
			v.butter:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.ButterPosition1.CFrame)
			enableModel(v.butter, false)
			loadModelAnimations(
				v.butter.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Butter,
				v.animations.butter
			)
			v.knife = Assets.TenBillionEvent.Knife:Clone()
			v.knife.Parent = TenBillionCakeMinigame.table.Objects
			v.knife:PivotTo(v.butter.Butter.ButterRootLocations["1"].CFrame)
			enableModel(v.knife, false)
			loadModelAnimations(
				v.knife.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Knife,
				v.animations.knife
			)
			v.bowl = Assets.TenBillionEvent.MixingBowl:Clone()
			v.bowl.Parent = TenBillionCakeMinigame.table.Objects
			v.bowl:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.BowlPosition1.CFrame)
			enableModel(v.bowl, false)
			loadModelAnimations(
				v.bowl.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Bowl,
				v.animations.bowl
			)
			v.batter = v.bowl.Items.Batter
			loadModelAnimations(
				v.batter.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Batter,
				v.animations.batter
			)
			v.batter:SetAttribute("embedded", true)
			v.sugar = Assets.TenBillionEvent.SugarBowl:Clone()
			v.sugar.Parent = TenBillionCakeMinigame.table.Objects
			v.sugar:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.SugarPosition1.CFrame)
			enableModel(v.sugar, false)
			loadModelAnimations(
				v.sugar.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Sugar,
				v.animations.sugar
			)
			v.scoop = Assets.TenBillionEvent.Scoop:Clone()
			v.scoop.Parent = TenBillionCakeMinigame.table.Objects
			v.scoop:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.ScooperPosition1.CFrame)
			enableModel(v.scoop, false)
			loadModelAnimations(
				v.scoop.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Scooper,
				v.animations.scoop
			)
			v.whisk = Assets.TenBillionEvent.Whisk:Clone()
			v.whisk.Parent = TenBillionCakeMinigame.table.Objects
			v.whisk:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.BowlPosition2.CFrame)
			enableModel(v.whisk, false)
			loadModelAnimations(
				v.whisk.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Whisk,
				v.animations.whisk
			)
			v.egg = Assets.TenBillionEvent.Egg:Clone()
			v.egg.Parent = TenBillionCakeMinigame.table.Objects
			v.egg:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.EggPosition1.CFrame)
			enableModel(v.egg, false)
			loadModelAnimations(
				v.egg.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Egg,
				v.animations.egg
			)
			v.milk = Assets.TenBillionEvent.Milk:Clone()
			v.milk.Parent = TenBillionCakeMinigame.table.Objects
			v.egg:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.MilkPosition1.CFrame)
			enableModel(v.milk, false)
			loadModelAnimations(
				v.milk.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Milk,
				v.animations.milk
			)
			v.flour = Assets.TenBillionEvent.FlourSack:Clone()
			v.flour.Parent = TenBillionCakeMinigame.table.Objects
			v.flour:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.SugarPosition1.CFrame)
			enableModel(v.flour, false)
			loadModelAnimations(
				v.flour.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Sugar,
				v.animations.flour
			)
			v.bakingtray = Assets.TenBillionEvent.BakingTray:Clone()
			v.bakingtray.Parent = TenBillionCakeMinigame.table.Objects
			v.bakingtray:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.TrayPosition1.CFrame)
			enableModel(v.bakingtray, false)
			loadModelAnimations(
				v.bakingtray.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.BakingTray,
				v.animations.bakingtray
			)
			v.oven = Assets.TenBillionEvent.Oven:Clone()
			v.oven.Parent = TenBillionCakeMinigame.table.Objects
			v.oven:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.OvenPosition1.CFrame)
			enableModel(v.oven, false)
			loadModelAnimations(
				v.oven.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Oven,
				v.animations.oven
			)
		elseif p == "decorating" then
			v.animations.caketray = {}
			v.animations.cake = {}
			v.animations.piping = {}
			v.animations.oven = {}
			v.caketray = Assets.TenBillionEvent.BakingTray_Decorating:Clone()
			v.caketray.Parent = TenBillionCakeMinigame.table.Objects
			v.caketray:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.TrayPosition1.CFrame)
			enableModel(v.caketray, false)
			loadModelAnimations(
				v.caketray.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.BakingTray_Decorating,
				v.animations.caketray
			)
			v.cake = Assets.TenBillionEvent.Cake:Clone()
			v.cake.Parent = TenBillionCakeMinigame.table.Objects
			v.cake:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.CakePosition2.CFrame)
			enableModel(v.cake, false)
			loadModelAnimations(
				v.cake.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Cake,
				v.animations.cake
			)
			v.piping = Assets.TenBillionEvent.PipingBag:Clone()
			v.piping.Parent = TenBillionCakeMinigame.table.Objects
			v.piping:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.Piping1.CFrame)
			enableModel(v.piping, false)
			loadModelAnimations(
				v.piping.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Piping,
				v.animations.piping
			)
			v.oven = Assets.TenBillionEvent.Oven_Decorating:Clone()
			v.oven.Parent = TenBillionCakeMinigame.table.Objects
			v.oven:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.OvenPosition1.CFrame)
			enableModel(v.oven, false)
			loadModelAnimations(
				v.oven.AnimationController.Animator,
				Assets.TenBillionEvent.Animations.Oven_Decorating,
				v.animations.oven
			)
		end

		v2 = true
	end)
	local lastTime = tick()
	local v3

	repeat
		v3 = tick() - lastTime >= 60
		task.wait(0.01)
	until v2 or v3

	TenBillionCakeMinigame.loadingScreen.clear()
	v.cakeMakingUI = PlayerGui:FindFirstChild("CakeMakingUI") or Assets.TenBillionEvent.CakeMakingUI:Clone()
	v.cakeMakingUI.Parent = PlayerGui
	v.cakeMakingUI.Enabled = true

	function v.removeItem(p2)
		if typeof(v[p2]) ~= "Instance" then
			return
		end

		v[p2]:Destroy()
		v[p2] = nil
		v.animations[p2] = nil
	end

	if v3 then
		warn("loading assets called off")

		for _, v4 in pairs(v) do
			v.removeItem(v4)
		end

		return false
	else
		for _, v4 in pairs(v) do
			if typeof(v4) ~= "Instance" then
				continue
			end

			for _, part in v4:GetChildren() do
				if part:IsA("BasePart") then
					part:SetAttribute("ignoreTransparencyForCanQuery", true)
				end
			end
		end

		return v
	end
end

function TenBillionCakeMinigame:DemoOven(p)
	if p then
		if TenBillionCakeMinigame.oven or TenBillionCakeMinigame.inGame then
			return
		end

		TenBillionCakeMinigame.oven = Assets.TenBillionEvent.BakingOvenModel:Clone()
		TenBillionCakeMinigame.oven.Parent = TenBillionCakeMinigame.table
		TenBillionCakeMinigame.oven:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.OvenPosition1.CFrame)
	elseif TenBillionCakeMinigame.oven then
		TenBillionCakeMinigame.oven:Destroy()
		TenBillionCakeMinigame.oven = nil
	end
end

function TenBillionCakeMinigame:DemoCake()
	TenBillionCakeMinigame.cake = Assets.TenBillionEvent.CompletedCake:Clone()
	TenBillionCakeMinigame.cake.Parent = TenBillionCakeMinigame.table
	TenBillionCakeMinigame.cake:PivotTo(TenBillionCakeMinigame.table.ObjectLocations.CakePosition2.CFrame)
end

TenBillionCakeMinigame.hiddenUI = {}
TenBillionCakeMinigame.toggledHiddenUI = false
TenBillionCakeMinigame.uiToIgnore = { "CakeIngredientList", "CakeMakingUI", "CakeMinigameTransition" }

function TenBillionCakeMinigame:toggleUI(flag: boolean)
	if TenBillionCakeMinigame.toggledHiddenUI or not flag then
		if TenBillionCakeMinigame.toggledHiddenUI and not flag then
			for _, screenGui in TenBillionCakeMinigame.hiddenUI do
				if screenGui:IsA("ScreenGui") and screenGui.Parent then
					screenGui.Enabled = true
				end
			end

			table.clear(TenBillionCakeMinigame.hiddenUI)
		end
	else
		for _, screenGui in PlayerGui:GetChildren() do
			if
				not screenGui:IsA("ScreenGui")
				or not screenGui.Parent
				or not screenGui.Enabled
				or table.find(TenBillionCakeMinigame.uiToIgnore, screenGui.Name)
			then
				continue
			end

			screenGui.Enabled = false
			table.insert(TenBillionCakeMinigame.hiddenUI, screenGui)
		end

		TenBillionCakeMinigame.toggledHiddenUI = true
	end
end

function TenBillionCakeMinigame:StartGame(gameType)
	if not TenBillionCakeMinigame.cache then
		TenBillionCakeMinigame.cache = Janitor.new()
	end

	TenBillionCakeMinigame.inGame = true
	TenBillionCakeMinigame.togglePrompt(false)
	toggleMovement(false)
	TenBillionCakeMinigame:toggleUI(true)
	local assets = TenBillionCakeMinigame:GetAssets(gameType)

	if not assets then
		TenBillionCakeMinigame:EndGame(false)
		return
	end

	TenBillionCakeMinigame.gameAssets = assets
	TenBillionCakeMinigame.gameType = gameType
	TenBillionCakeMinigame:Advance(0, 1, gameType)
end

function TenBillionCakeMinigame:registerIngredient(instance, flag: boolean)
	local folder = Instance.new("Folder")
	folder.Parent = workspace
	folder.Name = "debris"

	if not (instance and instance.Parent) then
		return
	end

	local vfx = Assets.TenBillionEvent.VFX
	local v = VFXUtil_Version2:highlight(false)
	v:setParent(instance)
	v:ping(TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		FillTransparency = 0
	})
	v:destroy(0.6)

	if not flag then
		for i = 1, 5 do
			local clone = vfx.Trail:Clone()
			clone.WorldCFrame = instance:GetPivot() * CFrame.new(
				random:NextNumber(-1, 1),
				random:NextNumber(-4, -2),
				random:NextNumber(-1, 1)
			) * CFrame.Angles(0, random:NextNumber(-360, 360), 0)
			clone.Parent = folder
			local tween = TweenService:Create(
				clone,
				TweenInfo.new(random:NextNumber(0.4, 0.7), Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{
					Position = (clone.CFrame * CFrame.new(0, random:NextNumber(5.5, 6.5) + i / 10, 0)).Position,
					Orientation = Vector3.new(0, random:NextNumber(-325, 325) * 1.2, 0)
				}
			)
			VFXUtil_Version2:openTrail(
				clone.offset,
				TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			)
			VFXUtil_Version2:enableExisting(clone.offset, true, true)
			task.delay(0.05, function()
				VFXUtil_Version2:closeTrail(
					clone.offset,
					TweenInfo.new(tween.TweenInfo.Time - 0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
				)
			end)
			task.delay(tween.TweenInfo.Time - 0.1, function()
				VFXUtil_Version2:enableExisting(clone.offset, false, false)
			end)
			tween:Play()
			VFXUtil_Version2:cleanTween(tween):bindTo(function()
				VFXUtil_Version2:addDebris(clone, clone.offset.Trail.Lifetime * 2)
			end)
		end
	end

	local clone = vfx.correctSpot:Clone()
	clone.Parent = folder
	clone.WorldCFrame = instance:GetPivot()
	VFXUtil_Version2:emitExisting(clone)
	VFXUtil_Version2:tweenItem(
		"NumberValue",
		instance:GetScale(),
		0.001,
		TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		function(p)
			instance:ScaleTo(p)
		end
	)
	task.delay(0.7, function()
		instance:Destroy()
	end)
	VFXUtil_Version2:addDebris(folder, 4)
end

function TenBillionCakeMinigame:CollectIngredients(list, callback)
	if TenBillionCakeMinigame.ingredientsInit then
		return
	end

	TenBillionCakeMinigame.mapIngredients = Assets.TenBillionEvent.IngredientsInMap:Clone()
	TenBillionCakeMinigame.mapIngredients.Parent = workspace

	for _, ingredientType in TenBillionCakeMinigame.configs.ingredientTypes do
		if table.find(list, ingredientType) then
			TenBillionCakeMinigame.mapIngredients[ingredientType]:Destroy()
		end
	end

	for _, child in TenBillionCakeMinigame.mapIngredients:GetChildren() do
		local proximityPrompt = Instance.new("ProximityPrompt")
		proximityPrompt.Style = Enum.ProximityPromptStyle.Custom
		proximityPrompt:SetAttribute("Theme", "Default")
		proximityPrompt.ActionText = "Take " .. child.Name
		proximityPrompt.RequiresLineOfSight = false
		proximityPrompt.Parent = child:WaitForChild("Root")
		local v = child
		proximityPrompt.Triggered:Connect(function()
			if remoteFunction3:InvokeServer(v.Name) then
				callback(v.Name)
				proximityPrompt.Enabled = false
				TenBillionCakeMinigame:registerIngredient(v)
			end
		end)
	end

	TenBillionCakeMinigame.ingredientsInit = true
end

function TenBillionCakeMinigame:CreateLoadingScreen()
	TenBillionCakeMinigame.loadingScreen = {}
	TenBillionCakeMinigame.loadingScreen.ui = Assets.TenBillionEvent.CakeMinigameTransition:Clone()
	TenBillionCakeMinigame.loadingScreen.ui.Parent = PlayerGui
	TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	ReplicatedStorage:WaitForChild("InterfaceEvents"):WaitForChild("Fade")
	local ui = TenBillionCakeMinigame.loadingScreen.ui
	local background = ui:WaitForChild("Background")
	local fadeIn = background:WaitForChild("FadeIn")
	local fadeOut = background:WaitForChild("FadeOut")
	local logo = ui:WaitForChild("Logo")
	local shine = logo:WaitForChild("Shine")
	Legacy:WaitForChild("RegTransitionSparkle")
	local sparkle = ui:WaitForChild("Sparkle")
	local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
	local tweenInfo2 = TweenInfo.new(1.25, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
	local tweenInfo3 = TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
	local tweenInfo4 = TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false)
	local tween = TweenService:Create(
		background,
		TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false),
		{ ImageRectOffset = Vector2.new(215, 0) }
	)
	ui:SetAttribute("open", false)
	local maid = Janitor.new()

	function TenBillionCakeMinigame.loadingScreen.load()
		maid:Cleanup()

		if ui:GetAttribute("open") then
			ui:SetAttribute("open", false)
		end

		ui:SetAttribute("open", true)
		local v = nil
		local flag = false
		maid:Add(function()
			flag = true

			if v and v.PlaybackState == Enum.PlaybackState.Playing then
				v:Cancel()
			end
		end)
		fadeOut.Enabled = false
		fadeIn.Enabled = true
		fadeIn.Offset = Vector2.new(-2, 0)
		background.ImageRectOffset = Vector2.new(0, 0)
		shine.UIGradient.Offset = Vector2.new(-1, 0)
		logo.Size = UDim2.fromScale(0, 0)
		background.ImageRectOffset = Vector2.new(0, 0)
		tween:Play()
		v = TweenService:Create(fadeIn, tweenInfo, { Offset = Vector2.new(2, 0) })

		local function openLogo()
			if flag then
				return
			end

			v:Destroy()
			v = nil
			Spring.target(logo, 0.4, 1.5, {
				Size = UDim2.fromScale(0.7, 0.7),
				ImageTransparency = 0
			})
			task.wait(0.5)

			if flag then
				return
			end

			Spring.target(shine.UIGradient, 0.5, 0.35, { Offset = Vector2.new(1, 0) })
			sparkleEffect(logo, 0.15, 0.0625, 40)
			sparkleEnabled = true
			sparkleEffect(logo, 0.15, 0.0625, 0)
		end

		maid:Add(v.Completed:Connect(openLogo), "Disconnect")
		v:Play()
	end

	function TenBillionCakeMinigame.loadingScreen.clear()
		maid:Cleanup()

		if not ui:GetAttribute("open") then
			ui:SetAttribute("open", true)
		end

		ui:SetAttribute("open", false)
		local v = nil
		local flag = false
		maid:Add(function()
			flag = true

			if v and v.PlaybackState == Enum.PlaybackState.Playing then
				v:Cancel()
			end
		end)
		sparkleEnabled = false
		fadeIn.Enabled = false
		fadeOut.Enabled = true
		fadeOut.Offset = Vector2.new(-2, 0)
		Spring.target(logo, 1, 1, { Size = UDim2.fromScale(0, 0), ImageTransparency = 1 })
		task.delay(0.25, function()
			if flag then
				return
			end

			local clone = sparkle:Clone()
			clone.Parent = ui
			local tween2 = TweenService:Create(clone, tweenInfo2, {
				Size = UDim2.fromScale(0.4, 0.4)
			})
			local tween3 = TweenService:Create(clone, tweenInfo3, { ImageTransparency = 1 })
			local tween4 = TweenService:Create(clone, tweenInfo4, { Rotation = 180 })
			tween2.Completed:Connect(function()
				tween2:Destroy()
				tween2 = nil
			end)
			tween3.Completed:Connect(function()
				tween4:Cancel()
				tween4:Destroy()
				tween4 = nil
				tween3:Destroy()
				tween3 = nil
				tween:Cancel()
				clone:Destroy()
			end)
			tween4:Play()
			tween2:Play()
			tween3:Play()
		end)
		v = TweenService:Create(fadeOut, tweenInfo, { Offset = Vector2.new(2, 0) })
		maid:Add(v.Completed:Connect(function()
			v:Destroy()
			v = nil
		end), "Disconnect")
		v:Play()
	end
end

function TenBillionCakeMinigame.Init(_)
	local v = DataController:WaitForMyReplica()

	if not v then
		print("returned")
		return
	end

	TenBillionCakeMinigame.table = ReplicatedStorage.Assets.TenBillionEvent.Table:Clone()
	TenBillionCakeMinigame.table.Parent = workspace

	if v.Data.CakeMinigame.stage == "complete" then
		TenBillionCakeMinigame:DemoCake()
		return
	end

	TenBillionCakeMinigame:CreateLoadingScreen()
	TenBillionCakeMinigame.ingList = ReplicatedStorage.Assets.TenBillionEvent.CakeIngredientList:Clone()
	TenBillionCakeMinigame.ingList.Parent = PlayerGui
	TenBillionCakeMinigame.ingList.Note.Exit.MouseButton1Click:Connect(function()
		TenBillionCakeMinigame.ingList.Note.Visible = false
	end)
	local ingredients = v.Data.CakeMinigame.ingredients
	local childNames = {}

	local function claimIngredient(childName, p)
		table.insert(childNames, childName)
		local child = TenBillionCakeMinigame.ingList.Note:FindFirstChild(childName)

		if child then
			child.Completed.Visible = true

			if not p then
				NotificationController:Notify("Collected " .. childName .. "!", 1.1, "Success")
			end

			if #childNames >= #TenBillionCakeMinigame.configs.ingredientTypes and not p then
				task.delay(1, function()
					NotificationController:Notify(
						"Collected all ingredients! Head back to the Cake Station!",
						3.5,
						"Success"
					)
				end)
			end
		end
	end

	local function toggleNoteSide(side, p)
		if p then
			if side == "middle" then
				TweenService:Create(
					TenBillionCakeMinigame.ingList.Note,
					TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ Position = UDim2.new(0.5, 0, 0.5, 0) }
				):Play()
				TweenService:Create(
					TenBillionCakeMinigame.ingList.Note.UIScale,
					TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ Scale = 1 }
				):Play()
			elseif side == "left" then
				TweenService:Create(
					TenBillionCakeMinigame.ingList.Note,
					TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{
						Position = TenBillionCakeMinigame.ingList.Note:GetAttribute("SidePosition")
					}
				):Play()
				TweenService:Create(
					TenBillionCakeMinigame.ingList.Note.UIScale,
					TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{
						Scale = TenBillionCakeMinigame.ingList.Note:GetAttribute("SideSize")
					}
				):Play()
			end
		elseif side == "middle" then
			TenBillionCakeMinigame.ingList.Note.Position = UDim2.new(0.5, 0, 0.5, 0)
			TenBillionCakeMinigame.ingList.Note.UIScale.Scale = 1
		elseif side == "left" then
			TenBillionCakeMinigame.ingList.Note.Position = TenBillionCakeMinigame.ingList.Note:GetAttribute("SidePosition")
			TenBillionCakeMinigame.ingList.Note.UIScale.Scale = TenBillionCakeMinigame.ingList.Note:GetAttribute("SideSize")
		end

		TenBillionCakeMinigame.ingList:SetAttribute("side", side)
	end

	for _, childName in ingredients do
		table.insert(childNames, childName)
		local child = TenBillionCakeMinigame.ingList.Note:FindFirstChild(childName)

		if not child then
			continue
		end

		child.Completed.Visible = true

		if #childNames >= #TenBillionCakeMinigame.configs.ingredientTypes then
		end
	end

	local startGame = TenBillionCakeMinigame.table:WaitForChild("Table"):WaitForChild("Toggle"):WaitForChild("StartGame")
	startGame.Triggered:Connect(function(_)
		local v2, v3 = remoteFunction:InvokeServer()

		if v2 then
			TenBillionCakeMinigame.ingList.Note.Visible = false
			TenBillionCakeMinigame:StartGame(v3)
		elseif not v2 and v3 == "noingredients" then
			TenBillionCakeMinigame.ingList.Note.Visible = true
			TenBillionCakeMinigame.ingList.Note.Position = UDim2.new(0.5, 0, 0.5, 0)
			TenBillionCakeMinigame.ingList.Note.UIScale.Scale = 1
			TenBillionCakeMinigame.ingList:SetAttribute("side", "middle")

			if not TenBillionCakeMinigame.ingredientsInit then
				TenBillionCakeMinigame:CollectIngredients(ingredients, claimIngredient)
			end

			if not TenBillionCakeMinigame.ingList:GetAttribute("repeated") then
				local blurEffect = Instance.new("BlurEffect")
				blurEffect.Size = 0
				blurEffect.Parent = game:GetService("Lighting")
				TweenService:Create(blurEffect, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					Size = 15
				}):Play()
				task.delay(1, function()
					TweenService:Create(
						blurEffect,
						TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{ Size = 0 }
					):Play()
					VFXUtil_Version2:addDebris(blurEffect, 0.5)
					toggleNoteSide("left", true)
					TenBillionCakeMinigame.ingList.Note.MouseButton1Click:Connect(function()
						toggleNoteSide(
							TenBillionCakeMinigame.ingList:GetAttribute("side") == "left" and "middle" or "left",
							true
						)
					end)
				end)
				TenBillionCakeMinigame.ingList:SetAttribute("repeated", true)
			end
		end
	end)

	function TenBillionCakeMinigame.togglePrompt(enabled)
		startGame.Enabled = enabled
	end

	local function raiseCake(bakingTray) -- 2 equivalent calls inferred from this helper
		bakingTray.Batter.Transparency = 1
		bakingTray.Cake.Transparency = 0
		NotificationController:Notify("Your cake is ready to be decorated!", 3.5, "Success")
	end

	local timerTextLabel = TenBillionCakeMinigame.table:WaitForChild("Table"):WaitForChild("Countdown"):WaitForChild("Timer"):WaitForChild("TimerTextLabel")
	remoteEvent2.OnClientEvent:Connect(function(enabled, p)
		timerTextLabel.Parent.Enabled = enabled

		if not enabled then
			TenBillionCakeMinigame.togglePrompt(true)

			if TenBillionCakeMinigame.oven then
				raiseCake(TenBillionCakeMinigame.oven.BakingTray) -- inferred equivalent call
			end
		end

		if p then
			timerTextLabel.Text = formatTime(p) -- inferred equivalent call
			local textLabel = timerTextLabel.TextLabel
			textLabel.Text = formatTime(p) -- inferred equivalent call
		end
	end)

	if v.Data.CakeMinigame.stage == "decorating" then
		TenBillionCakeMinigame:DemoOven(true)

		if remoteFunction2:InvokeServer() then
			TenBillionCakeMinigame.togglePrompt(true)

			if TenBillionCakeMinigame.oven then
				raiseCake(TenBillionCakeMinigame.oven.BakingTray) -- inferred equivalent call
			end
		end
	elseif v.Data.CakeMinigame.stage == "incomplete" then
		TenBillionCakeMinigame.togglePrompt(true)

		if #v.Data.CakeMinigame.ingredients >= 1 then
			TenBillionCakeMinigame:CollectIngredients(v.Data.CakeMinigame.ingredients, claimIngredient)
			print("has to collect more ingredients")
		else
			print("collected none, not started")
		end
	end
end

return TenBillionCakeMinigame