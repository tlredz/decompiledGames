local value = script:WaitForChild("Configuration"):WaitForChild("Character").Value or script.Parent
local humanoid = value:WaitForChild("Humanoid")
local v = {}
local v2 = {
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
math.randomseed(tick())

function configureAnimationSet(name, items)
	if v[name] ~= nil then
		for _, connection in pairs(v[name].connections) do
			connection:disconnect()
		end
	end

	v[name] = {}
	v[name].count = 0
	v[name].totalWeight = 0
	v[name].connections = {}
	local allowCustomAnimations = true
	local v3 = false
	local _, _ = pcall(function()
		v3 = UserSettings():IsUserFeatureEnabled("UserAllowDisableCustomAnims2")
	end)

	if v3 then
		local StarterPlayer = game:GetService("StarterPlayer")
		allowCustomAnimations = StarterPlayer.AllowCustomAnimations
	end

	local child = script:FindFirstChild(name)

	if allowCustomAnimations and child ~= nil then
		table.insert(v[name].connections, child.ChildAdded:connect(function(_)
			configureAnimationSet(name, items)
		end))
		table.insert(v[name].connections, child.ChildRemoved:connect(function(_)
			configureAnimationSet(name, items)
		end))
		local v4 = 1

		for _, animation in pairs(child:GetChildren()) do
			if not animation:IsA("Animation") then
				continue
			end

			table.insert(v[name].connections, animation.Changed:connect(function(_)
				configureAnimationSet(name, items)
			end))
			v[name][v4] = {}
			v[name][v4].anim = animation
			local weight = animation:FindFirstChild("Weight")

			if weight == nil then
				v[name][v4].weight = 1
			else
				v[name][v4].weight = weight.Value
			end

			v[name].count = v[name].count + 1
			v[name].totalWeight = v[name].totalWeight + v[name][v4].weight
			v4 += 1
		end
	end

	if v[name].count <= 0 then
		for k, item in pairs(items) do
			v[name][k] = {}
			v[name][k].anim = Instance.new("Animation")
			v[name][k].anim.Name = name
			v[name][k].anim.AnimationId = item.id
			v[name][k].weight = item.weight
			v[name].count = v[name].count + 1
			v[name].totalWeight = v[name].totalWeight + item.weight
		end
	end
end

function scriptChildModified(p)
	local v3 = v2[p.Name]

	if v3 ~= nil then
		configureAnimationSet(p.Name, v3)
	end
end

script.ChildAdded:connect(scriptChildModified)
script.ChildRemoved:connect(scriptChildModified)
local v3 = ""
local v4 = {
	wave = false,
	point = false,
	dance = true,
	dance2 = true,
	dance3 = true,
	laugh = false,
	cheer = false
}
local v5 = nil
local keyframeReachedConnection = nil
local track = nil
local keyframeReachedConnection2 = nil
local track2 = nil
local keyframeReachedConnection3 = nil
local track3 = nil
local v6 = 0.5
local v7 = nil
local v8 = "Standing"

for k, v9 in pairs(v2) do
	configureAnimationSet(k, v9)
end

local value2 = "None"
local v9 = 0
local v10 = 0

function stopAllAnimations()
	local v11 = v3
	local v12 = v4[v11] ~= nil and v4[v11] == false and "idle" or v11
	v3 = ""
	v5 = nil

	if keyframeReachedConnection ~= nil then
		keyframeReachedConnection:disconnect()
	end

	if track ~= nil then
		track:Stop()
		track:Destroy()
		track = nil
	end

	if keyframeReachedConnection2 ~= nil then
		keyframeReachedConnection2:disconnect()
	end

	if track2 ~= nil then
		track2:Stop()
		track2:Destroy()
		track2 = nil
	end

	if keyframeReachedConnection3 ~= nil then
		keyframeReachedConnection3:disconnect()
	end

	if track3 ~= nil then
		track3:Stop()
		track3:Destroy()
		track3 = nil
	end

	return v12
end

function getHeightScale()
	if humanoid then
		local bodyHeightScale = humanoid:FindFirstChild("BodyHeightScale")

		if bodyHeightScale and bodyHeightScale:IsA("NumberValue") then
			return bodyHeightScale.Value
		end
	end

	return 1
end

function setRunSpeed(p)
	if p < 0.33 then
		track:AdjustWeight(1)
		track2:AdjustWeight(0.0001)

		if track3 then
			track3:AdjustWeight(0.0001)
		end
	elseif p < 0.66 then
		local v11 = (p - 0.33) / 0.33
		track:AdjustWeight(1 - v11 + 0.0001)
		track2:AdjustWeight(v11 + 0.0001)

		if track3 then
			track3:AdjustWeight(v11 + 0.0001)
		end
	else
		track:AdjustWeight(0.0001)
		track2:AdjustWeight(1)

		if track3 then
			track3:AdjustWeight(1)
		end
	end

	local v11 = p * 1.25
	local heightScale = getHeightScale()

	if track3 then
		track3:AdjustSpeed(v11 / heightScale)
	end

	track2:AdjustSpeed(v11 / heightScale)
	track:AdjustSpeed(v11 / heightScale)
end

function setAnimationSpeed(p)
	if p ~= v6 then
		v6 = p

		if v3 == "walk" then
			setRunSpeed(p)
		else
			track:AdjustSpeed(v6)
		end
	end
end

function keyFrameReachedFunc(p)
	if p == "End" then
		if v3 == "walk" then
			if track3 then
				track3.TimePosition = 0
			end

			track2.TimePosition = 0
			track.TimePosition = 0
		else
			local v11 = v3
			local v12 = v4[v11] ~= nil and v4[v11] == false and "idle" or v11
			local v13 = v6
			playAnimation(v12, 0.15, humanoid)
			setAnimationSpeed(v13)
		end
	end
end

function rollAnimation(p)
	local v11 = math.random(1, v[p].totalWeight)
	local v12 = 1

	while v[p][v12].weight < v11 do
		v11 -= v[p][v12].weight
		v12 += 1
	end

	return v12
end

function playAnimation(p, p2, instance)
	local animator = instance:WaitForChild("Animator")
	local anim

	if value:GetAttribute("IceSkating") and (p == "walk" or p == "jump" or p == "idle" or p == "Run") then
		local v11 = rollAnimation("iceskating_" .. p)
		anim = v["iceskating_" .. p][v11].anim
	else
		local v11 = rollAnimation(p)
		anim = v[p][v11].anim
	end

	if anim ~= v5 then
		if track ~= nil then
			track:Stop(p2)
			track:Destroy()
		end

		if track2 ~= nil then
			track2:Stop(p2)
			track2:Destroy()
		end

		if track3 ~= nil then
			track3:Stop(p2)
			track3:Destroy()
		end

		v6 = 1

		if value:GetAttribute("IceSkating") then
			track = animator:LoadAnimation(anim)
			track.Priority = Enum.AnimationPriority.Core
			track:Play(p2)
			v3 = p
			v5 = anim

			if keyframeReachedConnection ~= nil then
				keyframeReachedConnection:disconnect()
			end

			keyframeReachedConnection = track.KeyframeReached:connect(keyFrameReachedFunc)

			if p == "iceskating_walk" then
				local v11 = rollAnimation("iceskating_run")
				track3 = animator:LoadAnimation(v.iceskating_run[v11].anim)
				track3.Priority = Enum.AnimationPriority.Core
				track3:Play(p2)

				if track2 then
					track2:Stop()
				end

				if v7 then
					v7:Stop()
					v7 = nil
				end

				if keyframeReachedConnection2 ~= nil then
					keyframeReachedConnection2:disconnect()
				end

				if keyframeReachedConnection3 ~= nil then
					keyframeReachedConnection3:disconnect()
				end

				keyframeReachedConnection3 = track3.KeyframeReached:connect(keyFrameReachedFunc)
			end
		else
			track = animator:LoadAnimation(anim)
			track.Priority = Enum.AnimationPriority.Core
			track:Play(p2)
			v3 = p
			v5 = anim

			if keyframeReachedConnection ~= nil then
				keyframeReachedConnection:disconnect()
			end

			keyframeReachedConnection = track.KeyframeReached:connect(keyFrameReachedFunc)

			if p == "walk" then
				v7 = track
				local v11 = rollAnimation("run")
				track2 = animator:LoadAnimation(v.run[v11].anim)
				track2.Priority = Enum.AnimationPriority.Core
				track2:Play(p2)

				if track3 then
					track3:Stop()
				end

				if keyframeReachedConnection2 ~= nil then
					keyframeReachedConnection2:disconnect()
				end

				if keyframeReachedConnection3 ~= nil then
					keyframeReachedConnection3:disconnect()
				end

				keyframeReachedConnection2 = track2.KeyframeReached:connect(keyFrameReachedFunc)
			end
		end
	end
end

local v11 = ""
local track4 = nil
local v12 = nil
local keyframeReachedConnection4 = nil

function toolKeyFrameReachedFunc(p)
	if p == "End" then
		playToolAnimation(v11, 0, humanoid)
	end
end

function playToolAnimation(p, p2, instance, priority)
	local animator = instance:WaitForChild("Animator")
	local v13 = rollAnimation(p)
	local anim = v[p][v13].anim

	if v12 ~= anim then
		if track4 ~= nil then
			track4:Stop()
			track4:Destroy()
			p2 = 0
		end

		track4 = animator:LoadAnimation(anim)

		if priority then
			track4.Priority = priority
		end

		track4:Play(p2)
		v11 = p
		v12 = anim
		keyframeReachedConnection4 = track4.KeyframeReached:connect(toolKeyFrameReachedFunc)
	end
end

function stopToolAnimations()
	local v13 = v11

	if keyframeReachedConnection4 ~= nil then
		keyframeReachedConnection4:disconnect()
	end

	v11 = ""
	v12 = nil

	if track4 ~= nil then
		track4:Stop()
		track4:Destroy()
		track4 = nil
	end

	return v13
end

function onRunning(p)
	if p > 0.5 then
		playAnimation("walk", 0.2, humanoid)
		setAnimationSpeed(p / 16)
		v8 = "Running"
	elseif v4[v3] == nil then
		playAnimation("idle", 0.2, humanoid)
		v8 = "Standing"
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
	v8 = "Dead"
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalModules = ReplicatedStorage.LocalModules
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local v13 = DataController:WaitForMyReplica()

function onJumping()
	if v8 == "Jumping" then
		return
	end

	if value:GetAttribute("IceSkating") then
		playAnimation("iceskating_jump", 0.1, humanoid)
		v10 = 1.5
	else
		playAnimation("jump", 0.1, humanoid)
		v10 = v13.Data.EquippedJump == "Ice Skating Walk Pack" and 1.5 or 0.31
	end

	v8 = "Jumping"
end

function onClimbing(p)
	playAnimation("climb", 0.1, humanoid)
	setAnimationSpeed(p / 5)
	v8 = "Climbing"
end

function onGettingUp()
	v8 = "GettingUp"
end

function onFreeFall()
	if v10 <= 0 then
		playAnimation("fall", 0.2, humanoid)
	end

	v8 = "FreeFall"
end

function onFallingDown()
	v8 = "FallingDown"
end

function onSeated()
	v8 = "Seated"
end

function onPlatformStanding()
	v8 = "PlatformStanding"
end

function onSwimming(p)
	if p > 1 then
		playAnimation("swim", 0.4, humanoid)
		setAnimationSpeed(p / 10)
		v8 = "Swimming"
	else
		playAnimation("swimidle", 0.4, humanoid)
		v8 = "Standing"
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

local v14 = 0

function stepAnimate(p)
	local v15 = p - v14
	v14 = p

	if v10 > 0 then
		v10 -= v15
	end

	if v8 == "FreeFall" and v10 <= 0 then
		playAnimation("fall", 0.2, humanoid)
	else
		if v8 == "Seated" then
			playAnimation("sit", 0.5, humanoid)
			return
		end

		if v8 == "Running" then
			playAnimation("walk", 0.2, humanoid)
		elseif
			v8 == "Dead"
			or v8 == "GettingUp"
			or v8 == "FallingDown"
			or v8 == "Seated"
			or v8 == "PlatformStanding"
		then
			stopAllAnimations()
		end
	end

	local tool = value:FindFirstChildOfClass("Tool")

	if tool and (tool.RequiresHandle or tool:FindFirstChild("Handle")) then
		local toolAnim = getToolAnim(tool)

		if toolAnim then
			value2 = toolAnim.Value
			toolAnim.Parent = nil
			v9 = p + 0.3
		end

		if v9 < p then
			v9 = 0
			value2 = "None"
		end

		animateTool()
	else
		stopToolAnimations()
		value2 = "None"
		v12 = nil
		v9 = 0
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
	local v15 = ""

	if string.sub(value3, 1, 3) == "/e " then
		v15 = string.sub(value3, 4)
	elseif string.sub(value3, 1, 7) == "/emote " then
		v15 = string.sub(value3, 8)
	end

	if v8 == "Standing" and v4[v15] ~= nil then
		playAnimation(v15, 0.1, humanoid)
	end
end)
local Gravity = workspace.Gravity
value:GetAttributeChangedSignal("IceSkating"):Connect(function()
	workspace.Gravity = value:GetAttribute("IceSkating") and Gravity * 0.8 or Gravity
end)
local WalkPackAnimations = require(game.ReplicatedStorage:WaitForChild("Content"):WaitForChild("WalkPackAnimations"))
local man = WalkPackAnimations.Man

local function updatePack()
	stopAllAnimations()
	local Players2 = game:GetService("Players")
	local equippedIdle, equippedWalk, equippedJump

	if Players2.LocalPlayer:GetAttribute("Mermaid") then
		equippedIdle = "Mermaid"
		equippedWalk = "Mermaid"
		equippedJump = ""
	else
		equippedIdle = v13.Data.EquippedIdle
		equippedWalk = v13.Data.EquippedWalk
		equippedJump = v13.Data.EquippedJump
	end

	local v15 = man[equippedIdle]
	local v16 = man[equippedWalk]
	local v17 = man[equippedJump]

	if v15 then
		for _, v18 in v2.idle do
			if not v18.default then
				v18.default = v18.id
			end

			v18.id = v15.Idle
		end

		for _, animation in script.idle:GetChildren() do
			if not animation:IsA("Animation") then
				continue
			end

			if not animation:GetAttribute("DefaultId") then
				animation:SetAttribute("DefaultId", animation.AnimationId)
			end

			animation.AnimationId = v15.Idle
		end
	else
		for _, v18 in v2.idle do
			if v18.default then
				v18.id = v18.default
			end
		end

		for _, animation in script.idle:GetChildren() do
			if animation:IsA("Animation") and animation:GetAttribute("DefaultId") then
				animation.AnimationId = animation:GetAttribute("DefaultId")
			end
		end
	end

	if v17 and v17.Jump then
		for _, v18 in v2.jump do
			if not v18.default then
				v18.default = v18.id
			end

			v18.id = v17.Jump
		end

		for _, animation in script.jump:GetChildren() do
			if not animation:IsA("Animation") then
				continue
			end

			if not animation:GetAttribute("DefaultId") then
				animation:SetAttribute("DefaultId", animation.AnimationId)
			end

			animation.AnimationId = v17.Jump
		end
	else
		for _, v18 in v2.jump do
			if v18.default then
				v18.id = v18.default
			end
		end

		for _, animation in script.jump:GetChildren() do
			if animation:IsA("Animation") and animation:GetAttribute("DefaultId") then
				animation.AnimationId = animation:GetAttribute("DefaultId")
			end
		end
	end

	if v16 then
		for _, v18 in v2.walk do
			if not v18.default then
				v18.default = v18.id
			end

			v18.id = v16.Walk
		end

		for _, animation in script.walk:GetChildren() do
			if not animation:IsA("Animation") then
				continue
			end

			if not animation:GetAttribute("DefaultId") then
				animation:SetAttribute("DefaultId", animation.AnimationId)
			end

			animation.AnimationId = v16.Walk
		end

		for _, v18 in v2.run do
			if not v18.default then
				v18.default = v18.id
			end

			v18.id = v16.Run
		end

		for _, animation in script.run:GetChildren() do
			if not animation:IsA("Animation") then
				continue
			end

			if not animation:GetAttribute("DefaultId") then
				animation:SetAttribute("DefaultId", animation.AnimationId)
			end

			animation.AnimationId = v16.Run
		end
	else
		for _, v18 in v2.walk do
			if v18.default then
				v18.id = v18.default
			end
		end

		for _, animation in script.walk:GetChildren() do
			if animation:IsA("Animation") and animation:GetAttribute("DefaultId") then
				animation.AnimationId = animation:GetAttribute("DefaultId")
			end
		end

		for _, v18 in v2.run do
			if v18.default then
				v18.id = v18.default
			end
		end

		for _, animation in script.run:GetChildren() do
			if animation:IsA("Animation") and animation:GetAttribute("DefaultId") then
				animation.AnimationId = animation:GetAttribute("DefaultId")
			end
		end
	end

	if v8 == "Standing" then
		playAnimation("idle", 0.1, humanoid)
	elseif v8 == "Running" then
		playAnimation("walk", 0.2, humanoid)
	end
end

local Players2 = game:GetService("Players")
local PlayerScripts = Players2.LocalPlayer:WaitForChild("PlayerScripts")
local TestModule = require(PlayerScripts:WaitForChild("AnimationListenerCleaner"):WaitForChild("TestModule"))
updatePack()
local v15 = v13:ListenToChange("EquippedIdle", updatePack)
local v16 = v13:ListenToChange("EquippedWalk", updatePack)
local v17 = v13:ListenToChange("EquippedJump", updatePack)
TestModule:AddConnection(v15)
TestModule:AddConnection(v16)
TestModule:AddConnection(v17)
local Players3 = game:GetService("Players")
Players3.LocalPlayer:GetAttributeChangedSignal("Mermaid"):Connect(function()
	updatePack()
end)
playAnimation("idle", 0.1, humanoid)
v8 = "Standing"

while value.Parent ~= nil do
	local _, v18 = wait(0.1)
	stepAnimate(v18)
end