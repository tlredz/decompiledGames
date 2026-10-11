local LightingController = { Name = "LightingController", IsCustom = false }
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local PhotoMode = require(ReplicatedStorage.Client.UI.Legacy.HUDControl.WidgetControl.PhotoMode)
local PlayerLocation = require(ReplicatedStorage.Utilities.PlayerLocation)
local LocalPlayer = Players.LocalPlayer
local lightingProfiles = ReplicatedStorage:WaitForChild("Content"):WaitForChild("LightingProfiles")
local v = nil
local v2 = {
	Atmosphere = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" },
	ColorCorrectionEffect = { "Brightness", "Contrast", "Enabled", "Saturation", "TintColor" },
	SunRaysEffect = { "Enabled", "Intensity", "Spread" },
	BloomEffect = { "Enabled", "Intensity", "Size", "Threshold" },
	BlurEffect = { "Enabled", "Size" },
	DepthOfFieldEffect = {
		"Enabled",
		"FarIntensity",
		"FocusDistance",
		"InFocusRadius",
		"NearIntensity"
	},
	Sky = {
		"CelestialBodiesShown",
		"MoonAngularSize",
		"MoonTextureI",
		"SkyboxBk",
		"SkyboxDn",
		"SkyboxFt",
		"SkyboxLf",
		"SkyboxRt",
		"SkyboxUp",
		"StarCount",
		"SunAngularSize",
		"SunTextureId"
	}
}
local v3 = { "Bloom", "Blur", "ColorCorrection", "DepthOfField", "SunRays" }
local v4 = workspace:GetAttribute("ServerType") ~= "Showdown"
workspace:GetAttributeChangedSignal("ServerType"):Connect(function()
	v4 = workspace:GetAttribute("ServerType") ~= "Showdown"
end)
local v5 = {
	Lighting = { "GlobalShadows", "EnvironmentSpecularScale", "ClockTime" },
	ColorCorrection = { "Contrast" },
	Atmosphere = { "Density" }
}
local instancesByClassName = {}
local v6 = nil

local function TableToColor3(data) -- 1 equivalent call inferred from this helper
	local r = data.r
	local g = data.g
	local b = data.b
	return Color3.fromRGB(r, g, b)
end

local function CreatePostProcessEffect(className) -- 1 equivalent call inferred from this helper
	local instance = Instance.new(className)
	instance.Parent = Lighting
	return instance
end

local function TweenProperies(instance, items, value)
	local v7 = {}

	for k, item in pairs(items) do
		if
			type(item) == "string"
			or k == "ClockTime" and not (Lighting:GetAttribute("ClockTime") or Lighting:GetAttribute("ForcedTime"))
			or k == "GeographicLatitude"
		then
			instance[k] = item
		else
			v7[k] = item
		end
	end

	if v5[instance.Name] and v4 then
		for _, attributeName in ipairs(v5[instance.Name]) do
			local attribute = instance:GetAttribute(attributeName)

			if attribute ~= nil then
				v7[attributeName] = attribute
			end
		end
	end

	TweenService:Create(instance, TweenInfo.new(value or 0.5, Enum.EasingStyle.Linear), v7):Play()
end

function LightingController.GetCurrentProfileName(_)
	return v
end

function LightingController:ChangeLightingInstantly()
	warn("INSTANT CHANGING!!!!")

	if v6.Atmosphere then
		if not Lighting:FindFirstChild("Atmosphere") then
			local atmosphere = CreatePostProcessEffect("Atmosphere") -- inferred equivalent call
			instancesByClassName.Atmosphere = atmosphere

			for k, v7 in pairs(v6.Atmosphere) do
				atmosphere[k] = v7
			end
		end
	else
		local atmosphere = Lighting:FindFirstChild("Atmosphere")

		if atmosphere then
			atmosphere:Destroy()
		end
	end

	for k, v7 in pairs(v6) do
		if typeof(v7) == "table" then
			local v8 = instancesByClassName[k]

			if k == "Lighting" then
				v8 = Lighting
			end

			if v8 then
				for attributeName, v9 in pairs(v7) do
					if v5[v8.Name] and v4 and table.find(v5[v8.Name], attributeName) then
						local attribute = v8:GetAttribute(attributeName)

						if attribute ~= nil then
							v8[attributeName] = attribute
							continue
						end
					end

					v8[attributeName] = v9
				end
			end

			if v7.isColor3 then
				Lighting[k] = TableToColor3(v7) -- inferred equivalent call
			end
		else
			Lighting[k] = v7
		end
	end
end

function LightingController:ChangeLightingWithDuration(p)
	if not v6 then
		return
	end

	for k, v7 in pairs(instancesByClassName) do
		TweenProperies(v7, v6[k] or { Enabled = false }, p)
	end

	if v6.Lighting then
		TweenProperies(Lighting, v6.Lighting, p)
	end
end

local v7 = {}

function LightingController:UpdateLighting(childName: string, flag: boolean, value: number?, flag2: boolean)
	if not childName then
		return
	end

	local child = lightingProfiles:FindFirstChild(childName)

	if not child then
		warn("No profile named ", childName)
		return
	end

	if LocalPlayer:GetAttribute("LowQuality") then
		child = lightingProfiles:FindFirstChild(childName .. "Low") or child
	end

	local v8 = value or 1

	if not v7[child.Name] then
		local v9 = v7
		local module = require(child)
		v9[child] = module

		for k, v10 in pairs(v7[child]) do
			for k2, v11 in pairs(v10) do
				if typeof(v11) == "number" then
					v7[child][k][k2] = math.floor(v11 * 100 + 0.5) / 100
				end
			end
		end
	end

	v6 = v7[child]
	v = childName

	if LocalPlayer:GetAttribute("PHOTO_MODE") and not flag2 then
		PhotoMode:ResetSettings(v6, false)
		return
	end

	if flag then
		LightingController:ChangeLightingInstantly()
	else
		LightingController:ChangeLightingWithDuration(v8)
	end

	warn("Setting to ", v)
	PhotoMode:ResetSettings(v6, flag2 or not LightingController.IsCustom)

	if flag2 then
		LightingController.IsCustom = false
	end

	if not LightingController.IsCustom then
		PhotoMode.LightingEditor.Frame.Reset.Visible = false
	end
end

local v8 = {
	["Lights Off"] = 0.5,
	Desaturate = 2,
	["Night Time"] = 3,
	RedLight = 0,
	GreenLight = 0,
	Reboot = 0,
	SpotlightEffect = 0.75
}

local function toggleLighting(p: string?)
	local v9 = p or workspace:GetAttribute("LightingType")

	if v9 ~= nil then
		local v10 = not v8[v9] and 2 or v8[v9]

		if v10 > 0 then
			LightingController:UpdateLighting(v9, false, v10, not LocalPlayer:GetAttribute("PHOTO_MODE"))
		else
			LightingController:UpdateLighting(v9, true)
		end
	end
end

function LightingController:ResetLighting(flag: boolean)
	LightingController:UpdateLighting(v, false, 0.5, flag)
end

function LightingController.Start(_)
	workspace:GetAttributeChangedSignal("LightingType"):Connect(toggleLighting)
	task.delay(2, function()
		toggleLighting()

		if workspace:GetAttribute("ServerType") == "Showdown" then
			return
		end

		local lightingZones = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("LightingZones")

		for _, child in ipairs(lightingZones:GetChildren()) do
			local tracker = PlayerLocation:CreateTracker()
			tracker:SetPlayers({ LocalPlayer })
			tracker:SetPart(child)
			local v9 = child
			tracker.Entered:Connect(function()
				LightingController:UpdateLighting(v9.Name, false, 1.5)
			end)
		end
	end)

	local function OnLightingChange(p, p2, p3)
		if not p2 then
			return
		end

		if table.find(v3, p) then
			p ..= "Effect"
		end

		local v9 = { [p2] = p3 }

		if p == "Lighting" then
			TweenService:Create(Lighting, TweenInfo.new(0.1, Enum.EasingStyle.Linear), v9):Play()
		else
			if not instancesByClassName[p] then
				warn("Cant find ", p, " in ", instancesByClassName)
				return
			end

			if instancesByClassName[p][p2] == p3 then
				return
			else
				TweenService:Create(instancesByClassName[p], TweenInfo.new(0.1, Enum.EasingStyle.Linear), v9):Play()
			end
		end

		local v10 = v6[p]

		if v10 then
			if v10[p2] ~= p3 then
				LightingController.IsCustom = true
				PhotoMode.LightingEditor.Frame.Reset.Visible = true
			end
		else
			LightingController.IsCustom = true
			PhotoMode.LightingEditor.Frame.Reset.Visible = true
		end
	end

	PhotoMode.LightingEditor.ValueChanged:Connect(OnLightingChange)
	PhotoMode.ResetLighting:Connect(function(flag: boolean)
		LightingController:ResetLighting(flag)
	end)
	PhotoMode.LightingEditor.Frame.Reset.Visible = false
end

function LightingController.Init(_)
	for className, _ in pairs(v2) do
		local instance = Lighting:FindFirstChildOfClass(className)

		if not instance and className ~= "Atmosphere" then
			instance = Instance.new(className)
			instance.Parent = Lighting

			if instance.Enabled then
				instance.Enabled = false
			end
		end

		instancesByClassName[className] = instance
	end
end

return LightingController