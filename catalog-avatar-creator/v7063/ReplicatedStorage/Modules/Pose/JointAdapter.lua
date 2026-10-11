local JointAdapter = {}
local class = {}
class.__index = class

function JointAdapter.IsUpgradedJoint(animationConstraint)
	return animationConstraint:IsA("AnimationConstraint")
end

function JointAdapter.IsPoseJoint(instance)
	return instance:IsA("Motor6D") or instance:IsA("AnimationConstraint")
end

function JointAdapter.IsUpgradedCharacter(folder)
	for _, animationConstraint in ipairs(folder:GetDescendants()) do
		if animationConstraint:IsA("AnimationConstraint") then
			return true
		end
	end

	return false
end

function JointAdapter.wrap(instance)
	if instance:IsA("Motor6D") then
		return (setmetatable({ Instance = instance, Kind = "Motor6D" }, class))
	end

	if instance:IsA("AnimationConstraint") then
		return (setmetatable({ Instance = instance, Kind = "AnimationConstraint" }, class))
	end

	return nil
end

function JointAdapter.FindJoint(p: string, folder)
	for _, descendant in ipairs(folder:GetDescendants()) do
		if descendant.Name == p and JointAdapter.IsPoseJoint(descendant) then
			return JointAdapter.wrap(descendant)
		end
	end

	return nil
end

function JointAdapter.GetPoseJoints(folder)
	local result = {}

	for _, descendant in ipairs(folder:GetDescendants()) do
		if not JointAdapter.IsPoseJoint(descendant) then
			continue
		end

		local wrapped = JointAdapter.wrap(descendant)

		if wrapped then
			result[descendant.Name] = wrapped
		end
	end

	return result
end

function class.GetC0(p)
	if p.Kind == "Motor6D" then
		return p.Instance.C0
	end

	local attachment0 = p.Instance.Attachment0
	return attachment0 and attachment0.CFrame or CFrame.identity
end

function class.SetC0(p, cframe: CFrame)
	if p.Kind == "Motor6D" then
		p.Instance.C0 = cframe
		return
	end

	local attachment0 = p.Instance.Attachment0

	if attachment0 then
		attachment0.CFrame = cframe
	end
end

function class.GetC1(p)
	if p.Kind == "Motor6D" then
		return p.Instance.C1
	end

	local attachment1 = p.Instance.Attachment1
	return attachment1 and attachment1.CFrame or CFrame.identity
end

function class.SetC1(p, cframe: CFrame)
	if p.Kind == "Motor6D" then
		p.Instance.C1 = cframe
		return
	end

	local attachment1 = p.Instance.Attachment1

	if attachment1 then
		attachment1.CFrame = cframe
	end
end

function class.OnC0Changed(p, callback)
	if p.Kind == "Motor6D" then
		return p.Instance:GetPropertyChangedSignal("C0"):Connect(callback)
	end

	local attachment0 = p.Instance.Attachment0

	if attachment0 then
		return attachment0:GetPropertyChangedSignal("CFrame"):Connect(callback)
	end

	return p.Instance.Destroying:Connect(function() end)
end

function class.OnC1Changed(p, callback)
	if p.Kind == "Motor6D" then
		return p.Instance:GetPropertyChangedSignal("C1"):Connect(callback)
	end

	local attachment1 = p.Instance.Attachment1

	if attachment1 then
		return attachment1:GetPropertyChangedSignal("CFrame"):Connect(callback)
	end

	return p.Instance.Destroying:Connect(function() end)
end

function class.EnsureKinematic(p)
	if p.Kind == "AnimationConstraint" then
		p.Instance.IsKinematic = true
	end
end

return JointAdapter