local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@Shared/Assets")
local module3 = require("@SFXManager")
local _1x1x1x1xClientExecutor = {
	PayloadType = module.strictInterface({ ExecutorId = module.number })
}
local flag = false
local v = {
	{
		R = { Min = 100, Max = 200 },
		G = { Set = 0 },
		B = { Set = 0 }
	}
}

local function doRedGlitch(duration)
	if flag then
		return
	end

	local humanoid = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	local cameraOffset = not humanoid and createVector(0, 0, 0) or humanoid.CameraOffset
	local colorCorrection = Lighting:FindFirstChild("ColorCorrection")
	local color = Color3.new(1, 1, 1)
	local saturation

	if colorCorrection then
		color = colorCorrection.TintColor
		saturation = colorCorrection.Saturation
	else
		saturation = 0
	end

	flag = true
	task.spawn(function()
		local _ = { R = 0, G = 0, B = 0 }

		if duration == nil then
			duration = math.random(40, 60) / 100
		end

		local total = 0

		while total < duration do
			local v2 = math.random(0, 5) / 100

			if math.random(0, 3) == 3 then
				v2 *= 2
			end

			local vector = Vector3.new(math.random(-1, 1), math.random(-1, 1), math.random(-1, 1))
			local v3 = { R = math.random(-2500, 2555), G = -255, B = -255 }
			local saturation2 = math.random(-50, 50)
			total += v2
			local clone = module2["1x1x1x1x"].Static:Clone()
			clone.Parent = workspace
			clone.PlaybackSpeed = math.random(80, 120) / 100
			clone.Distortion.Level = math.random(0, 100) / 100
			clone.Looped = false
			clone:Play()
			clone.Ended:Connect(function()
				clone:Destroy()
			end)
			local character = Players.LocalPlayer.Character

			if character then
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				humanoid.CameraOffset = vector
			end

			local colorCorrection2 = Lighting:FindFirstChild("ColorCorrection")

			if colorCorrection2 then
				colorCorrection2.TintColor = Color3.fromRGB(v3.R, v3.G, v3.B)
				colorCorrection2.Saturation = saturation2
			end

			task.wait(v2)
		end

		local character = Players.LocalPlayer.Character

		if character then
			local humanoid_2 = character:FindFirstChildOfClass("Humanoid")
			humanoid_2.CameraOffset = cameraOffset
		end

		local colorCorrection2 = Lighting:FindFirstChild("ColorCorrection")

		if colorCorrection2 then
			colorCorrection2.TintColor = color
			colorCorrection2.Saturation = saturation
		end

		flag = false
	end)
end

local function doGlitch(duration: number, glitchStrength, p)
	if flag then
		return
	end

	local v2 = p or { Min = -100, Max = 100 }
	local v3 = duration or 60
	local v4 = v[math.random(1, #v)]
	local v5 = glitchStrength or 1
	local humanoid = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	local cameraOffset = not humanoid and createVector(0, 0, 0) or humanoid.CameraOffset
	local colorCorrection = Lighting:FindFirstChild("ColorCorrection")
	local color = Color3.new(1, 1, 1)
	local saturation

	if colorCorrection then
		color = colorCorrection.TintColor
		saturation = colorCorrection.Saturation
	else
		saturation = 0
	end

	flag = true
	task.spawn(function()
		local _ = { R = 0, G = 0, B = 0 }
		local clone = module2["1x1x1x1x"].Static:Clone()
		clone.Parent = workspace
		clone.Playing = true

		while v3 > 0 do
			glitchStrength = v5
			local v6 = math.random(0, 5) / 100

			if math.random(0, 3) == 3 then
				v6 *= 2
			end

			local cameraOffset2 = Vector3.new(math.random(-1, 1) / 4, math.random(-1, 1) / 4, math.random(-1, 1) / 4) * glitchStrength
			local v7 = {}

			for k, v8 in v4 do
				if v8.Min and v8.Max then
					v7[k] = math.random(v8.Min, v8.Max) * glitchStrength
				else
					v7[k] = v8.Set
				end
			end

			local saturation2 = math.random(v2.Min, v2.Max) * glitchStrength * 0.1
			v3 -= v6
			local character = Players.LocalPlayer.Character

			if character then
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				humanoid.CameraOffset = cameraOffset2
			end

			local colorCorrection2 = Lighting:FindFirstChild("ColorCorrection")

			if colorCorrection2 then
				colorCorrection2.TintColor = Color3.fromRGB(v7.R, v7.G, v7.B)
				colorCorrection2.Saturation = saturation2
			end

			task.wait(v6)
		end

		local character = Players.LocalPlayer.Character

		if character then
			local humanoid_2 = character:FindFirstChildOfClass("Humanoid")
			humanoid_2.CameraOffset = cameraOffset
		end

		local colorCorrection2 = Lighting:FindFirstChild("ColorCorrection")

		if colorCorrection2 then
			colorCorrection2.TintColor = color
			colorCorrection2.Saturation = saturation
		end

		clone.Playing = false
		clone:Destroy()
		flag = false
	end)
end

function _1x1x1x1xClientExecutor.Start(p)
	local janitor = p.Janitor
	module3:Play("X1IntroBass", { Parent = workspace })
	module3:Play("X1IntroHorns", { Parent = workspace })
	janitor:Add(p.Server.Glitch:Connect(function(p2)
		if math.random(1, 2) == 1 then
			doRedGlitch(p2.duration)
		else
			doGlitch(p2.duration, p2.glitchStrength, { Min = -1, Max = 1 })
		end
	end))
	janitor:Add(p.Server.BeamAttack:Connect(function(p2)
		local v2 = CollectionService:GetTagged("1x1x1x1xBoss")[1]
		local faceCenterAttachment = v2 and v2:FindFirstChild("FaceCenterAttachment", true)

		if not faceCenterAttachment then
			return
		end

		local playerByUserId = Players:GetPlayerByUserId(p2.TargetUserId)
		local character = playerByUserId and playerByUserId.Character
		local upperTorso = character and character:FindFirstChild("UpperTorso")
		local bodyFrontAttachment = upperTorso and upperTorso:FindFirstChild("BodyFrontAttachment")

		if not bodyFrontAttachment then
			return
		end

		local worldPosition = faceCenterAttachment.WorldPosition
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Transparency = 1
		part.Size = createVector(0.05, 0.05, 0.05)
		part.CFrame = CFrame.new(worldPosition)
		part.Parent = workspace
		local attachment = Instance.new("Attachment")
		attachment.Parent = part
		local beam = Instance.new("Beam")
		beam.Attachment0 = faceCenterAttachment
		beam.Attachment1 = attachment
		beam.Color = ColorSequence.new(Color3.fromRGB(255, 0, 80))
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Width0 = 1.5
		beam.Width1 = 0.8
		beam.Brightness = 10
		beam.ZOffset = 2
		beam.FaceCamera = true
		beam.Segments = 1
		beam.Transparency = NumberSequence.new(0)
		beam.Parent = workspace
		local total = 0
		local v3 = "travel"
		local heartbeatConnection = nil
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
			total += dt

			if v3 == "travel" then
				if bodyFrontAttachment.Parent then
					local v4 = math.clamp(total / 0.2, 0, 1)
					part.CFrame = CFrame.new(worldPosition:Lerp(bodyFrontAttachment.WorldPosition, v4))

					if total >= 0.2 then
						v3 = "hold"
						total = 0
					end
				else
					heartbeatConnection:Disconnect()
					beam:Destroy()
					part:Destroy()
				end
			elseif v3 == "hold" then
				if bodyFrontAttachment.Parent then
					part.CFrame = CFrame.new(bodyFrontAttachment.WorldPosition)
				end

				if total >= 0.15 then
					v3 = "fade"
					total = 0
				end
			elseif v3 == "fade" then
				if bodyFrontAttachment.Parent then
					part.CFrame = CFrame.new(bodyFrontAttachment.WorldPosition)
				end

				beam.Transparency = NumberSequence.new((math.clamp(total / 0.1, 0, 1)))

				if total >= 0.1 then
					heartbeatConnection:Disconnect()
					beam:Destroy()
					part:Destroy()
				end
			end
		end)
		janitor:Add(function()
			heartbeatConnection:Disconnect()

			if beam.Parent then
				beam:Destroy()
			end

			if part.Parent then
				part:Destroy()
			end
		end)
	end))
end

function _1x1x1x1xClientExecutor.Stop(_) end

return _1x1x1x1xClientExecutor