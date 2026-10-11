local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@SFXManager")
local ReverseGravityClientExecutor = {}
ReverseGravityClientExecutor.PayloadType = module.strictInterface({ ExecutorId = module.number })

function ReverseGravityClientExecutor.Start(p)
	local v = 0
	local lastTime = tick()
	local flag = false
	module2:Play("ReverseGravityActivate", { Parent = workspace })
	module2:Play("ReverseGravityMusicEletricGuitar", { Parent = workspace })
	local sound = module2:CreateSound("ReverseGravityRipples", { Parent = workspace })

	if sound then
		sound.Looped = true
		sound:Play()
	end

	local sound2 = module2:CreateSound("ReverseGravityAmbientSpace", { Parent = workspace })

	if sound2 then
		sound2.Looped = true
		sound2:Play()
	end

	p.Janitor:Add(function()
		module2:Play("ReverseGravityEnd", { Parent = workspace })

		if sound2 and sound2.Parent then
			sound2:Destroy()
		end

		if sound and sound.Parent then
			sound.Looped = false
			sound.Ended:Once(function()
				sound:Destroy()
			end)
		end
	end)
	RunService:BindToRenderStep("ReverseGravity_CameraFlip", Enum.RenderPriority.Camera.Value + 1, function(p2)
		if flag then
			v = math.max(v - p2 / 9, 0)

			if v <= 0 then
				RunService:UnbindFromRenderStep("ReverseGravity_CameraFlip")
				return
			end
		else
			v = math.min(v + p2 / 9, 1)
		end

		local v2

		if flag then
			v2 = v ^ 3
		else
			v2 = 1 - (1 - v) ^ 3
		end

		local v3 = math.sin((tick() - lastTime) * 0.35 * 2 * 3.141592653589793) * 0.08726646259971647 * v2
		workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * CFrame.fromEulerAnglesXYZ(0, 0, v2 * 3.141592653589793 + v3)
	end)
	p.Janitor:Add(function()
		flag = true
	end)
end

function ReverseGravityClientExecutor.Stop(_) end

return ReverseGravityClientExecutor