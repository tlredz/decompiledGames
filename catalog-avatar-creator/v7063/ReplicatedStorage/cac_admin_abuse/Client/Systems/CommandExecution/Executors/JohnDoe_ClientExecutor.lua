local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@CommandNetworking")
local module3 = require("@Assets")
local module4 = require("@SFXManager")
local LocalPlayer = Players.LocalPlayer
local infectionGui = module3.JohnDoe.InfectionGui
local _ = { FovDefault = 70, FovGlitchMin = 50, FovGlitchMax = 110, GlitchChance = 0.08 }

local function slowHumanoid(humanoid) -- 1 equivalent call inferred from this helper
	local walkSpeed = humanoid.WalkSpeed
	local jumpPower = humanoid.JumpPower
	local jumpHeight = humanoid.JumpHeight
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	return function()
		if humanoid.Parent then
			humanoid.WalkSpeed = walkSpeed
			humanoid.JumpPower = jumpPower
			humanoid.JumpHeight = jumpHeight
		end
	end
end

local function startFovGlitch(fn)
	local v = true
	RunService:BindToRenderStep("JohnDoeInfectionCamera", Enum.RenderPriority.Camera.Value + 1, function()
		if not v then
			return
		end

		local v2 = fn()

		if not v2 or v2.MoveDirection.Magnitude == 0 then
			return
		end

		if math.random() < 0.08 then
			workspace.CurrentCamera.FieldOfView = math.random(50, 110)
		else
			workspace.CurrentCamera.FieldOfView = 70
		end
	end)
	return function()
		v = false
		RunService:UnbindFromRenderStep("JohnDoeInfectionCamera")
		workspace.CurrentCamera.FieldOfView = 70
	end
end

local function startVhsGlitch(p) -- 1 equivalent call inferred from this helper
	local flag = true
	task.spawn(function()
		while flag do
			task.wait(math.random() * 0.3 + 0.05)

			if not flag then
				break
			end

			p.Visible = false
			module4:Play("JohnDoeGlitch", { Parent = workspace })
			task.wait(math.random() * 0.08 + 0.02)

			if not flag then
				break
			end

			p.Visible = true
		end
	end)
	return function()
		flag = false
		p.Visible = true
	end
end

local JohnDoeClientExecutor = {}
JohnDoeClientExecutor.PayloadType = module.strictInterface({ ExecutorId = module.number })
JohnDoeClientExecutor.Server = { Possess = module2.createEvent() }

function JohnDoeClientExecutor.Start(p)
	local janitor = p.Janitor
	local clone = infectionGui:Clone()
	clone.Parent = LocalPlayer.PlayerGui
	clone.Enabled = false
	janitor:Add(clone, "Destroy")
	local vhs = clone:WaitForChild("VHS")
	local v = 0
	local v2 = nil
	local v3 = nil
	local v4 = nil
	local v5 = nil

	local function stopPossess()
		if v2 then
			v2()
			v2 = nil
		end

		if v3 then
			v3()
			v3 = nil
		end

		if v4 then
			v4()
			v4 = nil
		end

		if v5 and v5.Parent then
			v5:Destroy()
			v5 = nil
		end

		clone.Enabled = false
		LocalPlayer:SetAttribute("Possessed", false)
	end

	janitor:Add(stopPossess)
	janitor:Add(p.Server.Possess:Connect(function(p2)
		v = os.clock() + p2.Duration

		if LocalPlayer:GetAttribute("Possessed") then
			return
		end

		task.spawn(function()
			local character = LocalPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if not humanoid then
				return
			end

			LocalPlayer:SetAttribute("Possessed", true)
			clone.Enabled = true
			v4 = slowHumanoid(humanoid) -- inferred equivalent call
			v5 = module4:CreateSound("JohnDoeNoise", { Parent = workspace })

			if v5 then
				v5.Looped = true
				v5:Play()
			end

			v2 = startVhsGlitch(vhs) -- inferred equivalent call
			v3 = startFovGlitch(function()
				local character2 = LocalPlayer.Character
				return character2 and character2:FindFirstChildOfClass("Humanoid")
			end)

			repeat
				task.wait(0.5)
				local now = os.clock()
			until v <= now

			stopPossess()
		end)
	end))
end

function JohnDoeClientExecutor.Stop(_) end

return JohnDoeClientExecutor