local createVector = vector.create
local CatalogModule = {}
game:GetService("MarketplaceService")
game:GetService("AssetService")
game:GetService("GuiService")
game:GetService("UserInputService")
game:GetService("TweenService")
local RunService = game:GetService("RunService")
game:GetService("HttpService")
local AvatarEditorService = game:GetService("AvatarEditorService")
game:GetService("CollectionService")
game.ReplicatedStorage:WaitForChild("Assets")
local CatalogGuiRemote = game.ReplicatedStorage.Events.CatalogGuiRemote
local CatalogGuiBindableEvent = game.ReplicatedStorage.Events.CatalogGuiBindableEvent
local Configs = require(game.ReplicatedStorage.Configs)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local ItemDetailsFetcher = require(script.ItemDetailsFetcher)
require(script.PurchasePrompter)
local EmoteHandler = require(script.EmoteHandler)
local AccessoryRefinementUtil = require(game.ReplicatedStorage.Modules.Util.AccessoryRefinementUtil)
local BlacklistedAssetsHashMap = require(game.ReplicatedStorage.Data.BlacklistedAssetsHashMap)
local privateServerOwnerId = nil

if RunService:IsServer() then
	privateServerOwnerId = game.PrivateServerOwnerId ~= 0 and game.PrivateServerOwnerId or RunService:IsStudio() and 1

	game.ReplicatedStorage.Events.GetIsVIPServer.OnServerInvoke = function()
		return privateServerOwnerId
	end
elseif RunService:IsClient() then
	privateServerOwnerId = game.ReplicatedStorage.Events.GetIsVIPServer:InvokeServer()

	if not privateServerOwnerId then
		local localPlayer = game.Players.LocalPlayer

		local function DetectMaxAccessories(instance)
			instance:WaitForChild("Humanoid").ApplyDescriptionFinished:Connect(function(object)
				if #object:GetAccessories(true) >= Configs.MaxAccessoriesOnPublicServers then
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Public servers have a max accessory limit of " .. Configs.MaxAccessoriesOnPublicServers .. ".")
				end
			end)
		end

		if localPlayer.Character then
			localPlayer.Character:WaitForChild("Humanoid").ApplyDescriptionFinished:Connect(function(object)
				if #object:GetAccessories(true) >= Configs.MaxAccessoriesOnPublicServers then
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Public servers have a max accessory limit of " .. Configs.MaxAccessoriesOnPublicServers .. ".")
				end
			end)
		end

		localPlayer.CharacterAdded:Connect(DetectMaxAccessories)
	end
end

function CatalogModule:GetHumanDescProperties(p)
	if p then
		return {
			Clothes = { "GraphicTShirt", "Pants", "Shirt" },
			Accessory = {
				"BackAccessory",
				"FaceAccessory",
				"FrontAccessory",
				"HairAccessory",
				"HatAccessory",
				"NeckAccessory",
				"ShouldersAccessory",
				"WaistAccessory"
			},
			Animation = {
				"ClimbAnimation",
				"FallAnimation",
				"IdleAnimation",
				"JumpAnimation",
				"RunAnimation",
				"SwimAnimation",
				"WalkAnimation",
				"MoodAnimation"
			},
			BodyParts = { "Face", "Head", "LeftArm", "LeftLeg", "RightArm", "RightLeg", "Torso" },
			BodyColors = {
				"HeadColor",
				"LeftArmColor",
				"LeftLegColor",
				"RightArmColor",
				"RightLegColor",
				"TorsoColor"
			},
			Scale = {
				"BodyTypeScale",
				"DepthScale",
				"HeadScale",
				"HeightScale",
				"ProportionScale",
				"WidthScale"
			},
			Toggles = { "StaticFacialAnimation" }
		}
	end

	return {
		Clothes = { "GraphicTShirt", "Pants", "Shirt" },
		Accessory = {
			"BackAccessory",
			"FaceAccessory",
			"FrontAccessory",
			"HairAccessory",
			"HatAccessory",
			"NeckAccessory",
			"ShouldersAccessory",
			"WaistAccessory"
		},
		Animation = {
			"ClimbAnimation",
			"FallAnimation",
			"IdleAnimation",
			"JumpAnimation",
			"RunAnimation",
			"SwimAnimation",
			"WalkAnimation",
			"MoodAnimation"
		},
		BodyParts = { "Face", "Head", "LeftArm", "LeftLeg", "RightArm", "RightLeg", "Torso" }
	}
end

function CatalogModule:GetHumanDescPropertiesAsAnArray(p)
	local humanDescProperties = CatalogModule:GetHumanDescProperties(p)
	local result = {}

	for _, humanDescProperty in pairs(humanDescProperties) do
		for _, v in pairs(humanDescProperty) do
			table.insert(result, v)
		end
	end

	return result
end

local CatalogConstants = require(game.ReplicatedStorage.Data.CatalogConstants)

function CatalogModule:GetScaleLimits()
	return {
		BodyTypeScale = { Min = 0, Max = 1 },
		DepthScale = { Min = 0.8, Max = 1.2 },
		HeadScale = { Min = 0.7, Max = 1.2 },
		HeightScale = { Min = 0.8, Max = 1.2 },
		ProportionScale = { Min = 0, Max = 1 },
		WidthScale = { Min = 0.65, Max = 1.2 }
	}
end

CatalogModule.CreatorName = "ItsMuneeeb"
CatalogModule.CreatorId = 61648063

function CatalogModule:ApplyDefaultClothing(p)
	p.Pants = CatalogConstants.DefaultClothingIds[math.random(1, #CatalogConstants.DefaultClothingIds)]
	return p
end

function CatalogModule.ValidateHumanDesc(_, instance, _)
	local success, result = pcall(function()
		if AvatarEditorService:CheckApplyDefaultClothing(instance) ~= nil then
			CatalogModule:ApplyDefaultClothing(instance)
		end
	end)

	if not success then
		warn("CheckApplyDefaultClothing Error:", result)
	end

	for k, assetReplacement in pairs(CatalogConstants.AssetReplacements) do
		local v = assetReplacement[instance[k]]

		if v then
			instance[k] = v
		end
	end

	if not privateServerOwnerId then
		local scaleLimits = CatalogModule:GetScaleLimits()
		local humanDescProperties = CatalogModule:GetHumanDescProperties(true)

		for _, v in pairs(humanDescProperties.Scale) do
			local scaleLimit = scaleLimits[v]
			instance[v] = math.clamp(instance[v], scaleLimit.Min or 0, scaleLimit.Max or 2)
		end
	end

	for _, accessoryDescription in pairs(instance:GetChildren()) do
		if accessoryDescription:IsA("AccessoryDescription") then
			AccessoryRefinementUtil:ClampAccessoryDescriptionWithinBounds(accessoryDescription)
		end
	end

	if BlacklistedAssetsHashMap[instance.Head] then
		instance.Head = 0
	end

	if BlacklistedAssetsHashMap[instance.Torso] then
		instance.Torso = 0
	end

	local flag = false

	for _, v in pairs(instance:GetAccessories(true)) do
		if not BlacklistedAssetsHashMap[v.AssetId] then
			continue
		end

		flag = true
		break
	end

	if flag then
		local v = {}

		for _, v2 in pairs(instance:GetAccessories(true)) do
			if BlacklistedAssetsHashMap[v2.AssetId] == nil then
				table.insert(v, v2)
			end
		end

		instance:SetAccessories(v, true)
	end

	local maxAccessoriesOnPrivateServers = privateServerOwnerId and Configs.MaxAccessoriesOnPrivateServers
		or Configs.MaxAccessoriesOnPublicServers

	if maxAccessoriesOnPrivateServers < #instance:GetAccessories(true) then
		local v = {}
		local v2 = {}

		for k, v3 in pairs(instance:GetAccessories(true)) do
			if k <= maxAccessoriesOnPrivateServers then
				table.insert(v, v3)
			else
				table.insert(v2, v3)
			end
		end

		instance:SetAccessories(v, true)

		if RunService:IsClient() then
			print(#v2 .. (#v2 == 1 and " accessory was" or " accessories were") .. " unequipped. The max number of accessories you can have equipped in public servers is " .. Configs.MaxAccessoriesOnPublicServers .. ".")
		end
	end

	local descendants = instance:QueryDescendants("MakeupDescription")
	table.sort(descendants, function(a, b)
		return a.Order < b.Order
	end)

	if #descendants > Configs.MaxMakeupItems then
		for i = 1, #descendants - Configs.MaxMakeupItems do
			descendants[i]:Destroy()
		end
	end

	local clone = instance:Clone()
	local success2, result2 = pcall(function()
		return AvatarEditorService:ConformToAvatarRulesAsync(clone)
	end)

	if success2 and result2 then
		instance.Face = result2.Face

		if instance.Head ~= result2.Head then
			instance.Head = result2.Head
		end

		instance.MoodAnimation = result2.MoodAnimation
		instance.StaticFacialAnimation = result2.StaticFacialAnimation
	end

	clone:Destroy()
	return instance
end

function CatalogModule:GetAssetType(value)
	if value == nil then
		return nil
	end

	if typeof(value) == "EnumItem" and value.EnumType == Enum.AssetType then
		return value
	end

	if typeof(value) == "string" then
		local success, result = pcall(function()
			return Enum.AssetType[value]
		end)

		if success then
			return result
		end
	end

	for _, v in pairs(Enum.AssetType:GetEnumItems()) do
		if v == value or v.Name == value or v.Value == tonumber(value) then
			return v
		end
	end

	return nil
end

function CatalogModule:GetBundleType(value)
	if value == nil then
		return
	end

	if typeof(value) == "EnumItem" and value.EnumType == Enum.BundleType then
		return value
	end

	if typeof(value) == "string" then
		local success, result = pcall(function()
			return Enum.BundleType[value]
		end)

		if success then
			return result
		end
	end

	for _, v in pairs(Enum.BundleType:GetEnumItems()) do
		if v == value or v.Name == value or v.Value == tonumber(value) then
			return v
		end
	end

	return nil
end

function CatalogModule:GetPriceFromItemDetails(data)
	return data.LowestPrice or data.Price or data.PriceInRobux or nil
end

function CatalogModule.GetPriceLabelTextFromItemDetails(_, p, flag: boolean?)
	return p.PriceStatus
		or not CatalogModule:GetPriceFromItemDetails(p) and "Price N/A"
		or (flag and "" or "") .. NumbersUtil:addComas(CatalogModule:GetPriceFromItemDetails(p))
		or "Price N/A"
end

function CatalogModule:EnsureR15(value: string?)
	if not RunService:IsClient() then
		return true
	end

	local character = game.Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if not humanoid or humanoid.RigType ~= Enum.HumanoidRigType.R6 then
		return true
	end

	local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)

	if ModalPrompt.Prompt({
		Title = "Switch to R15",
		Text = value or "Update your body type to R15 to enable this item.",
		Buttons = {
			{ Text = "Cancel", Id = "Cancel", Style = "Secondary" },
			{ Text = "Switch", Id = "Switch", Style = "Primary" }
		}
	}) ~= "Switch" then
		return false
	end

	CatalogGuiRemote:InvokeServer({ Action = "ChangeRig", RigType = Enum.HumanoidRigType.R15 })
	return true
end

function CatalogModule.TryItem(_, p: number, p2, assetType, p3)
	if
		RunService:IsClient()
		and game.Players.LocalPlayer:GetAttribute("Budget")
		and p3
		and (game.Players.LocalPlayer:GetAttribute("CurrentOutfitPrice") or 0) + (CatalogModule:GetPriceFromItemDetails(p3) or 0) > game.Players.LocalPlayer:GetAttribute("Budget")
	then
		game.ReplicatedStorage.Events.ClientTriedToTryOnItemButExceededBudget:Fire()
		return
	end

	if p2 == Enum.AvatarItemType.Bundle then
		if
			p3
			and CatalogModule:GetBundleType(p3.BundleType) == Enum.BundleType.Animations
			and not CatalogModule:EnsureR15("Animation packs only work on R15. Update your body type to R15 to use this animation pack.")
		then
			return
		else
			game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "TryBundle",
				BundleId = p
			})
		end
	else
		local propertyNameForAssetType = CatalogModule:GetPropertyNameForAssetType(assetType)
		assetType = CatalogModule:GetAssetType(assetType)

		if propertyNameForAssetType then
			CatalogGuiRemote:InvokeServer({
				Action = "TryItem",
				Id = p,
				PropertyName = propertyNameForAssetType
			})
		elseif CatalogModule:IsAssetTypeLayered(assetType) then
			if not CatalogModule:EnsureR15("Layered clothing only works on R15. Update your body type to R15 to wear this item.") then
				return
			end

			CatalogGuiRemote:InvokeServer({
				Action = "WearLayeredClothing",
				AssetId = p,
				AssetType = assetType
			})
		elseif CatalogModule:IsAssetTypeMakeup(assetType) then
			CatalogGuiRemote:InvokeServer({
				Action = "WearMakeup",
				AssetId = p,
				AssetType = assetType
			})
		elseif assetType == Enum.AssetType.EmoteAnimation then
			if not CatalogModule:EnsureR15("Emotes only work on R15. Update your body type to R15 to play this emote.") then
				return
			end

			EmoteHandler:PlayEmote(p)
		elseif assetType == Enum.AssetType.Gear then
			CatalogGuiRemote:InvokeServer({ Action = "ToggleGear", Id = p })
		elseif assetType == Enum.AssetType.AvatarBackground then
			CatalogGuiRemote:InvokeServer({ Action = "EquipAvatarBackground", Id = p })
		else
			warn(
				"Property name: " .. tostring(propertyNameForAssetType) .. " does not exist on HumanoidDescription! AssetType:",
				assetType,
				"AssetId:",
				p
			)
		end
	end

	game.ReplicatedStorage.Events.ClientOnItemTriedOn:Fire(p, p2, assetType, p3)
end

function CatalogModule.TakeOffItem(_, p: number, p2, bundleDetails)
	if p2 == Enum.AvatarItemType.Bundle then
		CatalogGuiRemote:InvokeServer({
			Action = "TakeOffBundle",
			BundleId = p,
			BundleDetails = bundleDetails
		})
	else
		CatalogGuiRemote:InvokeServer({ Action = "TakeOffItem", Id = p })
	end
end

function CatalogModule:GetEquippedAssetIds(object)
	local result = {}
	local result2 = {}

	for _, v in pairs(CatalogModule:GetHumanDescPropertiesAsAnArray(false)) do
		for _, v2 in pairs(string.split(object[v], ",")) do
			if not (tonumber(v2) and tonumber(v2) > 0) then
				continue
			end

			table.insert(result, (tonumber(v2)))
			result2[tonumber(v2)] = true
		end
	end

	for _, v in pairs(object:GetAccessories(true)) do
		if result2[tonumber(v.AssetId)] then
			continue
		end

		result2[tonumber(v.AssetId)] = true
		table.insert(result, v.AssetId)
	end

	for _, v in pairs(object:QueryDescendants("MakeupDescription")) do
		if result2[v.AssetId] then
			continue
		end

		result2[v.AssetId] = true
		table.insert(result, v.AssetId)
	end

	return result, result2
end

function CatalogModule.GetOutfitItemNames(_, p)
	local batchItemDetails = ItemDetailsFetcher:GetBatchItemDetails(
		CatalogModule:GetEquippedAssetIds(p),
		Enum.AvatarItemType.Asset,
		1,
		false
	)

	if not batchItemDetails then
		error("Failed to fetch item details whilst getting outfit item names")
		return
	end

	local result = {}
	local result2 = {}

	for _, batchItemDetail in pairs(batchItemDetails) do
		if not (string.find(batchItemDetail.AssetType, "Accessory") or table.find(
			{
				Enum.AssetType.Hat,
				Enum.AssetType.ShoulderAccessory,
				Enum.AssetType.Shirt,
				Enum.AssetType.TShirt,
				Enum.AssetType.Pants
			},
			CatalogModule:GetAssetType(batchItemDetail.AssetType)
		)) then
			continue
		end

		local name = string.gsub(batchItemDetail.Name, ",", "")
		table.insert(result, name)
		table.insert(result2, { AssetId = batchItemDetail.Id, Name = name })
	end

	return result, result2
end

function CatalogModule.CalculateOutfitPrice(_, p)
	local batchItemDetails = ItemDetailsFetcher:GetBatchItemDetails(
		CatalogModule:GetEquippedAssetIds(p),
		Enum.AvatarItemType.Asset
	)
	local total = 0
	local bundleIdFromAssetIdsById = {}
	local bundleIdFromAssetIds = {}
	local result = {}
	local v = false

	for _, v2 in pairs(batchItemDetails or {}) do
		total += CatalogModule:GetPriceFromItemDetails(v2) or 0

		if not v2.IsOffSale or v2.HasResellers then
			continue
		end

		local bundleIdFromAssetId = ItemDetailsFetcher:GetBundleIdFromAssetId(v2.Id)

		if bundleIdFromAssetId then
			bundleIdFromAssetIdsById[v2.Id] = bundleIdFromAssetId

			if not table.find(bundleIdFromAssetIds, bundleIdFromAssetId) then
				table.insert(bundleIdFromAssetIds, bundleIdFromAssetId)
			end
		elseif
			not table.find(CatalogConstants.DefaultClothingIds, v2.Id)
			and v2.AssetType ~= Enum.AvatarAssetType.MoodAnimation.Name
		then
			v = true
		end
	end

	local batchItemDetails2 = ItemDetailsFetcher:GetBatchItemDetails(bundleIdFromAssetIds, Enum.AvatarItemType.Bundle)

	for _, v2 in pairs(batchItemDetails2 or {}) do
		total += CatalogModule:GetPriceFromItemDetails(v2) or 0

		for k, v3 in pairs(bundleIdFromAssetIdsById) do
			if v3 == v2.Id then
				result[k] = v2
			end
		end

		if not v2.IsOffSale or v2.HasResellers then
			continue
		end

		v = true
	end

	return total, result, v
end

function CatalogModule.GetOwnedAndUnownedItems(_, p, options)
	local equippedAssetIds = CatalogModule:GetEquippedAssetIds(p)

	for _, v in pairs(options or {}) do
		table.insert(equippedAssetIds, v)
	end

	local itemDetails = {}
	local count = 0

	for _, equippedAssetId in pairs(equippedAssetIds) do
		local v = equippedAssetId
		task.spawn(function()
			itemDetails[v] = ItemDetailsFetcher:GetItemDetails(v, Enum.AvatarItemType.Asset, 2, function(p2)
				return not (p2 and p2.Owned)
			end)
			count += 1
		end)
	end

	repeat
		task.wait(0.2)
	until #equippedAssetIds <= count

	local result = {}
	local batchItemDetails = {}
	local result2 = {}
	local batchItemDetails2 = {}
	local result3 = {}
	local total = 0

	for k, v in pairs(itemDetails) do
		local bundleIdFromAssetId = v.IsOffSale and ItemDetailsFetcher:GetBundleIdFromAssetId(k)

		if bundleIdFromAssetId then
			result[bundleIdFromAssetId] = result[bundleIdFromAssetId] or {}
			table.insert(result[bundleIdFromAssetId], v)
		end

		if v.Owned then
			if bundleIdFromAssetId then
				if not table.find(batchItemDetails, bundleIdFromAssetId) then
					table.insert(batchItemDetails, bundleIdFromAssetId)
				end
			else
				table.insert(result2, v)
			end
		elseif bundleIdFromAssetId then
			if not table.find(batchItemDetails2, bundleIdFromAssetId) then
				table.insert(batchItemDetails2, bundleIdFromAssetId)
			end
		else
			table.insert(result3, v)
		end
	end

	if #batchItemDetails > 0 then
		batchItemDetails = ItemDetailsFetcher:GetBatchItemDetails(batchItemDetails, Enum.AvatarItemType.Bundle) or {}
	end

	if #batchItemDetails2 > 0 then
		batchItemDetails2 = ItemDetailsFetcher:GetBatchItemDetails(batchItemDetails2, Enum.AvatarItemType.Bundle) or {}
	end

	for _, batchItemDetail in pairs(batchItemDetails) do
		batchItemDetail.Owned = true
	end

	for _, v in pairs(result3) do
		total += CatalogModule:GetPriceFromItemDetails(v) or 0
	end

	for _, batchItemDetail in pairs(batchItemDetails2) do
		total += CatalogModule:GetPriceFromItemDetails(batchItemDetail) or 0
	end

	return result2, batchItemDetails, result3, batchItemDetails2, result, total
end

function CatalogModule.GetLayoutOrderFromAssetType(_, p)
	local assetType = CatalogModule:GetAssetType(p)
	local v = not assetType and 999 or assetType.Value or 999

	if not assetType then
		return v
	end

	if assetType == Enum.AssetType.Head or assetType == Enum.AssetType.DynamicHead then
		return 98
	end

	if assetType.Value >= 27 and assetType.Value <= 32 then
		return 99
	end

	return assetType.Value >= 48 and assetType.Value <= 56 and 100 or v
end

if RunService:IsClient() then
	task.defer(function()
		require(script.AssetButtonFactory)
	end)
end

function CatalogModule.ToDictionary(_, object)
	local result = {}

	for k, v in pairs(CatalogModule:GetHumanDescProperties(true)) do
		for _, v2 in pairs(v) do
			if k == "BodyColors" then
				local v3 = object[v2]
				result[v2] = {
					IsRGBTable = true,
					r = v3.r * 255,
					g = v3.g * 255,
					b = v3.b * 255
				}
			else
				result[v2] = object[v2]
			end
		end
	end

	local accessories = object:GetAccessories(false) or {}

	for _, accessory in pairs(accessories) do
		accessory.AccessoryType = accessory.AccessoryType and accessory.AccessoryType.Name

		for k, v in pairs(accessory) do
			if typeof(v) == "Vector3" then
				accessory[k] = { Vector3 = true, X = v.X, Y = v.Y, Z = v.Z }
			elseif typeof(v) == "EnumItem" then
				accessory[k] = tostring(v)
			elseif typeof(v) == "Color3" then
				accessory[k] = {
					Color3 = true,
					R = math.round(v.R * 255),
					G = math.round(v.G * 255),
					B = math.round(v.B * 255)
				}
			end
		end
	end

	result.LayeredAccessories = accessories
	local accessoryRefinements = {}

	for _, v in pairs(object:GetAccessories(true)) do
		if not (v.Position and v.Position ~= createVector(0, 0, 0) or v.Rotation and v.Rotation ~= createVector(0, 0, 0) or v.Scale and v.Scale ~= createVector(1, 1, 1)) then
			continue
		end

		accessoryRefinements[tostring(v.AssetId)] = {}

		if v.Position ~= createVector(0, 0, 0) then
			accessoryRefinements[tostring(v.AssetId)].Position = {
				Vector3 = true,
				X = v.Position.X,
				Y = v.Position.Y,
				Z = v.Position.Z
			}
		end

		if v.Rotation ~= createVector(0, 0, 0) then
			accessoryRefinements[tostring(v.AssetId)].Rotation = {
				Vector3 = true,
				X = v.Rotation.X,
				Y = v.Rotation.Y,
				Z = v.Rotation.Z
			}
		end

		if v.Scale ~= createVector(1, 1, 1) then
			accessoryRefinements[tostring(v.AssetId)].Scale = {
				Vector3 = true,
				X = v.Scale.X,
				Y = v.Scale.Y,
				Z = v.Scale.Z
			}
		end
	end

	result.AccessoryRefinements = accessoryRefinements
	local makeupItems = {}

	for _, v in pairs(object:QueryDescendants("MakeupDescription")) do
		table.insert(makeupItems, {
			AssetId = v.AssetId,
			MakeupType = v.MakeupType.Name,
			Order = v.Order
		})
	end

	result.MakeupItems = makeupItems

	for _, v in pairs(object:QueryDescendants("BodyPartDescription")) do
		if v.BodyPart ~= Enum.BodyPart.Head then
			continue
		end

		if typeof(v.HeadShape) ~= "string" or v.HeadShape == "" then
			break
		end

		result.HeadShape = v.HeadShape
		return result
	end

	return result
end

function CatalogModule.FromDictionary(_, p)
	local humanoidDescription = Instance.new("HumanoidDescription")

	for k, v in pairs(p) do
		if k == "LayeredAccessories" or k == "LayeredClothing" then
			local clones = {}

			for _, v2 in pairs(v) do
				local clone = table.clone(v2)

				if typeof(clone.AccessoryType) == "string" and not string.match(clone.AccessoryType, "^Enum%.") then
					clone.AccessoryType = clone.AccessoryType
						and Enum.AccessoryType[clone.AccessoryType or "Unknown"]
						or Enum.AccessoryType.Unknown
				end

				for k2, v3 in pairs(clone) do
					if typeof(v3) == "table" and v3.Vector3 then
						clone[k2] = Vector3.new(v3.X, v3.Y, v3.Z)
					elseif typeof(v3) == "table" and v3.Color3 then
						clone[k2] = Color3.fromRGB(v3.R, v3.G, v3.B)
					elseif typeof(v3) == "string" and string.match(v3, "^Enum%.") then
						local v4 = string.split(v3, ".")

						if #v4 == 3 and v4[1] == "Enum" then
							local success, result = pcall(function()
								return Enum[v4[2]][v4[3]]
							end)

							if success and result then
								clone[k2] = result
							else
								clone[k2] = nil
								warn("CatalogModule:FromDictionary invalid enum. key:", k2, "value:", v3)
							end
						end
					end
				end

				table.insert(clones, clone)
			end

			humanoidDescription:SetAccessories(clones, false)
		elseif k == "AllAccessories" then
			local v2 = {}

			for _, v3 in pairs(v) do
				for k2, v4 in pairs(v3) do
					if typeof(v4) == "table" and v4.Vector3 then
						v3[k2] = Vector3.new(v4.X, v4.Y, v4.Z)
					elseif typeof(v4) == "table" and v4.Color3 then
						v3[k2] = Color3.fromRGB(v4.R, v4.G, v4.B)
					elseif typeof(v4) == "string" and string.match(v4, "^Enum%.") then
						local v5 = string.split(v4, ".")

						if #v5 == 3 and v5[1] == "Enum" then
							local success, result = pcall(function()
								return Enum[v5[2]][v5[3]]
							end)

							if success and result then
								v3[k2] = result
							else
								v3[k2] = nil
								warn("CatalogModule:FromDictionary invalid enum. key:", k2, "value:", v4)
							end
						end
					end
				end

				table.insert(v2, v3)
			end

			humanoidDescription:SetAccessories(v2, true)
		elseif k ~= "AccessoryRefinements" and k ~= "HeadShape" then
			if k == "MakeupItems" then
				for _, v2 in pairs(v) do
					local makeupDescription = Instance.new("MakeupDescription")
					makeupDescription.AssetId = v2.AssetId
					makeupDescription.MakeupType = Enum.MakeupType[v2.MakeupType]
					makeupDescription.Order = v2.Order
					makeupDescription.Parent = humanoidDescription
				end
			elseif type(v) == "table" and v.r and v.g and v.b then
				humanoidDescription[k] = Color3.fromRGB(v.r, v.g, v.b)
			elseif CatalogModule:DoesHumanDescPropertyExist(k) then
				humanoidDescription[k] = v
			else
				warn(
					"Unable to handle property name:",
					k,
					"value:",
					v,
					"in HumanoidDescriptionService:FromDictionary!! HumanDescDictionary:",
					p
				)
			end
		end
	end

	local accessoryRefinements = p.AccessoryRefinements or {}

	for _, accessoryDescription in pairs(humanoidDescription:GetChildren()) do
		if not (accessoryDescription:IsA("AccessoryDescription") and accessoryRefinements[tostring(accessoryDescription.AssetId)]) then
			continue
		end

		for k, v in pairs(accessoryRefinements[tostring(accessoryDescription.AssetId)]) do
			if typeof(v) == "table" and v.Vector3 then
				accessoryDescription[k] = Vector3.new(v.X, v.Y, v.Z)
			end
		end
	end

	if typeof(p.HeadShape) ~= "string" or p.HeadShape == "" then
		return humanoidDescription
	end

	local v = nil

	for _, v2 in pairs(humanoidDescription:QueryDescendants("BodyPartDescription")) do
		if v2.BodyPart ~= Enum.BodyPart.Head then
			continue
		end

		v = v2
		break
	end

	if not v then
		v = Instance.new("BodyPartDescription")
		v.BodyPart = Enum.BodyPart.Head
		v.AssetId = humanoidDescription.Head
		v.Color = humanoidDescription.HeadColor
		v.Parent = humanoidDescription
	end

	v.HeadShape = string.sub(p.HeadShape, 1, 100)
	return humanoidDescription
end

function CatalogModule.DoesHumanDescHave(_, object, p: number)
	for _, v in pairs(object:GetAccessories(false)) do
		if v.AssetId == tonumber(p) then
			return "LayeredClothing"
		end
	end

	for _, v in pairs(object:QueryDescendants("MakeupDescription")) do
		if v.AssetId == p then
			return "Makeup"
		end
	end

	for _, v in pairs(CatalogModule:GetHumanDescProperties(false)) do
		for _, v2 in pairs(v) do
			if type(object[v2]) == "number" and object[v2] == tonumber(p) then
				return v2
			end

			for _, v3 in pairs(string.split(object[v2], ",")) do
				if v3 == tostring(p) then
					return v2
				end
			end
		end
	end
end

function CatalogModule.IsPlayerWearingBundle(_, player, p)
	local humanoid = player.Character and player.Character:FindFirstChild("Humanoid")
		or player.Character:WaitForChild("Humanoid")

	for k, v in pairs(humanoid:GetAttributes()) do
		if tonumber(v) == tonumber(p) and string.match(k, "Bundle$") then
			return true
		end
	end

	return false
end

function CatalogModule.DoesPlayerHaveGear(_, player, childName: number)
	return player.Backpack:FindFirstChild(childName)
		or player.Character:FindFirstChildOfClass("Tool")
		and player.Character:FindFirstChildOfClass("Tool").Name == tostring(childName)
		and player.Character:FindFirstChildOfClass("Tool")
		or nil
end

function CatalogModule:DoesHumanDescPropertyExist(p)
	local humanoidDescription = Instance.new("HumanoidDescription")
	local success, _ = pcall(function()
		return humanoidDescription[p]
	end)
	humanoidDescription:Destroy()
	return success
end

function CatalogModule.GetHumanDescFromBundleDetails(_, data)
	for _, v in pairs(data.Items or data.BundledItems or {}) do
		if v.Type == "UserOutfit" then
			return game.Players:GetHumanoidDescriptionFromOutfitId(v.Id)
		end
	end

	if CatalogModule:GetBundleType(data.BundleType) ~= Enum.BundleType.Shoes then
		return Instance.new("HumanoidDescription")
	end

	local humanoidDescription = Instance.new("HumanoidDescription")
	local v = {}

	for k, item in pairs(data.Items) do
		table.insert(v, {
			AssetId = item.Id,
			AccessoryType = k == 1 and Enum.AccessoryType.LeftShoe or Enum.AccessoryType.RightShoe or Enum.AccessoryType.Unknown,
			Puffiness = 0.5,
			Order = k
		})
	end

	humanoidDescription:SetAccessories(v, false)
	return humanoidDescription
end

function CatalogModule.GetAssetTypeDisplayName(_, p)
	local assetType = CatalogModule:GetAssetType(p)
	local success, result = pcall(function()
		return AvatarEditorService:GetAvatarRules()
	end)

	if assetType and success then
		for _, v in pairs(result.WearableAssetTypes or {}) do
			if v.Id == assetType.Value then
				return v.Name
			end
		end
	end

	return "Unknown Type"
end

function CatalogModule:GetPropertyNameForAssetType(p)
	local assetType = CatalogModule:GetAssetType(p)

	if assetType then
		local name = assetType.Name
		local v

		if assetType == Enum.AssetType.TShirt then
			v = "GraphicTShirt"
		elseif assetType == Enum.AssetType.Hat then
			v = "HatAccessory"
		elseif assetType == Enum.AssetType.ShoulderAccessory then
			v = "ShouldersAccessory"
		elseif assetType == Enum.AssetType.DynamicHead then
			v = "Head"
		else
			v = name
		end

		if CatalogModule:DoesHumanDescPropertyExist(v) then
			return v
		end
	end
end

function CatalogModule:IsAssetTypeLayered(p)
	local assetType = CatalogModule:GetAssetType(p)

	if not assetType then
		return false
	end

	return assetType.Value >= 64 and assetType.Value <= 72 or assetType.Value >= 76 and assetType.Value <= 77
end

function CatalogModule:IsAssetTypeMakeup(p)
	local assetType = CatalogModule:GetAssetType(p)

	if assetType then
		return string.match(assetType.Name, "Makeup") ~= nil
	end
end

return CatalogModule