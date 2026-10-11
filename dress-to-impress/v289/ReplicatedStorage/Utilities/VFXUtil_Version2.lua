local createVector = vector.create
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local random = Random.new()
local LocalPlayer = game.Players.LocalPlayer
local VFXUtilVersion2 = {
	addDebris = function(self, instance, duration: number)
		task.delay(duration, function()
			instance:Destroy()
		end)
	end,
	cleanTween = function(self, instance)
		local v = {}
		instance.Completed:Once(function()
			for _, v2 in pairs(v) do
				v2()
			end

			instance:Destroy()
		end)
		return {
			Play = function(self)
				instance:Play()
			end,
			bindTo = function(self, p)
				table.insert(v, p)
			end
		}
	end
}

function VFXUtilVersion2:detectHit(p, p2, callback)
	local position = p.Position
	local renderSteppedConnection = nil
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local raycast = VFXUtilVersion2:raycast(position, (p.Position - position).Unit, 1, p2)

		if not raycast then
			position = p.Position
			return
		end

		renderSteppedConnection:Disconnect()
		callback(p, raycast, true)
	end)
	task.delay(3, function()
		if not renderSteppedConnection.Connected then
			return
		end

		renderSteppedConnection:Disconnect()
		callback(p, false, false)
	end)
end

function VFXUtilVersion2:addVelocity(parent, vector: Vector3, p: number, value: number)
	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = createVector(1e999, 1e999, 1e999)
	bodyVelocity.Velocity = vector * p
	bodyVelocity.Parent = parent
	VFXUtilVersion2:addDebris(bodyVelocity, value or 0.1)
end

function VFXUtilVersion2.spawnTrail(_, instance, cframe: CFrame, vector: Vector3, p: number, p2, parent, p3)
	local clone = instance:Clone()
	clone.CFrame = cframe
	clone.Anchored = false
	clone.Parent = parent
	VFXUtilVersion2:addVelocity(clone, vector, p)
	VFXUtilVersion2:detectHit(clone, p2, p3)
end

function VFXUtilVersion2.debrisPart(_, instance, cframe: CFrame, vector: Vector3, p: number, canCollide: boolean, vector2: Vector3, p2: number, color: Color3, material, parent)
	local clone = instance:Clone()
	clone.Size = createVector(0, 0, 0)
	clone.Color = color
	clone.Material = material
	clone.CFrame = cframe * CFrame.Angles(
		math.rad((random:NextNumber(-360, 360))),
		math.rad((random:NextNumber(-360, 360))),
		(math.rad((random:NextNumber(-360, 360))))
	)
	clone.CanCollide = canCollide
	clone.Anchored = false
	clone.Parent = parent
	VFXUtilVersion2:addVelocity(clone, vector2, p2, 0.3)
	TweenService:Create(clone, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Size = vector
	}):Play()
	task.delay(p + 0.15, function()
		TweenService:Create(clone, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Size = createVector(0, 0, 0)
		}):Play()
		VFXUtilVersion2:addDebris(clone, 1)
	end)
end

function VFXUtilVersion2.emitExisting(_, folder)
	local reduceMotion = LocalPlayer:GetAttribute("ReduceMotion")

	for _, descendant in pairs(folder:GetDescendants()) do
		if descendant:IsA("ParticleEmitter") then
			local emitCount = descendant:GetAttribute("EmitCount")

			if reduceMotion then
				emitCount *= 0.5
			end

			descendant:Emit(emitCount)
		elseif descendant:IsA("Sound") then
			descendant:Play()
		end
	end
end

function VFXUtilVersion2.enableExisting(_, folder, enabled, p)
	for _, descendant in pairs(folder:GetDescendants()) do
		if descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") and p then
			descendant.Enabled = enabled
		elseif descendant:IsA("Sound") then
			if enabled then
				descendant:Play()
			else
				descendant:Stop()
			end
		end
	end
end

function VFXUtilVersion2.enableParticle(_, p: string, enabled: boolean, cframe: CFrame, p2: number, parent, color: Color3)
	local folder = VFXUtilVersion2:spawnParticle(p, cframe, p2, color)

	if not folder then
		return
	end

	folder.Parent = parent

	for _, effect in pairs(folder:GetDescendants()) do
		if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
			effect.Enabled = enabled
		end
	end

	VFXUtilVersion2:addDebris(folder, folder:GetAttribute("debrisTime"))
	return folder, function()
		for _, effect in pairs(folder:GetDescendants()) do
			if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
				effect.Enabled = not enabled
			end
		end
	end
end

function VFXUtilVersion2:raycast(vector: Vector3, vector2: Vector3, p: number, p2)
	return workspace:Raycast(vector, vector2 * p, p2)
end

function VFXUtilVersion2.scaleModel(_, object, p: number, p2, callback)
	local scale = object:GetScale()
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = scale
	local tween = TweenService:Create(numberValue, p2, { Value = p })
	local valueChangedConnection = numberValue:GetPropertyChangedSignal("Value"):Connect(function()
		callback(numberValue.Value)
	end)
	tween:Play()
	tween.Completed:Once(function()
		valueChangedConnection:Disconnect()
		numberValue:Destroy()
		tween:Destroy()
	end)
end

function VFXUtilVersion2.returnCubic(_, p, p2, p3, p4, p5)
	local v = 1 - p5
	return v ^ 3 * p + 3 * v ^ 2 * p5 * p2 + 3 * v * p5 ^ 2 * p3 + p5 ^ 3 * p4
end

function VFXUtilVersion2.returnQuad(_, p, p2, p3, p4)
	local v = 1 - p4
	return v ^ 2 * p + 2 * v * p4 * p2 + p4 ^ 2 * p3
end

function VFXUtilVersion2.cubicBezier(_, vector: Vector3, vector2: Vector3, p: number, p2: number, callback)
	for i = 1, p do
		local v = i / p
		callback((VFXUtilVersion2:returnCubic(
			vector,
			vector + Vector3.new(random:NextNumber(-p2, p2), random:NextNumber(-p2, p2), random:NextNumber(-p2, p2)),
			vector2 + Vector3.new(random:NextNumber(-p2, p2), random:NextNumber(-p2, p2), random:NextNumber(-p2, p2)),
			vector2,
			v
		)))
	end
end

function VFXUtilVersion2.modelVisible(_, folder, transparency: number)
	for _, part in pairs(folder:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Transparency = transparency
		end
	end
end

function VFXUtilVersion2.highlight(_, p)
	local highlight = Instance.new("Highlight")
	highlight.FillColor = Color3.fromRGB(255, 255, 255)
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.OutlineTransparency = 1
	highlight.FillTransparency = 1
	highlight.DepthMode = p and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
	local v = {
		setParent = function(_, parent)
			highlight.Parent = parent
		end,
		setColor = function(_, p2)
			highlight.FillColor = p2
			highlight.OutlineColor = p2
		end
	}

	function v.ping(_, p2, p3)
		if v.isPinging then
			return
		end

		v.isPinging = true
		local tween = TweenService:Create(highlight, p2, p3)
		tween:Play()
		VFXUtilVersion2:cleanTween(tween):bindTo(function()
			v.isPinging = nil
		end)
	end

	function v.changeInterest(_, p2, fillTransparency, outlineTransparency)
		local tween = TweenService:Create(highlight, p2, {
			FillTransparency = fillTransparency,
			OutlineTransparency = outlineTransparency
		})
		tween:Play()
		VFXUtilVersion2:cleanTween(tween)
	end

	function v.destroy(_, value)
		task.delay(value or 0, function()
			highlight:Destroy()
		end)
	end

	v.highlight = highlight
	return v
end

function VFXUtilVersion2.openTrail(_, instance, p)
	local _0 = instance:FindFirstChild("0")
	local _1 = instance:FindFirstChild("1")

	if not (instance:GetAttribute("0Distance") and instance:GetAttribute("1Distance")) then
		instance:SetAttribute("0Distance", _0.CFrame)
		instance:SetAttribute("1Distance", _1.CFrame)
	end

	_0.CFrame = CFrame.new()
	_1.CFrame = CFrame.new()
	local tween = TweenService:Create(_0, p, {
		CFrame = instance:GetAttribute("0Distance")
	})
	local tween2 = TweenService:Create(_1, p, {
		CFrame = instance:GetAttribute("1Distance")
	})
	VFXUtilVersion2:cleanTween(tween):Play()
	VFXUtilVersion2:cleanTween(tween2):Play()
end

function VFXUtilVersion2.closeTrail(_, instance, p)
	local _0 = instance:FindFirstChild("0")
	local _1 = instance:FindFirstChild("1")

	if not (instance:GetAttribute("0Distance") and instance:GetAttribute("1Distance")) then
		instance:SetAttribute("0Distance", _0.CFrame)
		instance:SetAttribute("1Distance", _1.CFrame)
	end

	local tween = TweenService:Create(_0, p, { CFrame = CFrame.new() })
	local tween2 = TweenService:Create(_1, p, { CFrame = CFrame.new() })
	VFXUtilVersion2:cleanTween(tween):Play()
	VFXUtilVersion2:cleanTween(tween2):Play()
end

function VFXUtilVersion2.openBeam(_, instance, p)
	if not (instance:GetAttribute("Width0") and instance:GetAttribute("Width1")) then
		instance:SetAttribute("Width0", instance.Width0)
		instance:SetAttribute("Width1", instance.Width1)
	end

	instance.Width0 = 0
	instance.Width1 = 0
	VFXUtilVersion2:cleanTween((TweenService:Create(instance, p, {
		Width0 = instance:GetAttribute("Width0"),
		Width1 = instance:GetAttribute("Width1")
	}))):Play()
end

function VFXUtilVersion2.closeBeam(_, instance, p)
	if not (instance:GetAttribute("Width0") and instance:GetAttribute("Width1")) then
		instance:SetAttribute("Width0", instance.Width0)
		instance:SetAttribute("Width1", instance.Width1)
	end

	VFXUtilVersion2:cleanTween((TweenService:Create(instance, p, { Width0 = 0, Width1 = 0 }))):Play()
end

function VFXUtilVersion2.spawnSoundOnPart(_, parent, instance, p: number)
	local clone = instance:Clone()
	clone.Parent = parent
	clone:Play()
	VFXUtilVersion2:addDebris(clone, p)
end

function VFXUtilVersion2.cache(_)
	if not script:FindFirstChild("cache") then
		local folder = Instance.new("Folder")
		folder.Name = "cache"
		folder.Parent = script
	end

	local v = { cache = {} }

	function v.add(_, p)
		p.Parent = script.cache
		table.insert(v.cache, p)
	end

	function v.get(_)
		local v2 = v.cache[1]
		table.remove(v.cache, 1)
		return v2
	end

	function v.clear(_)
		for _, v2 in pairs(v.cache) do
			v2:Destroy()
		end

		table.clear(v.cache)
	end

	function v.destroy(_)
		v:clear()
		v.add = nil
		v.get = nil
		v.clear = nil
		v.destroyed = true
	end

	return v
end

function VFXUtilVersion2.tweenMesh(_, instance, parent, callback)
	local clone = instance:Clone()
	clone.Parent = parent
	callback(clone)
end

function VFXUtilVersion2.tweenItem(_, className: string, p, p2, p3, callback)
	local instance = Instance.new(className)
	instance.Value = p
	local tween = TweenService:Create(instance, p3, { Value = p2 })
	tween:Play()
	tween.Completed:Once(function()
		instance:Destroy()
	end)
	instance:GetPropertyChangedSignal("Value"):Connect(function()
		callback(instance.Value)
	end)
	return tween
end

return VFXUtilVersion2