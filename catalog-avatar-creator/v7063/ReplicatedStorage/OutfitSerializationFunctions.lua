local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local v = {
	"BackAccessory",
	"FaceAccessory",
	"FrontAccessory",
	"HairAccessory",
	"HatAccessory",
	"NeckAccessory",
	"ShouldersAccessory",
	"WaistAccessory",
	"ClimbAnimation",
	"FallAnimation",
	"IdleAnimation",
	"JumpAnimation",
	"RunAnimation",
	"SwimAnimation",
	"WalkAnimation",
	"HeadColor",
	"LeftArmColor",
	"LeftLegColor",
	"RightArmColor",
	"RightLegColor",
	"TorsoColor",
	"Face",
	"Head",
	"LeftArm",
	"LeftLeg",
	"RightArm",
	"RightLeg",
	"Torso",
	"GraphicTShirt",
	"Pants",
	"Shirt",
	"BodyTypeScale",
	"DepthScale",
	"HeadScale",
	"HeightScale",
	"ProportionScale",
	"WidthScale",
	"LayeredClothing",
	"MoodAnimation",
	"StaticFacialAnimation",
	"MakeupItems"
}
local OutfitSerializationFunctions = {}

function OutfitSerializationFunctions.GetHumanDescPropertyValues(_, object)
	local result = {}

	for _, v2 in pairs(v) do
		if v2 == "LayeredClothing" then
			local accessories = object:GetAccessories(false) or {}

			for _, accessory in pairs(accessories) do
				accessory.AccessoryType = accessory.AccessoryType and accessory.AccessoryType.Name

				for k, v3 in pairs(accessory) do
					if typeof(v3) == "Vector3" then
						accessory[k] = { Vector3 = true, X = v3.X, Y = v3.Y, Z = v3.Z }
					end
				end
			end

			table.insert(result, accessories)
		elseif v2 == "MakeupItems" then
			local v3 = {}

			for _, v4 in pairs(object:QueryDescendants("MakeupDescription")) do
				table.insert(v3, {
					AssetId = v4.AssetId,
					MakeupType = v4.MakeupType.Name,
					Order = v4.Order
				})
			end

			table.insert(result, v3)
		elseif CatalogModule:DoesHumanDescPropertyExist(v2) then
			local v3 = object[v2]

			if typeof(v3) == "Color3" then
				v3 = tostring(math.round(v3.r * 255) .. "," .. math.round(v3.g * 255) .. "," .. math.round(v3.b * 255))
			end

			table.insert(result, v3)
		end
	end

	return result
end

function OutfitSerializationFunctions.CreateHumanDescFromPropertyValues(_, items, p)
	local humanoidDescription = Instance.new("HumanoidDescription")
	local colors = {}

	for k, color in pairs(items) do
		local v2 = v[k]

		if v2 == nil then
			continue
		end

		if v2 == "LayeredClothing" then
			for _, vectors in pairs(color) do
				if typeof(vectors.AccessoryType) == "string" then
					local v3 = vectors
					local success, result = pcall(function()
						return Enum.AccessoryType[v3.AccessoryType or "Unknown"]
					end)
					vectors.AccessoryType = success and result or Enum.AccessoryType.Unknown
				end

				for k2, v3 in pairs(vectors) do
					if typeof(v3) == "table" and v3.Vector3 then
						vectors[k2] = Vector3.new(v3.X, v3.Y, v3.Z)
					end
				end
			end

			humanoidDescription:SetAccessories(color, false)
		elseif v2 == "MakeupItems" then
			for _, v3 in pairs(color) do
				local makeupDescription = Instance.new("MakeupDescription")
				makeupDescription.AssetId = v3.AssetId
				makeupDescription.MakeupType = Enum.MakeupType[v3.MakeupType]
				makeupDescription.Order = v3.Order
				makeupDescription.Parent = humanoidDescription
			end
		elseif CatalogModule:DoesHumanDescPropertyExist(v2) then
			if typeof(humanoidDescription[v2]) == "Color3" then
				color = Color3.fromRGB(unpack(string.split(color, ",")))
			end

			humanoidDescription[v2] = color
			colors[v2] = color
		end
	end

	if p then
		return humanoidDescription, colors
	end

	humanoidDescription.GraphicTShirt = 0
	colors.GraphicTShirt = 0
	return humanoidDescription, colors
end

return OutfitSerializationFunctions