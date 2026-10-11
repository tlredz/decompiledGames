local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
require(ReplicatedStorage.Utilities.GetRemoteFunction)
local v = {
	SnowflakeCollected = GetRemoteEvent("SnowflakeCollected")
}
TweenInfo.new(0.5, Enum.EasingStyle.Linear)
TweenInfo.new(3.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1, false)
local LocalPlayer = Players.LocalPlayer
local v2 = {}

local function PlayCollection(p, p2)
	for _, emitter in p.Attachment:GetChildren() do
		if emitter:IsA("ParticleEmitter") then
			emitter:Emit(emitter:GetAttribute("EmitCount"))
		end
	end

	if p2 and p2 == LocalPlayer then
		p.Collect.PlaybackSpeed = 1 + math.random(-10, 10) / 200
		p.Collect:Play()
	end
end

local function ConfigureIndexedTween(p, p2, p3, p4, p5, p6)
	pcall(function()
		if not (v2[p] and v2[p][p2]) then
			return
		end

		if p3 then
			v2[p][p2]:Play()
		else
			v2[p][p2]:Cancel()
		end
	end)

	if p4 ~= nil and p5 ~= nil and p6 ~= nil then
		v2[p][p2] = TweenService:Create(p4, p5, p6)
		v2[p][p2]:Play()
	end
end

local function HideMoney(p, p2) -- 1 equivalent call inferred from this helper
	PlayCollection(p, p2)
end

v.SnowflakeCollected.OnClientEvent:Connect(function(p, p2)
	if not p2 then
		return
	end

	HideMoney(p, p2) -- inferred equivalent call
end)
local v3 = {}

for _, v4 in CollectionService:GetTagged("Snowflake") do
	v3[v4] = true
	v2[v4.Name] = {}
end

CollectionService:GetInstanceAddedSignal("Snowflake"):Connect(function(p)
	if v3[p] then
		return
	end

	v3[p] = true
	v2[p.Name] = {}
end)
local lastTime = tick()

while task.wait() do
	for k in v3 do
		if k.Parent == nil then
			v3[k] = nil
		else
			k.Orientation = Vector3.new(0, (tick() - lastTime) * 360 * 0.25, 0)
		end
	end
end