local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
local module2 = require("@CameraShakeController")
local module3 = require("@SFXManager")
local v = {
	HueCycleSpeed = 0.15,
	ColorSaturation = 0.4,
	ColorValue = 0.9,
	FovBoostAmount = 25,
	FovZoomOutTime = 0.12,
	FovReturnTime = 0.55,
	ShakeConfig = {
		MaxMagnitude = 0.35,
		Roughness = 10,
		Intensity = 1,
		FadeIn = 0,
		FadeOut = 0.45,
		PositionInfluence = createVector(0.05, 0.05, 0.15),
		RotationInfluence = createVector(0.4, 0.1, 0.6)
	},
	ShakeDuration = 0.15
}
local RainbowClientExecutor = {}
RainbowClientExecutor.PayloadType = module.interface({})

function RainbowClientExecutor.Start(data)
	local janitor = data.Janitor
	local currentCamera = workspace.CurrentCamera
	local v2 = "Rainbow_Boost_" .. data.InstanceId
	local baseplate = workspace:FindFirstChild("Baseplate")

	if baseplate and baseplate:IsA("BasePart") then
		local color = baseplate.Color
		local v3 = 0
		janitor:Add(RunService.Heartbeat:Connect(function(dt)
			v3 = (v3 + dt * v.HueCycleSpeed) % 1
			baseplate.Color = Color3.fromHSV(v3, v.ColorSaturation, v.ColorValue)
		end), "Disconnect")
		janitor:Add(function()
			if baseplate.Parent then
				baseplate.Color = color
			end
		end)
	end

	local sound = module3:CreateSound("RainbowAmbient", { Parent = workspace })

	if sound then
		sound.Looped = true
		sound:Play()
		janitor:Add(sound, "Destroy")
	end

	local fieldOfView = currentCamera.FieldOfView
	local v3 = nil
	janitor:Add(data.Server.BoostTriggered:Connect(function()
		if v3 then
			v3:Cancel()
		end

		v3 = TweenService:Create(
			currentCamera,
			TweenInfo.new(v.FovZoomOutTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{
				FieldOfView = fieldOfView + v.FovBoostAmount
			}
		)
		module2:BeginDynamic(v2, v.ShakeConfig)
		task.delay(v.ShakeDuration, function()
			module2:EndDynamic(v2, v.ShakeConfig.FadeOut)
		end)

		if v3 then
			v3:Play()
			v3.Completed:Once(function(p)
				if p ~= Enum.PlaybackState.Completed then
					return
				end

				v3 = TweenService:Create(
					currentCamera,
					TweenInfo.new(v.FovReturnTime, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{ FieldOfView = fieldOfView }
				)
				v3:Play()
			end)
		end
	end), "Disconnect")
	janitor:Add(function()
		if v3 then
			v3:Cancel()
		end
	end)
end

function RainbowClientExecutor.Stop(_) end

return RainbowClientExecutor