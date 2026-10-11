local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LiveAdminConfig = require(ReplicatedStorage.Shared.LiveAdminConfig)

local function sanitizeParts(folder)
	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("Script") or descendant:IsA("LocalScript") or descendant:IsA("ModuleScript") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.Massless = true
		elseif descendant:IsA("Humanoid") then
			descendant.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			descendant.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
			descendant.NameDisplayDistance = 0
		end
	end
end

local function createFallbackAvatar()
	local humanoidDescription = Instance.new("HumanoidDescription")
	local success, result = pcall(
		Players.CreateHumanoidModelFromDescriptionAsync,
		Players,
		humanoidDescription,
		Enum.HumanoidRigType.R15
	)
	humanoidDescription:Destroy()

	if success and result and result:IsA("Model") then
		result.Name = "DeveloperAvatarFallback"
		return result
	end

	local model = Instance.new("Model")
	model.Name = "DeveloperAvatarFallback"

	local function createPart(name, size, color, position)
		local part = Instance.new("Part")
		part.Name = name
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.Size = size
		part.CFrame = CFrame.new(position)
		part.Parent = model
		return part
	end

	local color = Color3.fromRGB(40, 40, 45)
	local part = Instance.new("Part")
	part.Name = "HumanoidRootPart"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Size = createVector(2, 2, 1)
	part.CFrame = CFrame.new(createVector(0, 3, 0))
	part.Parent = model
	part.Transparency = 1
	local color2 = Color3.fromRGB(33, 117, 255)
	local part2 = Instance.new("Part")
	part2.Name = "Torso"
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.Color = color2
	part2.Material = Enum.Material.SmoothPlastic
	part2.Size = createVector(3.2, 3.5, 1.7)
	part2.CFrame = CFrame.new(createVector(0, 4.5, 0))
	part2.Parent = model
	local color3 = Color3.fromRGB(255, 204, 145)
	local part3 = Instance.new("Part")
	part3.Name = "Head"
	part3.Anchored = true
	part3.CanCollide = false
	part3.CanQuery = false
	part3.CanTouch = false
	part3.Color = color3
	part3.Material = Enum.Material.SmoothPlastic
	part3.Size = createVector(2.2, 2.2, 2.2)
	part3.CFrame = CFrame.new(createVector(0, 7.35, 0))
	part3.Parent = model
	local color4 = Color3.fromRGB(255, 204, 145)
	local part4 = Instance.new("Part")
	part4.Name = "Left Arm"
	part4.Anchored = true
	part4.CanCollide = false
	part4.CanQuery = false
	part4.CanTouch = false
	part4.Color = color4
	part4.Material = Enum.Material.SmoothPlastic
	part4.Size = createVector(1.2, 3.5, 1.2)
	part4.CFrame = CFrame.new(createVector(-2.25, 4.5, 0))
	part4.Parent = model
	local color5 = Color3.fromRGB(255, 204, 145)
	local part5 = Instance.new("Part")
	part5.Name = "Right Arm"
	part5.Anchored = true
	part5.CanCollide = false
	part5.CanQuery = false
	part5.CanTouch = false
	part5.Color = color5
	part5.Material = Enum.Material.SmoothPlastic
	part5.Size = createVector(1.2, 3.5, 1.2)
	part5.CFrame = CFrame.new(createVector(2.25, 4.5, 0))
	part5.Parent = model
	local color6 = Color3.fromRGB(35, 44, 65)
	local part6 = Instance.new("Part")
	part6.Name = "Left Leg"
	part6.Anchored = true
	part6.CanCollide = false
	part6.CanQuery = false
	part6.CanTouch = false
	part6.Color = color6
	part6.Material = Enum.Material.SmoothPlastic
	part6.Size = createVector(1.35, 3.4, 1.4)
	part6.CFrame = CFrame.new(createVector(-0.85, 1.45, 0))
	part6.Parent = model
	local color7 = Color3.fromRGB(35, 44, 65)
	local part7 = Instance.new("Part")
	part7.Name = "Right Leg"
	part7.Anchored = true
	part7.CanCollide = false
	part7.CanQuery = false
	part7.CanTouch = false
	part7.Color = color7
	part7.Material = Enum.Material.SmoothPlastic
	part7.Size = createVector(1.35, 3.4, 1.4)
	part7.CFrame = CFrame.new(createVector(0.85, 1.45, 0))
	part7.Parent = model
	model.PrimaryPart = part
	return model
end

local function createAvatar(p)
	local v = false
	local flag = true
	local v2 = nil
	local v3 = nil
	task.spawn(function()
		local success, result = pcall(function()
			return Players:CreateHumanoidModelFromUserIdAsync(p)
		end)

		if flag then
			if success and result and result:IsA("Model") then
				v2 = result
			else
				v3 = result
			end

			v = true
		elseif success and result and typeof(result) == "Instance" then
			result:Destroy()
		end
	end)
	local v4 = os.clock() + LiveAdminConfig.AvatarLoadTimeoutSeconds

	while not v and os.clock() < v4 do
		task.wait()
	end

	flag = false

	if v2 then
		v2.Name = "DeveloperAvatar"
		return v2
	end

	warn(`Could not load the admin avatar; using the local fallback model: {v3}`)
	return (createFallbackAvatar())
end

return { create = createAvatar, fallback = createFallbackAvatar, sanitize = sanitizeParts }