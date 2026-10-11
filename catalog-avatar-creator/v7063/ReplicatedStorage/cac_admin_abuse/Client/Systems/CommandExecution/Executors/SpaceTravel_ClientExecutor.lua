local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@SFXManager")
local Quad = Enum.EasingStyle.Quad
local Out = Enum.EasingDirection.Out

local function getOrCreateFadeFrame(playerGui)
	local spaceTravelFadeGui = playerGui:FindFirstChild("SpaceTravelFadeGui")

	if spaceTravelFadeGui and spaceTravelFadeGui:IsA("ScreenGui") then
		local fadeFrame = spaceTravelFadeGui:FindFirstChild("FadeFrame")

		if fadeFrame and fadeFrame:IsA("Frame") then
			return fadeFrame
		else
			spaceTravelFadeGui:Destroy()
		end
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SpaceTravelFadeGui"
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 1000
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = playerGui
	local frame = Instance.new("Frame")
	frame.Name = "FadeFrame"
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromScale(1, 1)
	frame.Position = UDim2.fromScale(0, 0)
	frame.Parent = screenGui
	return frame
end

local SpaceTravelClientExecutor = {}
SpaceTravelClientExecutor.PayloadType = module.strictInterface({ ExecutorId = module.number })

function SpaceTravelClientExecutor.Start(p)
	local janitor = p.Janitor
	local fadeFrame = getOrCreateFadeFrame(Players.LocalPlayer:WaitForChild("PlayerGui"))
	local v = nil
	janitor:Add(function()
		if v then
			v:Cancel()
		end

		local parent = fadeFrame.Parent

		if parent and parent:IsA("ScreenGui") and parent.Parent then
			parent:Destroy()
		end
	end)
	local v2 = nil
	p.Server.Ambience:Connect(function(flag: boolean)
		if v2 then
			local v3 = v2
			local tween = TweenService:Create(v3, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Volume = 0
			})
			tween:Play()
			tween.Completed:Once(function()
				v3:Stop()
				v3:Destroy()
			end)
			v2 = nil
		end

		if flag then
			v2 = module2:CreateSound("SpaceTravelAmbience")
			v2.Looped = true
			v2:Play()
		end
	end)
	janitor:Add(function()
		if v2 then
			local v3 = v2
			local tween = TweenService:Create(v3, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Volume = 0
			})
			tween:Play()
			tween.Completed:Once(function()
				v3:Stop()
				v3:Destroy()
			end)
			v2 = nil
		end
	end)
	janitor:Add(p.Server.ScreenFade:Connect(function(p2)
		if v then
			v:Cancel()
		end

		local duration = p2.Duration or 0.35
		local backgroundTransparency = p2.ToBlack and 0 or 1
		local tween = TweenService:Create(fadeFrame, TweenInfo.new(duration, Quad, Out), {
			BackgroundTransparency = backgroundTransparency
		})
		v = tween
		tween:Play()

		if not p2.ToBlack then
			task.delay(duration, function()
				module2:Play("SpaceTravelMusicIntro")
				local sound = module2:CreateSound("SpaceTravelBreathing")
				sound.Looped = true
				sound:Play()
				janitor:Add(sound)
			end)
		end
	end))
end

function SpaceTravelClientExecutor:Stop() end

return SpaceTravelClientExecutor