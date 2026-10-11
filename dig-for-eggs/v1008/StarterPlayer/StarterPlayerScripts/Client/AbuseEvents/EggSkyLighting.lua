local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local object = setmetatable({}, { __mode = "k" })

local function destroyNamed(Lighting2, childName) -- 3 equivalent calls inferred from this helper
	local child = Lighting2:FindFirstChild(childName)

	if child then
		child:Destroy()
	end
end

local function createAtmosphere(data)
	destroyNamed(Lighting, "IngredientRainAtmosphere") -- inferred equivalent call
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	local created

	if atmosphere then
		created = false
	else
		atmosphere = Instance.new("Atmosphere")
		atmosphere.Name = "IngredientRainAtmosphere"
		atmosphere.Density = 0
		atmosphere.Haze = 0
		atmosphere.Glare = 0
		atmosphere.Parent = Lighting
		created = true
	end

	local snapshot = {
		Color = atmosphere.Color,
		Decay = atmosphere.Decay,
		Density = atmosphere.Density,
		Glare = atmosphere.Glare,
		Haze = atmosphere.Haze,
		Offset = atmosphere.Offset
	}
	local v = object[atmosphere]

	if v then
		snapshot = v.Snapshot

		if v.Tween then
			v.Tween:Cancel()
		end

		if v.RestoreTween then
			v.RestoreTween:Cancel()
		end
	end

	local v2 = { Atmosphere = atmosphere, Created = created, Snapshot = snapshot }
	object[atmosphere] = v2
	v2.Tween = TweenService:Create(atmosphere, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
		Color = data.AtmosphereColor,
		Decay = data.AtmosphereDecayColor,
		Density = data.AtmosphereDensity,
		Glare = data.AtmosphereGlare,
		Haze = data.AtmosphereHaze,
		Offset = data.AtmosphereOffset
	})
	v2.Tween:Play()
	return atmosphere, created, snapshot, v2
end

local function createPostEffects(data)
	destroyNamed(Lighting, "IngredientRainColor") -- inferred equivalent call
	destroyNamed(Lighting, "IngredientRainBloom") -- inferred equivalent call
	local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
	colorCorrectionEffect.Name = "IngredientRainColor"
	colorCorrectionEffect.TintColor = Color3.new(1, 1, 1)
	colorCorrectionEffect.Parent = Lighting
	local tween = TweenService:Create(colorCorrectionEffect, TweenInfo.new(2.2, Enum.EasingStyle.Sine), {
		Brightness = data.PostBrightness,
		Contrast = data.PostContrast,
		Saturation = data.PostSaturation,
		TintColor = data.PostTintColor
	})
	tween:Play()
	local bloomEffect = Instance.new("BloomEffect")
	bloomEffect.Name = "IngredientRainBloom"
	bloomEffect.Intensity = 0
	bloomEffect.Size = 38
	bloomEffect.Threshold = 0.9
	bloomEffect.Parent = Lighting
	local tween2 = TweenService:Create(bloomEffect, TweenInfo.new(2.2, Enum.EasingStyle.Sine), {
		Intensity = data.BloomIntensity
	})
	tween2:Play()
	return colorCorrectionEffect, bloomEffect, { tween, tween2 }
end

return {
	destroy = function(self, p)
		for _, v in self.PostTweens or {} do
			v:Cancel()
		end

		self.PostTweens = {}
		local atmosphereOwnership = self.AtmosphereOwnership

		if atmosphereOwnership and object[atmosphereOwnership.Atmosphere] == atmosphereOwnership then
			if atmosphereOwnership.Tween then
				atmosphereOwnership.Tween:Cancel()
				atmosphereOwnership.Tween = nil
			end

			if atmosphereOwnership.RestoreTween then
				atmosphereOwnership.RestoreTween:Cancel()
				atmosphereOwnership.RestoreTween = nil
			end

			local atmosphere = atmosphereOwnership.Atmosphere

			if p then
				object[atmosphere] = nil

				if atmosphere.Parent then
					if atmosphereOwnership.Created then
						atmosphere:Destroy()
					else
						for k, v in atmosphereOwnership.Snapshot do
							atmosphere[k] = v
						end
					end
				end
			elseif atmosphere.Parent then
				local v = atmosphereOwnership.Created and { Density = 0, Glare = 0, Haze = 0 }
					or atmosphereOwnership.Snapshot
				atmosphereOwnership.RestoreTween = TweenService:Create(
					atmosphere,
					TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					v
				)
				atmosphereOwnership.RestoreTween:Play()
				task.delay(2.5, function()
					if object[atmosphere] ~= atmosphereOwnership then
						return
					end

					object[atmosphere] = nil

					if atmosphereOwnership.Created and atmosphere.Parent then
						atmosphere:Destroy()
					end
				end)
			end
		end

		local function disposePost()
			for _, v in { self.Color, self.Bloom } do
				if v and v.Parent then
					v:Destroy()
				end
			end
		end

		if p then
			disposePost()
			return
		end

		for k, v in {
			[self.Color] = {
				Brightness = 0,
				Contrast = 0,
				Saturation = 0,
				TintColor = Color3.new(1, 1, 1)
			},
			[self.Bloom] = { Intensity = 0 }
		} do
			if not k.Parent then
				continue
			end

			local tween = TweenService:Create(k, TweenInfo.new(1.5), v)
			table.insert(self.PostTweens, tween)
			tween:Play()
		end

		task.delay(1.6, disposePost)
	end,
	atmosphere = createAtmosphere,
	post = createPostEffects
}