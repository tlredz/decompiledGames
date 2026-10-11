local createVector = vector.create
game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Packages = ReplicatedStorage.Packages
local Janitor = require(Packages.Janitor)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local CameraShaker = require(ReplicatedStorage.Utilities.CameraShaker)
local BubbleModule = require(ReplicatedStorage.Utilities.BubbleModule)
local VFXUtil_Version2 = require(ReplicatedStorage.Utilities.VFXUtil_Version2)
local funAdmin = ReplicatedStorage.Assets.FunAdmin
local v = {
	tomato = {
		TomatoPart = funAdmin:WaitForChild("Tomato"):WaitForChild("Tomato"),
		TOMATOES_TO_THROW = 10,
		HOMING_DURATION = 1.25,
		PROXIMITY_THRESHOLD = 1
	},
	murderMystery = {
		roleColors = {
			Innocent = Color3.fromRGB(0, 255, 0),
			Murderer = Color3.fromRGB(255, 0, 0),
			Sheriff = Color3.fromRGB(0, 0, 255)
		}
	}
}
local random = Random.new()
local CurrentCamera = workspace.CurrentCamera
local folder = Instance.new("Folder")

if RunService:IsClient() then
	folder.Name = "funAdminDebris_client"
elseif RunService:IsServer() then
	folder.Name = "funAdminDebris_sever"
end

folder.Parent = workspace
local v2 = {
	addDebris = function(instance, duration: number)
		task.delay(duration, function()
			instance:Destroy()
		end)
	end,
	toggleFace = function(instance, p)
		for _, decal in pairs(instance:GetChildren()) do
			if not decal:IsA("Decal") then
				continue
			end

			if not p then
				decal:SetAttribute("originalT", decal.Transparency)
			end

			decal.Transparency = not p and 1 or decal:GetAttribute("originalT") or 0
		end
	end,
	createFace = function(parent, texture)
		local decal = Instance.new("Decal")
		decal.Parent = parent
		decal.Texture = texture
		return decal
	end,
	createCameraShaker = function()
		return (CameraShaker.new(Enum.RenderPriority.Camera.Value, function(p)
			CurrentCamera.CFrame *= p
		end))
	end,
	spawnParticle = function(instance, cframe: CFrame, p: number, color: Color3)
		local clone = instance:Clone()

		if not clone then
			return
		end

		clone:PivotTo(cframe)
		clone:ScaleTo(p)

		if not color then
			return clone
		end

		for _, descendant in pairs(clone:GetDescendants()) do
			if descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
				descendant.Color = ColorSequence.new(color)
			elseif descendant:IsA("PointLight") then
				descendant.Color = color
			end
		end

		return clone
	end
}

function v2.emitParticle(p: string, cframe: CFrame, p2: number, parent, color: Color3)
	local folder2 = v2.spawnParticle(p, cframe, p2, color)

	if not folder2 then
		return
	end

	folder2.Parent = parent

	for _, descendant in pairs(folder2:GetDescendants()) do
		if descendant:IsA("ParticleEmitter") then
			descendant:Emit(descendant:GetAttribute("EmitCount"))
		elseif descendant:IsA("Sound") then
			descendant:Play()
		end
	end

	v2.addDebris(folder2, folder2:GetAttribute("debrisTime"))
	return folder2
end

function v2.enableParticle(p: string, enabled: boolean, cframe: CFrame, p2: number, parent, color: Color3)
	local folder2 = v2.spawnParticle(p, cframe, p2, color)

	if not folder2 then
		return
	end

	folder2.Parent = parent

	for _, effect in pairs(folder2:GetDescendants()) do
		if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
			effect.Enabled = enabled
		end
	end

	v2.addDebris(folder2, folder2:GetAttribute("debrisTime"))
	return folder2, function()
		for _, effect in pairs(folder2:GetDescendants()) do
			if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
				effect.Enabled = not enabled
			end
		end
	end
end

function v2.addVelocity(parent, vector: Vector3, p: number, value: number)
	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = createVector(1e999, 1e999, 1e999)
	bodyVelocity.Velocity = vector * p
	bodyVelocity.Parent = parent
	v2.addDebris(bodyVelocity, value or 0.1)
end

function v2:debrisPart(cframe: CFrame, vector: Vector3, p: number, canCollide: boolean, vector2: Vector3, p2: number, color: Color3, material, parent)
	self.Size = createVector(0, 0, 0)
	self.Color = color
	self.Material = material
	self.CFrame = cframe * CFrame.Angles(
		math.rad((random:NextNumber(-360, 360))),
		math.rad((random:NextNumber(-360, 360))),
		(math.rad((random:NextNumber(-360, 360))))
	)
	self.CanCollide = canCollide
	self.Anchored = false
	self.Parent = parent
	v2.addVelocity(self, vector2, p2, 0.3)
	VFXUtil_Version2:cleanTween(TweenService:Create(
		self,
		TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ Size = vector }
	)):Play()
	task.delay(p + 0.15, function()
		VFXUtil_Version2:cleanTween(TweenService:Create(
			self,
			TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ Size = createVector(0, 0, 0) }
		)):Play()
		v2.addDebris(self, 1)
	end)
end

function v2.colorParticleToRaycast(folder2, raycastResult: RaycastResult)
	if not raycastResult then
		return
	end

	for _, emitter in pairs(folder2:GetDescendants()) do
		if emitter:IsA("ParticleEmitter") and emitter:GetAttribute("FloorColor") then
			emitter.Color = ColorSequence.new(raycastResult.Instance.Color)
		end
	end
end

function v2.castRock(p, cframe: CFrame, size: Vector3, callback, raycastResult: RaycastResult)
	local v3 = p.cache:get() or p.part:Clone()
	v3.Parent = folder
	v3.CFrame = cframe
	v3.Size = size

	if raycastResult then
		v3.Color = raycastResult.Instance.Color
		v3.Material = raycastResult.Material
	end

	callback(v3)
end

function v2:typeWrite(value: string, p: number)
	local v3 = string.len(value)
	local v4 = p / v3

	for i = 1, v3 do
		self.Text = string.sub(value, 1, i)
		task.wait(v4)
	end
end

function v2.createSound(instance, p)
	local clone = instance:Clone()
	clone.Parent = p or workspace
	clone:Play()
	clone.Stopped:Connect(function()
		clone:Stop()
	end)
	clone.Ended:Connect(function()
		clone:Stop()
	end)
	return {
		fadeOut = function(self, p2)
			VFXUtil_Version2:cleanTween(TweenService:Create(clone, p2, { Volume = 0 })):Play()
			task.delay(p2.Time, function()
				clone:Destroy()
			end)
		end
	}
end

local LocalPlayer = Players.LocalPlayer
local v3 = {}
local cameraShaker = v2.createCameraShaker()
cameraShaker:Start()
local FunAdmin = {
	chatCMDS = {
		Fly = { "/fly" },
		Flamethrower = { "/flamethrower", "/ft" },
		ScaleTo = { "/scaleTo", "/st" }
	},
	abilityData = {
		Lina = {
			abilities = {
				{
					name = "Grab",
					displayName = "Grab",
					keycode = Enum.KeyCode.R,
					doesRequirePlayer2 = true,
					cooldown = 4,
					order = 1
				},
				{
					name = "Tunnel",
					displayName = "Tunnel (Toggle On/Off)",
					keycode = Enum.KeyCode.G,
					doesRequirePlayer2 = false,
					cooldown = 3,
					order = 2
				}
			}
		}
	},
	limitedAccessCMDS = { "Explode", "Poop", "Trip", "Snatch", "Ugly Face" },
	limitedAccessMORPHS = { "Lana" },
	limitedAccessMEMES = { "HoldingSpace" },
	globalAccess = { 1343720874, 1342592770 },
	giveCMDSAccess = { 1343720874, 1342592770 }
}
FunAdmin.replication = {
	morph = {
		setMorph = function(_) end,
		loadAnimation = function(parent, animationId: string)
			local animation = Instance.new("Animation")
			animation.AnimationId = animationId
			animation.Parent = parent
			return parent:LoadAnimation(animation)
		end,
		morphAnimations = {
			Lina = {
				Idle1 = "rbxassetid://99981522614044",
				Walk = "rbxassetid://133461971004951",
				Summon = "rbxassetid://102863490497924",
				LinaGrab = "rbxassetid://105748824959871",
				PlayerGrab = "rbxassetid://108475095957926",
				CameraGrab = "rbxassetid://83985553138163",
				TunnelsDown = "rbxassetid://89018376588953",
				TunnelsUp = "rbxassetid://102863490497924"
			}
		}
	},
	linaMorph = {
		spawn = function(p)
			local plr = p.plr

			if not plr then
				return
			end

			local character = plr.Character

			if not (character and character:GetAttribute("LinaMorph")) then
				return
			end

			local humanoid = character:WaitForChild("Humanoid", 2)
			local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 2)

			if not (humanoid and humanoidRootPart) then
				return
			end

			if not v3.linaMorph then
				v3.linaMorph = {}
			end

			if v3.linaMorph.isPlayingCutscene then
				return
			end

			v3.linaMorph.isPlayingCutscene = true
			local transparenciesByPart = {}

			local function spawnAnim(clone)
				if character == plr.Character then
					if LocalPlayer == plr then
						humanoidRootPart.Anchored = true
					end

					local animation = FunAdmin.replication.morph.loadAnimation(
						humanoid.Animator,
						FunAdmin.replication.morph.morphAnimations.Lina.Summon
					)
					animation:Play()
					local raycastParams = RaycastParams.new()
					raycastParams.FilterType = Enum.RaycastFilterType.Exclude
					raycastParams.FilterDescendantsInstances = { character }
					local raycastResult = workspace:Raycast(
						humanoidRootPart.Position,
						createVector(0, -25, 0),
						raycastParams
					)
					local position = raycastResult and raycastResult.Position
						or humanoidRootPart.Position + createVector(0, -3.9, 0)
					local clone2 = funAdmin.Lina.VFX.Portal:Clone()
					clone2.Parent = folder
					clone2.CFrame = CFrame.new(position)
					VFXUtil_Version2:enableExisting(clone2, true)

					repeat
						task.wait()
					until animation.Length > 0

					v2.createSound(funAdmin.Lina.SFX.Lina_2, false)
					v2.createSound(funAdmin.Lina.SFX.Boom, false)
					local sound = v2.createSound(funAdmin.Lina.SFX.Introduction, false)
					VFXUtil_Version2:cleanTween(TweenService:Create(
						clone.Base,
						TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ GroupTransparency = 1 }
					)):Play()
					VFXUtil_Version2:addDebris(clone, 5)
					CurrentCamera.CameraType = Enum.CameraType.Scriptable
					CurrentCamera.CFrame = humanoidRootPart.SummonCamera["0"].WorldCFrame
					CurrentCamera.FieldOfView = 30
					VFXUtil_Version2:cleanTween(TweenService:Create(
						CurrentCamera,
						TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ CFrame = humanoidRootPart.SummonCamera["1"].WorldCFrame }
					)):Play()
					VFXUtil_Version2:cleanTween(TweenService:Create(
						CurrentCamera,
						TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ FieldOfView = 70 }
					)):Play()

					for k, transparency in pairs(transparenciesByPart) do
						k.Transparency = transparency
					end

					local flag = true
					task.spawn(function()
						while flag do
							VFXUtil_Version2:tweenMesh(funAdmin.Lina.VFX.Wind1, folder, function(p2)
								p2.CFrame = CFrame.new(raycastResult.Position + createVector(0, 5, 0)) * CFrame.Angles(
									0,
									math.rad((random:NextNumber(-360, 360))),
									0
								)
								p2.Size = createVector(0.1, 0.3, 0.1)
								p2.Transparency = 0.2
								VFXUtil_Version2:cleanTween(TweenService:Create(
									p2,
									TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
									{
										Size = createVector(32.475, 15, 37.5),
										Transparency = 1,
										CFrame = p2.CFrame * CFrame.Angles(0, -11.344640137963141, 0)
									}
								)):Play()
								VFXUtil_Version2:addDebris(p2, 0.4)
							end)
							task.wait(0.125)
						end
					end)
					animation:GetMarkerReachedSignal("WebOut"):Once(function()
						v2.createSound(funAdmin.Lina.SFX.WebOut, false)
						VFXUtil_Version2:addDebris(clone2, 4)
					end)
					animation:GetMarkerReachedSignal("Laugh"):Once(function()
						VFXUtil_Version2:enableExisting(clone2, false)
						flag = false
						local sound2 = v2.createSound(funAdmin.Lina.SFX.Lina_1, false)
						task.delay(2, function()
							sound2:fadeOut(TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out))
						end)
						local clone3 = funAdmin.Lina.SFX.ThemeSong:Clone()
						clone3.Parent = humanoidRootPart
						clone3:Play()
					end)
					animation.Stopped:Once(function()
						task.wait(0.4)

						if LocalPlayer == plr then
							humanoidRootPart.Anchored = false
						end

						CurrentCamera.CameraType = Enum.CameraType.Custom
						v3.linaMorph.isPlayingCutscene = nil
						sound:fadeOut(TweenInfo.new(1.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out))
					end)
				else
					v3.linaMorph.isPlayingCutscene = false
					clone:Destroy()
				end
			end

			local clone = funAdmin.Lina.LinaSpawn:Clone()
			clone.Parent = LocalPlayer.PlayerGui

			if LocalPlayer == plr then
				local adminCommands = LocalPlayer.PlayerGui:FindFirstChild("AdminCommands")

				if adminCommands then
					adminCommands.Frame.CMDFrame.Visible = false
					adminCommands.Morphs.CMDFrame.Visible = false
					adminCommands.Memes.CMDFrame.Visible = false
				end

				clone.Base.BackgroundTransparency = 0
			else
				VFXUtil_Version2:cleanTween(TweenService:Create(
					clone.Base,
					TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ BackgroundTransparency = 0 }
				)):Play()

				for _, part in pairs(character:GetDescendants()) do
					if not part:IsA("MeshPart") then
						continue
					end

					transparenciesByPart[part] = part.Transparency
					part.Transparency = 1
				end
			end

			v2.createSound(funAdmin.Lina.SFX.FadeScreen, false)
			local flag = true
			task.spawn(function()
				while flag do
					local udim = UDim2.new(
						0.5 + random:NextNumber(-0.01, 0.01),
						0,
						0.5 + random:NextNumber(-0.01, 0.01),
						0
					)

					for _, child in pairs(clone.Base.Title:GetChildren()) do
						child.Position = udim
					end

					task.wait(0.05)
				end
			end)
			task.delay(2.5, function()
				for _, child in pairs(clone.Base.Title:GetChildren()) do
					task.spawn(v2.typeWrite, child, "...?", 3)
				end

				task.wait(4)
				v2.createSound(funAdmin.Lina.SFX.Lina_4, false)
				v2.createSound(funAdmin.Lina.SFX.FirstTalk, false)

				for _, child in pairs(clone.Base.Title:GetChildren()) do
					task.spawn(v2.typeWrite, child, "I'm sure you know who i am...", 1.25)
				end

				task.delay(3.25, function()
					spawnAnim(clone)
					task.wait(0.5)
					flag = false
				end)
			end)
		end,
		grab = function(data)
			if not v3.linaMorph then
				v3.linaMorph = {}
			end

			if not v3.linaMorph.rocks then
				v3.linaMorph.rocks = VFXUtil_Version2:cache()
			end

			local caster = data.caster
			local target = data.target
			local character = caster.Character
			local character2 = target.Character
			local humanoid = character.Humanoid
			local humanoid2 = character2.Humanoid
			local v4 = LocalPlayer == caster or LocalPlayer == target

			if workspace:GetServerTimeNow() - data.timeSent >= 5 and not v4 then
				return
			end

			local clone, fn

			if v4 then
				clone = funAdmin.Lina.CameraController:Clone()
				clone.Parent = folder
				clone.PrimaryPart.LockToCharacter.Part0 = character2.HumanoidRootPart
				clone.PrimaryPart.LockToCharacter.Part1 = clone.PrimaryPart
				clone.PrimaryPart.LockToCharacter.C0 = CFrame.new(-0.084, -3.535, 0.181)
				local clone2 = funAdmin.Lina.VFX.GrabCameraFadeIn:Clone()
				clone2.Parent = CurrentCamera
				clone2["1"].CFrame = clone2["0"].CFrame
				VFXUtil_Version2:cleanTween(TweenService:Create(
					clone2["1"],
					TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ CFrame = CFrame.new(-1.4, 0, 0) }
				)):Play()

				fn = function()
					VFXUtil_Version2:cleanTween(TweenService:Create(
						clone2["0"],
						TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{ CFrame = CFrame.new(-1.4, 0, 0) }
					)):Play()
					task.delay(0.6, function()
						clone2:Destroy()
					end)
					fn = nil
				end
			else
				clone = nil
				fn = nil
			end

			local track = humanoid:LoadAnimation(funAdmin.Lina.Animations.Grab_Caster)
			local track2 = humanoid2:LoadAnimation(funAdmin.Lina.Animations.Grab_Victim)
			local track3 = clone
				and clone.AnimationController.Animator:LoadAnimation(funAdmin.Lina.Animations.Grab_Camera)
			track.Looped = false
			track2.Looped = false
			track3.Looped = false

			repeat
				task.wait()
			until track.Length > 0 and track2.Length > 0

			if track3 then
				local _ = track3.Length > 0
			end

			track:Play()
			track3:Play()
			track2:Play()
			local clone2 = funAdmin.Lina.VFX.GrabAttack:Clone()
			clone2.Parent = character.HumanoidRootPart
			local clones = {}
			local renderSteppedConnection

			if track3 then
				track3:Play()
				CurrentCamera.CameraType = Enum.CameraType.Scriptable
				renderSteppedConnection = RunService.RenderStepped:Connect(function()
					CurrentCamera.CFrame = clone.CameraPart.CFrame
					CurrentCamera.FieldOfView = (clone.FieldOfView.Position - clone.PrimaryPart.Position).Magnitude

					for _, v5 in pairs(clones) do
						v5.CFrame = CurrentCamera.CFrame * (v5:GetAttribute("offset") or CFrame.new())
					end
				end)
			else
				renderSteppedConnection = nil
			end

			v2.createSound(funAdmin.Lina.SFX.Lina_3, character.HumanoidRootPart)
			local connections = {}
			table.insert(connections, track:GetMarkerReachedSignal("Strike"):Connect(function()
				BubbleModule.CreateBubble(
					folder,
					clone2.Strike.WorldCFrame,
					createVector(0, 0, 0),
					4,
					createVector(11, 11, 11),
					0.3
				)
				VFXUtil_Version2:emitExisting(clone2.Strike)
			end))
			local v5 = { part = funAdmin.Drag.Rock, cache = v3.linaMorph.rocks }
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = { character, character2 }
			table.insert(connections, track:GetMarkerReachedSignal("GroundHit"):Connect(function()
				local raycastResult = workspace:Raycast(
					character2.UpperTorso.Position,
					createVector(0, -10, 0),
					raycastParams
				)

				if not raycastResult then
					return
				end

				VFXUtil_Version2:tweenMesh(funAdmin.Drag.SmashMesh, folder, function(p)
					p.CFrame = CFrame.new(raycastResult.Position) * CFrame.Angles(
						0,
						math.rad((random:NextNumber(-360, 360))),
						0
					)
					p.Size = createVector(0.1, 4, 0.1)
					VFXUtil_Version2:cleanTween(TweenService:Create(
						p,
						TweenInfo.new(0.15, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Size = createVector(4.33, 2.1, 5), Transparency = 1 }
					)):Play()
					VFXUtil_Version2:addDebris(p, 0.15)
				end)
				VFXUtil_Version2:tweenMesh(funAdmin.HumanTornado.Wind2, folder, function(p)
					local raycastResult2 = workspace:Raycast(
						character2.UpperTorso.Position,
						createVector(0, -10, 0),
						raycastParams
					)

					if not raycastResult2 then
						return
					end

					p.CFrame = CFrame.new(raycastResult2.Position + createVector(0, 3, 0)) * CFrame.Angles(
						0,
						math.rad((random:NextNumber(-360, 360))),
						0
					)
					p.Size = createVector(0.1, 1.5, 0.1)
					p.Transparency = 0.5
					VFXUtil_Version2:cleanTween(TweenService:Create(
						p,
						TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						{
							Size = createVector(22.7325, 10.5, 26.25),
							Transparency = 1,
							CFrame = p.CFrame * CFrame.Angles(0, -11.344640137963141, 0)
						}
					)):Play()
					VFXUtil_Version2:addDebris(p, 0.4)
				end)

				for i = 1, 16 do
					v2.castRock(
						v5,
						CFrame.new(raycastResult.Position) * CFrame.Angles(0, math.rad(i * 22.5), 0) * CFrame.new(0, 0, -4.7),
						Vector3.new(
							random:NextNumber(1, 1.35),
							random:NextNumber(0.4, 0.7),
							random:NextNumber(0.9, 1.2)
						) * 2.2,
						function(instance)
							local _cframe = instance.CFrame
							instance.Position += createVector(0, -2.5, 0)
							local tween = TweenService:Create(
								instance,
								TweenInfo.new(
									random:NextNumber(0.15, 0.35),
									Enum.EasingStyle.Quad,
									Enum.EasingDirection.Out
								),
								{
									CFrame = CFrame.new(instance.Position + Vector3.new(0, random:NextNumber(2, 2.4), 0)) * instance.CFrame.Rotation * CFrame.Angles(math.rad((random:NextNumber(10, 20))), 0, 0)
								}
							)
							local tween2 = TweenService:Create(
								instance,
								TweenInfo.new(random:NextNumber(2, 3), Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
								{
									Position = instance.Position + Vector3.new(0, -random:NextNumber(2.5, 3.1), 0)
								}
							)
							VFXUtil_Version2:cleanTween(tween):Play()
							task.delay(2.5, function()
								VFXUtil_Version2:cleanTween(tween2):Play()
								task.delay(3, function()
									if v5.cache.destroyed then
										instance:Destroy()
									else
										v5.cache:add(instance)
									end
								end)
							end)
						end,
						raycastResult
					)
				end

				v2.colorParticleToRaycast(clone2.Smash, raycastResult)
				VFXUtil_Version2:emitExisting(clone2.Smash)
			end))
			table.insert(connections, track:GetMarkerReachedSignal("Expand"):Connect(function()
				VFXUtil_Version2:emitExisting(clone2.Expand)
			end))
			table.insert(connections, track:GetMarkerReachedSignal("Grab"):Connect(function()
				VFXUtil_Version2:emitExisting(clone2.Grab)
			end))
			table.insert(connections, track:GetMarkerReachedSignal("Hiss"):Connect(function()
				local head = character.HumanoidRootPart.Root.HumanoidRootNode.LowerTorso.UpperTorso.Head
				v2.createSound(funAdmin.Lina.SFX.Lina_5, character.Head)
				task.wait(0.6)
				VFXUtil_Version2:emitExisting(clone2.Hiss)
				local flag = true
				local clone3

				if v4 then
					clone3 = funAdmin.Lina.VFX.ScreenWind:Clone()
					clone3.Parent = folder
					VFXUtil_Version2:enableExisting(clone3, true)
					table.insert(clones, clone3)
				else
					clone3 = nil
				end

				task.delay(1.2, function()
					VFXUtil_Version2:enableExisting(clone3, false)
					task.delay(0.5, function()
						if clone3 then
							table.remove(clones, table.find(clones, clone3))
							clone3:Destroy()
						end
					end)
					flag = false
				end)

				while flag do
					BubbleModule.CreateBubble(
						folder,
						head.WorldCFrame * CFrame.new(0, 0, -0.2),
						createVector(0, 0, 0),
						3,
						createVector(8, 8, 8),
						0.2
					)
					task.wait(0.08)
				end
			end))
			table.insert(connections, track:GetMarkerReachedSignal("ZoomOut"):Connect(function()
				v2.createSound(funAdmin.Lina.SFX.Lina_1, character.HumanoidRootPart)
			end))
			table.insert(connections, track:GetMarkerReachedSignal("Land"):Connect(function()
				local raycastResult = workspace:Raycast(
					character2.UpperTorso.Position,
					createVector(0, -10, 0),
					raycastParams
				)

				if raycastResult then
					v2.colorParticleToRaycast(clone2.Land, raycastResult)
				end

				VFXUtil_Version2:emitExisting(clone2.Land)
			end))
			local flag = false

			local function disconnect()
				if flag then
					return
				end

				flag = true

				if v4 then
					renderSteppedConnection:Disconnect()
					clone:Destroy()
					CurrentCamera.CameraType = Enum.CameraType.Custom
					CurrentCamera.FieldOfView = 70
				end

				track:Stop(1.25)
				track2:Stop(0.5)

				if fn then
					fn()
				end

				for _, connection in pairs(connections) do
					connection:Disconnect()
				end
			end

			table.insert(connections, track:GetMarkerReachedSignal("Stop"):Connect(function()
				disconnect()
			end))
			caster.CharacterRemoving:Connect(disconnect)
			target.CharacterRemoving:Connect(disconnect)
		end,
		tunnelMovement = function(data)
			local caster = data.caster
			local _duration = data.duration
			local _sentAt = data.sentAt

			if not (caster and caster:GetAttribute("tunneling")) then
				return
			end

			local linearVelocity = Instance.new("LinearVelocity")
			linearVelocity.Parent = caster.HumanoidRootPart
			linearVelocity.Attachment0 = caster.HumanoidRootPart.RootRigAttachment
			linearVelocity.ForceLimitsEnabled = true
			linearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			linearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
			linearVelocity.MaxAxesForce = createVector(10000, 100, 10000)
			local alignOrientation = Instance.new("AlignOrientation")
			alignOrientation.Parent = caster.HumanoidRootPart
			alignOrientation.Attachment0 = caster.HumanoidRootPart.RootRigAttachment
			alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
			alignOrientation.Responsiveness = 20
			local flag = true
			task.spawn(function()
				while flag do
					local _lookVector = CurrentCamera.CFrame.LookVector
					local moveDirection

					if caster.Humanoid.MoveDirection.Magnitude > 0 then
						moveDirection = caster.Humanoid.MoveDirection
					else
						moveDirection = caster.HumanoidRootPart.CFrame.LookVector
					end

					alignOrientation.CFrame = alignOrientation.CFrame:Lerp(
						CFrame.lookAt(
							caster.HumanoidRootPart.Position,
							caster.HumanoidRootPart.Position + moveDirection
						),
						0.1
					)
					linearVelocity.VectorVelocity = linearVelocity.VectorVelocity:Lerp(moveDirection * 24, 0.045)
					task.wait(0.02)
				end
			end)
			local tunnelingChangedConnection = nil
			tunnelingChangedConnection = caster:GetAttributeChangedSignal("tunneling"):Connect(function()
				flag = false
				linearVelocity:Destroy()
				alignOrientation:Destroy()
				tunnelingChangedConnection:Disconnect()
			end)
		end,
		tunnel = function(p)
			if not v3.linaMorph then
				v3.linaMorph = {}
			end

			if not v3.linaMorph.rocks2 then
				v3.linaMorph.rocks2 = VFXUtil_Version2:cache()
			end

			local caster = p.caster
			local character = caster.Character
			local _sentAt = p.sentAt

			if not character:GetAttribute("tunneling") then
				return
			end

			local v4 = { part = funAdmin.Lina.VFX.Rock, cache = v3.linaMorph.rocks2 }
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = { character }
			local flag = true
			local v5 = false
			local clone = funAdmin.Lina.VFX:WaitForChild("Tunnel"):Clone()
			clone.Parent = folder
			local raycastResult = nil
			task.spawn(function()
				while flag do
					raycastResult = workspace:Raycast(
						character.PrimaryPart.Position,
						createVector(0, -35, 0),
						raycastParams
					)

					if raycastResult then
						VFXUtil_Version2:enableExisting(clone, true)
						clone.CFrame = CFrame.new(raycastResult.Position + createVector(0, 0.05, 0))
					else
						VFXUtil_Version2:enableExisting(clone, false)
					end

					if not v5 then
						v5 = true
						local clone2 = funAdmin.Lina.VFX.TunnelToggle:Clone()
						clone2.Parent = folder
						clone2.CFrame = CFrame.new(raycastResult.Position + createVector(0, 0.1, 0))
						VFXUtil_Version2:emitExisting(clone2)
						VFXUtil_Version2:addDebris(clone2, 5)

						if not LocalPlayer:GetAttribute("ReduceMotion") then
							cameraShaker:Shake(CameraShaker.Presets.Explosion)
						end

						BubbleModule.CreateBubble(
							folder,
							CFrame.new(raycastResult.Position),
							createVector(0, 0, 0),
							8,
							createVector(35, 35, 35),
							0.6
						)
					end

					task.wait()
				end
			end)
			task.spawn(function()
				while flag do
					local children = funAdmin.Lina.SFX.TunnelSFX:GetChildren()
					VFXUtil_Version2:spawnSoundOnPart(
						character.HumanoidRootPart,
						children[math.random(1, #children)],
						2
					)
					task.wait(0.15)
				end
			end)
			task.delay(1.6, function()
				while flag do
					local raycastResult2 = workspace:Raycast(
						character.HumanoidRootPart.Position,
						createVector(0, -10, 0),
						raycastParams
					)

					if raycastResult2 then
						local v6 = CFrame.new(raycastResult2.Position) * CFrame.Angles(
							math.rad((random:NextNumber(-360, 360))),
							math.rad((random:NextNumber(-360, 360))),
							(math.rad((random:NextNumber(-360, 360))))
						)
						local vector = Vector3.new(
							2.7 + random:NextNumber(-2, 2),
							2.7 + random:NextNumber(-2, 2),
							2.7 + random:NextNumber(-2, 2)
						)
						v2.castRock(v4, v6, vector, function(instance)
							local cframe = instance.CFrame
							instance.Position += createVector(0, -3, 0)
							local tween = TweenService:Create(
								instance,
								TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
								{ Position = cframe.Position }
							)
							local tween2 = TweenService:Create(
								instance,
								TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
								{
									Position = instance.Position + createVector(0, -3, 0)
								}
							)
							VFXUtil_Version2:cleanTween(tween):Play()
							task.delay(2.5, function()
								VFXUtil_Version2:cleanTween(tween2):Play()
								task.delay(2, function()
									if v4.cache.destroyed then
										instance:Destroy()
									else
										v4.cache:add(instance)
									end
								end)
							end)

							if
								(character.HumanoidRootPart.Position - CurrentCamera.CFrame.Position).Magnitude <= 25
								or caster == LocalPlayer and not LocalPlayer:GetAttribute("ReduceMotion")
							then
								cameraShaker:Shake(CameraShaker.Presets.Bump)
							end
						end, raycastResult2)
						task.wait(0.085)
					else
						task.wait()
					end
				end
			end)
			local tunnelingChangedConnection = nil
			tunnelingChangedConnection = character:GetAttributeChangedSignal("tunneling"):Connect(function()
				tunnelingChangedConnection:Disconnect()
				flag = false

				if raycastResult then
					local clone2 = funAdmin.Lina.VFX.TunnelToggle:Clone()
					clone2.Parent = folder
					clone2.CFrame = CFrame.new(raycastResult.Position + createVector(0, 0.1, 0))
					VFXUtil_Version2:emitExisting(clone2)
					VFXUtil_Version2:addDebris(clone2, 5)

					if not LocalPlayer:GetAttribute("ReduceMotion") then
						cameraShaker:Shake(CameraShaker.Presets.Explosion)
					end

					BubbleModule.CreateBubble(
						folder,
						CFrame.new(raycastResult.Position),
						createVector(0, 0, 0),
						8,
						createVector(35, 35, 35),
						0.6
					)
				end

				VFXUtil_Version2:enableExisting(clone, false)
				VFXUtil_Version2:addDebris(clone, 4)
			end)
		end
	},
	tomato = {
		throw = function(p)
			local _caster = p.caster
			local target = p.target
			local v4 = workspace.ActiveClones:FindFirstChild(target.Name) or target.Character

			if not (v4 and v4.PrimaryPart) then
				return
			end

			local primaryPart = v4.PrimaryPart
			local _, _ = v4:GetBoundingBox()

			for _ = 1, v.tomato.TOMATOES_TO_THROW do
				task.delay(random:NextNumber(0, 3.5), function()
					local maid = Janitor.new()
					local clone = v.tomato.TomatoPart:Clone()
					clone.Anchored = true
					clone.CanCollide = false
					clone.Parent = workspace
					local v5 = math.rad((random:NextNumber(0, 360)))
					local number = random:NextNumber(18, 26)
					local number2 = random:NextNumber(6, 10)
					local vector = Vector3.new(math.cos(v5) * number, number2, math.sin(v5) * number)
					local position = primaryPart.Position + vector
					clone.Position = position
					local cframe = CFrame.lookAt(position, primaryPart.Position)
					local unit = Vector3.new(random:NextNumber(), random:NextNumber(), random:NextNumber()).Unit
					local v6 = random:NextNumber(6.283185307179586, 18.84955592153876) / v.tomato.HOMING_DURATION

					local function getTargetPoint() -- 2 equivalent calls inferred from this helper
						local primaryPart2 = v4.PrimaryPart

						if primaryPart2 then
							return primaryPart2.Position
						end

						return primaryPart.Position
					end

					local targetPoint = getTargetPoint() -- inferred equivalent call
					local v7 = targetPoint
					local v8 = (position + targetPoint) / 2 + (targetPoint - position):Cross(createVector(0, 1, 0)).Unit * random:NextNumber(10, 14)
					maid:Add(function()
						clone.Transparency = 1

						for _, emitter in clone:GetDescendants() do
							if emitter:IsA("ParticleEmitter") then
								emitter:Emit(emitter:GetAttribute("EmitCount") or 1)
							end
						end

						Sound.byName("Tomato")({
							Parent = clone,
							Volume = random:NextNumber(0.55, 0.8)
						})
						task.delay(2, function()
							clone:Destroy()
						end)
					end)

					local function ease(p2: number) -- 1 equivalent call inferred from this helper
						return p2 > 0.5 and p2 * 2 * p2 or (4 - p2 * 2) * p2 + -1
					end

					local now = tick()
					maid:Add(RunService.Heartbeat:Connect(function()
						local now2 = tick()
						local v9 = math.clamp((now2 - now) / v.tomato.HOMING_DURATION, 0, 1)
						local v10 = ease(v9) -- inferred equivalent call
						local targetPoint2 = getTargetPoint() -- inferred equivalent call
						v7 = v7:Lerp(targetPoint2, 0.15)
						local v11 = (1 - v10) ^ 2
						local v12 = (1 - v10) * 2 * v10
						local v13 = v10 ^ 2
						local v14 = v11 * position + v12 * v8 + v13 * v7
						local cframe2 = CFrame.fromAxisAngle(unit, v6 * (now2 - now))
						clone.CFrame = CFrame.new(v14) * cframe2 * cframe.Rotation

						if (v14 - v7).Magnitude <= v.tomato.PROXIMITY_THRESHOLD or v9 >= 1 then
							maid:Destroy()
						end
					end))
					task.delay(v.tomato.HOMING_DURATION + 2, function()
						if Janitor.Is(maid) then
							maid:Destroy()
						end
					end)
				end)
			end
		end
	},
	largeFart = {
		fart = function(p)
			local _caster = p.caster
			local target = p.target

			if not (target and target.PrimaryPart) then
				return
			end

			local humanoid = target:FindFirstChild("Humanoid")

			if not (humanoid and humanoid:FindFirstChild("Animator")) then
				return
			end

			local track = humanoid.Animator:LoadAnimation(funAdmin.LargeFart.FartAnim)
			track:Play()
			track:AdjustSpeed(4)
			VFXUtil_Version2:spawnSoundOnPart(target.HumanoidRootPart, funAdmin.LargeFart.Scream, 15)
			v2.toggleFace(target.Head, false)
			local face = v2.createFace(target.Head, "rbxassetid://85037001118055")
			local clone = funAdmin.LargeFart.TorsoFart:Clone()
			clone.Parent = target.LowerTorso
			VFXUtil_Version2:enableExisting(clone, true)
			local clone2 = funAdmin.LargeFart.GroundFart:Clone()
			clone2.Parent = folder
			clone2.Weld.Part0 = target.HumanoidRootPart
			VFXUtil_Version2:enableExisting(clone2, true)
			local flag = true
			local children = funAdmin.LargeFart.Farts:GetChildren()
			task.spawn(function()
				while flag do
					VFXUtil_Version2:spawnSoundOnPart(clone2, children[math.random(1, #children)], 6)

					if
						(target:GetPivot().Position - workspace.CurrentCamera.CFrame.Position).Magnitude <= 35
						and not LocalPlayer:GetAttribute("ReduceMotion")
					then
						cameraShaker:Shake(CameraShaker.Presets.ExplosionSmall)
					end

					if target and target.Parent and clone2 and clone2.Parent then
						task.wait(0.15)
					else
						break
					end
				end
			end)
			task.delay(6.75, function()
				flag = false
				VFXUtil_Version2:enableExisting(clone, false)
				VFXUtil_Version2:enableExisting(clone2, false)
				VFXUtil_Version2:addDebris(clone, 2)
				VFXUtil_Version2:addDebris(clone2, 3)
				face:Destroy()
				track:Stop()
				v2.toggleFace(target.Head, true)
			end)
		end
	},
	explode = {
		explode = function(p)
			local target = p.target
			local pivot = p.pivot

			if not (target and target.PrimaryPart) then
				return
			end

			v2.emitParticle(funAdmin.PassTheBomb.Explode, pivot, 1, folder)

			if
				(target:GetPivot().Position - workspace.CurrentCamera.CFrame.Position).Magnitude <= 35
				and not LocalPlayer:GetAttribute("ReduceMotion")
			then
				cameraShaker:Shake(CameraShaker.Presets.Explosion)
			end

			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = { target:GetDescendants() }

			local function launch(clone, p2, p3)
				local vector = Vector3.new(random:NextNumber(-6, 6), 0, random:NextNumber(-6, 6))
				local raycastResult = workspace:Raycast(
					pivot.Position + vector,
					createVector(-0, -25, -0),
					raycastParams
				)

				if raycastResult then
					local number = random:NextNumber(1, 2)
					local number2 = random:NextNumber(1, 2)
					v2.debrisPart(
						clone,
						CFrame.new(raycastResult.Position + createVector(0, 1, 0)),
						Vector3.new(number, number2, number),
						p3,
						p2,
						Vector3.new(
							random:NextNumber(-1.5, 1.5),
							random:NextNumber(0.5, 2),
							random:NextNumber(-1.5, 1.5)
						),
						random:NextNumber(15, 25),
						raycastResult.Instance.Color,
						raycastResult.Instance.Material,
						folder
					)
				end
			end

			for _ = 1, 10 do
				launch(funAdmin.PassTheBomb.ExplosionDebris1:Clone(), true, random:NextNumber(2, 3))
			end

			for _ = 1, 8 do
				launch(funAdmin.PassTheBomb.ExplosionDebris2:Clone(), false, random:NextNumber(1, 1.5))
			end
		end,
		flamethrowerFirePlayer = function(p)
			local target = p.target
			local duration = p.duration

			if not (target and duration and target:FindFirstChild("HumanoidRootPart")) then
				return
			end

			local clone = funAdmin.Flamethrower.PlayerOnFire:Clone()
			clone.Parent = target.HumanoidRootPart
			VFXUtil_Version2:enableExisting(clone, true)
			VFXUtil_Version2:emitExisting(clone.Emit)
			clone.femalescream:Play()

			if
				LocalPlayer == Players:GetPlayerFromCharacter(target)
				and not LocalPlayer:GetAttribute("ReduceMotion")
			then
				cameraShaker:Shake(CameraShaker.Presets.Explosion)
			end

			task.delay(duration, function()
				VFXUtil_Version2:enableExisting(clone, false)
				VFXUtil_Version2:addDebris(clone, 3)
			end)
		end,
		flamethrowerFire = function(p)
			if not v3.explode then
				v3.explode = { objectFirePositions = {}, fireCache = VFXUtil_Version2:cache() }
			end

			local position = p.position
			local duration = p.duration

			if not (position and duration) then
				return
			end

			for _, objectFirePosition in pairs(v3.explode.objectFirePositions) do
				if (objectFirePosition - position).Magnitude <= 3 then
					return
				end
			end

			local v4 = v3.explode.fireCache:get() or funAdmin.Flamethrower.PositionOnFire:Clone()
			v4.Parent = folder
			v4.WorldPosition = position
			VFXUtil_Version2:enableExisting(v4, true)
			task.delay(duration, function()
				VFXUtil_Version2:enableExisting(v4, false)
				task.delay(3, function()
					v3.explode.fireCache:add(v4)
				end)
			end)
			table.insert(v3.explode.objectFirePositions, position)
			task.delay(duration, function()
				table.remove(v3.explode.objectFirePositions, table.find(v3.explode.objectFirePositions, position))
			end)
		end
	},
	drag = {
		drag = function(data)
			if not v3.drag then
				v3.drag = { rocks = VFXUtil_Version2:cache() }
			end

			local caster = data.caster
			local target = data.target
			local duration = data.duration
			local sentAt = data.sentAt
			local lessIntense = data.lessIntense
			local v4 = workspace:GetServerTimeNow() - sentAt

			if not caster or not target or not duration or not sentAt or duration <= v4 then
				return
			end

			local v5 = duration - v4
			local v6 = { part = funAdmin.Drag.Rock, cache = v3.drag.rocks }
			local clone = funAdmin.Drag.DragPlayerVFX:Clone()
			clone.Parent = caster.HumanoidRootPart
			VFXUtil_Version2:enableExisting(clone, true)
			local clone2 = funAdmin.Drag.DragVictimVFX:Clone()
			clone2.Parent = target.HumanoidRootPart
			VFXUtil_Version2:enableExisting(clone2, true)
			local clone3 = funAdmin.Drag.RunWind:Clone()
			clone3.Parent = folder
			clone3.WindWeld.Part0 = caster.HumanoidRootPart
			clone3.WindWeld.Part1 = clone3
			VFXUtil_Version2:enableExisting(clone3, true)
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = { caster, target }
			local flag = true
			task.spawn(function()
				if lessIntense then
					return
				end

				while flag do
					local raycastResult = workspace:Raycast(
						caster.HumanoidRootPart.Position,
						createVector(0, -10, 0),
						raycastParams
					)

					if raycastResult then
						v2.colorParticleToRaycast(clone, raycastResult)
						v2.colorParticleToRaycast(clone2, raycastResult)
						local v7 = CFrame.new(raycastResult.Position) * caster.HumanoidRootPart.CFrame.Rotation
						v2.castRock(
							v6,
							v7 * CFrame.new(-1.5, -0.2, -3) * CFrame.Angles(
								math.rad((random:NextNumber(-25, 25))),
								0,
								(math.rad((random:NextNumber(-360, 360))))
							),
							createVector(0.75, 1.125, 3),
							function(instance)
								local cframe = instance.CFrame
								instance.Position += createVector(0, -3, 0)
								local tween = TweenService:Create(
									instance,
									TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
									{ Position = cframe.Position }
								)
								local tween2 = TweenService:Create(
									instance,
									TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
									{
										Position = instance.Position + createVector(0, -3, 0)
									}
								)
								VFXUtil_Version2:cleanTween(tween):Play()
								task.delay(2.5, function()
									VFXUtil_Version2:cleanTween(tween2):Play()
									task.delay(2, function()
										if v6.cache.destroyed then
											instance:Destroy()
										else
											v6.cache:add(instance)
										end
									end)
								end)
							end,
							raycastResult
						)
						v2.castRock(
							v6,
							v7 * CFrame.new(1.5, -0.2, -3) * CFrame.Angles(
								math.rad((random:NextNumber(-25, 25))),
								0,
								(math.rad((random:NextNumber(-360, 360))))
							),
							createVector(0.75, 1.125, 3),
							function(instance)
								local cframe = instance.CFrame
								instance.Position += createVector(0, -3, 0)
								local tween = TweenService:Create(
									instance,
									TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
									{ Position = cframe.Position }
								)
								local tween2 = TweenService:Create(
									instance,
									TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
									{
										Position = instance.Position + createVector(0, -3, 0)
									}
								)
								VFXUtil_Version2:cleanTween(tween):Play()
								task.delay(2.5, function()
									VFXUtil_Version2:cleanTween(tween2):Play()
									task.delay(2, function()
										if v6.cache.destroyed then
											instance:Destroy()
										else
											v6.cache:add(instance)
										end
									end)
								end)
							end,
							raycastResult
						)
						task.wait(0.1)
					else
						task.wait()
					end
				end
			end)
			task.spawn(function()
				if lessIntense then
					return
				end

				while flag do
					local clone4 = funAdmin.Drag.PushSFX:GetChildren()[math.random(1, #funAdmin.Drag.PushSFX:GetChildren())]:Clone()
					clone4.Parent = clone
					clone4:Play()
					task.delay(3, function()
						if clone4 and clone4.Parent then
							clone4:Destroy()
						end
					end)

					if
						Players:GetPlayerFromCharacter(caster) == LocalPlayer
						or Players:GetPlayerFromCharacter(target) == LocalPlayer
						and not LocalPlayer:GetAttribute("ReduceMotion")
					then
						cameraShaker:Shake(CameraShaker.Presets.ExplosionSmall)
					end

					task.wait(0.3)
				end
			end)
			task.delay(v5, function()
				flag = false
				VFXUtil_Version2:enableExisting(clone, false)
				VFXUtil_Version2:enableExisting(clone2, false)
				VFXUtil_Version2:enableExisting(clone3, false)
				VFXUtil_Version2:addDebris(clone, 3)
				VFXUtil_Version2:addDebris(clone2, 3)
				VFXUtil_Version2:addDebris(clone3, 3)
			end)
		end,
		forceMove = function(data)
			local caster = data.caster
			local duration = data.duration
			local sentAt = data.sentAt
			local v4 = workspace:GetServerTimeNow() - sentAt

			if not caster or not duration or not sentAt or duration <= v4 then
				return
			end

			local linearVelocity = Instance.new("LinearVelocity")
			linearVelocity.Parent = caster.HumanoidRootPart
			linearVelocity.Attachment0 = caster.HumanoidRootPart.RootRigAttachment
			linearVelocity.ForceLimitsEnabled = true
			linearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			linearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
			linearVelocity.MaxAxesForce = createVector(10000, 100, 10000)
			local alignOrientation = Instance.new("AlignOrientation")
			alignOrientation.Parent = caster.HumanoidRootPart
			alignOrientation.Attachment0 = caster.HumanoidRootPart.RootRigAttachment
			alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
			alignOrientation.Responsiveness = 20
			local flag = true
			task.spawn(function()
				while flag do
					local _lookVector = CurrentCamera.CFrame.LookVector
					local moveDirection

					if caster.Humanoid.MoveDirection.Magnitude > 0 then
						moveDirection = caster.Humanoid.MoveDirection
					else
						moveDirection = caster.HumanoidRootPart.CFrame.LookVector
					end

					alignOrientation.CFrame = alignOrientation.CFrame:Lerp(
						CFrame.lookAt(
							caster.HumanoidRootPart.Position,
							caster.HumanoidRootPart.Position + moveDirection
						),
						0.1
					)
					linearVelocity.VectorVelocity = linearVelocity.VectorVelocity:Lerp(moveDirection * 24, 0.045)
					task.wait(0.02)
				end
			end)
			local v5 = duration - v4
			task.delay(v5, function()
				flag = false
				linearVelocity:Destroy()
				alignOrientation:Destroy()
			end)
		end,
		headSmash = function(data)
			local caster = data.caster
			local target = data.target
			local lessIntense = data.lessIntense
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = { caster, target }
			local raycastResult = workspace:Raycast(target.Head.Position, createVector(0, -10, 0), raycastParams)

			if not (caster and target and raycastResult) then
				return
			end

			local v4 = { part = funAdmin.Drag.Rock, cache = v3.drag.rocks }

			if not lessIntense then
				for i = 1, 9 do
					v2.castRock(
						v4,
						CFrame.new(raycastResult.Position) * CFrame.Angles(0, math.rad(i * 40), 0) * CFrame.new(0, 0, -2.3),
						Vector3.new(
							random:NextNumber(1, 1.35),
							random:NextNumber(0.4, 0.7),
							random:NextNumber(0.9, 1.2)
						) * 2.2,
						function(instance)
							local _cframe = instance.CFrame
							instance.Position += Vector3.new(0, -random:NextNumber(2.5, 3.1), 0)
							local tween = TweenService:Create(
								instance,
								TweenInfo.new(
									random:NextNumber(0.15, 0.35),
									Enum.EasingStyle.Quad,
									Enum.EasingDirection.Out
								),
								{
									CFrame = CFrame.new(instance.Position + createVector(0, 2.3, 0)) * instance.CFrame.Rotation * CFrame.Angles(math.rad((random:NextNumber(10, 20))), 0, 0)
								}
							)
							local tween2 = TweenService:Create(
								instance,
								TweenInfo.new(random:NextNumber(2, 3), Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
								{
									Position = instance.Position + Vector3.new(0, -random:NextNumber(2.5, 3.1), 0)
								}
							)
							VFXUtil_Version2:cleanTween(tween):Play()
							task.delay(2.5, function()
								VFXUtil_Version2:cleanTween(tween2):Play()
								task.delay(3, function()
									if v4.cache.destroyed then
										instance:Destroy()
									else
										v4.cache:add(instance)
									end
								end)
							end)
						end,
						raycastResult
					)
				end
			end

			local clone = funAdmin.Drag.HeadSmash1:Clone()
			clone.Parent = folder
			clone.Position = raycastResult.Position + createVector(0, 0.1, 0)
			v2.colorParticleToRaycast(clone, raycastResult)
			VFXUtil_Version2:emitExisting(clone)
			VFXUtil_Version2:addDebris(clone, 3)
			local clone2 = funAdmin.Drag.HeadSmash2:Clone()
			clone2.Parent = target.Head
			VFXUtil_Version2:emitExisting(clone2)
			VFXUtil_Version2:addDebris(clone2, 3)
			local v5 = VFXUtil_Version2:highlight(false)
			v5:setParent(target.Head)
			v5.highlight.OutlineTransparency = 1
			v5:setColor(Color3.fromRGB(255, 255, 255))
			v5:ping(TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), {
				FillTransparency = 0
			})
			v5:destroy(0.3)
			VFXUtil_Version2:tweenMesh(funAdmin.Drag.SmashMesh, folder, function(p)
				p.CFrame = CFrame.new(raycastResult.Position) * CFrame.Angles(
					0,
					math.rad((random:NextNumber(-360, 360))),
					0
				)
				p.Size = createVector(0.1, 4, 0.1)
				VFXUtil_Version2:cleanTween(TweenService:Create(
					p,
					TweenInfo.new(0.15, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Size = createVector(4.33, 2.1, 5), Transparency = 1 }
				)):Play()
				VFXUtil_Version2:addDebris(p, 0.15)
			end)
			VFXUtil_Version2:tweenMesh(funAdmin.Drag.SmashMesh, folder, function(p)
				p.CFrame = CFrame.new(raycastResult.Position) * CFrame.Angles(
					0,
					math.rad((random:NextNumber(-360, 360))),
					0
				)
				p.Size = createVector(0.1, 4, 0.1)
				VFXUtil_Version2:cleanTween(TweenService:Create(
					p,
					TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Size = createVector(8.66, 4.2, 10), Transparency = 1 }
				)):Play()
				VFXUtil_Version2:addDebris(p, 0.25)
			end)

			if
				Players:GetPlayerFromCharacter(caster) == LocalPlayer
				or Players:GetPlayerFromCharacter(target) == LocalPlayer
				and not LocalPlayer:GetAttribute("ReduceMotion")
			then
				cameraShaker:Shake(CameraShaker.Presets.Explosion)
			end
		end
	},
	humanTornado = {
		swing = function(data)
			local caster = data.caster
			local target = data.target
			local duration = data.duration
			local sentAt = data.sentAt
			local lessIntense = data.lessIntense
			local v4 = workspace:GetServerTimeNow() - sentAt

			if not caster or not target or not duration or not sentAt or duration <= v4 then
				return
			end

			local v5 = duration - v4
			local clone = funAdmin.HumanTornado.Wind:Clone()
			clone.Parent = folder
			clone.WindWeld.Part0 = caster.HumanoidRootPart
			VFXUtil_Version2:enableExisting(clone, true)
			local clone2 = funAdmin.HumanTornado.MovePlayerVFX:Clone()
			clone2.Parent = caster.HumanoidRootPart
			VFXUtil_Version2:enableExisting(clone2, true)
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = { caster, target }
			local flag = true
			task.spawn(function()
				if lessIntense then
					return
				end

				while flag do
					clone.WindWeld.C0 *= CFrame.Angles(0, 0.08726646259971647, 0)
					local raycastResult = workspace:Raycast(
						caster.HumanoidRootPart.Position,
						createVector(0, -10, 0),
						raycastParams
					)

					if raycastResult then
						v2.colorParticleToRaycast(clone, raycastResult)
						v2.colorParticleToRaycast(clone2, raycastResult)
						task.wait(0.1)
					else
						task.wait()
					end
				end
			end)
			task.spawn(function()
				if lessIntense or LocalPlayer:GetAttribute("ReduceMotion") then
					return
				end

				while flag do
					if
						LocalPlayer:GetAttribute("ReduceMotion")
						and (Players:GetPlayerFromCharacter(caster) == LocalPlayer or Players:GetPlayerFromCharacter(target) == LocalPlayer and not LocalPlayer:GetAttribute("ReduceMotion"))
					then
						cameraShaker:Shake(CameraShaker.Presets.ExplosionSmall)
					end

					task.wait(0.3)
				end
			end)
			task.delay(v5, function()
				flag = false
				VFXUtil_Version2:enableExisting(clone, false)
				VFXUtil_Version2:enableExisting(clone2, false)
				VFXUtil_Version2:addDebris(clone, 3)
				VFXUtil_Version2:addDebris(clone2, 3)
			end)
		end,
		forceMove = function(data)
			local caster = data.caster
			local duration = data.duration
			local sentAt = data.sentAt
			local v4 = workspace:GetServerTimeNow() - sentAt

			if not caster or not duration or not sentAt or duration <= v4 then
				return
			end

			local linearVelocity = Instance.new("LinearVelocity")
			linearVelocity.Parent = caster.HumanoidRootPart
			linearVelocity.Attachment0 = caster.HumanoidRootPart.RootRigAttachment
			linearVelocity.ForceLimitsEnabled = true
			linearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			linearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
			linearVelocity.MaxAxesForce = createVector(10000, 100, 10000)
			local alignOrientation = Instance.new("AlignOrientation")
			alignOrientation.Parent = caster.HumanoidRootPart
			alignOrientation.Attachment0 = caster.HumanoidRootPart.RootRigAttachment
			alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
			alignOrientation.Responsiveness = 30
			local flag = true
			task.spawn(function()
				while flag do
					local _lookVector = CurrentCamera.CFrame.LookVector
					local v5 = not (caster.Humanoid.MoveDirection.Magnitude > 0) and createVector(0, 0, 0)
						or caster.Humanoid.MoveDirection
					alignOrientation.CFrame = alignOrientation.CFrame:Lerp(
						CFrame.lookAt(
							caster.HumanoidRootPart.Position,
							(caster.HumanoidRootPart.CFrame * CFrame.new(-7, 0, -2)).Position
						),
						0.3
					)
					linearVelocity.VectorVelocity = linearVelocity.VectorVelocity:Lerp(v5 * 5, 0.035)
					task.wait(0.01)
				end
			end)
			local v5 = duration - v4
			task.delay(v5, function()
				flag = false
				linearVelocity:Destroy()
				alignOrientation:Destroy()
			end)
		end,
		windBlast = function(data)
			local caster = data.caster
			local target = data.target
			local _lessIntense = data.lessIntense
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = { caster, target }
			local raycastResult = workspace:Raycast(
				target.HumanoidRootPart.Position,
				createVector(0, -10, 0),
				raycastParams
			)

			if not (caster and target and raycastResult) then
				return
			end

			local clone = funAdmin.HumanTornado.WindBlast:Clone()
			clone.Parent = folder
			clone.CFrame = caster.HumanoidRootPart.CFrame
			VFXUtil_Version2:emitExisting(clone)
			VFXUtil_Version2:addDebris(clone, 3)
			VFXUtil_Version2:tweenMesh(funAdmin.HumanTornado.Wind1, folder, function(p)
				p.CFrame = CFrame.new(raycastResult.Position + createVector(0, 0.5, 0)) * CFrame.Angles(
					0,
					math.rad((random:NextNumber(-360, 360))),
					0
				)
				p.Size = createVector(0.1, 4, 0.1)
				VFXUtil_Version2:cleanTween(TweenService:Create(
					p,
					TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{
						Size = createVector(18.4025, 8.924999, 21.25),
						Transparency = 1
					}
				)):Play()
				VFXUtil_Version2:addDebris(p, 0.3)
			end)
			VFXUtil_Version2:tweenMesh(funAdmin.HumanTornado.Wind1, folder, function(p)
				p.CFrame = CFrame.new(raycastResult.Position + createVector(0, 0.5, 0)) * CFrame.Angles(
					0,
					math.rad((random:NextNumber(-360, 360))),
					0
				)
				p.Size = createVector(0.25, 10, 0.25)
				p.Transparency = 0.85
				VFXUtil_Version2:cleanTween(TweenService:Create(
					p,
					TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{
						Size = createVector(30.31, 14.699999, 35),
						Transparency = 1
					}
				)):Play()
				VFXUtil_Version2:addDebris(p, 0.4)
			end)
			VFXUtil_Version2:tweenMesh(funAdmin.HumanTornado.Wind2, folder, function(p)
				p.CFrame = CFrame.new(raycastResult.Position + createVector(0, 5, 0)) * CFrame.Angles(
					0,
					math.rad((random:NextNumber(-360, 360))),
					0
				)
				p.Size = createVector(0.1, 1.5, 0.1)
				p.Transparency = 0.5
				VFXUtil_Version2:cleanTween(TweenService:Create(
					p,
					TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{
						Size = createVector(22.7325, 10.5, 26.25),
						Transparency = 1,
						CFrame = p.CFrame * CFrame.Angles(0, -11.344640137963141, 0)
					}
				)):Play()
				VFXUtil_Version2:addDebris(p, 0.4)
			end)

			if
				Players:GetPlayerFromCharacter(caster) == LocalPlayer
				or Players:GetPlayerFromCharacter(target) == LocalPlayer
				and not LocalPlayer:GetAttribute("ReduceMotion")
			then
				cameraShaker:Shake(CameraShaker.Presets.ExplosionSmall)
			end
		end,
		release = function(p)
			local caster = p.caster
			local target = p.target

			if not (caster and target) then
				return
			end

			local clone = funAdmin.HumanTornado.Release:Clone()
			clone.Parent = target.HumanoidRootPart
			VFXUtil_Version2:emitExisting(clone)
			VFXUtil_Version2:addDebris(clone, 3)
			local v4 = VFXUtil_Version2:highlight(false)
			v4:setParent(target)
			v4.highlight.OutlineTransparency = 1
			v4:setColor(Color3.fromRGB(255, 255, 255))
			v4:ping(TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), {
				FillTransparency = 0
			})
			v4:destroy(0.4)

			if
				Players:GetPlayerFromCharacter(caster) == LocalPlayer
				or Players:GetPlayerFromCharacter(target) == LocalPlayer
				and not LocalPlayer:GetAttribute("ReduceMotion")
			then
				cameraShaker:Shake(CameraShaker.Presets.Explosion)
			end
		end
	},
	murderMystery = {
		startGame = function(p)
			local role = p.role
			local countdown = p.countdown
			local murderMysteryUI = LocalPlayer.PlayerGui:FindFirstChild("MurderMysteryUI")

			local function new() -- 2 equivalent calls inferred from this helper
				murderMysteryUI = funAdmin.MurderMystery.MurderMysteryUI:Clone()
				murderMysteryUI.Parent = LocalPlayer.PlayerGui
			end

			if murderMysteryUI then
				if murderMysteryUI:GetAttribute("Finished") then
					local v4 = nil

					for _, child in pairs(murderMysteryUI:GetChildren()) do
						if child.Name ~= "MurderMysteryUI" or child:GetAttribute("Finished") then
							continue
						end

						v4 = child
						break
					end

					if not v4 then
						new() -- inferred equivalent call
					end
				end
			else
				new() -- inferred equivalent call
			end

			local v4 = { "Innocent", "Murderer", "Sheriff" }
			local serverTimeNow = workspace:GetServerTimeNow()
			local flag = false
			local finishedChangedConnection = nil
			task.spawn(function()
				murderMysteryUI.MM.Select.Visible = true
				murderMysteryUI.MM.Select.WeaponIn.Text = "Your chance of being Murderer/Sheriff is " .. 100 / #Players:GetPlayers() .. "%"
				local v5 = 1

				while not flag do
					murderMysteryUI.MM.Select.Role.Text = v4[v5]
					murderMysteryUI.MM.Select.Role.TextColor3 = v.murderMystery.roleColors[v4[v5]]
					local clone = funAdmin.MurderMystery.SFX.RolePicker:Clone()
					clone.Parent = LocalPlayer
					clone:Play()
					task.delay(0.5, function()
						clone:Destroy()
					end)
					task.wait(0.1)
					v5 = v5 == #v4 and 1 or v5 + 1
					local serverTimeNow2 = workspace:GetServerTimeNow()

					if serverTimeNow + 3 <= serverTimeNow2 then
						break
					end
				end

				murderMysteryUI.MM.Select.Role.Text = role
				murderMysteryUI.MM.Select.Role.TextColor3 = v.murderMystery.roleColors[role]
				local clone = funAdmin.MurderMystery.SFX.Selected:Clone()
				clone.Parent = LocalPlayer
				clone:Play()
				task.delay(3, function()
					clone:Destroy()
				end)

				for i = 1, countdown do
					if flag then
						break
					end

					local v6 = role == "Murderer" and "You will receive a knife in "
						or role == "Sheriff" and "You will receive a gun in "
						or "Game starts in "
					murderMysteryUI.MM.Select.WeaponIn.Text = v6 .. countdown - i .. " seconds!"
					task.wait(1)
				end

				murderMysteryUI.MM.Select.Visible = false
				finishedChangedConnection:Disconnect()
			end)
			finishedChangedConnection = murderMysteryUI:GetAttributeChangedSignal("Finished"):Connect(function()
				if not murderMysteryUI:GetAttribute("Finished") then
					return
				end

				flag = true
			end)
		end,
		castTimer = function(p)
			local sentAt = p.sentAt
			local v4 = p.duration - (workspace:GetServerTimeNow() - sentAt)

			if v4 < 0 then
				return
			end

			local clone = funAdmin.MurderMystery.MM2ATMOSPHERE:Clone()
			clone.Parent = game:GetService("Lighting")
			local clone2 = funAdmin.MurderMystery.SFX.PowerDown:Clone()
			clone2.Parent = LocalPlayer
			clone2:Play()
			task.delay(4, function()
				clone2:Destroy()
			end)
			local value = workspace:WaitForChild("Music Player").CurrentSong.Value
			local soundId

			if value then
				soundId = value.SoundId
				value.SoundId = funAdmin.MurderMystery.SFX.Music.SoundId
			else
				soundId = nil
			end

			local murderMysteryUI = LocalPlayer.PlayerGui:FindFirstChild("MurderMysteryUI")

			local function new() -- 2 equivalent calls inferred from this helper
				murderMysteryUI = funAdmin.MurderMystery.MurderMysteryUI:Clone()
				murderMysteryUI.Parent = LocalPlayer.PlayerGui
			end

			if murderMysteryUI then
				if murderMysteryUI:GetAttribute("Finished") then
					local v5 = nil

					for _, child in pairs(murderMysteryUI:GetChildren()) do
						if child.Name ~= "MurderMysteryUI" or child:GetAttribute("Finished") then
							continue
						end

						v5 = child
						break
					end

					if not v5 then
						new() -- inferred equivalent call
					end
				end
			else
				new() -- inferred equivalent call
			end

			murderMysteryUI.MM.Duration.Visible = true
			local flag = false
			local finishedChangedConnection = nil
			task.spawn(function()
				for i = 1, v4 do
					if flag then
						break
					end

					murderMysteryUI.MM.Duration.Duration.Text = "Time Left: " .. math.ceil(v4 - i) .. "s"
					task.wait(1)
				end

				finishedChangedConnection:Disconnect()
				murderMysteryUI.MM.Duration.Visible = false
				clone:Destroy()

				if value then
					value.SoundId = soundId
				end
			end)
			finishedChangedConnection = murderMysteryUI:GetAttributeChangedSignal("Finished"):Connect(function()
				if not murderMysteryUI:GetAttribute("Finished") then
					return
				end

				flag = true
			end)
		end,
		finishMatch = function(p)
			local winner = p.winner
			local murderMysteryUI = LocalPlayer.PlayerGui:FindFirstChild("MurderMysteryUI")

			if not murderMysteryUI then
				return
			end

			murderMysteryUI:SetAttribute("Finished", true)
			murderMysteryUI.MM.TeamWin.Visible = true
			murderMysteryUI.MM.TeamWin.Role.Text = winner
			murderMysteryUI.MM.TeamWin.Role.TextColor3 = v.murderMystery.roleColors[winner]
			task.delay(3, function()
				murderMysteryUI:Destroy()
			end)
		end,
		shootGun = function(data)
			local tool = data.Tool
			local hitPosition = data.hitPosition
			local victim = data.victim
			local clone = funAdmin.MurderMystery.Bullet:Clone()
			clone.Parent = folder
			clone.CFrame = CFrame.new(tool.Handle.Attachment0.WorldPosition)
			local v4 = (hitPosition - tool.Handle.Attachment0.WorldPosition).Magnitude / 350
			local tween = TweenService:Create(clone, TweenInfo.new(v4, Enum.EasingStyle.Linear), {
				CFrame = CFrame.new(hitPosition)
			})
			VFXUtil_Version2:cleanTween(tween):bindTo(function()
				VFXUtil_Version2:addDebris(clone, 2)
			end)
			tween:Play()

			if victim and victim.Character and victim.Character:FindFirstChild("HumanoidRootPart") then
				local clone2 = funAdmin.MurderMystery.BulletWin:Clone()
				clone2.Parent = victim.Character.HumanoidRootPart
				VFXUtil_Version2:enableExisting(clone2, true)
				task.delay(1.25, function()
					VFXUtil_Version2:enableExisting(clone2, false)
					VFXUtil_Version2:addDebris(clone2, 2)
				end)
			end
		end,
		stabKnife = function(p)
			local victim = p.victim

			if victim and victim.Character and victim.Character:FindFirstChild("HumanoidRootPart") then
				local clone = funAdmin.MurderMystery.KnifeWin:Clone()
				clone.Parent = victim.Character.HumanoidRootPart
				VFXUtil_Version2:enableExisting(clone, true)
				task.delay(1.25, function()
					VFXUtil_Version2:enableExisting(clone, false)
					VFXUtil_Version2:addDebris(clone, 2)
				end)
			end
		end,
		showInventoryBar = function(flag: boolean)
			local StarterGui = game:GetService("StarterGui")
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, flag)
		end,
		pingPlayers = function(items)
			for _, item in pairs(items) do
				local character = item.Character

				if not (character and character:GetAttribute("MM")) then
					continue
				end

				local highlight = Instance.new("Highlight")
				highlight.FillColor = Color3.fromRGB(255, 0, 0)
				highlight.OutlineTransparency = 1
				highlight.FillTransparency = 1
				TweenService:Create(
					highlight,
					TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
					{ FillTransparency = 0.4 }
				):Play()
				task.delay(2, function()
					highlight:Destroy()
				end)
				highlight.Parent = character
			end
		end
	}
}
return FunAdmin