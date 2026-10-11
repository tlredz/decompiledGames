local TweenService = game:GetService("TweenService")
local parent = script.Parent
local TblUtil = require(parent.TblUtil)
local Promise = require(parent.Parent.Promise)
require(parent.RailUtilTypes)
local InstanceUtil = {}
local promisify = Promise.promisify(workspace.WaitForChild)

function InstanceUtil.promiseChild(instance, p: string, p2: number?)
	local traceback = debug.traceback()
	local v = promisify(instance, p, 1e999)

	if p2 then
		return (v:timeout(
			p2,
			("Timed out after %s seconds waiting for child %s in parent %s\n%s"):format(
				p2,
				p,
				instance:GetFullName(),
				traceback
			)
		))
	end

	return v
end

function InstanceUtil.findFirstChildFromPredicate(folder, callback, flag: boolean?)
	local descendants

	if flag then
		descendants = folder:GetDescendants()
	else
		descendants = folder:GetChildren()
	end

	for i = 1, #descendants do
		local descendant = descendants[i]

		if callback(descendant) then
			return descendant
		end
	end

	return nil
end

function InstanceUtil.findFirstChildThatMatches(instance, p: string, flag: boolean?)
	assert(
		instance and typeof(instance) == "Instance",
		"Parent argument of findFirstChildThatMatches must be an Instance."
	)
	return InstanceUtil.findFirstChildFromPredicate(instance, function(p2)
		return p2.Name:match(p) ~= nil
	end, flag)
end

function InstanceUtil.findFirstChildOfAncestor(parent2, instance)
	assert(
		parent2 and typeof(parent2) == "Instance",
		"Descendant argument of getFirstChildOfAncestor must be an Instance."
	)
	assert(
		instance and typeof(instance) == "Instance",
		"Ancestor argument of getFirstChildOfAncestor must be an Instance."
	)

	if not parent2:IsDescendantOf(instance) then
		return nil
	end

	while parent2.Parent ~= instance do
		parent2 = parent2.Parent
	end

	return parent2
end

function InstanceUtil.getDescendantsWhichAre(folder, p)
	local v = typeof(p) ~= "table" and { p } or p
	local descendants = {}

	for _, descendant in folder:GetDescendants() do
		for _, className in v do
			if not descendant:IsA(className) then
				continue
			end

			table.insert(descendants, descendant)
			break
		end
	end

	return descendants
end

function InstanceUtil.waitForChildFromPredicate(instance, callback, value: number?, flag: boolean?)
	assert(
		instance and typeof(instance) == "Instance",
		"Parent argument of waitForChildFromPredicate must be an Instance."
	)
	assert(
		callback and typeof(callback) == "function",
		"Predicate argument of waitForChildFromPredicate must be a function."
	)
	local firstChildFromPredicate = InstanceUtil.findFirstChildFromPredicate(instance, callback, flag)

	if firstChildFromPredicate then
		return Promise.resolve(firstChildFromPredicate)
	end

	local descendantAdded

	if flag then
		descendantAdded = instance.DescendantAdded
	else
		descendantAdded = instance.ChildAdded
	end

	local v = value or 10
	return Promise.fromEvent(descendantAdded, callback):timeout(
		v,
		`[waitForChildFromPredicate] {v} second timeout reached while waiting for child!`
	)
end

InstanceUtil.promiseChildFromPredicate = InstanceUtil.waitForChildFromPredicate

function InstanceUtil.waitForChildWhichIsA(instance, className: string, value: number?)
	assert(
		instance and typeof(instance) == "Instance",
		"Ancestor argument of waitForChildWhichIsA must be an Instance."
	)
	local firstChildWhichIsA = instance:FindFirstChildWhichIsA(className)

	if firstChildWhichIsA then
		return Promise.resolve(firstChildWhichIsA)
	end

	local v = value or 10
	return Promise.fromEvent(instance.ChildAdded, function(instance2)
		return instance2:IsA(className)
	end):timeout(v, `[waitForChildWhichIsA] {v} second timeout reached while waiting for: "{className}"`)
end

InstanceUtil.promiseChildWhichIsA = InstanceUtil.waitForChildWhichIsA

function InstanceUtil.waitForChildThatMatches(instance, p: string, p2: number?, flag: boolean?)
	assert(
		instance and typeof(instance) == "Instance",
		"Ancestor argument of waitForChildThatMatches must be an Instance."
	)
	return InstanceUtil.waitForChildFromPredicate(instance, function(p3)
		return p3.Name:match(p) ~= nil
	end, p2, flag)
end

InstanceUtil.promiseChildThatMatches = InstanceUtil.waitForChildThatMatches

function InstanceUtil.ensureInstance(parent2, instance, p: string?)
	local clone = parent2:FindFirstChild(p or instance.Name)

	if not clone then
		clone = instance:Clone()
		clone.Name = p or instance.Name
		clone.Parent = parent2
	end

	return clone
end

function InstanceUtil.destroyFirstChild(instance, childName: string, flag: boolean?)
	local child = instance:FindFirstChild(childName, flag)

	if child then
		child:Destroy()
	end
end

function InstanceUtil.safeDestroy(instance)
	local success, result = pcall(function()
		instance:Destroy()
	end)
	return success, result
end

function InstanceUtil.weld(p, part)
	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = p
	weldConstraint.Part1 = part
	weldConstraint.Parent = p
	return weldConstraint
end

function InstanceUtil.weldAssembly(folder, p)
	local v = p or folder.PrimaryPart
	assert(v, "Model must have a PrimaryPart to weld to.")
	local result = {}

	for _, part in pairs(folder:GetDescendants()) do
		if part:IsA("BasePart") and part ~= v then
			table.insert(result, InstanceUtil.weld(v, part))
		end
	end

	return result
end

function InstanceUtil.getAttachmentsAlignedCFrame(attachment, attachment2)
	assert(attachment:IsA("Attachment") or not attachment2:IsA("Attachment"), "Both inputs must be attachments")
	return attachment2.WorldCFrame * attachment.CFrame:Inverse()
end

function InstanceUtil.getModelFitDistance(model, p, p2)
	local size

	if model:IsA("Model") then
		local boundingBox
		boundingBox, size = model:GetBoundingBox()
	else
		size = model.Size
	end

	local absoluteSize = p.AbsoluteSize
	local v = p2 or p.CurrentCamera
	assert(v, "ViewportFrame must have a CurrentCamera to get the fit distance.")
	local v2 = math.min(1, absoluteSize.X / absoluteSize.Y)
	local v3 = math.atan(math.tan((math.rad(v.FieldOfView / 2))) * v2)
	return size.Magnitude / 2 / math.sin(v3)
end

function InstanceUtil.cloneChildren(instance, parent2, callback)
	local clones = {}

	for _, child in pairs(instance:GetChildren()) do
		if not (not callback or callback(child)) then
			continue
		end

		local clone = child:Clone()
		table.insert(clones, clone)
		clone.Parent = parent2
	end

	return clones
end

function InstanceUtil.isClass(instance, p)
	for _, className in typeof(p) ~= "table" and { p } or p do
		if instance:IsA(className) then
			return true
		end
	end

	return false
end

function InstanceUtil.fetchModule(moduleScript, childName: string, p)
	local value = nil

	if moduleScript.Name == childName and moduleScript:IsA("ModuleScript") then
		value = moduleScript
	else
		local instance = moduleScript:FindFirstChild(childName, true)

		if instance then
			if instance:IsA("ModuleScript") then
				value = instance
			elseif instance:IsA("ObjectValue") then
				value = instance.Value
				assert(value and value:IsA("ModuleScript"), ("Failed to find a ModuleScript: %s"):format(childName))
			end
		end
	end

	if value or not p then
		assert(value and value:IsA("ModuleScript"), ("Failed to find a ModuleScript: %s"):format(childName))
		local module = require(value)
		return module
	else
		return p
	end
end

function InstanceUtil.hasProperty(clone, childName: string)
	if clone:FindFirstChild(childName) then
		clone = clone:Clone()
		clone:ClearAllChildren()
	end

	local success, result = pcall(function()
		return clone[childName]
	end)
	return success, result
end

function InstanceUtil.playTween(instance, p, p2)
	if typeof(instance) == "Instance" and not instance:IsA("TweenBase") then
		instance = TweenService:Create(instance, p, p2)
	end

	assert(instance:IsA("Tween"))
	local v = Promise.fromEvent(instance.Completed):andThen(function(p3)
		if p3 == Enum.PlaybackState.Cancelled then
			return Promise.reject(p3)
		end

		return Promise.resolve(p3)
	end)
	instance:Play()
	return v
end

function InstanceUtil.playTracksAsync(p, options, p2: string?)
	local v = options or {}
	local v2 = typeof(p) ~= "table" and { p } or p
	assert(typeof(v2) == "table", "Tracks must be an array of AnimationTracks.")
	assert(typeof(v) == "table", "AnimInfo must be a table.")
	return Promise.all(TblUtil.Map(v2, function(object)
		object:Play(v.FadeInTime, v.Weight, v.Speed)
		local v3

		if p2 then
			v3 = Promise.race({
				Promise.fromEvent(object:GetMarkerReachedSignal(p2)),
				Promise.fromEvent(object.Stopped)
			})
		else
			v3 = Promise.fromEvent(object.Stopped)
		end

		return v3:finally(function(p3)
			if p3 == Promise.Status.Cancelled then
				object:Stop(v.FadeOutTime)
			end
		end)
	end))
end

function InstanceUtil.emitParticles(emitter, p: number?)
	local threads = {}

	local function Emit(instance)
		local emitDelay = instance:GetAttribute("EmitDelay")
		local v = p or instance:GetAttribute("EmitCount") or instance.Rate

		if not emitDelay or typeof(emitDelay) ~= "number" then
			instance:Emit(v)
			return
		end

		local thread = task.delay(emitDelay, function()
			instance:Emit(v)
		end)
		table.insert(threads, thread)
	end

	if emitter:IsA("ParticleEmitter") then
		Emit(emitter)
	else
		for _, v in emitter:QueryDescendants("ParticleEmitter") do
			Emit(v)
		end
	end

	return function()
		for _, v in threads do
			task.cancel(v)
		end
	end
end

function InstanceUtil.guaranteeAnchoringToAnimate(p)
	local descendantsWhichAre = InstanceUtil.getDescendantsWhichAre(p, "BasePart")

	for _, v in ipairs(descendantsWhichAre) do
		if v.Name ~= "HumanoidRootPart" then
			v.Anchored = false
		end
	end
end

function InstanceUtil.ensureAnimator(parent2)
	local parent3 = parent2:FindFirstChildOfClass("AnimationController") or parent2:FindFirstChildOfClass("Humanoid")

	if not parent3 then
		warn(
			"No Humanoid or AnimationController found in Parent",
			parent2:GetFullName(),
			"; Consider setting one up at Edit Time."
		)
		parent3 = Instance.new("AnimationController")
		parent3.Parent = parent2
	end

	local v = parent3:FindFirstChildOfClass("Animator")

	if not v then
		warn("Failed to Find Animator in Parent", parent3, "; Consider setting one up at Edit Time.")
		v = Instance.new("Animator")
		v.Parent = parent3
	end

	return v
end

function InstanceUtil.loadAnimAsync(instance, animation)
	local function AttemptLoad()
		return Promise.new(function(callback, callback2)
			local success, result = pcall(function()
				return instance:LoadAnimation(animation)
			end)

			if success then
				result.Name = animation.Name
				callback(result)
			else
				warn("Failed to Load Animation:", instance:GetFullName(), animation.Name)
				callback2(result)
			end
		end)
	end

	return Promise.retryWithDelay(AttemptLoad, 50, 0.1)
end

function InstanceUtil.getMass(folder)
	assert(folder and typeof(folder) == "Instance", "Model argument of getMass must be an Instance.")
	local total = 0

	for _, part in pairs(folder:GetDescendants()) do
		if not part:IsA("BasePart") or part.Massless then
			continue
		end

		total += part.AssemblyMass
	end

	return total
end

function InstanceUtil.getFirstAncestorWithPredicate(parent2, callback, flag: boolean?)
	if not flag then
		parent2 = parent2.Parent
	end

	while parent2 do
		if callback(parent2) then
			return parent2
		else
			parent2 = parent2.Parent
		end
	end

	return nil
end

return InstanceUtil