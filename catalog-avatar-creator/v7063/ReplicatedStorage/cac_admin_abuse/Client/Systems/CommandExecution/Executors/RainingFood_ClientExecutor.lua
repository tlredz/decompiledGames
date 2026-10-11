local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
local module2 = require("@SFXManager")
local RainingFoodClientExecutor = {}
RainingFoodClientExecutor.PayloadType = module.strictInterface({ ExecutorId = module.number })

function RainingFoodClientExecutor.Start(p)
	local sound = module2:CreateSound("RainingFoodBGM")

	if sound then
		sound.Looped = true
		sound:Play()
		p.Janitor:Add(sound, "Destroy")
	end

	local v = {}

	local function startAnim(part) -- 2 equivalent calls inferred from this helper
		if v[part] then
			return
		end

		local position = part.CFrame.Position
		local total = 0
		v[part] = RunService.Heartbeat:Connect(function(dt: number)
			total += dt
			part.CFrame = CFrame.new(position.X, position.Y + math.sin(total * 2) * 0.4, position.Z) * CFrame.Angles(0, math.rad(total * 90), 0)
		end)
	end

	local function stopAnim(p2)
		local connection = v[p2]

		if connection then
			connection:Disconnect()
			v[p2] = nil
		end
	end

	for _, part in CollectionService:GetTagged("RainingFoodGear") do
		if part:IsA("BasePart") then
			startAnim(part) -- inferred equivalent call
		end
	end

	p.Janitor:Add(CollectionService:GetInstanceAddedSignal("RainingFoodGear"):Connect(function(part)
		if part:IsA("BasePart") then
			startAnim(part) -- inferred equivalent call
		end
	end), "Disconnect")
	p.Janitor:Add(CollectionService:GetInstanceRemovedSignal("RainingFoodGear"):Connect(function(part)
		local connection = part:IsA("BasePart") and v[part]

		if connection then
			connection:Disconnect()
			v[part] = nil
		end
	end), "Disconnect")
	p.Janitor:Add(function()
		for _, connection in v do
			connection:Disconnect()
		end

		table.clear(v)
	end, true)
end

function RainingFoodClientExecutor.Stop(_) end

return RainingFoodClientExecutor