local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
require(ReplicatedStorage.Utilities.GetRemoteFunction)
local v = {
	MoneyCollected = GetRemoteEvent("MoneyCollected")
}
local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Linear)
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

local function FlyMoneyTowardsCharacter(instance, player)
	print("flying money")

	if not (player.Character and player.Character:FindFirstChild("HumanoidRootPart")) then
		PlayCollection(instance, player)
		return
	end

	local name = instance.Name
	local v3 = "SpinTween"
	local flag = false
	pcall(function()
		if not (v2[name] and v2[name][v3]) then
			return
		end

		if flag then
			v2[name][v3]:Play()
		else
			v2[name][v3]:Cancel()
		end
	end)
	local clone = instance:Clone()
	clone.DecalBack.Transparency = 0
	clone.DecalFront.Transparency = 0
	clone.Parent = workspace
	TweenService:Create(clone.DecalBack, tweenInfo, { Transparency = 1 }):Play()
	TweenService:Create(clone.DecalFront, tweenInfo, { Transparency = 1 }):Play()
	local cframe = clone.CFrame
	local total = 0

	while total < tweenInfo.Time do
		clone.CFrame = cframe:Lerp(player.Character.HumanoidRootPart.CFrame, total / tweenInfo.Time)
		total += RunService.RenderStepped:Wait()
	end

	PlayCollection(clone, player)
	task.wait(1)
	clone:Destroy()
end

v.MoneyCollected.OnClientEvent:Connect(function(p, p2)
	if not p2 then
		return
	end

	HideMoney(p, p2) -- inferred equivalent call
end)
local v3 = {}

for _, v4 in CollectionService:GetTagged("Money") do
	v3[v4] = true
	v2[v4.Name] = {}
end

CollectionService:GetInstanceAddedSignal("Money"):Connect(function(p)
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