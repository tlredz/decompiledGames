local createVector = vector.create
local Config = {}
local v = {
	Background = Color3.fromRGB(13, 14, 15),
	Panel = Color3.fromRGB(24, 26, 28),
	Elevated = Color3.fromRGB(55, 56, 63),
	Accent = Color3.fromRGB(88, 130, 255),
	AccentSecondary = Color3.fromRGB(70, 200, 120),
	Text = Color3.fromRGB(235, 238, 245),
	MutedText = Color3.fromRGB(150, 155, 170),
	Warning = Color3.fromRGB(255, 170, 90),
	Error = Color3.fromRGB(255, 120, 120),
	Invalid = Color3.fromRGB(255, 60, 60),
	Danger = Color3.fromRGB(180, 70, 70)
}
Config.Colors = table.clone(v)
local ColorPalette = script.Parent:FindFirstChild("ColorPalette")

if ColorPalette then
	local function absorbAttributes(object) -- 2 equivalent calls inferred from this helper
		for k, v2 in object:GetAttributes() do
			if typeof(v2) == "Color3" then
				Config.Colors[k] = v2
			end
		end
	end

	absorbAttributes(ColorPalette) -- inferred equivalent call

	for _, configuration in ColorPalette:GetChildren() do
		if configuration:IsA("Configuration") then
			absorbAttributes(configuration) -- inferred equivalent call
		end
	end
end

Config.ImageInputEnabled = game.PlaceId == 90645325222168
Config.ImageBrowserMode = "FreeDecals"
Config.TokenIds = {
	Hat = "ac69277a-0a3d-45bc-9686-3db4cb3e7152",
	Hair = "6b0f7171-09e4-41bc-9803-27540afed575",
	FaceAccessory = "4c306b8b-9012-4fb4-a566-fd6d7dd8b183",
	NeckAccessory = "1e10e01c-e368-4ca5-9dac-e914fd7ad7e3",
	ShoulderAccessory = "3a6fa385-facc-49b3-8b81-555c93f95813",
	FrontAccessory = "6298d025-26d6-482f-86ed-be5dbe6c43de",
	BackAccessory = "6c148867-6dd6-4980-9d25-48b611c9697e",
	WaistAccessory = "6c159e43-42a6-4a3f-939f-d9f9cc037a79"
}
Config.GenerationCooldown = 15
Config.MaxPromptLength = 512
Config.MaxTriangles = 4000
local success, result = pcall(function()
	local AvatarCreationService = game:GetService("AvatarCreationService")
	return AvatarCreationService:GetValidationRules().MeshRules.AccessoryMaxTriangles
end)

if success and typeof(result) == "number" and result > 0 then
	Config.MaxTriangles = result
end

Config.EstimatedGenerationSeconds = 45
Config.RigOptions = {
	{ Id = "Blocky", DisplayName = "Blocky Rig" },
	{ Id = "MyAvatar", DisplayName = "My Avatar" },
	{ Id = "Woman", DisplayName = "Woman Rig", BundleId = 239 },
	{ Id = "Man", DisplayName = "Man Rig", BundleId = 238 }
}

function Config.GetRigById(p: string)
	for _, rigOption in Config.RigOptions do
		if rigOption.Id == p then
			return rigOption
		end
	end
end

Config.AccessoryTypes = {
	{
		Id = "Hat",
		DisplayName = "Hat",
		AvatarAssetType = Enum.AvatarAssetType.Hat,
		AccessoryType = Enum.AccessoryType.Hat,
		CharacterAttachment = "HatAttachment",
		SuggestedSize = createVector(2.5, 2.5, 2.5)
	},
	{
		Id = "Hair",
		DisplayName = "Hair",
		AvatarAssetType = Enum.AvatarAssetType.HairAccessory,
		AccessoryType = Enum.AccessoryType.Hair,
		CharacterAttachment = "HairAttachment",
		SuggestedSize = createVector(2.5, 2.5, 2.5),
		GenerationNoun = "hairpiece",
		EnhanceNoun = "Hair"
	},
	{
		Id = "FaceAccessory",
		DisplayName = "Face",
		AvatarAssetType = Enum.AvatarAssetType.FaceAccessory,
		AccessoryType = Enum.AccessoryType.Face,
		CharacterAttachment = "FaceFrontAttachment",
		SuggestedSize = createVector(2, 2, 2)
	},
	{
		Id = "NeckAccessory",
		DisplayName = "Neck",
		AvatarAssetType = Enum.AvatarAssetType.NeckAccessory,
		AccessoryType = Enum.AccessoryType.Neck,
		CharacterAttachment = "NeckAttachment",
		SuggestedSize = createVector(2, 2, 2)
	},
	{
		Id = "ShoulderAccessory",
		DisplayName = "Shoulder",
		AvatarAssetType = Enum.AvatarAssetType.ShoulderAccessory,
		AccessoryType = Enum.AccessoryType.Shoulder,
		CharacterAttachment = "RightCollarAttachment",
		SuggestedSize = createVector(1.5, 1.5, 1.5)
	},
	{
		Id = "FrontAccessory",
		DisplayName = "Front",
		AvatarAssetType = Enum.AvatarAssetType.FrontAccessory,
		AccessoryType = Enum.AccessoryType.Front,
		CharacterAttachment = "BodyFrontAttachment",
		SuggestedSize = createVector(1.5, 1.5, 1.5)
	},
	{
		Id = "BackAccessory",
		DisplayName = "Back",
		AvatarAssetType = Enum.AvatarAssetType.BackAccessory,
		AccessoryType = Enum.AccessoryType.Back,
		CharacterAttachment = "BodyBackAttachment",
		SuggestedSize = createVector(2.5, 2.5, 1.5)
	},
	{
		Id = "WaistAccessory",
		DisplayName = "Waist",
		AvatarAssetType = Enum.AvatarAssetType.WaistAccessory,
		AccessoryType = Enum.AccessoryType.Waist,
		CharacterAttachment = "WaistCenterAttachment",
		SuggestedSize = createVector(2.5, 2.5, 2.5)
	}
}

function Config.GetTypeById(p: string)
	for _, accessoryType in Config.AccessoryTypes do
		if accessoryType.Id == p then
			return accessoryType
		end
	end

	return nil
end

return Config