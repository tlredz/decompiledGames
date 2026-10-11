local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("Players")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
require(ReplicatedStorage.Utilities.Player)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local VFXUtil = require(ReplicatedStorage.Utilities.VFXUtil)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local TweenItemOnCurve = require(ReplicatedStorage.Utilities.TweenItemOnCurve)
local Assets = ReplicatedStorage:WaitForChild("Assets")
local Spring = require(ReplicatedStorage.LocalModules.Spring)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Observer = Fusion.Observer
local LocalPlayer = game.Players.LocalPlayer
local v = nil
local dollQuest = nil
local v2 = {}
local LanaDollQuest = {
	_onItemPickup = function(self)
		local v3 = 3
		local v4

		if #v2 < 3 then
			v4 = "" .. #v2 .. "/3 Items Collected"
		else
			v4 = "I should be able to repair Lana's Doll now!"
			v3 = 4.5
		end

		NotificationController:Notify(v4, v3)
	end
}

local function ToggleDoll(flag: boolean)
	for _, v3 in ipairs(CollectionService:GetTagged("DOLL")) do
		for _, part in ipairs(v3:GetChildren()) do
			if part:IsA("BasePart") then
				part.Transparency = flag and 0 or 1
			end
		end
	end
end

local function visualize(data)
	if data.scale then
		Spring.target(data.hay, data.damp, data.freq, { Scale = data.scale })
	end

	if data.pivotVal then
		Spring.target(data.pivotVal, data.damp, data.freq, { Value = data.pivot })
	end
end

local function logHay(hay)
	local visual = hay:FindFirstChild("Visual")

	if not visual then
		warn("No visual model in hay")
		return
	end

	local value = Fusion.Value(false)
	local value2 = Fusion.Value(false)
	local scale = visual:GetScale()
	local pivot = visual:GetPivot()
	local y = visual:GetExtentsSize().Y
	local cframeValue = Instance.new("CFrameValue")
	cframeValue.Value = pivot
	cframeValue:GetPropertyChangedSignal("Value"):Connect(function()
		hay:PivotTo(cframeValue.Value)
	end)
	local v3 = hay:FindFirstChild("ProximityPrompt", true)

	if not v3 then
		v3 = Instance.new("ProximityPrompt")
		v3.HoldDuration = 5
		v3.RequiresLineOfSight = false
		v3.Parent = hay
	end

	v3.PromptButtonHoldBegan:Connect(function(p)
		if p ~= LocalPlayer then
			return
		end

		visual.PrimaryPart.Rustle:Resume()
		value:set(true)
	end)
	v3.PromptButtonHoldEnded:Connect(function(p)
		if p ~= LocalPlayer then
			return
		end

		visual.PrimaryPart.Rustle:Pause()
		value:set(false)
	end)
	local observer = Observer(value)
	local observer2 = Observer(value2)
	observer:onChange(function()
		if value:get() then
			while value:get() do
				value2:set(true)
				task.wait(0.3)
				value2:set(false)
				task.wait(0.75)
			end
		else
			value2:set(false)
		end
	end)
	observer2:onChange(function()
		if value2:get() then
			visualize({
				hay = visual,
				scale = scale * 0.9,
				pivot = pivot * CFrame.new(0, y / 2, 0),
				damp = 1,
				freq = 3,
				cfVal = cframeValue
			})
		else
			visualize({
				hay = visual,
				scale = scale,
				pivot = pivot,
				damp = 0.125,
				freq = 1.75,
				cfVal = cframeValue
			})
		end
	end)
end

function LanaDollQuest:_initHay()
	local hay = dollQuest:FindFirstChild("Hay")

	if not hay then
		warn("no Hay!")
		return
	end

	local proximityPrompt = hay:FindFirstChild("ProximityPrompt", true)

	if not proximityPrompt then
		warn("no prompt!")
		return
	end

	hay.Highlight.Enabled = true
	proximityPrompt.Triggered:Connect(function(_)
		proximityPrompt.Enabled = false
		hay.Highlight.Enabled = false
		local needle = dollQuest:FindFirstChild("Needle")

		if not needle then
			warn("No Needle!")
			return
		end

		local position = proximityPrompt.Parent.WorldCFrame.Position
		local cframe = needle.CFrame
		needle.Position = position
		local v3 = {
			Object = needle,
			Target = cframe,
			MiddleHeight = 10,
			Speed = needle:GetAttribute("Speed")
		}
		needle.Transparency = 0
		needle.Shine:Play()
		TweenItemOnCurve(v3)
		needle:AddTag("Floater")
		needle.ProximityPrompt.Triggered:Connect(function()
			needle.ProximityPrompt.Enabled = false
			needle.Transparency = 1
			v:FireServer("Needle")
			table.insert(v2, "Needle")
			LanaDollQuest:_onItemPickup()
			needle:Destroy()
		end)
		needle.ProximityPrompt.Enabled = true
	end)
	proximityPrompt.Enabled = true
	logHay(hay)
end

function LanaDollQuest:_initBear()
	local bear = dollQuest:FindFirstChild("Bear")

	if not bear then
		warn("no Hay!")
		return
	end

	local proximityPrompt = bear.PrimaryPart:FindFirstChild("ProximityPrompt")

	if not proximityPrompt then
		warn("no prompt!")
		return
	end

	bear.Highlight.Enabled = true
	proximityPrompt.PromptButtonHoldBegan:Connect(function()
		bear.PrimaryPart.Squeek:Play()
	end)
	proximityPrompt.Triggered:Connect(function(_)
		proximityPrompt.Enabled = false
		local eyes = bear:FindFirstChild("Eyes")

		if eyes then
			eyes.Transparency = 1
		end

		bear.Highlight.Enabled = false
		local buttons = dollQuest:FindFirstChild("Buttons")

		if not buttons then
			warn("No Buttons!")
			return
		end

		local position = eyes.Position
		local cframe = buttons.CFrame
		buttons.Position = position
		local v3 = {
			Object = buttons,
			Target = cframe,
			Speed = buttons:GetAttribute("Speed"),
			MiddleHeight = 7
		}
		buttons.Transparency = 0
		bear.PrimaryPart.Ripped:Play()
		TweenItemOnCurve(v3)
		buttons:AddTag("Floater")
		buttons.ProximityPrompt.Triggered:Connect(function()
			v:FireServer("Buttons")
			table.insert(v2, "Buttons")
			LanaDollQuest:_onItemPickup()
			buttons:Destroy()
		end)
		buttons.ProximityPrompt.Enabled = true
	end)
	proximityPrompt.Enabled = true
end

function LanaDollQuest:_initThread()
	local thread = dollQuest:FindFirstChild("Thread")

	if not thread then
		warn("no thread!")
		return
	end

	local proximityPrompt = thread:FindFirstChild("ProximityPrompt")

	if not proximityPrompt then
		warn("no prompt!")
		return
	end

	thread.Highlight.Enabled = true
	proximityPrompt.Triggered:Connect(function(_)
		proximityPrompt.Enabled = false
		v:FireServer("Thread")
		table.insert(v2, "Thread")
		LanaDollQuest:_onItemPickup()
		thread:Destroy()
	end)
	proximityPrompt.Enabled = true
end

function LanaDollQuest:_SetupDollClaim()
	local brokenDoll = dollQuest:FindFirstChild("BrokenDoll")
	local proximityPrompt = brokenDoll:FindFirstChild("ProximityPrompt", true)

	if not proximityPrompt then
		warn("no prompt!")
		return
	end

	local buildEffect = dollQuest:FindFirstChild("BuildEffect")
	proximityPrompt.PromptButtonHoldBegan:Connect(function(_)
		if #v2 < 3 then
			proximityPrompt:InputHoldEnd()
			NotificationController:Notify("I wonder if I can repair this...(" .. #v2 .. "/3)", 2.5)
		elseif buildEffect then
			for _, emitter in buildEffect:GetChildren() do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			brokenDoll.PrimaryPart.Craft:Resume()
		end
	end)
	proximityPrompt.PromptButtonHoldEnded:Connect(function(_)
		if #v2 < 3 then
			return
		end

		if buildEffect then
			for _, emitter in buildEffect:GetChildren() do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = false
				end
			end

			brokenDoll.PrimaryPart.Craft:Pause()
		end
	end)
	proximityPrompt.Triggered:Connect(function(_)
		if #v2 < 3 then
			return
		end

		proximityPrompt.Enabled = false
		VFXUtil:EmitAll(buildEffect.Complete)
		v:FireServer("CLAIM")
		brokenDoll:Destroy()
		ToggleDoll(true)
	end)
	proximityPrompt.Enabled = true
end

function LanaDollQuest._LoadItems(_)
	dollQuest = Assets:WaitForChild("DollQuest")

	if not dollQuest then
		warn("No folder!")
		return
	end

	dollQuest = dollQuest:Clone()
	local temp = dollQuest:FindFirstChild("TEMP")

	if temp then
		temp:Destroy()
	end

	dollQuest.Parent = workspace

	if DataController:Get("DollQuest") then
		local brokenDoll = dollQuest:FindFirstChild("BrokenDoll")

		if brokenDoll then
			brokenDoll:Destroy()
		end

		ToggleDoll(true)
		local thread = dollQuest:FindFirstChild("Thread")

		if thread then
			thread:Destroy()
		end
	else
		ToggleDoll(false)
		warn("[CLIENT]: Loading Doll Quest!")
		v = GetRemoteEvent("PickUpDollItem")
		LanaDollQuest:_initHay()
		LanaDollQuest:_initBear()
		LanaDollQuest:_initThread()
		LanaDollQuest:_SetupDollClaim()
	end
end

function LanaDollQuest._SetupDoll(_)
	dollQuest = Assets:WaitForChild("DollQuest")

	if not dollQuest then
		warn("No folder!")
		return
	end

	local temp = dollQuest:FindFirstChild("TEMP")

	if temp then
		temp:Destroy()
	end

	local brokenDoll = dollQuest:FindFirstChild("BrokenDoll")

	if DataController:Get("DollQuest") then
		return
	end

	brokenDoll.Parent = workspace
	ToggleDoll(false)
	CollectionService:GetInstanceAddedSignal("DOLL"):Connect(function(_)
		ToggleDoll(false)
	end)
end

return LanaDollQuest