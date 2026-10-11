local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ActiveClones = workspace.ActiveClones
local RunwayEffects = ReplicatedStorage.Assets.RunwayEffects
local RunwayEffectUtils = require(ReplicatedStorage.Utilities.RunwayEffectUtils)
local random = Random.new()
local color = Color3.fromRGB(156, 57, 255)

local function CreateCandles(p, p2, folder)
	local v = 0
	local clones = {}

	for i = 1, p2 do
		local clone = RunwayEffects.Candle:Clone()
		local scale = clone:GetScale()
		clone:ScaleTo(0.01)
		local cframe = CFrame.new(p.Position + Vector3.new(math.cos(v) * 4.5, 0, math.sin(v) * 4.5), p.Position)
		clone:PivotTo(cframe * CFrame.new(0, 2, 0))
		clone.Parent = folder
		TweenService:Create(clone.PrimaryPart, TweenInfo.new(0.5, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
			CFrame = cframe
		}):Play()
		RunwayEffectUtils:scaleModel(
			clone,
			scale,
			TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			function(p3)
				clone:ScaleTo(p3)
			end
		)
		v = 6.283185307179586 / p2 * i
		table.insert(clones, clone)
		clone.PrimaryPart.Land:Play()
		task.wait(0.07)
	end

	return clones
end

local function FallCandles(list, folder)
	local v, v2 = RunwayEffectUtils:enableParticle("Light1", true, list[1]:GetPivot(), 1, folder, color)
	local v3 = list[1]
	local total = 0.6

	for i, v4 in ipairs(list) do
		if i ~= 1 then
			RunwayEffectUtils:cubicBezier(
				v3:GetPivot().Position + createVector(0, 1.5, 0),
				v4:GetPivot().Position + createVector(0, 1.5, 0),
				6,
				0.5,
				function(position)
					v.PrimaryPart.Position = position
					task.wait(0.03)
				end
			)
			RunwayEffectUtils:emitParticle(
				"CandleHit",
				CFrame.new(v4:GetPivot().Position + createVector(0, 1.5, 0)),
				3,
				folder,
				color
			)
		end

		for _, emitter in pairs(v4.Wick.Fire:GetChildren()) do
			if not emitter:IsA("ParticleEmitter") then
				continue
			end

			emitter.Color = ColorSequence.new(color)
			emitter.Enabled = true
		end

		v4.Lamp1.Source.Light.Color = color
		TweenService:Create(
			v4.Lamp1.Source.Light,
			TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ Brightness = 0.65 }
		):Play()
		v4.PrimaryPart.Light.PitchShift.Octave = total
		v4.PrimaryPart.Light:Play()
		total += 0.05
		v3 = v4
	end

	RunwayEffectUtils:cubicBezier(
		v3:GetPivot().Position + createVector(0, 1.5, 0),
		list[1]:GetPivot().Position + createVector(0, 1.5, 0),
		6,
		0.5,
		function(position)
			v.PrimaryPart.Position = position
			task.wait(0.05)
		end
	)
	RunwayEffectUtils:emitParticle(
		"CandleHit",
		CFrame.new(list[1]:GetPivot().Position + createVector(0, 1.5, 0)),
		3,
		folder,
		color
	)
	v2()
	return v
end

return function()
	local folder = Instance.new("Folder")
	folder.Name = "DebrisCatcher"
	folder.Parent = workspace.Debris
	local count = #ActiveClones:GetChildren()

	if count < 1 then
		return
	end

	local v = 7 / count

	for _, child in ActiveClones:GetChildren() do
		local v2 = child
		task.spawn(function()
			local v3 = v2:GetPivot() * CFrame.new(0, -2.9, 0)
			local candles = CreateCandles(v3, v, folder)
			TweenService:Create(
				FallCandles(candles, folder).PrimaryPart.Trail.Light,
				TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ Brightness = 0 }
			):Play()
			local v4, v5 = RunwayEffectUtils:enableParticle(
				"FireFloor",
				true,
				v3 * CFrame.new(0, -1, 0),
				1,
				folder,
				color
			)
			v4.PrimaryPart.Summon:Play()
			v4.PrimaryPart.FireCrackle:Play()

			for _, v6 in ipairs(candles) do
				local number = random:NextNumber(2, 2.5)
				TweenService:Create(
					v6.PrimaryPart,
					TweenInfo.new(number, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
					{
						CFrame = v6:GetPivot() * CFrame.new(0, random:NextNumber(2, 4), 0) * CFrame.Angles(
							math.rad((random:NextNumber(-35, 35))),
							math.rad((random:NextNumber(-35, 35))),
							(math.rad((random:NextNumber(-35, 35))))
						)
					}
				):Play()
				TweenService:Create(
					v6.PrimaryPart.Source.Light,
					TweenInfo.new(number, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ Brightness = 0 }
				):Play()
				local v7 = v6
				task.delay(number, function()
					RunwayEffectUtils:emitParticle("CandleHit", v7.PrimaryPart.CFrame, 3, folder, color)
					RunwayEffectUtils:scaleModel(
						v7,
						0,
						TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
						function(value)
							v7:ScaleTo((math.clamp(value, 0.01, 1e999)))
						end
					)
				end)
			end

			task.delay(2.5, function()
				v5()
				task.wait(1)
				folder:Destroy()
			end)
		end)
	end
end