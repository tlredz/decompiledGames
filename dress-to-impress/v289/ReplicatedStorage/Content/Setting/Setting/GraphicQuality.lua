local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Content = ReplicatedStorage.Content
local parentModule = require(script.Parent)
local Selection = require(Content.Selection)
local v = nil
local v2 = {
	Low = {
		GlobalShadows = false,
		EnvironmentSpecularScale = 0,
		ColorCorrection = false,
		ColorCorrectionContrast = false,
		AtmosphereDensity = 0.1
	},
	High = {
		GlobalShadows = true,
		ColorCorrection = true,
		EnvironmentSpecularScale = 1,
		ColorCorrectionContrast = true,
		AtmosphereDensity = 0.442
	}
}
return parentModule.new({
	Id = "QualityLevel",
	DisplayName = "Lighting Quality",
	Layout = -1,
	Metadata = {
		Selections = {
			Selection.new({
				Name = "Low",
				Metadata = { LayoutOrder = 1 }
			}),
			Selection.new({
				Name = "High",
				Metadata = { LayoutOrder = 2, Default = true }
			})
		}
	},
	OnChangeLocal = function(_, p: string)
		if not v then
			local LightingController = require(ReplicatedStorage.Client.Controllers.LightingController)
			v = LightingController
		end

		local localPlayer = Players.LocalPlayer
		local v3 = (p == "Default" or not p) and "High" or p

		if workspace:GetAttribute("ServerType") == "Showdown" then
			for k, v4 in v2[v3] do
				if k == "ColorCorrection" then
					if Lighting:FindFirstChild("ColorCorrection") then
						Lighting.ColorCorrection:SetAttribute("Enabled", v4)
						Lighting.ColorCorrection.Enabled = v4
					end
				elseif k == "ColorCorrectionContrast" then
					if Lighting:FindFirstChild("ColorCorrection") then
						Lighting.ColorCorrection:SetAttribute("Contrast", v4 and 0.1 or 0)
						Lighting.ColorCorrection.Contrast = v4 and 0.1 or 0
					end
				elseif k == "AtmosphereDensity" then
					if Lighting:FindFirstChild("Atmosphere") then
						Lighting.Atmosphere.Density = v4
					end
				else
					Lighting[k] = v4
					Lighting:SetAttribute(k, v4)
				end
			end
		else
			localPlayer:SetAttribute("LowQuality", v3 == "Low" or nil)
			v:ResetLighting()
		end
	end,
	Type = parentModule.Type.ListSelection
})