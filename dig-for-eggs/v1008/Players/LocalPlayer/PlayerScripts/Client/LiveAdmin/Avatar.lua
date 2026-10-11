local createVector = vector.create
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LiveAdminConfig = require(ReplicatedStorage.Shared.LiveAdminConfig)
local AvatarSource = require(script.Parent.AvatarSource)
local Hammer = require(script.Parent.Hammer)
local Nameplate = require(script.Parent.Nameplate)

local function hide(p, folder)
	local hiddenTransparencies = p.HiddenTransparencies

	if not hiddenTransparencies then
		return
	end

	for _, descendant in folder:GetDescendants() do
		if not (descendant:IsA("BasePart") or descendant:IsA("Decal")) then
			continue
		end

		if hiddenTransparencies[descendant] == nil then
			hiddenTransparencies[descendant] = descendant.Transparency
		end

		descendant.Transparency = 1
	end
end

local function getPartBottomY(instance) -- 2 equivalent calls inferred from this helper
	local cframe = instance.CFrame
	local size = instance.Size
	local _, _, _, _, _, _, v, v2, v3 = cframe:GetComponents()
	local v4 = 0.5 * (math.abs(v) * size.X + math.abs(v2) * size.Y + math.abs(v3) * size.Z)
	return cframe.Position.Y - v4
end

local function getRootToGroundOffset(folder, humanoidRootPart, hammer)
	local v = 1e999

	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") or hammer and part:IsDescendantOf(hammer) then
			continue
		end

		v = math.min(v, getPartBottomY(part)) -- inferred equivalent call
	end

	if v == 1e999 then
		return 0
	end

	return humanoidRootPart.Position.Y - v
end

local function getFlatFacingDirection(p) -- 1 equivalent call inferred from this helper
	local v = typeof(p) ~= "Vector3" and createVector(0, 0, 0) or Vector3.new(p.X, 0, p.Z)

	if v.Magnitude > 0.01 then
		return v.Unit
	end

	return createVector(0, 0, -1)
end

local Avatar = {}

function Avatar.create(parent, p, p2, p3)
	local v = type(p3) ~= "table" and {} or p3
	local userId = math.floor(tonumber(v.UserId) or 0)
	local folder = AvatarSource.create(userId)

	if not pcall(folder.ScaleTo, folder, LiveAdminConfig.AvatarScale) then
		folder:Destroy()
		folder = AvatarSource.fallback()
		folder:ScaleTo(LiveAdminConfig.AvatarScale)
	end

	AvatarSource.sanitize(folder)
	local humanoidRootPart = folder:FindFirstChild("HumanoidRootPart", true)
		or folder:FindFirstChildWhichIsA("BasePart", true)
	local head = folder:FindFirstChild("Head", true) or humanoidRootPart

	if not (humanoidRootPart and head and head:IsA("BasePart")) then
		folder:Destroy()
		return nil
	end

	if humanoidRootPart:IsA("BasePart") then
		folder.PrimaryPart = humanoidRootPart
	end

	local v2 = {
		Avatar = folder,
		Head = head,
		HiddenTransparencies = {},
		Root = humanoidRootPart,
		RootToGroundOffset = 0
	}
	hide(v2, folder)
	local flatFacingDirection = getFlatFacingDirection(p2) -- inferred equivalent call

	local function pivotToSpawn()
		local rootToGroundOffset = getRootToGroundOffset(folder, humanoidRootPart, v2.Hammer)
		local v3

		if typeof(p) == "Vector3" then
			v3 = p
		else
			v3 = humanoidRootPart.Position - Vector3.new(0, rootToGroundOffset, 0)
		end

		local v4 = v3 + Vector3.new(0, rootToGroundOffset, 0)
		folder:PivotTo(CFrame.lookAt(v4, v4 + flatFacingDirection, createVector(0, 1, 0)))
		v2.RootToGroundOffset = rootToGroundOffset
	end

	pivotToSpawn()
	folder.Parent = parent
	local humanoid = folder:FindFirstChildOfClass("Humanoid")
	v2.Humanoid = humanoid

	if humanoid then
		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") and part ~= humanoidRootPart then
				part.Anchored = false
			end
		end
	end

	local nameplate = Nameplate(head, v.DisplayName or "Developer", v.ShowVerifiedBadge)
	nameplate.Enabled = false
	v2.Nameplate = nameplate

	if humanoid then
		local hammer, hammerHandle, hammerGrip = Hammer.createAndEquip(folder, humanoid, function(p4)
			hide(v2, p4)
		end)
		v2.Hammer = hammer
		v2.HammerGrip = hammerGrip
		v2.HammerHandle = hammerHandle
	end

	hide(v2, folder)
	RunService.RenderStepped:Wait()
	pivotToSpawn()
	v2.EmergeDepth = head.Position.Y + head.Size.Y * 0.5 - p.Y + 0.1
	return v2
end

function Avatar:getRootToFeetOffset()
	local feet = self.Feet

	if not feet then
		feet = {}

		for _, childName in { "LeftFoot", "RightFoot", "Left Leg", "Right Leg" } do
			local part = self.Avatar:FindFirstChild(childName, true)

			if part and part:IsA("BasePart") then
				table.insert(feet, part)
			end
		end

		self.Feet = feet
	end

	local v = 1e999

	for _, v2 in feet do
		if v2.Parent then
			v = math.min(v, getPartBottomY(v2)) -- inferred equivalent call
		end
	end

	if v == 1e999 then
		return nil
	end

	return self.Root.Position.Y - v
end

function Avatar:reveal()
	local hiddenTransparencies = self.HiddenTransparencies

	if not hiddenTransparencies then
		return
	end

	self.HiddenTransparencies = nil

	for k, hiddenTransparency in hiddenTransparencies do
		if k.Parent then
			k.Transparency = hiddenTransparency
		end
	end

	if self.Nameplate then
		self.Nameplate.Enabled = true
	end
end

return Avatar