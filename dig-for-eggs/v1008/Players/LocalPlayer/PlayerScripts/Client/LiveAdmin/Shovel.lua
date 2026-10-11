local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LiveAdminConfig = require(ReplicatedStorage.Shared.LiveAdminConfig)
local ShovelGrip = require(ReplicatedStorage.Shared.ShovelGrip)
local ShovelSupport = require(ReplicatedStorage.Shared.ShovelSupport)
local ShovelHold = require(ReplicatedStorage.Shared.ShovelHold)
local ToolScale = require(script.Parent.ToolScale)

local function scaledFrame(handOffset) -- 1 equivalent call inferred from this helper
	return CFrame.new(handOffset.Position * LiveAdminConfig.AvatarScale) * handOffset.Rotation
end

local Shovel = {}

function Shovel.create(p)
	local avatar = p.Avatar
	local rightHand = avatar and (avatar:FindFirstChild("RightHand") or avatar:FindFirstChild("Right Arm"))
	local child = ReplicatedStorage:FindFirstChild(LiveAdminConfig.AssetsFolderName)
	local child2 = child and child:FindFirstChild(LiveAdminConfig.ShovelTemplateName)

	if not (avatar and avatar.Parent and rightHand and rightHand:IsA("BasePart") and child2) then
		return nil
	end

	local clone = child2:Clone()
	local handle = clone and clone:FindFirstChild("Handle")

	if handle and handle:IsA("BasePart") then
		clone.Name = "LiveBasicShovel"
		clone.Grip = ShovelGrip.get(clone)

		for _, descendant in clone:GetDescendants() do
			if descendant:IsA("JointInstance") or descendant:IsA("WeldConstraint") then
				descendant:Destroy()
			end
		end

		ToolScale(clone, LiveAdminConfig.AvatarScale)
		local c0 = scaledFrame(ShovelGrip.HandOffset) -- inferred equivalent call
		local cframe = handle.CFrame
		local v = rightHand.CFrame * c0 * clone.Grip:Inverse()

		for _, part in clone:GetDescendants() do
			if not part:IsA("BasePart") then
				continue
			end

			part.CFrame = v * cframe:ToObjectSpace(part.CFrame)

			if part == handle then
				continue
			end

			local weldConstraint = Instance.new("WeldConstraint")
			weldConstraint.Part0 = handle
			weldConstraint.Part1 = part
			weldConstraint.Parent = part
		end

		local folder = Instance.new("Folder")
		folder.Name = "LiveDigEquipment"
		folder.Parent = avatar
		clone.Parent = folder
		local motor6D = Instance.new("Motor6D")
		motor6D.Name = "Handle"
		motor6D.Part0 = rightHand
		motor6D.Part1 = handle
		local grip = clone.Grip
		motor6D.C0 = c0
		motor6D.C1 = grip
		motor6D.Parent = rightHand
		local hidden = {}

		if p.Hammer then
			for _, descendant in p.Hammer:GetDescendants() do
				if descendant:IsA("BasePart") or descendant:IsA("Decal") then
					hidden[descendant] = descendant.Transparency
					descendant.Transparency = 1
				elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") or descendant:IsA("Beam") then
					hidden[descendant] = descendant.Enabled
					descendant.Enabled = false
				end
			end
		end

		return {
			Folder = folder,
			Joint = motor6D,
			Handle = handle,
			Hidden = hidden,
			Support = ShovelSupport.create(avatar, clone),
			Hold = ShovelHold.create(avatar)
		}
	else
		if clone then
			clone:Destroy()
		end

		return nil
	end
end

function Shovel:destroy()
	if not self or self.Destroyed then
		return
	end

	self.Destroyed = true

	if self.Hold then
		self.Hold.destroy()
	end

	if self.Support then
		self.Support.destroy()
	end

	for k, v in self.Hidden do
		if not k.Parent then
			continue
		end

		if type(v) == "boolean" then
			k.Enabled = v
		else
			k.Transparency = v
		end
	end

	self.Joint:Destroy()
	self.Folder:Destroy()
end

return Shovel