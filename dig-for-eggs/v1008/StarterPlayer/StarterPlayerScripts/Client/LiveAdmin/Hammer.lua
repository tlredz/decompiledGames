local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local LiveAdminConfig = require(ReplicatedStorage2.Shared.LiveAdminConfig)
local ToolScale = require(script.Parent.ToolScale)

local function createFallback()
	local tool = Instance.new("Tool")
	tool.Name = "AdminHammerFallback"
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	local part = Instance.new("Part")
	part.Name = "Handle"
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Color = Color3.fromRGB(94, 55, 32)
	part.Material = Enum.Material.Wood
	part.Size = createVector(0.55, 7, 0.55)
	part.CFrame = CFrame.new()
	part.Parent = tool
	local part2 = Instance.new("Part")
	part2.Name = "HammerHead"
	part2.Anchored = false
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.Color = Color3.fromRGB(255, 198, 45)
	part2.Material = Enum.Material.Metal
	part2.Size = createVector(5, 2.2, 2.2)
	part2.CFrame = CFrame.new(0, 4.1, 0)
	part2.Parent = tool
	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Name = "HammerHeadWeld"
	weldConstraint.Part0 = part
	weldConstraint.Part1 = part2
	weldConstraint.Parent = part2
	return tool
end

local function cloneTemplate()
	local child = ReplicatedStorage:FindFirstChild(LiveAdminConfig.AssetsFolderName)
	local tool = child and child:FindFirstChild(LiveAdminConfig.HammerTemplateName)

	if tool and tool:IsA("Tool") and tool:FindFirstChild("Handle") and tool.Handle:IsA("BasePart") then
		local clone = tool:Clone()
		clone.Name = "AdminHammer"
		return clone
	else
		return nil
	end
end

local function findRightGrip(folder, handle)
	for _, jointInstance in folder:GetDescendants() do
		if
			jointInstance.Name == "RightGrip"
			and jointInstance:IsA("JointInstance")
			and (jointInstance.Part0 == handle or jointInstance.Part1 == handle)
		then
			return jointInstance
		end
	end

	return nil
end

local function createRightGrip(parent, instance, handle)
	local rightHand = parent:FindFirstChild("RightHand", true) or parent:FindFirstChild("Right Arm", true)

	if not (rightHand and rightHand:IsA("BasePart")) then
		return nil
	end

	local rightGripAttachment = rightHand:FindFirstChild("RightGripAttachment")
	local rightGripAttachment2 = handle:FindFirstChild("RightGripAttachment")
	local motor6D = Instance.new("Motor6D")
	motor6D.Name = "RightGrip"
	motor6D.Part0 = rightHand
	motor6D.Part1 = handle
	local c0

	if rightGripAttachment and rightGripAttachment:IsA("Attachment") then
		c0 = rightGripAttachment.CFrame
	else
		c0 = CFrame.new(0, -rightHand.Size.Y * 0.5, 0) * CFrame.Angles(-1.5707963267948966, 0, 0)
	end

	motor6D.C0 = c0
	local c1

	if rightGripAttachment2 and rightGripAttachment2:IsA("Attachment") then
		c1 = rightGripAttachment2.CFrame
	else
		c1 = instance.Grip * CFrame.Angles(1.5707963267948966, 0, 0)
	end

	motor6D.C1 = c1
	motor6D.Parent = rightHand
	return motor6D
end

local function equip(parent, object, instance)
	instance.Parent = parent
	object:EquipTool(instance)
	local handle = instance:FindFirstChild("Handle")

	if not (handle and handle:IsA("BasePart")) then
		return nil, nil
	end

	local v = os.clock() + 0.35
	local v2

	while true do
		v2 = findRightGrip(parent, handle)

		if v2 then
			break
		end

		task.wait()

		if not (v <= os.clock() or not parent.Parent) then
			continue
		end

		local rightGrip = createRightGrip(parent, instance, handle)

		if rightGrip then
			return handle, rightGrip
		end

		return nil, nil
	end

	return handle, v2
end

local function prepare(instance) -- 2 equivalent calls inferred from this helper
	if pcall(ToolScale, instance, LiveAdminConfig.AvatarScale) then
		return instance
	end

	instance:Destroy()
	return nil
end

return {
	createAndEquip = function(parent, p, callback)
		local template = cloneTemplate()

		if template and not pcall(ToolScale, template, LiveAdminConfig.AvatarScale) then
			template:Destroy()
			template = nil
		end

		if not template then
			template = createFallback()
			template = prepare(template) -- inferred equivalent call
		end

		if not template then
			return nil, nil, nil
		end

		if callback then
			callback(template)
		end

		local v, v2 = equip(parent, p, template)

		if v and v2 then
			return template, v, v2
		end

		template:Destroy()
		local v3 = prepare(createFallback()) -- inferred equivalent call

		if not v3 then
			return nil, nil, nil
		end

		if callback then
			callback(v3)
		end

		local v4, v5 = equip(parent, p, v3)

		if v4 and v5 then
			return v3, v4, v5
		end

		v3:Destroy()
		return nil, nil, nil
	end
}