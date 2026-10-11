local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local ActiveClones = workspace.ActiveClones
local SpotlightVFX = ReplicatedStorage.Assets.RunwayEffects.SpotlightVFX
local lightingType = nil
local SpotlightServer = {}

function SpotlightServer.Start(_)
	lightingType = workspace:GetAttribute("LightingType")
	game.Lighting:SetAttribute("ForcedTime", true)
	workspace:SetAttribute("LightingType", "SpotlightEffect")

	for _, v in ipairs(CollectionService:GetTagged("SpotlightEffect")) do
		v.Enabled = true
	end

	for _, v in ipairs(CollectionService:GetTagged("RunwayLight")) do
		if not v:GetAttribute("Brightness") then
			v:SetAttribute("Brightness", v.Brightness)
		end

		TweenService:Create(v, TweenInfo.new(1.5, Enum.EasingStyle.Quad), { Brightness = 0 }):Play()
	end
end

function SpotlightServer.CleanUp(_)
	game.Lighting:SetAttribute("ForcedTime", nil)
	workspace:SetAttribute("LightingType", lightingType or "DressingRoom")

	for _, v in ipairs(CollectionService:GetTagged("SpotlightEffect")) do
		v.Enabled = false
	end

	for _, v in ipairs(CollectionService:GetTagged("RunwayLight")) do
		v.Enabled = true
		local brightness = v:GetAttribute("Brightness") or 0.2
		TweenService:Create(v, TweenInfo.new(1, Enum.EasingStyle.Quad), { Brightness = brightness }):Play()
	end

	lightingType = nil
end

return SpotlightServer