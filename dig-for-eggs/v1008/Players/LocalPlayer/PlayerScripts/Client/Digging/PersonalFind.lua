local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local DigConfig = require(Shared.DigConfig)
local PersonalCells = require(script.Parent.PersonalCells)
local PersonalVisuals = require(script.Parent.PersonalVisuals)
local LocalPlayer = Players.LocalPlayer
local v = nil
local mineFind = nil
local child = nil
local v2 = false
local flag = false
local v3 = nil
local v4 = false

local function clear() -- 5 equivalent calls inferred from this helper
	if not v then
		return
	end

	v.Mask.destroy()
	v.Folder:Destroy()
	v = nil
end

local function update()
	if not v then
		return
	end

	PersonalVisuals.inspection(v.Folder, child:GetAttribute("BlocksCleared") == true)
	local findsCleared = child:GetAttribute("FindsCleared") == true

	for k, entry in v.Entries do
		local cell = v.Data.Cells[k]
		local stage

		if flag then
			stage = v.Data.Stage
		else
			stage = LocalPlayer:GetAttribute("TutorialStage")
		end

		local runId

		if flag then
			runId = v.Data.RunId
		else
			runId = LocalPlayer:GetAttribute("TutorialRunId")
		end

		local active = not findsCleared and not v2 and cell.Active

		if active then
			if stage == k then
				active = runId == v.Data.RunId
			else
				active = false
			end
		end

		PersonalVisuals.update(entry, cell, active, findsCleared)
	end
end

local function safelyAway()
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

	if not humanoidRootPart then
		return false
	end

	local pointToObjectSpace = v.Data.DigFrame:PointToObjectSpace(humanoidRootPart.Position)
	return math.abs(pointToObjectSpace.X) > DigConfig.Radius + 3
		or math.abs(pointToObjectSpace.Z) > DigConfig.Radius + 3
end

local function apply(data) -- 1 equivalent call inferred from this helper
	if data then
		v2 = false

		if v and v.Data.RunId == data.RunId then
			v.Data = data
		else
			clear() -- inferred equivalent call
			local folder = Instance.new("Folder")
			folder.Name = "PersonalTutorialFinds"
			folder.Parent = workspace
			PersonalVisuals.surface(folder, data.DigFrame, data.Cells)
			local entries = {}
			local supports = {}

			for k, cell in data.Cells do
				entries[k] = PersonalVisuals.create(folder, k, cell)
				supports[k] = entries[k].Support
			end

			v = {
				Data = data,
				Folder = folder,
				Entries = entries,
				Mask = PersonalCells.new(child, data.DigFrame, data.Cells, supports)
			}
		end

		update()
	else
		v2 = true
		update()

		if v and (flag or safelyAway()) then
			clear() -- inferred equivalent call
		end
	end
end

local PersonalFind = {}

function PersonalFind.observe(p)
	if not child then
		return
	end

	if not flag then
		clear() -- inferred equivalent call
		flag = true
	end

	apply(p)
end

function PersonalFind.stopObserving()
	if not flag then
		return
	end

	clear() -- inferred equivalent call
	flag = false

	if v3 then
		apply(v3)
	end

	if v4 then
		apply(nil) -- inferred equivalent call
	end
end

function PersonalFind.start(instance)
	mineFind = instance:WaitForChild("MineFind")
	child = workspace:WaitForChild("RuntimeMap"):WaitForChild(DigConfig.MineName)
	child:GetAttributeChangedSignal("BlocksCleared"):Connect(update)
	child:GetAttributeChangedSignal("FindsCleared"):Connect(update)
	instance:WaitForChild("Target").OnClientEvent:Connect(function(p)
		if p then
			v3 = p
		end

		v4 = p == nil

		if not flag then
			apply(p)
		end
	end)
	LocalPlayer:GetAttributeChangedSignal("TutorialStage"):Connect(update)
	LocalPlayer:GetAttributeChangedSignal("TutorialRunId"):Connect(update)
	local total = 0
	RunService.Heartbeat:Connect(function(dt)
		total += dt

		if total < 0.1 then
			return
		end

		total = 0

		if v2 and v and safelyAway() then
			clear() -- inferred equivalent call
		end
	end)
end

function PersonalFind.target()
	if flag or not v or v2 then
		return nil
	end

	local entry = v.Entries[LocalPlayer:GetAttribute("TutorialStage")]

	if entry and entry.Active and not entry.Collected then
		return entry
	end

	return nil
end

function PersonalFind.owns(p)
	if not v then
		return false
	end

	for _, entry in v.Entries do
		if entry.Part == p then
			return true
		end
	end

	return false
end

function PersonalFind.isObserving()
	return flag
end

function PersonalFind.exclusions()
	local characters = {}

	for _, v5 in Players:GetPlayers() do
		if v5.Character then
			table.insert(characters, v5.Character)
		end
	end

	return characters
end

function PersonalFind.mine(p)
	if flag then
		return true
	end

	if not v then
		return false
	end

	for k, entry in v.Entries do
		if entry.Part ~= p.Instance then
			continue
		end

		if
			entry.Active
			and not v2
			and child:GetAttribute("FindsCleared") ~= true
			and LocalPlayer:GetAttribute("TutorialStage") == k
			and LocalPlayer:GetAttribute("TutorialRunId") == v.Data.RunId
		then
			mineFind:FireServer(v.Data.RunId, k, p.Position)
		end

		return true
	end

	return false
end

return PersonalFind