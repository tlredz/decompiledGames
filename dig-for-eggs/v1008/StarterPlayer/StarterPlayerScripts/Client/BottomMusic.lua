local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DigConfig = require(ReplicatedStorage.Shared.DigConfig)
local Playback = require(script.Playback)
local flag = false
local v = nil
local v2 = 0
local v3 = false

local function inChamber()
	local character = Players.LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local runtimeMap = workspace:FindFirstChild("RuntimeMap")
	local child = runtimeMap and runtimeMap:FindFirstChild(DigConfig.MineName)

	if
		not character
		or not character.Parent
		or not humanoidRootPart
		or not humanoid
		or humanoid.Health <= 0
		or not child
	then
		return false
	end

	local digFrame = child:GetAttribute("DigFrame")
	local digDepth = child:GetAttribute("DigDepth")
	local digRadius = child:GetAttribute("DigRadius")

	if typeof(digFrame) ~= "CFrame" or type(digDepth) ~= "number" or type(digRadius) ~= "number" then
		return false
	end

	local pointToObjectSpace = digFrame:PointToObjectSpace(humanoidRootPart.Position)
	local v4 = pointToObjectSpace.Y + digDepth - DigConfig.CellSize
	local v5 = v and 2 or 0
	return math.abs(pointToObjectSpace.X) < digRadius + v5
		and math.abs(pointToObjectSpace.Z) < digRadius + v5
		and -v5 <= v4
		and v4 <= DigConfig.CellSize * 3 + v5
end

local function stop() -- 2 equivalent calls inferred from this helper
	local v4 = v

	if not v4 then
		return
	end

	v = nil

	if v4.Playback then
		v4.Playback:Destroy()
	end

	if v4.Sound then
		v4.Sound:Destroy()
	end

	if v4.Group then
		v4.Group:Destroy()
	end
end

local function update()
	if v3 or not inChamber() then
		stop() -- inferred equivalent call
	else
		if v or os.clock() < v2 then
			return
		end

		local v4 = {}
		v = v4
		local success, result = pcall(function()
			v4.Group = Instance.new("SoundGroup")
			v4.Group.Parent = SoundService
			v4.Sound = Instance.new("Sound")
			v4.Sound.Parent = SoundService
			v4.Playback = Playback.new(v4.Sound, v4.Group)
			v4.Playback:Play()
		end)

		if not success then
			stop() -- inferred equivalent call
			v2 = os.clock() + 5
			warn("Could not start the bottom chamber music: " .. tostring(result))
		end
	end
end

local BottomMusic = {}

function BottomMusic.suspend(p)
	v3 = p == true
	update()
end

function BottomMusic.start()
	if flag then
		return
	end

	flag = true
	local total = 0
	RunService.Heartbeat:Connect(function(dt)
		total += dt

		if total < 0.1 then
			return
		end

		total = 0
		update()
	end)
	update()
end

return BottomMusic