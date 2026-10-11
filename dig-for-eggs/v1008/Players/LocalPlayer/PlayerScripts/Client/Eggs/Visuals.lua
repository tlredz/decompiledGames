local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local EggModel = require(ReplicatedStorage.Shared.EggModel)
local EggConfig = require(ReplicatedStorage.Shared.EggConfig)
local EggCatalog = require(ReplicatedStorage.Shared.EggCatalog)
local NightCycleRules = require(ReplicatedStorage.Shared.NightCycleRules)
local MoonTotemConfig = require(ReplicatedStorage.Shared.MoonTotemConfig)
local MoonGlow = require(script.Parent.MoonGlow)
local FormatDuration = require(ReplicatedStorage.Shared.FormatDuration)
local PickupEffects = require(script.Parent.Parent.Dirt.PickupEffects)
local HatchReveal = require(script.Parent.HatchReveal)
local FitFindToCell = require(ReplicatedStorage.Shared.FitFindToCell)
local Glow = require(script.Parent.Glow)
local HatchAudio = require(script.Parent.HatchAudio)
local InstantHatch = require(script.Parent.InstantHatch)
local Ready = require(script.Parent.Ready)
local PlantedPose = require(script.Parent.PlantedPose)
local HeldTools = require(script.Parent.Parent.DiscoveryVFX.HeldTools)
local EggProfiles = require(script.Parent.Parent.DiscoveryVFX.EggProfiles)
local PickupBudget = require(script.Parent.Parent.DiscoveryVFX.PickupBudget)
local EggText = require(script.Parent.Parent.UI.EggText)

local function timer(parent)
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "HatchCountdown"
	billboardGui.Size = UDim2.fromScale(3, 0.8)
	billboardGui.StudsOffsetWorldSpace = Vector3.new(0, EggConfig.Height / 2 + 0.65, 0)
	billboardGui.MaxDistance = 60
	billboardGui.Adornee = parent.PrimaryPart
	billboardGui.Parent = parent
	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.BackgroundTransparency = 1
	textLabel.Parent = billboardGui
	EggText.apply(textLabel)
	return billboardGui, textLabel
end

local function pickup(player, pivot, p, p2)
	local kind = EggCatalog.Types[p]

	if not kind then
		return
	end

	local function notify() -- 3 equivalent calls inferred from this helper
		if player == Players.LocalPlayer then
			PickupEffects.collectEgg(kind.Name, kind.Rarity)
		end
	end

	local v = PickupBudget.acquire(player == Players.LocalPlayer)

	if v then
		local v2 = EggModel.create(p)

		if p2 then
			FitFindToCell(v2, pivot, p2)
			pivot = v2:GetPivot()
		else
			v2:PivotTo(pivot)
		end

		local scale = v2:GetScale()
		v2.Parent = workspace
		Glow.burst(pivot, p, not p2 and 1.5 or p2 * 0.38)
		local v3 = Glow.attach(v2, p, { Reveal = false })
		v3.show(true)
		local total = 0
		local renderSteppedConnection = nil
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			if v2.Parent then
				total += dt
				local v4 = math.min(total / 0.48, 1)
				local character = player.Character
				local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
				local v5

				if humanoidRootPart then
					v5 = humanoidRootPart.Position
				else
					v5 = pivot.Position
				end

				local v6 = pivot.Position:Lerp(v5, v4 * v4) + createVector(0, 1, 0) * math.sin(v4 * 3.141592653589793)
				v2:ScaleTo(scale * math.max(0.05, math.sin(v4 * 3.141592653589793) * 0.18 + 1 - v4))
				v2:PivotTo(CFrame.new(v6) * pivot.Rotation * CFrame.Angles(0, v4 * 3, 0))

				if v4 >= 1 then
					renderSteppedConnection:Disconnect()
					v3.destroy()
					v2:Destroy()
					v()
					notify() -- inferred equivalent call
				end
			else
				renderSteppedConnection:Disconnect()
				v3.destroy()
				v()
				notify() -- inferred equivalent call
			end
		end)
	else
		notify() -- inferred equivalent call
	end
end

return {
	start = function(instance, object, p)
		HeldTools.start("EggTool", "EggType", EggProfiles, EggCatalog.Types)
		local v = {}
		local scheduler = Ready.scheduler()

		local function add(model)
			if not model:IsA("Model") or v[model] then
				return
			end

			local handle = model:WaitForChild("Handle", 5)

			if not handle or model.Parent ~= instance then
				return
			end

			local hatchAt = model:GetAttribute("HatchAt")

			if not hatchAt then
				return
			end

			local function hide(part) -- 1 equivalent call inferred from this helper
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = 1
				end
			end

			local descendantAddedConnection = model.DescendantAdded:Connect(hide)

			for _, descendant in model:GetDescendants() do
				hide(descendant) -- inferred equivalent call
			end

			local eggType = model:GetAttribute("EggType")
			local kind = EggCatalog.Types[eggType]
			local shell = EggModel.create(eggType)
			local bottomOffset = shell:GetAttribute("BottomOffset")
			local topOffset = shell:GetAttribute("TopOffset")
			local groundFrame = model:GetAttribute("GroundFrame") or model:GetPivot() * CFrame.new(0, -bottomOffset, 0)
			shell:PivotTo(groundFrame * CFrame.new(0, bottomOffset, 0))
			shell.Parent = workspace
			local gui, text = timer(shell)
			v[model] = {
				frame = groundFrame,
				shell = shell,
				gui = gui,
				text = text,
				readyGui = Ready.attach(shell),
				hatchAt = hatchAt,
				connection = descendantAddedConnection,
				duration = model:GetAttribute("HatchSeconds") or EggConfig.HatchSeconds,
				handle = handle,
				instant = InstantHatch.attach(model, handle, p),
				baseScale = shell:GetScale(),
				bottom = bottomOffset,
				top = topOffset,
				radius = shell:GetAttribute("FootprintRadius"),
				glow = Glow.attach(shell, eggType),
				moonGlow = MoonGlow.attach(shell),
				nightEligible = kind ~= nil and not kind.FixedGrowth
			}
		end

		instance.ChildAdded:Connect(function(child)
			task.spawn(add, child)
		end)

		for _, child in instance:GetChildren() do
			task.spawn(add, child)
		end

		RunService.RenderStepped:Connect(function()
			local serverTimeNow = workspace:GetServerTimeNow()
			local night = NightCycleRules.isNight(
				serverTimeNow,
				ReplicatedStorage:GetAttribute(NightCycleRules.OffsetAttribute)
			)

			for k, v2 in v do
				if k.Parent then
					v2.hatchAt = k:GetAttribute("HatchAt") or v2.hatchAt
					v2.duration = k:GetAttribute("HatchSeconds") or v2.duration
					v2.instant.update(serverTimeNow)
					local v3 = math.max(0, v2.hatchAt - serverTimeNow)
					local progress = math.clamp((v2.duration - v3) / v2.duration, 0, 1)
					local hatchState = k:GetAttribute("HatchState") or "Growing"
					HatchAudio.update(k, v2, hatchState, serverTimeNow)
					local hatchEgg = v2.handle:FindFirstChild("HatchEgg")
					local v4 = k:GetAttribute("OwnerUserId") == Players.LocalPlayer.UserId

					if hatchEgg then
						hatchEgg.Enabled = hatchState == "Ready" and v4 and k:GetAttribute("HatchQueueToken") == nil
					end

					local currentCamera = workspace.CurrentCamera
					local near = currentCamera and (currentCamera.CFrame.Position - v2.frame.Position).Magnitude < 150
					v2.near = near
					v2.status = hatchState
					v2.progress = progress
					v2.readyEligible = near == true and v4 and hatchState == "Ready"
					local shell = v2.shell
					local parent

					if near then
						parent = workspace
					end

					shell.Parent = parent
					v2.glow.show(near == true)
					local playerByUserId = Players:GetPlayerByUserId(k:GetAttribute("OwnerUserId"))
					local v5 = v2.nightEligible
						and playerByUserId
						and serverTimeNow < (playerByUserId:GetAttribute(MoonTotemConfig.UntilAttribute) or 0)
					local moonGlow = v2.moonGlow
					moonGlow.Enabled = near == true and v5 == true and hatchState == "Growing" and v3 > 0

					if near then
						v2.readyGui.Enabled = hatchState == "Ready"
						local gui = v2.gui
						gui.Enabled = hatchState == "Growing" and v3 > 0
						local v6 = (not (night and v2.nightEligible) and 1 or NightCycleRules.GrowthMultiplier) * (not v5 and 1 or MoonTotemConfig.Multiplier)
						local nightBoosted = v6 > 1

						if v2.nightBoosted ~= nightBoosted then
							v2.nightBoosted = nightBoosted
							v2.gui.Size = UDim2.fromScale(nightBoosted and 5 or 3, 0.8)
						end

						local text = v2.text
						local textColor

						if v5 then
							textColor = Color3.fromRGB(218, 177, 255)
						else
							textColor = Color3.fromRGB(255, 241, 205)
						end

						text.TextColor3 = textColor
						v2.text.Text = FormatDuration(v3) .. (not nightBoosted and "" or ` ({v6}x)`)
					end
				else
					v2.readyEligible = false
					v2.connection:Disconnect()
					v2.instant.destroy()
					v2.glow.destroy()
					v2.shell:Destroy()
					v[k] = nil
				end
			end

			scheduler(v, serverTimeNow)

			for k, v2 in v do
				if v2.near then
					PlantedPose.update(v2, v2.status, serverTimeNow, v2.progress, k:GetAttribute("HatchStartedAt"))
				end
			end
		end)
		object.OnClientEvent:Connect(function(p2, p3, p4, p5, p6, value)
			if p2 == "HatchStart" then
				HatchAudio.start(p3, p4, p5)
				return
			end

			if p2 == "Hatch" then
				HatchAudio.reveal(p3, p4, p6)
			end

			if p2 ~= "Pickup" and p2 ~= "Hatch" then
				return
			end

			local fn = p2 == "Hatch" and p3 == Players.LocalPlayer and type(value) == "string" and function()
				object:FireServer("HatchAnimationFinished", value)
			end or nil
			local currentCamera = workspace.CurrentCamera

			if currentCamera and not ((currentCamera.CFrame.Position - p4.Position).Magnitude > 120) then
				if p2 == "Pickup" then
					pickup(p3, p4, p5, p6)
				elseif p2 == "Hatch" then
					HatchReveal.play(p4, p5, p6, p3, fn)
				end
			elseif fn then
				fn()
			end
		end)
	end
}