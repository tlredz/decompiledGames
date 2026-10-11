local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local PathfindingService = game:GetService("PathfindingService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Assets = ReplicatedStorage:WaitForChild("Assets")
local assets = script:WaitForChild("assets")
local Spring = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
local CameraShaker = require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("CameraShaker"))
local BhristtBezier = require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("BhristtBezier"))
local VFXUtil_Version2 = require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("VFXUtil_Version2"))
local random = Random.new()
local folder = Instance.new("Folder")
folder.Name = "EventVFXDebris"
folder.Parent = workspace
local EventEffects = { KATSEYE = {} }

function EventEffects.KATSEYE.registerRigPosition(_, instance, flag: boolean)
	if not (instance and instance.Parent) then
		return
	end

	local objective1 = assets:WaitForChild("KATSEYE"):WaitForChild("Objective1")
	local v = VFXUtil_Version2:highlight(false)
	v:setParent(instance)
	v:ping(TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), {
		FillTransparency = 0.1
	})
	v:destroy(0.6)

	if not flag then
		for i = 1, 5 do
			local clone = objective1.Trail:Clone()
			clone.WorldCFrame = instance:GetPivot() * CFrame.new(
				random:NextNumber(-3, 3),
				random:NextNumber(-4, -2),
				random:NextNumber(-3, 3)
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

	local clone = objective1.correctSpot:Clone()
	clone.Parent = instance.PrimaryPart
	clone.CFrame = CFrame.new()
	VFXUtil_Version2:emitExisting(clone)
	VFXUtil_Version2:addDebris(clone, 6)
end

function EventEffects.KATSEYE.createMoveToLocation(_, p, instance, cframe: CFrame, animationId: string, p2)
	if not (p and instance and cframe) then
		return
	end

	local clone = instance:Clone()
	local animator = clone:WaitForChild("Humanoid"):WaitForChild("Animator")
	local characterWeld = clone.PrimaryPart:FindFirstChild("CharacterWeld")

	if characterWeld then
		characterWeld:Destroy()
	end

	clone:PivotTo(cframe * CFrame.new(0, 3.5, 0))
	clone.PrimaryPart.Anchored = true

	for _, descendant in pairs(clone:GetDescendants()) do
		if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
			descendant.CanCollide = false
			descendant.Color = Color3.fromRGB(255, 255, 255)
			descendant.Material = Enum.Material.Neon
			descendant.Transparency = 0.97
		elseif descendant:IsA("Decal") or descendant:IsA("SurfaceAppearance") then
			descendant:Destroy()
		end
	end

	clone.Parent = folder
	local animation = Instance.new("Animation")
	animation.AnimationId = animationId
	animator:LoadAnimation(animation):Play()
	local objective1 = assets:WaitForChild("KATSEYE"):WaitForChild("Objective1")
	local clone2 = objective1.MoveToZone:Clone()
	clone2.Parent = folder
	clone2:PivotTo(cframe)
	VFXUtil_Version2:enableExisting(clone2.ring.center, true)

	for _, child in pairs(clone2.beams.beams:GetChildren()) do
		child:SetAttribute("original_width0", child.Width0)
		child:SetAttribute("original_width1", child.Width1)
	end

	local playbackLoudnesses = {}
	local flag = true
	local lastTime = tick()
	task.spawn(function()
		while flag do
			clone2.ring.CFrame *= CFrame.Angles(0, 0.003490658503988659, 0)

			if p2 and p2.IsPlaying then
				local playbackLoudness = p2.PlaybackLoudness

				for _, child in pairs(clone2.beams.beams:GetChildren()) do
					local width = math.clamp(child:GetAttribute("original_width0") + playbackLoudness / 110, 0.5, 6)
					local width2 = math.clamp(child:GetAttribute("original_width1") + playbackLoudness / 110, 0.5, 6)
					child.Width0 = width
					child.Width1 = width2
					child.Brightness = math.clamp(1 + playbackLoudness / 110, 1, 2)
				end

				clone2.ring.center.circle2.Size = NumberSequence.new(3 + playbackLoudness / 550)
				local total = 0
				table.insert(playbackLoudnesses, playbackLoudness)

				if #playbackLoudnesses > 20 then
					table.remove(playbackLoudnesses, 1)
				end

				for _, v in ipairs(playbackLoudnesses) do
					total += v
				end

				local v = total / #playbackLoudnesses

				if v + 50 < playbackLoudness and tick() - lastTime > 0.125 then
					local v2 = playbackLoudness + 50 - v
					local vector = Vector3.new(clone2.ring.Size.X + v2 / 100, 0, clone2.ring.Size.Z + v2 / 100)
					local clone3 = objective1.volumeRing:Clone()
					clone3.Parent = folder
					clone3.CFrame = clone2.ring.CFrame * CFrame.new(0, random:NextNumber(0.15, 0.8), 0)
					clone3.Size = Vector3.new(0, random:NextNumber(0.4, 0.6) * 3.5, 0)
					local tween = TweenService:Create(
						clone3,
						TweenInfo.new(0.8, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Transparency = 1, Size = vector }
					)
					VFXUtil_Version2:cleanTween(tween):bindTo(function()
						clone3:Destroy()
					end)
					tween:Play()
					lastTime = tick()
				end
			end

			task.wait()
		end
	end)
	local guideArrows = EventEffects:guideArrows(p, clone2.beams.Goal)
	return function()
		flag = false
		VFXUtil_Version2:enableExisting(clone2.ring.center, false)

		for _, child in pairs(clone2.beams.beams:GetChildren()) do
			VFXUtil_Version2:closeBeam(
				child,
				TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			)
		end

		for _, part in pairs(clone:GetDescendants()) do
			if part:IsA("BasePart") then
				VFXUtil_Version2:cleanTween(TweenService:Create(
					part,
					TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ Transparency = 1 }
				)):Play()
			end
		end

		guideArrows()
		VFXUtil_Version2:scaleModel(
			clone,
			clone:GetScale() * 1.6,
			TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			function(p3)
				clone:ScaleTo(p3)
			end
		)
		VFXUtil_Version2:addDebris(clone2, 4)
		VFXUtil_Version2:addDebris(clone, 4)
	end
end

function EventEffects.KATSEYE.createPlushMoveTo(_, p, instance, cframe: CFrame, p2)
	if not (p and instance and cframe) then
		return
	end

	local clone = instance:Clone()
	local characterWeld = clone.PrimaryPart:FindFirstChild("CharacterWeld")

	if characterWeld then
		characterWeld:Destroy()
	end

	clone:PivotTo(cframe)
	clone.PrimaryPart.Anchored = true

	for _, descendant in pairs(clone:GetDescendants()) do
		if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
			descendant.CanCollide = false
			descendant.Color = Color3.fromRGB(255, 255, 255)
			descendant.Material = Enum.Material.Neon
			descendant.Transparency = 0.97
		elseif descendant:IsA("Decal") or descendant:IsA("SurfaceAppearance") then
			descendant:Destroy()
		end
	end

	clone.Parent = folder
	local objective1 = assets:WaitForChild("KATSEYE"):WaitForChild("Objective1")
	local clone2 = objective1.MoveToZone:Clone()
	clone2.Parent = folder
	clone2:PivotTo(cframe)
	VFXUtil_Version2:enableExisting(clone2.ring.center, true)

	for _, child in pairs(clone2.beams.beams:GetChildren()) do
		child:SetAttribute("original_width0", child.Width0)
		child:SetAttribute("original_width1", child.Width1)
	end

	local playbackLoudnesses = {}
	local flag = true
	local lastTime = tick()
	task.spawn(function()
		while flag do
			clone2.ring.CFrame *= CFrame.Angles(0, 0.003490658503988659, 0)

			if p2 and p2.IsPlaying then
				local playbackLoudness = p2.PlaybackLoudness

				for _, child in pairs(clone2.beams.beams:GetChildren()) do
					local width = math.clamp(child:GetAttribute("original_width0") + playbackLoudness / 110, 0.5, 6)
					local width2 = math.clamp(child:GetAttribute("original_width1") + playbackLoudness / 110, 0.5, 6)
					child.Width0 = width
					child.Width1 = width2
					child.Brightness = math.clamp(1 + playbackLoudness / 110, 1, 2)
				end

				clone2.ring.center.circle2.Size = NumberSequence.new(3 + playbackLoudness / 550)
				local total = 0
				table.insert(playbackLoudnesses, playbackLoudness)

				if #playbackLoudnesses > 20 then
					table.remove(playbackLoudnesses, 1)
				end

				for _, v in ipairs(playbackLoudnesses) do
					total += v
				end

				local v = total / #playbackLoudnesses

				if v + 50 < playbackLoudness and tick() - lastTime > 0.125 then
					local v2 = playbackLoudness + 50 - v
					local vector = Vector3.new(clone2.ring.Size.X + v2 / 100, 0, clone2.ring.Size.Z + v2 / 100)
					local clone3 = objective1.volumeRing:Clone()
					clone3.Parent = folder
					clone3.CFrame = clone2.ring.CFrame * CFrame.new(0, random:NextNumber(0.15, 0.8), 0)
					clone3.Size = Vector3.new(0, random:NextNumber(0.4, 0.6) * 3.5, 0)
					local tween = TweenService:Create(
						clone3,
						TweenInfo.new(0.8, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Transparency = 1, Size = vector }
					)
					VFXUtil_Version2:cleanTween(tween):bindTo(function()
						clone3:Destroy()
					end)
					tween:Play()
					lastTime = tick()
				end
			end

			task.wait()
		end
	end)
	local guideArrows = EventEffects:guideArrows(p, clone2.beams.Goal)
	return function()
		flag = false
		VFXUtil_Version2:enableExisting(clone2.ring.center, false)

		for _, child in pairs(clone2.beams.beams:GetChildren()) do
			VFXUtil_Version2:closeBeam(
				child,
				TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			)
		end

		for _, part in pairs(clone:GetDescendants()) do
			if part:IsA("BasePart") then
				VFXUtil_Version2:cleanTween(TweenService:Create(
					part,
					TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ Transparency = 1 }
				)):Play()
			end
		end

		guideArrows()
		VFXUtil_Version2:scaleModel(
			clone,
			clone:GetScale() * 1.6,
			TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			function(p3)
				clone:ScaleTo(p3)
			end
		)
		VFXUtil_Version2:addDebris(clone2, 4)
		VFXUtil_Version2:addDebris(clone, 4)
	end
end

function EventEffects.KATSEYE.closeRehearsalZone(_, p)
	VFXUtil_Version2:enableExisting(p.ring["0"].arrow, false)
	VFXUtil_Version2:enableExisting(p.ring["0"].particles, false)
	VFXUtil_Version2:enableExisting(p.ring.center, false)

	for _, child in pairs(p.beams.beams:GetChildren()) do
		VFXUtil_Version2:cleanTween(TweenService:Create(
			child,
			TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ Width0 = 20, Width1 = 20, Brightness = 0 }
		)):Play()
	end

	VFXUtil_Version2:cleanTween(TweenService:Create(
		p.ring["0"].Beam,
		TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ Brightness = 0 }
	)):Play()
end

function EventEffects.KATSEYE:pickupCharm(instance, instance2, callback)
	assert(
		instance2.PrimaryPart,
		"Charm MUST have a PrimaryPart and ideally be directly in the middle. welds not required."
	)
	local katseye = assets:WaitForChild("KATSEYE")
	local humanoidRootPart = instance.HumanoidRootPart
	local _humanoid = instance.Humanoid
	local clone = instance2:Clone()
	clone.Parent = workspace

	for _, descendant in pairs(clone:GetDescendants()) do
		if descendant:IsA("ProximityPrompt") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		end
	end

	local clone2 = katseye.PickUpItem.item:Clone()
	clone2.Parent = clone.PrimaryPart
	VFXUtil_Version2:enableExisting(clone2, true, true)
	VFXUtil_Version2:emitExisting(clone2.emit)
	local position = clone.PrimaryPart.Position
	local v = position:Lerp(humanoidRootPart.Position, 0.5) + Vector3.new(
		random:NextNumber(-5, 5),
		10,
		random:NextNumber(-5, 5)
	)
	local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local tweenInfo2 = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
	local tweenInfo3 = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	local v2 = VFXUtil_Version2:highlight(false)
	v2:setParent(clone)
	v2:setColor(Color3.fromRGB(255, 255, 255))
	local vector3Value = Instance.new("Vector3Value")
	local vector3Tween = BhristtBezier.new(position, v, humanoidRootPart):CreateVector3Tween(
		vector3Value,
		{ "Value" },
		tweenInfo
	)
	vector3Tween:Play()
	VFXUtil_Version2:scaleModel(clone, clone:GetScale() * 1.5, tweenInfo2, function(p)
		clone:ScaleTo(p)
	end)
	task.delay(tweenInfo2.Time, function()
		VFXUtil_Version2:scaleModel(clone, 0, tweenInfo3, function(value)
			clone:ScaleTo((math.clamp(value, 0.01, 1e999)))
		end)
	end)
	task.delay(0.25, function()
		v2:ping(TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true), {
			FillTransparency = 0
		})
	end)
	local total = 0
	vector3Value:GetPropertyChangedSignal("Value"):Connect(function()
		clone:PivotTo(CFrame.new(vector3Value.Value) * CFrame.Angles(0, math.rad(total), 0))
		total += 10
	end)
	task.delay(1, function()
		if callback then
			callback()
		end
	end)
	VFXUtil_Version2:cleanTween(vector3Tween):bindTo(function()
		v2:destroy()
		vector3Value:Destroy()
		VFXUtil_Version2:modelVisible(clone, 1)
		VFXUtil_Version2:enableExisting(clone, false, false)
		VFXUtil_Version2:addDebris(clone, 3)
	end)
end

function EventEffects.KATSEYE.explodeRollBall(_, parent, data, callback, callback2)
	assert(parent and typeof(parent) == "Instance", "ball specified is not correct")
	local v = Players.LocalPlayer:GetAttribute("ReduceMotion") and true or false
	local katseye = assets:WaitForChild("KATSEYE")
	local currentCamera = workspace.CurrentCamera
	VFXUtil_Version2.character:toggleMovement(Players.LocalPlayer.Character, false)
	local cframe = currentCamera.CFrame
	currentCamera.CameraType = Enum.CameraType.Scriptable
	parent.Anchored = true
	local tween = TweenService:Create(
		parent,
		TweenInfo.new(v and 2.5 or 5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ CFrame = data.RevealCharm.WorldCFrame }
	)
	local tween2 = TweenService:Create(
		currentCamera,
		TweenInfo.new(v and 3 or 6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{
			CFrame = CFrame.lookAt(data.RevealCharmCamera.WorldPosition, data.RevealCharm.WorldPosition)
		}
	)
	VFXUtil_Version2:cleanTween(tween):Play()
	VFXUtil_Version2:cleanTween(tween2):Play()
	local v2 = VFXUtil_Version2:highlight(false)
	v2:setParent(parent)
	v2:setColor(Color3.fromRGB(255, 255, 255))
	local sound = VFXUtil_Version2:createSound(Assets.BallRoll.SFX.BallLift)
	sound.sound.Parent = workspace
	sound.sound.PlaybackSpeed = v and 2.75 or 1.05
	sound:play()
	task.delay(v and 2.5 or 5, function()
		local v3 = v and 2.5 or 6
		local sound2 = VFXUtil_Version2:createSound(Assets.BallRoll.SFX.whoosh)
		sound2.sound.Parent = workspace
		sound2.sound.PlaybackSpeed = v and 1.5 or 0.55
		sound2:play()
		local clone = katseye.RollBall.Charge:Clone()
		clone.Parent = parent
		VFXUtil_Version2:enableExisting(clone.Phase1, true)
		v2:ping(TweenInfo.new(v3 / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			FillTransparency = 0
		})
		task.delay(v3 / 2, function()
			VFXUtil_Version2:enableExisting(clone.Phase2, true)
		end)
		local size = parent.Size
		local total = 0
		task.spawn(function()
			while total < v3 do
				local v4 = math.clamp((v3 - total) / 100, 0.03, 1e999)
				local v5 = math.clamp(total / 2.35, 0.2, 1e999)
				local number = random:NextNumber(-v5, v5)
				local size2 = size + Vector3.new(number, number, number)
				VFXUtil_Version2:cleanTween(TweenService:Create(
					parent,
					TweenInfo.new(v4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ Size = size2 }
				)):Play()
				total += v4
				task.wait(v4)
			end

			VFXUtil_Version2:cleanTween(TweenService:Create(
				parent,
				TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ Size = createVector(35, 35, 35) }
			)):Play()
			local transitionScreen = VFXUtil_Version2:transitionScreen(
				Players.LocalPlayer,
				TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				Color3.fromRGB(255, 255, 255)
			)
			task.delay(1, function()
				v2:destroy()
				transitionScreen(false, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out))
				sound:fadeOutStop(5)
				local folder2 = callback()
				folder2.PrimaryPart.Anchored = true
				folder2:ScaleTo(2)
				local clone2 = katseye.RollBall.Charm:Clone()
				clone2.Parent = folder2.PrimaryPart
				VFXUtil_Version2:enableExisting(clone2, true)

				for _, part in pairs(folder2:GetDescendants()) do
					if part:IsA("BasePart") then
						part.CanCollide = false
					end
				end

				VFXUtil_Version2:cleanTween((TweenService:Create(
					currentCamera,
					TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ FieldOfView = 70 }
				))):Play()
				task.wait(1.5)
				VFXUtil_Version2:scaleModel(
					folder2,
					1,
					TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					function(value)
						folder2:ScaleTo((math.clamp(value, 0.1, 1e999)))
					end
				)
				task.delay(4.25, function()
					VFXUtil_Version2:enableExisting(folder2, false)
				end)
				local cframeValue = Instance.new("CFrameValue")
				cframeValue.Value = data.RevealCharm.WorldCFrame
				local tween3 = TweenService:Create(
					cframeValue,
					TweenInfo.new(6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ Value = data.RevealCharm_lowered.WorldCFrame }
				)
				tween3:Play()
				VFXUtil_Version2:cleanTween(tween3):bindTo(function()
					cframeValue:Destroy()
					EventEffects.KATSEYE:pickupCharm(Players.LocalPlayer.Character, folder2, function()
						callback2()
					end)
					folder2:Destroy()
					sound:destroy()
					sound2:destroy()
				end)
				local tween4 = TweenService:Create(
					currentCamera,
					TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ CFrame = cframe }
				)
				tween4:Play()
				VFXUtil_Version2:cleanTween(tween4):bindTo(function()
					currentCamera.CameraType = Enum.CameraType.Custom
					VFXUtil_Version2.character:toggleMovement(Players.LocalPlayer.Character, true)
				end)
				cframeValue:GetPropertyChangedSignal("Value"):Connect(function()
					folder2:PivotTo(cframeValue.Value)
				end)
			end)
		end)
		VFXUtil_Version2:cleanTween((TweenService:Create(
			currentCamera,
			TweenInfo.new(v3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ FieldOfView = 30 }
		))):Play()
	end)
end

function EventEffects.KATSEYE.OpenDoor(_, p)
	Players.LocalPlayer:GetAttribute("ReduceMotion")
	local reduceMotion = Players.LocalPlayer:GetAttribute("ReduceMotion")

	if not reduceMotion then
		local v = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(cframe: CFrame)
			workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * cframe
		end)
		v:Start()
		v:ShakeSustain(CameraShaker.Presets.Vibration)
		task.delay(6, function()
			if not reduceMotion then
				v:Shake(CameraShaker.Presets.Explosion)
			end

			v:StopSustained(1.5)
			task.delay(1.5, function()
				v:Stop()
			end)
		end)
	end

	VFXUtil_Version2:iterate(p, function(_, instance)
		assert(
			instance:GetAttribute("openCF") and instance:GetAttribute("DoorOpenCF"),
			"doesnt have an openCF attribute"
		)
		local clone = assets.KATSEYE.doorUnlock:Clone()
		clone:PivotTo(instance:GetAttribute("openCF"))
		clone.Parent = workspace
		VFXUtil_Version2:iterate(clone.Parts:GetChildren(), function(_, p2)
			p2.Transparency = 1
			VFXUtil_Version2:cleanTween(TweenService:Create(
				p2,
				TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ Transparency = 0 }
			)):Play()
		end)
		task.delay(15 / 14, function()
			VFXUtil_Version2:iterate(clone.VFX.Beams:GetChildren(), function(_, p2)
				VFXUtil_Version2:cleanTween(TweenService:Create(
					p2.Beam,
					TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
					{ Width0 = 17.5, Width1 = 17.5 }
				)):Play()
			end)
			task.delay(3, function()
				VFXUtil_Version2:enableExisting(clone.VFX, true)
			end)
		end)
		task.delay(6, function()
			VFXUtil_Version2:iterate(clone.VFX.Beams:GetChildren(), function(_, p2)
				VFXUtil_Version2:cleanTween(TweenService:Create(
					p2.Beam,
					TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
					{ Width0 = 0, Width1 = 0, Brightness = 0 }
				)):Play()
			end)
			VFXUtil_Version2:enableExisting(clone.VFX, false)
			task.wait(0.1)
			instance.CFrame = instance:GetAttribute("DoorOpenCF")
			VFXUtil_Version2:emitExisting(clone.Burst)
			clone.VFX.Beams:Destroy()
			VFXUtil_Version2:iterate(clone.Parts:GetChildren(), function(_, instance2)
				local cframe = instance2.CFrame * CFrame.new(random:NextNumber(2.5, 8) * 4, 0, 0) * CFrame.Angles(
					math.rad((random:NextNumber(-45, 45))),
					math.rad((random:NextNumber(-45, 45))),
					(math.rad((random:NextNumber(-45, 45))))
				)
				local tween = TweenService:Create(
					instance2,
					TweenInfo.new(random:NextNumber(0.4, 0.8) * 3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ Transparency = 1, Color = Color3.fromRGB(255, 255, 255) }
				)
				local tween2 = TweenService:Create(
					instance2,
					TweenInfo.new(random:NextNumber(0.3, 1) * 3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{
						Size = instance2.Size * 0.1
					}
				)
				local tween3 = TweenService:Create(
					instance2,
					TweenInfo.new(
						random:NextNumber(0.2, 1.2) * 3,
						Enum.EasingStyle.Exponential,
						Enum.EasingDirection.Out
					),
					{ CFrame = cframe }
				)
				VFXUtil_Version2:cleanTween(tween):Play()
				VFXUtil_Version2:cleanTween(tween2):Play()
				VFXUtil_Version2:cleanTween(tween3):Play()
				instance2.CanCollide = false
			end)
		end)
		VFXUtil_Version2:addDebris(clone, 12.5)
	end)
	local size = Lighting.Bloom.Size
	local tween = TweenService:Create(
		Lighting.Bloom,
		TweenInfo.new(3.9, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ Size = 56 }
	)
	VFXUtil_Version2:cleanTween(tween):bindTo(function()
		VFXUtil_Version2:cleanTween(TweenService:Create(
			Lighting.Bloom,
			TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ Size = size }
		)):Play()
	end)
	tween:Play()
end

function EventEffects:guideArrows(instance, p)
	local cache = VFXUtil_Version2:cache()
	local cache2 = VFXUtil_Version2:cache()
	assets:WaitForChild("KATSEYE")
	local function makePath(value)
		local v = value or 1

		if v >= 5 then
			return
		end

		local path = PathfindingService:CreatePath({ WaypointSpacing = 12, AgentRadius = 1 })
		local success, result = pcall(function()
			path:ComputeAsync(instance:GetPivot().Position, p.WorldPosition)
		end)

		if success and path.Status == Enum.PathStatus.Success then
			return path
		end

		task.wait(0.1)
		print(result)
		return makePath(v + 1)
	end

	local v = { attachments = {}, beams = {} }
	local flag = true
	task.spawn(function()
		while flag do
			local path = makePath()

			if not (path and flag) then
				break
			end

			local v2 = {}

			for i, attachment in ipairs(v.attachments) do
				v2[i] = attachment.WorldPosition - createVector(0, 3.5, 0)
				cache:add(attachment)
			end

			table.clear(v.attachments)

			for _, beam in pairs(v.beams) do
				cache2:add(beam)
			end

			table.clear(v.beams)

			for i, v3 in ipairs(path:GetWaypoints()) do
				local v4 = cache:get() or Instance.new("Attachment")
				v4.Visible = false
				v4.WorldPosition = (v2[i] and v2[i]:Lerp(v3.Position, 0.4) or v3.Position) + createVector(0, 3.5, 0)
				v4.Parent = folder
				table.insert(v.attachments, v4)

				if i >= 10 then
					break
				end
			end

			for k, rootRigAttachment in pairs(v.attachments) do
				if not (k >= 1 and k < #v.attachments) then
					continue
				end

				local v3 = cache2:get() or assets.ArrowGuide:Clone()
				v3.Parent = folder

				if k == 1 then
					rootRigAttachment = instance.PrimaryPart.RootRigAttachment or rootRigAttachment
				end

				v3.Attachment0 = rootRigAttachment
				v3.Attachment1 = k == #v.attachments - 1 and p or v.attachments[k + 1]
				table.insert(v.beams, v3)
			end

			task.wait()
		end
	end)
	return function()
		flag = false

		for _, beam in pairs(v.beams) do
			local tween = TweenService:Create(
				beam,
				TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ Brightness = 0 }
			)
			tween:Play()
			local v2 = beam
			VFXUtil_Version2:cleanTween(tween):bindTo(function()
				v2:Destroy()
			end)
		end

		task.delay(2, function()
			for _, attachment in pairs(v.attachments) do
				attachment:Destroy()
			end

			cache2:destroy()
			cache:destroy()
		end)
	end
end

function EventEffects.stun(_, instance)
	local v = VFXUtil_Version2:highlight(false)
	v:setParent(instance)
	local clone = assets.Stun:Clone()
	clone.Parent = instance:FindFirstChild("Head")
	VFXUtil_Version2:enableExisting(clone, true)
	local flag = true
	task.spawn(function()
		while flag do
			v:ping(TweenInfo.new(0.195, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true), {
				FillTransparency = 0.4,
				OutlineTransparency = 1
			})
			task.wait(0.4)
		end
	end)
	return function()
		flag = false
		VFXUtil_Version2:enableExisting(clone, false)
		VFXUtil_Version2:addDebris(clone, 3)
		task.delay(3, function()
			v:destroy()
		end)
	end
end

function EventEffects.stun2(_, p)
	local clone = ReplicatedStorage.Assets.VFX.DizzyVFX:Clone()
	clone:PivotTo(p.Head:GetPivot())
	clone.Parent = folder
	local flag = true
	local total = 0
	task.spawn(function()
		while flag do
			total += 10
			clone:PivotTo(p.Head.CFrame * CFrame.Angles(0, math.rad(total), 0))
			task.wait(0.05)
		end
	end)
	return function()
		flag = false

		for _, descendant in clone:GetDescendants() do
			if descendant:IsA("BasePart") then
				Spring.target(descendant, 1, 2, { Transparency = 1 })
			elseif descendant:IsA("Trail") or descendant:IsA("ParticleEmitter") then
				descendant.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
			elseif descendant:IsA("PointLight") then
				Spring.target(descendant, 1, 2, { Brightness = 1 })
			end
		end

		local Debris = game:GetService("Debris")
		Debris:AddItem(clone, 3)
	end
end

function EventEffects.alert(_, parent, vector: Vector3)
	local v = VFXUtil_Version2:highlight(false)
	v:setParent(parent)
	v:setColor(Color3.fromRGB(255, 0, 0))
	v:ping(TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		FillTransparency = 0.5
	})
	local head = parent:FindFirstChild("Head")
	local clone = assets.alert:Clone()
	clone.StudsOffsetWorldSpace = head and createVector(0, 1.75, 0) or vector or createVector(0, 2.5, 0)

	if head then
		parent = head or parent
	end

	clone.Parent = parent
	clone.Size = UDim2.new()
	local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	local udim = UDim2.new(1.6, 0, 1.6, 0)
	local v2 = {
		UDim2.new(udim.X.Scale * 0.5, 0, udim.Y.Scale * 1.5, 0),
		UDim2.new(udim.X.Scale * 1.5, 0, udim.Y.Scale * 0.5, 0),
		UDim2.new(udim.X.Scale * 0.75, 0, udim.Y.Scale * 1.25, 0),
		UDim2.new(udim.X.Scale * 1.1, 0, udim.Y.Scale * 0.9, 0),
		UDim2.new(udim.X.Scale, 0, udim.Y.Scale, 0)
	}

	for _, size in ipairs(v2) do
		VFXUtil_Version2:cleanTween(TweenService:Create(clone, tweenInfo, { Size = size })):Play()
		task.wait(tweenInfo.Time)
	end

	task.delay(1.2, function()
		local tweenInfo2 = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		v:ping(tweenInfo2, { FillTransparency = 1 })

		for _, child in pairs(clone:GetChildren()) do
			VFXUtil_Version2:cleanTween(TweenService:Create(child, tweenInfo2, {
				ImageTransparency = 1
			})):Play()
		end

		VFXUtil_Version2:addDebris(clone, 4)
		task.delay(0.5, function()
			v:destroy()
		end)
	end)
end

function EventEffects.teleportIn(_, player, value: number, callback, cframe: CFrame)
	local character = player.Character
	assert(character, "no character")
	assert(
		character:FindFirstChild("HumanoidRootPart") and character:FindFirstChild("Humanoid"),
		"humanoid or hrp is missing"
	)
	local teleport = assets.Teleport
	local humanoid = character.Humanoid
	local humanoidRootPart = character.HumanoidRootPart

	if not humanoidRootPart:FindFirstChild("Teleport") then
		local clone = teleport.Teleport:Clone()
		clone.Parent = humanoidRootPart
	end

	VFXUtil_Version2.character:toggleMovement(character, false)
	task.wait(1)
	character:PivotTo(cframe)
	local track = humanoid.Animator:LoadAnimation(assets.TeleportIn)
	local currentCamera = workspace.CurrentCamera
	local v = value or 0.2
	local transitionScreen = VFXUtil_Version2:transitionScreen(
		player,
		TweenInfo.new(v, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		Color3.fromRGB(255, 255, 255)
	)

	local function createWhisp(folder2)
		local clone = teleport.Trail:Clone()
		clone.WorldCFrame = character:GetPivot() * CFrame.new(
			random:NextNumber(-3, 3),
			random:NextNumber(-4, -2),
			random:NextNumber(-3, 3)
		) * CFrame.Angles(0, random:NextNumber(-360, 360), 0)
		clone.Parent = folder2
		local tween = TweenService:Create(
			clone,
			TweenInfo.new(random:NextNumber(0.4, 0.7), Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{
				Position = (clone.CFrame * CFrame.new(0, random:NextNumber(5.5, 6.5), 0)).Position,
				Orientation = Vector3.new(0, random:NextNumber(-325, 325) * 1.2, 0)
			}
		)
		VFXUtil_Version2:openTrail(clone.offset, TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.Out))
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

	local function getCameraAnim() -- 1 equivalent call inferred from this helper
		local worldCFrame = humanoidRootPart.Teleport.s.WorldCFrame
		local worldCFrame2 = humanoidRootPart.Teleport.e.WorldCFrame
		local worldCFrame3 = humanoidRootPart.Teleport.m.WorldCFrame
		currentCamera.CameraType = Enum.CameraType.Scriptable
		currentCamera.CFrame = worldCFrame
		return function(p)
			local cframeValue = Instance.new("CFrameValue")
			local cframeTween = BhristtBezier.new(worldCFrame.Position, worldCFrame3.Position, worldCFrame2.Position):CreateCFrameTween(
				cframeValue,
				{ "Value" },
				p
			)
			cframeTween:Play()
			local renderSteppedConnection = RunService.RenderStepped:Connect(function()
				currentCamera.CFrame = CFrame.new(
					cframeValue.Value.Position,
					(humanoidRootPart.CFrame * CFrame.new(0, 1.25, 0)).Position
				)
			end)
			VFXUtil_Version2:cleanTween(cframeTween):bindTo(function()
				renderSteppedConnection:Disconnect()
				cframeValue:Destroy()
			end)
		end
	end

	task.wait(v)
	local v2 = transitionScreen(true, TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out))
	local cameraAnim = getCameraAnim() -- inferred equivalent call
	task.delay(1.2, function()
		cameraAnim(TweenInfo.new(2.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out))
	end)
	track:Play()
	local v3 = VFXUtil_Version2:highlight(false)
	v3:setParent(character)
	v3:setColor(Color3.fromRGB(255, 255, 255))
	v3.highlight.OutlineTransparency = 1
	v3:ping(TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		FillTransparency = 0
	})
	local clone = teleport.Charge:Clone()
	clone.Parent = humanoidRootPart
	VFXUtil_Version2:enableExisting(clone.Phase1, true)
	local lastTime = tick()
	local total = 1

	while true do
		track:AdjustSpeed(total)
		total += 0.1
		createWhisp(folder)
		task.wait(0.2)

		if tick() - lastTime >= 4 then
			break
		end

		if not (tick() - lastTime >= 2) then
			continue
		end

		VFXUtil_Version2:enableExisting(clone.Phase2, true)
		createWhisp(folder)
	end

	VFXUtil_Version2.character:toggleCharacter(character, false)
	track:Stop()
	clone.Phase1:Destroy()
	clone.Phase2:Destroy()
	local clone2 = teleport.Star:Clone()
	clone2.Parent = folder
	clone2.Star.CFrame = character:GetPivot()
	VFXUtil_Version2:emitExisting(clone2.Star.Phase3)
	VFXUtil_Version2:enableExisting(clone2.Star.offset.Core, true)
	local position = clone2.Star.Position
	local position2 = (humanoidRootPart.CFrame * CFrame.new(-55, 135, -65)).Position
	local lerped = position:Lerp(position2, 0.5)
	local v4 = position:Lerp(lerped, 0.5) + Vector3.new(random:NextNumber(-25, 25), 0, random:NextNumber(-25, 25))
	local v5 = lerped:Lerp(position2, 0.5) + Vector3.new(random:NextNumber(-25, 25), 0, random:NextNumber(-25, 25))
	local cframeTween = BhristtBezier.new(position, v4, v5, position2):CreateCFrameTween(
		clone2.Star,
		{ "CFrame" },
		TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
	)
	local tween = TweenService:Create(
		currentCamera,
		TweenInfo.new(2.3000000000000003, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
		{ FieldOfView = 12 }
	)
	VFXUtil_Version2:cleanTween(cframeTween):Play()
	VFXUtil_Version2:cleanTween(tween):Play()
	VFXUtil_Version2:cleanTween(TweenService:Create(
		clone2.Star.offset.Core,
		TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ CFrame = CFrame.new(0, 0, -0.5) }
	)):Play()
	VFXUtil_Version2:cleanTween(TweenService:Create(
		Lighting.Bloom,
		TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true),
		{
			Size = Lighting.Bloom.Size * 1.65,
			Intensity = Lighting.Bloom.Intensity * 1.5
		}
	)):Play()
	VFXUtil_Version2:enableExisting(clone2.Star.offset.Core, true, true)
	VFXUtil_Version2:openTrail(
		clone2.Star.offset.Core,
		TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	)

	for _, attachment in pairs(clone2.Star.offset.Core:GetChildren()) do
		if attachment:IsA("Attachment") and attachment.Name == "Beam" then
			VFXUtil_Version2:openTrail(attachment, TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out))
		end
	end

	task.delay(0.5, function()
		VFXUtil_Version2:cleanTween(TweenService:Create(
			Lighting.Bloom,
			TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true),
			{
				Size = Lighting.Bloom.Size * 1.5,
				Intensity = Lighting.Bloom.Intensity * 1.5
			}
		)):Play()
	end)
	task.delay(0.9375, function()
		VFXUtil_Version2:emitExisting(clone2.Star.offset.Lense)
	end)
	task.delay(2.125, function()
		VFXUtil_Version2:emitExisting(clone2.Star.offset.FinalBurst)
	end)
	task.spawn(function()
		while cframeTween.PlaybackState == Enum.PlaybackState.Playing do
			currentCamera.CFrame = currentCamera.CFrame:Lerp(
				CFrame.lookAt(currentCamera.CFrame.Position, clone2.Star.Position),
				0.1
			)
			clone2.Star.offset.CFrame *= CFrame.Angles(0, 0.026179938779914945, 0)
			task.wait()
		end
	end)
	VFXUtil_Version2:cleanTween(TweenService:Create(
		clone2.Star.offset.Core,
		TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ CFrame = CFrame.new(0, 0, -0.5) }
	)):Play()
	local exposureCompensation = Lighting.ExposureCompensation
	local tween2 = TweenService:Create(Lighting, TweenInfo.new(5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		ExposureCompensation = 1.85
	})
	VFXUtil_Version2:cleanTween(tween2):Play()
	task.wait(1.875)
	local transitionScreen2 = VFXUtil_Version2:transitionScreen(
		player,
		TweenInfo.new(0.625, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		Color3.fromRGB(255, 255, 255)
	)
	task.wait(0.65)

	if callback then
		callback()
	end

	return function()
		clone:Destroy()
		clone2:Destroy()
		VFXUtil_Version2.character:toggleMovement(character, true)
		VFXUtil_Version2.character:toggleCharacter(character, true)

		if tween2.PlaybackState == Enum.PlaybackState.Playing then
			tween2:Cancel()
		end

		Lighting.ExposureCompensation = exposureCompensation
		currentCamera.FieldOfView = 70
		currentCamera.CameraType = Enum.CameraType.Custom
		v3:destroy()
		transitionScreen2(false, TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out))
		VFXUtil_Version2:restoreTransitionUIS(v2)
	end
end

return EventEffects