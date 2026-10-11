local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Utilities.VFXUtil)
local CreateCollectable = require(ReplicatedStorage.Utilities.CreateCollectable)
local Cones = {}
local v = {
	MemberAttribute = "SlotIndex",
	MemberCount = 3,
	StageOriginName = "StageOrigin",
	SlotSpacing = 6,
	FrontLaneOffset = 2,
	BackLaneOffset = -2,
	WalkSpeed = 13,
	LineupSlot = 3,
	LineupDepth = 3,
	LineupSpacing = 2,
	FaceDuration = 0.35
}
local v2 = false
local cframe = nil
local v3 = {}
local v4 = {}
local childrenByName = {}

local function stagePos(p, p2, p3)
	local v5 = cframe.RightVector * ((p - 2) * 6)
	local v6 = cframe.LookVector * p2
	local v7 = cframe.Position + v5 + v6
	return (Vector3.new(v7.X, p3, v7.Z))
end

local function travelTime(p, p2)
	return (p - p2).Magnitude / 13
end

local function getRootPart(instance) -- 2 equivalent calls inferred from this helper
	return instance:FindFirstChild("HumanoidRootPart") or instance:FindFirstChild("Torso") or instance.PrimaryPart
end

local function tweenTo(instance, position, duration)
	local rootPart = getRootPart(instance) -- inferred equivalent call

	if not rootPart then
		return
	end

	local v5 = position - rootPart.Position
	local cframe2

	if v5.Magnitude > 0.1 then
		cframe2 = CFrame.new(position, position + v5.Unit)
	else
		cframe2 = CFrame.new(position) * (rootPart.CFrame - rootPart.CFrame.Position)
	end

	local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		CFrame = cframe2
	})
	tween:Play()
	tween.Completed:Wait()
end

local function faceAudience(_) end

local function animateMember(p, waypoints)
	for _, v5 in ipairs(waypoints) do
		tweenTo(p, v5.position, v5.duration)
	end
end

function randomTable()
	local v5 = { 1, 2, 3 }

	for i = #v5, 2, -1 do
		local v6 = math.random(i)
		local v7 = v5[v6]
		local v8 = v5[i]
		v5[i] = v7
		v5[v6] = v8
	end

	return table.concat(v5)
end

local flag = false
local v5 = false

function Cones:ChangeFormation(value)
	if typeof(value) ~= "string" or #value ~= 3 then
		warn("[FormationManager] Code must be a " .. 3 .. "-digit string. Got: " .. tostring(value))
		return
	end

	local v6 = {}
	local v7 = {}

	for i = 1, #value do
		local v8 = tonumber(value:sub(i, i))

		if not v8 or v8 < 1 or v8 > 3 then
			warn("[FormationManager] Invalid digit '" .. value:sub(i, i) .. "' at position " .. i)
			return
		end

		if v6[v8] then
			warn("[FormationManager] Duplicate member " .. v8 .. " in code.")
			return
		else
			v6[v8] = true
			v7[i] = v8
		end
	end

	local v8 = {}

	for i, v9 in ipairs(v7) do
		v8[v9] = i
	end

	print("Starting... ", value)
	local v9 = 0
	local v10 = {}

	for i = 1, 3 do
		local v11 = v4[i]
		local v12 = v8[i]

		if v11 == v12 then
			continue
		end

		local v13 = v3[i]

		if not v13 then
			continue
		end

		local rootPart = getRootPart(v13) -- inferred equivalent call

		if not rootPart then
			continue
		end

		local y = rootPart.Position.Y
		local position = rootPart.Position
		local dot = cframe.RightVector:Dot(position - cframe.Position)
		local rightVector = cframe.RightVector
		local midpoint = (v.MemberCount + 1) / 2
		local v14 = cframe.RightVector * ((v12 - midpoint) * v.SlotSpacing)
		local v15 = cframe.LookVector * 0
		local v16 = cframe.Position + v14 + v15
		local v17 = dot < rightVector:Dot(Vector3.new(v16.X, y, v16.Z) - cframe.Position) and 2 or -2
		local v18 = cframe.Position + cframe.RightVector * dot + cframe.LookVector * v17
		local vector = Vector3.new(v18.X, y, v18.Z)
		local midpoint2 = (v.MemberCount + 1) / 2
		local v19 = cframe.RightVector * ((v12 - midpoint2) * v.SlotSpacing)
		local v20 = cframe.LookVector * v17
		local v21 = cframe.Position + v19 + v20
		local vector2 = Vector3.new(v21.X, y, v21.Z)
		local midpoint3 = (v.MemberCount + 1) / 2
		local v22 = cframe.RightVector * ((v12 - midpoint3) * v.SlotSpacing)
		local v23 = cframe.LookVector * 0
		local v24 = cframe.Position + v22 + v23
		local vector3 = Vector3.new(v24.X, y, v24.Z)
		local duration = (position - vector).Magnitude / v.WalkSpeed
		local duration2 = (vector - vector2).Magnitude / v.WalkSpeed
		local duration3 = (vector2 - vector3).Magnitude / v.WalkSpeed
		local v25 = duration + duration2 + duration3

		if v9 < v25 then
			v9 = v25
		end

		table.insert(v10, {
			npcName = v13.Name,
			waypoints = {
				{ position = vector, duration = duration },
				{ position = vector2, duration = duration2 },
				{ position = vector3, duration = duration3 }
			}
		})
	end

	if #v10 == 0 then
		print("[FormationManager] Already in that formation.")
		return
	end

	print(string.format("[FormationManager] → %s  (%d NPC(s) moving)", value, #v10))

	for _, v11 in ipairs(v10) do
		local v12 = childrenByName[v11.npcName]

		if v12 then
			local v13 = v11
			task.spawn(function()
				animateMember(v12, v13.waypoints)
			end)
		else
			warn("[FormationClient] NPC not found: " .. tostring(v11.npcName))
		end
	end

	task.delay(v9 + 0.2, function()
		v4[1] = v8[1]
		v4[2] = v8[2]
		v4[3] = v8[3]
		print("[FormationManager] State updated → " .. value)
	end)
end

local v6 = nil

function Cones:SwapCones()
	flag = true
	Cones:TogglePrompts(false)

	for _ = 1, 3 do
		if v6 then
			randomTable()
			local v7

			repeat
				v7 = randomTable()
			until v7 ~= v6

			v6 = v7
		else
			v6 = randomTable()
		end

		Cones:ChangeFormation(v6)
		task.wait(1.75)
	end

	Cones:TogglePrompts(true)
	flag = false
	v5 = true
end

function Cones:TogglePrompts(enabled: boolean)
	for _, v7 in pairs(childrenByName) do
		local proximityPrompt = v7:FindFirstChild("ProximityPrompt", true)

		if proximityPrompt then
			proximityPrompt.Enabled = enabled
		end
	end
end

local count = 0
local v7 = true
local clone = nil

function Cones:_OnInteraction(instance)
	if not v7 or flag then
		return
	end

	if not v5 then
		Cones:SwapCones()
		return
	end

	v5 = false
	warn("Player chose: ", instance.Name)

	if instance:GetAttribute("Charm") then
		warn("Correct!")
		count += 1

		if count == 3 then
			v7 = false
			CreateCollectable:SpawnCollectable(2, true)
			task.wait(2)
			clone:Destroy()
			return
		end
	else
		warn("WRONG!")
	end

	task.wait(1.5)
	Cones:SwapCones()
end

function Cones.Start(_)
	v2 = true
	clone = ReplicatedStorage.Assets.CharmQuest:WaitForChild("Cones"):Clone()
	clone.Parent = workspace
	local stageOrigin = clone:FindFirstChild("StageOrigin", true)
	cframe = stageOrigin.CFrame
	print(string.format("[FormationManager] Stage origin '%s' at %s", stageOrigin.Name, (tostring(cframe.Position))))
	local cones = clone:WaitForChild("Cones")

	for _, child in ipairs(cones:GetChildren()) do
		childrenByName[child.Name] = child
		local v8 = child
		child:FindFirstChild("ProximityPrompt", true).Triggered:Connect(function()
			Cones:_OnInteraction(v8)
		end)
	end

	for _, v8 in pairs(childrenByName) do
		local slotIndex = v8:GetAttribute("SlotIndex")

		if not (typeof(slotIndex) == "number" and slotIndex >= 1 and slotIndex <= 3) then
			continue
		end

		local v9 = math.round(slotIndex)

		if v3[v9] then
			warn(string.format(
				"[FormationManager] Two NPCs share %s = %d (%s and %s). Keeping first.",
				"SlotIndex",
				v9,
				v3[v9].Name,
				v8.Name
			))
		else
			v3[v9] = v8
			print(string.format("[FormationManager] Registered '%s' → slot %d", v8.Name, v9))
		end
	end

	for i = 1, 3 do
		if not v3[i] then
			warn(string.format("[FormationManager] No NPC found with %s = %d", "SlotIndex", i))
		end
	end

	print("[FormationManager] Ready.")
end

return Cones