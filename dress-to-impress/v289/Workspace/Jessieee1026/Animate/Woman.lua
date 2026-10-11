local createVector = vector.create
local value = script:WaitForChild("Configuration"):WaitForChild("Character").Value or script.Parent
local humanoid = value:WaitForChild("Humanoid")
local animator = humanoid:WaitForChild("Animator")
local v = "Standing"
local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserNoUpdateOnLoop")
end)
local v2 = success and result
local success2, result2 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserAnimateScaleRun")
end)
local v3 = success2 and result2

local function getRigScale()
	if v3 then
		return value:GetScale()
	end

	return 1
end

local ScaleDampeningPercent = script:FindFirstChild("ScaleDampeningPercent")
local v4 = ""
local v5 = nil
local track = nil
local keyframeReachedConnection = nil
local v6 = 1
local track2 = nil
local keyframeReachedConnection2 = nil
local v7 = nil
local track3 = nil
local keyframeReachedConnection3 = nil
local v8 = {}
local v9 = {}
local v10 = {
	iceskating_idle = {
		{ id = "rbxassetid://139605597354191", weight = 10 }
	},
	iceskating_run = {
		{ id = "rbxassetid://102525222122404", weight = 10 }
	},
	iceskating_walk = {
		{ id = "rbxassetid://73854393766327", weight = 10 }
	},
	iceskating_jump = {
		{ id = "rbxassetid://94789599320374", weight = 10 }
	},
	idle = {
		{ id = "http://www.roblox.com/asset/?id=14675185135", weight = 1 },
		{ id = "http://www.roblox.com/asset/?id=14675185135", weight = 1 },
		{ id = "http://www.roblox.com/asset/?id=14675185135", weight = 9 }
	},
	walk = {
		{ id = "rbxassetid://14971634043", weight = 10 }
	},
	run = {
		{ id = "rbxassetid://14873693710", weight = 10 }
	},
	swim = {
		{ id = "http://www.roblox.com/asset/?id=507784897", weight = 10 }
	},
	swimidle = {
		{ id = "http://www.roblox.com/asset/?id=507785072", weight = 10 }
	},
	jump = {
		{ id = "http://www.roblox.com/asset/?id=507765000", weight = 10 }
	},
	fall = {
		{ id = "http://www.roblox.com/asset/?id=507767968", weight = 10 }
	},
	climb = {
		{ id = "http://www.roblox.com/asset/?id=507765644", weight = 10 }
	},
	sit = {
		{ id = "http://www.roblox.com/asset/?id=507768133", weight = 10 }
	},
	toolnone = {
		{ id = "http://www.roblox.com/asset/?id=507768375", weight = 10 }
	},
	toolslash = {
		{ id = "http://www.roblox.com/asset/?id=522635514", weight = 10 }
	},
	toollunge = {
		{ id = "http://www.roblox.com/asset/?id=522638767", weight = 10 }
	},
	wave = {
		{ id = "http://www.roblox.com/asset/?id=507770239", weight = 10 }
	},
	point = {
		{ id = "http://www.roblox.com/asset/?id=507770453", weight = 10 }
	},
	dance = {
		{ id = "http://www.roblox.com/asset/?id=507771019", weight = 10 },
		{ id = "http://www.roblox.com/asset/?id=507771955", weight = 10 },
		{ id = "http://www.roblox.com/asset/?id=507772104", weight = 10 }
	},
	dance2 = {
		{ id = "http://www.roblox.com/asset/?id=507776043", weight = 10 },
		{ id = "http://www.roblox.com/asset/?id=507776720", weight = 10 },
		{ id = "http://www.roblox.com/asset/?id=507776879", weight = 10 }
	},
	dance3 = {
		{ id = "http://www.roblox.com/asset/?id=507777268", weight = 10 },
		{ id = "http://www.roblox.com/asset/?id=507777451", weight = 10 },
		{ id = "http://www.roblox.com/asset/?id=507777623", weight = 10 }
	},
	laugh = {
		{ id = "http://www.roblox.com/asset/?id=507770818", weight = 10 }
	},
	cheer = {
		{ id = "http://www.roblox.com/asset/?id=507770677", weight = 10 }
	}
}
local v11 = {
	wave = false,
	point = false,
	dance = true,
	dance2 = true,
	dance3 = true,
	laugh = false,
	cheer = false
}
math.randomseed(tick())

function findExistingAnimationInSet(p, p2)
	if p == nil or p2 == nil then
		return 0
	end

	for i = 1, p.count do
		if p[i].anim.AnimationId == p2.AnimationId then
			return i
		end
	end

	return 0
end

function configureAnimationSet(name, items)
	if v9[name] ~= nil then
		for _, connection in pairs(v9[name].connections) do
			connection:disconnect()
		end
	end

	v9[name] = {}
	v9[name].count = 0
	v9[name].totalWeight = 0
	v9[name].connections = {}
	local allowCustomAnimations = true
	local success3, _ = pcall(function()
		local StarterPlayer = game:GetService("StarterPlayer")
		allowCustomAnimations = StarterPlayer.AllowCustomAnimations
	end)

	if not success3 then
		allowCustomAnimations = true
	end

	local child = script:FindFirstChild(name)

	if allowCustomAnimations and child ~= nil then
		table.insert(v9[name].connections, child.ChildAdded:connect(function(_)
			configureAnimationSet(name, items)
		end))
		table.insert(v9[name].connections, child.ChildRemoved:connect(function(_)
			configureAnimationSet(name, items)
		end))

		for _, animation in pairs(child:GetChildren()) do
			if not animation:IsA("Animation") then
				continue
			end

			local weight = animation:FindFirstChild("Weight")
			local weight2 = weight == nil and 1 or weight.Value
			v9[name].count = v9[name].count + 1
			local count = v9[name].count
			v9[name][count] = {}
			v9[name][count].anim = animation
			v9[name][count].weight = weight2
			v9[name].totalWeight = v9[name].totalWeight + v9[name][count].weight
			table.insert(v9[name].connections, animation.Changed:connect(function(_)
				configureAnimationSet(name, items)
			end))
			table.insert(v9[name].connections, animation.ChildAdded:connect(function(_)
				configureAnimationSet(name, items)
			end))
			table.insert(v9[name].connections, animation.ChildRemoved:connect(function(_)
				configureAnimationSet(name, items)
			end))
		end
	end

	if v9[name].count <= 0 then
		for k, item in pairs(items) do
			v9[name][k] = {}
			v9[name][k].anim = Instance.new("Animation")
			v9[name][k].anim.Name = name
			v9[name][k].anim.AnimationId = item.id
			v9[name][k].weight = item.weight
			v9[name].count = v9[name].count + 1
			v9[name].totalWeight = v9[name].totalWeight + item.weight
		end
	end

	for _, v12 in pairs(v9) do
		for i = 1, v12.count do
			if v8[v12[i].anim.AnimationId] ~= nil then
				continue
			end

			animator:LoadAnimation(v12[i].anim)
			v8[v12[i].anim.AnimationId] = true
		end
	end
end

function configureAnimationSetOld(name, items)
	if v9[name] ~= nil then
		for _, connection in pairs(v9[name].connections) do
			connection:disconnect()
		end
	end

	v9[name] = {}
	v9[name].count = 0
	v9[name].totalWeight = 0
	v9[name].connections = {}
	local allowCustomAnimations = true
	local success3, _ = pcall(function()
		local StarterPlayer = game:GetService("StarterPlayer")
		allowCustomAnimations = StarterPlayer.AllowCustomAnimations
	end)

	if not success3 then
		allowCustomAnimations = true
	end

	local child = script:FindFirstChild(name)

	if allowCustomAnimations and child ~= nil then
		table.insert(v9[name].connections, child.ChildAdded:connect(function(_)
			configureAnimationSet(name, items)
		end))
		table.insert(v9[name].connections, child.ChildRemoved:connect(function(_)
			configureAnimationSet(name, items)
		end))
		local v12 = 1

		for _, animation in pairs(child:GetChildren()) do
			if not animation:IsA("Animation") then
				continue
			end

			table.insert(v9[name].connections, animation.Changed:connect(function(_)
				configureAnimationSet(name, items)
			end))
			v9[name][v12] = {}
			v9[name][v12].anim = animation
			local weight = animation:FindFirstChild("Weight")

			if weight == nil then
				v9[name][v12].weight = 1
			else
				v9[name][v12].weight = weight.Value
			end

			v9[name].count = v9[name].count + 1
			v9[name].totalWeight = v9[name].totalWeight + v9[name][v12].weight
			v12 += 1
		end
	end

	if v9[name].count <= 0 then
		for k, item in pairs(items) do
			v9[name][k] = {}
			v9[name][k].anim = Instance.new("Animation")
			v9[name][k].anim.Name = name
			v9[name][k].anim.AnimationId = item.id
			v9[name][k].weight = item.weight
			v9[name].count = v9[name].count + 1
			v9[name].totalWeight = v9[name].totalWeight + item.weight
		end
	end

	for _, v12 in pairs(v9) do
		for i = 1, v12.count do
			animator:LoadAnimation(v12[i].anim)
		end
	end
end

function scriptChildModified(p)
	local v12 = v10[p.Name]

	if v12 ~= nil then
		configureAnimationSet(p.Name, v12)
	end
end

script.ChildAdded:connect(scriptChildModified)
script.ChildRemoved:connect(scriptChildModified)
local animator2

if humanoid then
	animator2 = humanoid:FindFirstChildOfClass("Animator")
end

if animator2 then
	local playingAnimationTracks = animator2:GetPlayingAnimationTracks()

	for _, playingAnimationTrack in ipairs(playingAnimationTracks) do
		playingAnimationTrack:Stop(0)
		playingAnimationTrack:Destroy()
	end
end

for k, v12 in pairs(v10) do
	configureAnimationSet(k, v12)
end

local value2 = "None"
local v12 = 0
local v13 = 0
local flag = false

function stopAllAnimations()
	local v14 = v4
	local v15 = v11[v14] ~= nil and v11[v14] == false and "idle" or v14

	if flag then
		v15 = "idle"
		flag = false
	end

	v4 = ""
	v5 = nil

	if keyframeReachedConnection ~= nil then
		keyframeReachedConnection:disconnect()
	end

	if track ~= nil then
		track:Stop()
		track:Destroy()
		track = nil
	end

	if keyframeReachedConnection3 ~= nil then
		keyframeReachedConnection3:disconnect()
	end

	if track3 ~= nil then
		track3:Stop()
		track3:Destroy()
		track3 = nil
	end

	if track2 ~= nil then
		track2:Stop()
		track2:Destroy()
		track2 = nil
	end

	return v15
end

function getHeightScale()
	if not (humanoid and humanoid.AutomaticScalingEnabled) then
		return getRigScale()
	end

	local halfHipHeight = humanoid.HipHeight / 2

	if ScaleDampeningPercent == nil then
		ScaleDampeningPercent = script:FindFirstChild("ScaleDampeningPercent")
	end

	if ScaleDampeningPercent ~= nil then
		return 1 + (humanoid.HipHeight - 2) * ScaleDampeningPercent.Value / 2
	end

	return halfHipHeight
end

local function rootMotionCompensation(p) -- 1 equivalent call inferred from this helper
	return p * 1.25 / getHeightScale()
end

local function setRunSpeed(p)
	local v14 = rootMotionCompensation(p) -- inferred equivalent call
	local v15 = 0.0001
	local v16 = 0.0001
	local v17 = 1

	if v14 <= 0.5 then
		v17 = v14 / 0.5
		v15 = 1
	elseif v14 < 1 then
		v16 = (v14 - 0.5) / 0.5
		v15 = 1 - v16
	else
		v17 = v14 / 1
		v16 = 1
	end

	track:AdjustWeight(v15)

	if track3 then
		track3:AdjustWeight(v16)
	end

	if track2 then
		track2:AdjustWeight(v16)
	end

	track:AdjustSpeed(v17)

	if track3 then
		track3:AdjustSpeed(v17)
	end

	if track2 then
		track2:AdjustSpeed(v16)
	end
end

function setAnimationSpeed(p)
	if v4 == "walk" then
		setRunSpeed(p)
	elseif p ~= v6 then
		v6 = p
		track:AdjustSpeed(v6)
	end
end

function keyFrameReachedFunc(p)
	if p == "End" then
		if v4 == "walk" then
			if v2 == true then
				if track3 and track3.Looped ~= true then
					track3.TimePosition = 0
				end

				if track2 and track2.Looped ~= true then
					track2.TimePosition = 0
				end

				if track.Looped ~= true then
					track.TimePosition = 0
				end
			else
				if track2 then
					track2.TimePosition = 0
				end

				if track2 then
					track3.TimePosition = 0
				end

				track.TimePosition = 0
			end
		else
			local v14 = v4
			local v15 = v11[v14] ~= nil and v11[v14] == false and "idle" or v14

			if flag then
				if track.Looped then
					return
				end

				v15 = "idle"
				flag = false
			end

			local v16 = v6
			playAnimation(v15, 0.15, humanoid)
			setAnimationSpeed(v16)
		end
	end
end

function rollAnimation(p)
	local v14 = math.random(1, v9[p].totalWeight)
	local v15 = 1

	while v9[p][v15].weight < v14 do
		v14 -= v9[p][v15].weight
		v15 += 1
	end

	return v15
end

local function switchToAnim(_, p, p2, instance)
	local animator3 = instance:WaitForChild("Animator")
	local anim

	if value:GetAttribute("IceSkating") and (p == "walk" or p == "jump" or p == "idle" or p == "Run") then
		local v14 = rollAnimation("iceskating_" .. p)
		anim = v9["iceskating_" .. p][v14].anim
	else
		local v14 = rollAnimation(p)
		anim = v9[p][v14].anim
	end

	if anim ~= v5 then
		if track ~= nil then
			track:Stop(p2)
			track:Destroy()
		end

		if track3 ~= nil then
			track3:Stop(p2)
			track3:Destroy()
		end

		if track2 ~= nil then
			track2:Stop(p2)
			track2:Destroy()
		end

		v6 = 1

		if value:GetAttribute("IceSkating") then
			track = animator3:LoadAnimation(anim)
			track.Priority = Enum.AnimationPriority.Core
			track:Play(p2)
			v4 = p
			v5 = anim

			if keyframeReachedConnection ~= nil then
				keyframeReachedConnection:disconnect()
			end

			keyframeReachedConnection = track.KeyframeReached:connect(keyFrameReachedFunc)

			if p == "iceskating_walk" then
				local v14 = rollAnimation("iceskating_run")
				track2 = instance:LoadAnimation(v9.iceskating_run[v14].anim)
				track2.Priority = Enum.AnimationPriority.Core
				track2:Play(p2)

				if track3 then
					track3:Stop()
				end

				if v7 then
					v7:Stop()
					v7 = nil
				end

				if keyframeReachedConnection3 ~= nil then
					keyframeReachedConnection3:disconnect()
				end

				if keyframeReachedConnection2 ~= nil then
					keyframeReachedConnection2:disconnect()
				end

				keyframeReachedConnection2 = track2.KeyframeReached:connect(keyFrameReachedFunc)
			end
		else
			track = animator3:LoadAnimation(anim)
			track.Priority = Enum.AnimationPriority.Core
			track:Play(p2)
			v4 = p
			v5 = anim

			if keyframeReachedConnection ~= nil then
				keyframeReachedConnection:disconnect()
			end

			keyframeReachedConnection = track.KeyframeReached:connect(keyFrameReachedFunc)

			if p == "walk" then
				v7 = track
				local v14 = rollAnimation("run")
				track3 = animator3:LoadAnimation(v9.run[v14].anim)
				track3.Priority = Enum.AnimationPriority.Core
				track3:Play(p2)

				if track2 then
					track2:Stop()
				end

				if keyframeReachedConnection3 ~= nil then
					keyframeReachedConnection3:disconnect()
				end

				if keyframeReachedConnection2 ~= nil then
					keyframeReachedConnection2:disconnect()
				end

				keyframeReachedConnection3 = track3.KeyframeReached:connect(keyFrameReachedFunc)
			end
		end
	end
end

function playAnimation(p, p2, p3)
	local v14 = rollAnimation(p)
	switchToAnim(v9[p][v14].anim, p, p2, p3)
	flag = false
end

function playEmote(p, p2, p3)
	switchToAnim(p, p.Name, p2, p3)
	flag = true
end

local v14 = ""
local track4 = nil
local v15 = nil
local keyframeReachedConnection4 = nil

function toolKeyFrameReachedFunc(p)
	if p == "End" then
		playToolAnimation(v14, 0, humanoid)
	end
end

function playToolAnimation(p, p2, instance, priority)
	local animator3 = instance:WaitForChild("Animator")
	local v16 = rollAnimation(p)
	local anim = v9[p][v16].anim

	if v15 ~= anim then
		if track4 ~= nil then
			track4:Stop()
			track4:Destroy()
			p2 = 0
		end

		track4 = animator3:LoadAnimation(anim)

		if priority then
			track4.Priority = priority
		end

		track4:Play(p2)
		v14 = p
		v15 = anim
		keyframeReachedConnection4 = track4.KeyframeReached:connect(toolKeyFrameReachedFunc)
	end
end

function stopToolAnimations()
	local v16 = v14

	if keyframeReachedConnection4 ~= nil then
		keyframeReachedConnection4:disconnect()
	end

	v14 = ""
	v15 = nil

	if track4 ~= nil then
		track4:Stop()
		track4:Destroy()
		track4 = nil
	end

	return v16
end

function onRunning(p)
	local v16 = not v3 and 1 or getHeightScale()

	if ((not flag or humanoid.MoveDirection ~= createVector(0, 0, 0)) and 0.75 or humanoid.WalkSpeed / v16 or 0.75) * v16 < p then
		playAnimation("walk", 0.2, humanoid)
		setAnimationSpeed(p / 16)
		v = "Running"
	elseif v11[v4] == nil and not flag then
		playAnimation("idle", 0.2, humanoid)
		v = "Standing"
	end

	if value:GetAttribute("IceSkating") then
		local rightSkate = value:FindFirstChild("RightSkate")
		local leftSkate = value:FindFirstChild("LeftSkate")

		if rightSkate and leftSkate then
			rightSkate.Scratch.Enabled = true
			leftSkate.Scratch.Enabled = true
		end
	end
end

function onDied()
	v = "Dead"
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalModules = ReplicatedStorage.LocalModules
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local v16 = DataController:WaitForMyReplica()

function onJumping()
	if v == "Jumping" then
		return
	end

	v13 = v16.Data.EquippedJump == "Ice Skating Walk Pack" and 1.5 or 0.31
	playAnimation("jump", 0.1, humanoid)
	v = "Jumping"
end

function onClimbing(p)
	if v3 then
		p /= getHeightScale()
	end

	playAnimation("climb", 0.1, humanoid)
	setAnimationSpeed(p / 5)
	v = "Climbing"
end

function onGettingUp()
	v = "GettingUp"
end

function onFreeFall()
	if v13 <= 0 then
		playAnimation("fall", 0.2, humanoid)
	end

	v = "FreeFall"
end

function onFallingDown()
	v = "FallingDown"
end

function onSeated()
	v = "Seated"
end

function onPlatformStanding()
	v = "PlatformStanding"
end

function onSwimming(p)
	if v3 then
		p /= getHeightScale()
	end

	if p > 1 then
		playAnimation("swim", 0.4, humanoid)
		setAnimationSpeed(p / 10)
		v = "Swimming"
	else
		playAnimation("swimidle", 0.4, humanoid)
		v = "Standing"
	end
end

function animateTool()
	if value2 == "None" then
		playToolAnimation("toolnone", 0.1, humanoid, Enum.AnimationPriority.Idle)
		return
	elseif value2 == "Slash" then
		playToolAnimation("toolslash", 0, humanoid, Enum.AnimationPriority.Action)
		return
	end

	if value2 ~= "Lunge" then
		return
	end

	playToolAnimation("toollunge", 0, humanoid, Enum.AnimationPriority.Action)
end

function getToolAnim(instance)
	for _, child in ipairs(instance:GetChildren()) do
		if child.Name == "toolanim" and child.className == "StringValue" then
			return child
		end
	end

	return nil
end

local v17 = 0

function stepAnimate(p)
	local v18 = p - v17
	v17 = p

	if v13 > 0 then
		v13 -= v18
	end

	if v == "FreeFall" and v13 <= 0 then
		playAnimation("fall", 0.2, humanoid)
	else
		if v == "Seated" then
			playAnimation("sit", 0.5, humanoid)
			return
		end

		if v == "Running" then
			playAnimation("walk", 0.2, humanoid)
		elseif v == "Dead" or v == "GettingUp" or v == "FallingDown" or v == "Seated" or v == "PlatformStanding" then
			stopAllAnimations()
		end
	end

	local tool = value:FindFirstChildOfClass("Tool")

	if tool and tool:FindFirstChild("Handle") then
		local toolAnim = getToolAnim(tool)

		if toolAnim then
			value2 = toolAnim.Value
			toolAnim.Parent = nil
			v12 = p + 0.3
		end

		if v12 < p then
			v12 = 0
			value2 = "None"
		end

		animateTool()
	else
		stopToolAnimations()
		value2 = "None"
		v15 = nil
		v12 = 0
	end
end

humanoid.Died:connect(onDied)
humanoid.Running:connect(onRunning)
humanoid.Jumping:connect(onJumping)
humanoid.Climbing:connect(onClimbing)
humanoid.GettingUp:connect(onGettingUp)
humanoid.FreeFalling:connect(onFreeFall)
humanoid.FallingDown:connect(onFallingDown)
humanoid.Seated:connect(onSeated)
humanoid.PlatformStanding:connect(onPlatformStanding)
humanoid.Swimming:connect(onSwimming)
local Players = game:GetService("Players")
Players.LocalPlayer.Chatted:connect(function(value3)
	local v18 = ""

	if string.sub(value3, 1, 3) == "/e " then
		v18 = string.sub(value3, 4)
	elseif string.sub(value3, 1, 7) == "/emote " then
		v18 = string.sub(value3, 8)
	end

	if v == "Standing" and v11[v18] ~= nil then
		playAnimation(v18, 0.1, humanoid)
	end
end)
local Gravity = workspace.Gravity
value:GetAttributeChangedSignal("IceSkating"):Connect(function()
	workspace.Gravity = value:GetAttribute("IceSkating") and Gravity * 0.8 or Gravity
end)

if value.Parent ~= nil then
	playAnimation("idle", 0.1, humanoid)
	v = "Standing"
end

local WalkPackAnimations = require(game.ReplicatedStorage:WaitForChild("Content"):WaitForChild("WalkPackAnimations"))
local woman = WalkPackAnimations.Woman

local function updatePack()
	stopAllAnimations()
	local Players2 = game:GetService("Players")
	local equippedIdle, equippedWalk, equippedJump

	if Players2.LocalPlayer:GetAttribute("Mermaid") then
		equippedIdle = "Mermaid"
		equippedWalk = "Mermaid"
		equippedJump = ""
	else
		equippedIdle = v16.Data.EquippedIdle
		equippedWalk = v16.Data.EquippedWalk
		equippedJump = v16.Data.EquippedJump
	end

	local v18 = woman[equippedIdle]
	local v19 = woman[equippedWalk]
	local v20 = woman[equippedJump]

	if v18 then
		for _, v21 in v10.idle do
			if not v21.default then
				v21.default = v21.id
			end

			v21.id = v18.Idle
		end

		for _, animation in script.idle:GetChildren() do
			if not animation:IsA("Animation") then
				continue
			end

			if not animation:GetAttribute("DefaultId") then
				animation:SetAttribute("DefaultId", animation.AnimationId)
			end

			animation.AnimationId = v18.Idle
		end
	else
		for _, v21 in v10.idle do
			if v21.default then
				v21.id = v21.default
			end
		end

		for _, animation in script.idle:GetChildren() do
			if animation:IsA("Animation") and animation:GetAttribute("DefaultId") then
				animation.AnimationId = animation:GetAttribute("DefaultId")
			end
		end
	end

	if v20 and v20.Jump then
		for _, v21 in v10.jump do
			if not v21.default then
				v21.default = v21.id
			end

			v21.id = v20.Jump
		end

		for _, animation in script.jump:GetChildren() do
			if not animation:IsA("Animation") then
				continue
			end

			if not animation:GetAttribute("DefaultId") then
				animation:SetAttribute("DefaultId", animation.AnimationId)
			end

			animation.AnimationId = v20.Jump
		end
	else
		for _, v21 in v10.jump do
			if v21.default then
				v21.id = v21.default
			end
		end

		for _, animation in script.jump:GetChildren() do
			if animation:IsA("Animation") and animation:GetAttribute("DefaultId") then
				animation.AnimationId = animation:GetAttribute("DefaultId")
			end
		end
	end

	if v19 then
		for _, v21 in v10.walk do
			if not v21.default then
				v21.default = v21.id
			end

			v21.id = v19.Walk
		end

		for _, animation in script.walk:GetChildren() do
			if not animation:IsA("Animation") then
				continue
			end

			if not animation:GetAttribute("DefaultId") then
				animation:SetAttribute("DefaultId", animation.AnimationId)
			end

			animation.AnimationId = v19.Walk
		end

		for _, v21 in v10.run do
			if not v21.default then
				v21.default = v21.id
			end

			v21.id = v19.Run
		end

		for _, animation in script.run:GetChildren() do
			if not animation:IsA("Animation") then
				continue
			end

			if not animation:GetAttribute("DefaultId") then
				animation:SetAttribute("DefaultId", animation.AnimationId)
			end

			animation.AnimationId = v19.Run
		end
	else
		for _, v21 in v10.walk do
			if v21.default then
				v21.id = v21.default
			end
		end

		for _, animation in script.walk:GetChildren() do
			if animation:IsA("Animation") and animation:GetAttribute("DefaultId") then
				animation.AnimationId = animation:GetAttribute("DefaultId")
			end
		end

		for _, v21 in v10.run do
			if v21.default then
				v21.id = v21.default
			end
		end

		for _, animation in script.run:GetChildren() do
			if animation:IsA("Animation") and animation:GetAttribute("DefaultId") then
				animation.AnimationId = animation:GetAttribute("DefaultId")
			end
		end
	end

	if v == "Standing" then
		playAnimation("idle", 0.1, humanoid)
	elseif v == "Running" then
		playAnimation("walk", 0.2, humanoid)
	end
end

local Players2 = game:GetService("Players")
local PlayerScripts = Players2.LocalPlayer:WaitForChild("PlayerScripts")
local TestModule = require(PlayerScripts:WaitForChild("AnimationListenerCleaner"):WaitForChild("TestModule"))
updatePack()
local v18 = v16:ListenToChange("EquippedIdle", updatePack)
local v19 = v16:ListenToChange("EquippedWalk", updatePack)
local v20 = v16:ListenToChange("EquippedJump", updatePack)
TestModule:AddConnection(v18)
TestModule:AddConnection(v19)
TestModule:AddConnection(v20)
local Players3 = game:GetService("Players")
Players3.LocalPlayer:GetAttributeChangedSignal("Mermaid"):Connect(function()
	updatePack()
end)

while value.Parent ~= nil do
	local _, v21 = wait(0.1)
	stepAnimate(v21)
end