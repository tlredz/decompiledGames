local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
require("@CommandNetworking")
local module2 = require("@SFXManager")
local LocalPlayer = Players.LocalPlayer
local _ = { FovDefault = 70, FovGlitchMin = 50, FovGlitchMax = 110, GlitchChance = 0.08 }
local Guest666ClientExecutor = {}
Guest666ClientExecutor.PayloadType = module.strictInterface({ ExecutorId = module.number })

function Guest666ClientExecutor.Start(p)
	local janitor = p.Janitor
	module2:Play("Guest666IntroBass", { Parent = workspace })
	module2:Play("Guest666IntroHorns", { Parent = workspace })
	local v = 0
	local v2 = false
	local v3 = false
	local v4 = nil
	local thread = nil

	local function getLocalHumanoid() -- 2 equivalent calls inferred from this helper
		local character = LocalPlayer.Character

		if character then
			return character:FindFirstChildOfClass("Humanoid")
		end

		return nil
	end

	local function bindStep(p2: string, p3: number, callback, callback2)
		RunService:BindToRenderStep(p2, p3, callback)
		janitor:Add(function()
			RunService:UnbindFromRenderStep(p2)
			callback2()
		end)
	end

	janitor:Add(function()
		if v4 and v4.Parent then
			v4:Destroy()
		end

		if thread then
			task.cancel(thread)
		end
	end)

	local function applyDebuff(duration: number)
		v = os.clock() + duration

		if not (v4 and v4.Parent) then
			v4 = module2:CreateSound("Guest666PlayerGlitched", { Parent = workspace })

			if v4 then
				v4.Looped = true
				v4:Play()
			end
		end

		if thread then
			task.cancel(thread)
		end

		thread = task.delay(duration, function()
			if v4 and v4.Parent then
				v4:Destroy()
				v4 = nil
			end

			thread = nil
		end)

		if not v2 then
			v2 = true
			local v5 = Enum.RenderPriority.Character.Value + 1

			local function fn() -- 1 equivalent call inferred from this helper
				v2 = false
			end

			RunService:BindToRenderStep("Guest666InvertControls", v5, function()
				local now = os.clock()

				if v <= now then
					RunService:UnbindFromRenderStep("Guest666InvertControls")
					fn() -- inferred equivalent call
				else
					local localHumanoid = getLocalHumanoid() -- inferred equivalent call

					if not localHumanoid then
						return
					end

					local moveDirection = localHumanoid.MoveDirection

					if moveDirection.Magnitude > 0 then
						localHumanoid:Move(-moveDirection, false)
					end
				end
			end)
			local v6 = "Guest666InvertControls"
			janitor:Add(function()
				RunService:UnbindFromRenderStep(v6)
				fn()
			end)
		end

		if not v3 then
			v3 = true
			local v5 = Enum.RenderPriority.Camera.Value + 1

			local function fn()
				workspace.CurrentCamera.FieldOfView = 70
				v3 = false
			end

			RunService:BindToRenderStep("Guest666CameraGlitch", v5, function()
				local now = os.clock()

				if v <= now then
					workspace.CurrentCamera.FieldOfView = 70
					RunService:UnbindFromRenderStep("Guest666CameraGlitch")
					v3 = false
				else
					local localHumanoid = getLocalHumanoid() -- inferred equivalent call

					if not (localHumanoid and localHumanoid.MoveDirection.Magnitude ~= 0) then
						return
					end

					if math.random() < 0.08 then
						workspace.CurrentCamera.FieldOfView = math.random(50, 110)
					else
						workspace.CurrentCamera.FieldOfView = 70
					end
				end
			end)
			local v6 = "Guest666CameraGlitch"
			janitor:Add(function()
				RunService:UnbindFromRenderStep(v6)
				fn()
			end)
		end
	end

	janitor:Add(p.Server.InvertControls:Connect(function(p2)
		applyDebuff(p2.Duration)
	end))
end

function Guest666ClientExecutor.Stop(_) end

return Guest666ClientExecutor