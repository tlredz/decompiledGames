local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local v = {}
local flag = false

local function restore(state) -- 2 equivalent calls inferred from this helper
	local shoulder = state.shoulder

	if state.written and shoulder.Parent and shoulder.Transform == state.written then
		shoulder.Transform = state.original
	end

	state.written = nil
end

local function attach(ikControl)
	if v[ikControl] or not ikControl:IsA("IKControl") then
		return
	end

	local parent = ikControl.Parent
	local parent2 = parent and parent.Parent
	local leftUpperArm = parent2 and parent2:FindFirstChild("LeftUpperArm")
	local leftShoulder = leftUpperArm and leftUpperArm:FindFirstChild("LeftShoulder")

	if not leftShoulder then
		return
	end

	local descendantsByPart1 = {}

	for _, descendant in parent2:GetDescendants() do
		if not ((descendant:IsA("Motor6D") or descendant:IsA("AnimationConstraint")) and descendant.Part1 and descendant.Part0) then
			continue
		end

		descendantsByPart1[descendant.Part1] = descendant
	end

	v[ikControl] = { shoulder = leftShoulder, joints = descendantsByPart1, character = parent2 }
end

local function update(instance, state)
	if not (instance.Enabled and instance.Parent and state.shoulder.Parent) then
		return
	end

	local target = instance.Target
	local endEffector = instance.EndEffector

	if not (target and target:IsA("Attachment") and endEffector and state.character:IsDescendantOf(workspace)) then
		return
	end

	local cframesByPart = {}
	local function frame(part)
		if not (part and part:IsA("BasePart") and part:IsDescendantOf(workspace)) then
			return nil
		end

		if cframesByPart[part] then
			return cframesByPart[part]
		end

		local joint = state.joints[part]
		local cframe

		if joint then
			local parent = joint.Parent

			if parent then
				if joint.Part1 == part then
					parent = frame(joint.Part0)
				else
					parent = false
				end
			end

			if not parent then
				return nil
			end

			cframe = parent * joint.C0 * joint.Transform * joint.C1:Inverse()
		else
			cframe = part.CFrame
		end

		cframesByPart[part] = cframe
		return cframe
	end

	local shoulder = state.shoulder
	local v2 = frame(target.Parent)
	local v3 = frame(endEffector)
	local v4 = frame(shoulder.Part0)

	if not (v2 and v3 and v4) then
		return
	end

	local v5 = (v2 * target.CFrame).Position - v3.Position
	local upperTorso = state.character:FindFirstChild("UpperTorso")
	local v6 = not upperTorso and 0.8 or upperTorso.Size.X * 0.4

	if v6 < v5.Magnitude then
		v5 = v5.Unit * v6
	end

	local cframe = v4 * shoulder.C0
	state.original = shoulder.Transform
	state.written = state.original + cframe:VectorToObjectSpace(v5)
	shoulder.Transform = state.written
end

return {
	start = function()
		if flag then
			return
		end

		flag = true
		CollectionService:GetInstanceAddedSignal("ShovelSupport"):Connect(attach)
		CollectionService:GetInstanceRemovedSignal("ShovelSupport"):Connect(function(p)
			local v2 = v[p]

			if v2 then
				restore(v2) -- inferred equivalent call
				v[p] = nil
			end
		end)

		for _, v2 in CollectionService:GetTagged("ShovelSupport") do
			attach(v2)
		end

		RunService.PreAnimation:Connect(function()
			for _, v2 in v do
				restore(v2) -- inferred equivalent call
			end
		end)
		RunService.PreSimulation:Connect(function()
			for k, v2 in v do
				update(k, v2)
			end
		end)
	end
}