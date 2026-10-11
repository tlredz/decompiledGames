local cameraLightingSettings = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Settings"):WaitForChild("Holder"):WaitForChild("Frames"):WaitForChild("CameraLightingSettings")
local SettingsBinder = require(script.Parent.Parent.SettingsBinder)
local DefaultSettings = require(script.Parent.Parent.DefaultSettings)
local v = {
	{ Slider = cameraLightingSettings.FOVSlider, SettingName = "CameraFOV" },
	{ Slider = cameraLightingSettings.SaturationSlider, SettingName = "Saturation" },
	{ Slider = cameraLightingSettings.ContrastSlider, SettingName = "Contrast" },
	{ Slider = cameraLightingSettings.ExposureSlider, SettingName = "Exposure" },
	{ Slider = cameraLightingSettings.TimeSlider, SettingName = "ClockTime" }
}
SettingsBinder:BindSlider(cameraLightingSettings.FOVSlider, "CameraFOV", function(fieldOfView)
	workspace.CurrentCamera.FieldOfView = fieldOfView
end)
SettingsBinder:BindSlider(cameraLightingSettings.SaturationSlider, "Saturation", function(saturation)
	game.Lighting.ColorCorrection.Saturation = saturation
end)
SettingsBinder:BindSlider(cameraLightingSettings.ContrastSlider, "Contrast", function(contrast)
	game.Lighting.ColorCorrection.Contrast = contrast
end)
SettingsBinder:BindSlider(cameraLightingSettings.ExposureSlider, "Exposure", function(exposureCompensation)
	game.Lighting.ExposureCompensation = exposureCompensation
end)
task.delay(1, function()
	SettingsBinder:BindSlider(cameraLightingSettings.TimeSlider, "ClockTime", function(clockTime)
		game.Lighting.ClockTime = clockTime
	end)
	game.Lighting:GetPropertyChangedSignal("ClockTime"):Connect(function()
		cameraLightingSettings.TimeSlider:SetAttribute("Value", game.Lighting.ClockTime)
	end)
end)
local amount = cameraLightingSettings.TimeSlider:WaitForChild("Amount")
amount:GetPropertyChangedSignal("Text"):Connect(function()
	amount.Text = string.gsub(game.Lighting.TimeOfDay, ":00$", "")
end)
amount.Text = string.gsub(game.Lighting.TimeOfDay, ":00$", "")
SettingsBinder:BindToggleButton(cameraLightingSettings.Shadows, "ShadowsEnabled", function(globalShadows)
	game.Lighting.GlobalShadows = globalShadows
end)
local resetAll = cameraLightingSettings:FindFirstChild("ResetAll")

if resetAll then
	resetAll.Activated:Connect(function()
		for _, v2 in pairs(v) do
			v2.Slider:SetAttribute("Value", DefaultSettings[v2.SettingName])
		end

		cameraLightingSettings.Shadows:FindFirstChild("ToggleButton", true):SetAttribute(
			"Value",
			DefaultSettings.ShadowsEnabled
		)
	end)
end

return true