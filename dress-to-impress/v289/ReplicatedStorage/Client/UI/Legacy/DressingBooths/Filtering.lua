local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Player = require(ReplicatedStorage.Utilities.Player)
require(ReplicatedStorage.Utilities.Sound)
local Item = require(ReplicatedStorage.Content.Item.Item)
local dressingBooths = Player.GetPlayerGui():WaitForChild("DressingBooths")
local Filtering = {
	Current_Search = "",
	CurrentFlag = nil,
	CurrentType = "All",
	Tabs = {
		Items = { dressingBooths.Frame.Tabs.Items, dressingBooths.Frame.SearchBar },
		WalkPacks = { dressingBooths.Frame.Tabs.WalkPacks },
		Outfits = { dressingBooths.Frame.Tabs.Outfits },
		OutfitView = { dressingBooths.Frame.Tabs.OutfitView },
		OutfitSave = { dressingBooths.Frame.Tabs.OutfitSave }
	}
}

local function UpdateTitle(p)
	dressingBooths.Frame.Title.Text = p == "WalkPacks" and "Walk Packs"
		or (p == "Outfits" or p == "OutfitView" or p == "OutfitSave") and "Outfits"
		or Filtering.Flags[Filtering.CurrentFlag] and Filtering.Flags[Filtering.CurrentFlag].DisplayName
		or Filtering.CurrentFlag == "Rewards" and "Achievements Collection"
		or Filtering.CurrentFlag and Filtering.CurrentFlag .. " Collection"
		or "All Items"
end

function Filtering.SwitchTab(p)
	for _, list in pairs(Filtering.Tabs) do
		for _, v in ipairs(list) do
			v.Visible = list == Filtering.Tabs[p]
		end
	end

	UpdateTitle(p)
end

local v = {
	Accessories = { Item.ClothingTypes.OtherAccessories },
	Pants = { Item.ClothingTypes.Pants },
	Bags = { Item.ClothingTypes.Bags },
	Dresses = { Item.ClothingTypes.Dresses, Item.ClothingTypes.Skirts },
	Hats = { Item.ClothingTypes.HatsHeadAccessories },
	Shoes = { Item.ClothingTypes.Shoes },
	Tops = { Item.ClothingTypes.Tops }
}

local function MatchesType(clothingCell)
	if Filtering.CurrentType == nil or Filtering.CurrentType == "All" then
		return true
	end

	local v2 = v[Filtering.CurrentType]
	local clothingType = clothingCell.Metadata and clothingCell.Metadata.ClothingType

	if not clothingType then
		return false
	end

	for _, v3 in ipairs(clothingType) do
		for _, v4 in ipairs(v2) do
			if v3 == v4 then
				return true
			end
		end
	end

	return false
end

Filtering.Flags = {
	Brat = {
		Icon = "rbxassetid://70589713812482",
		Flags = { "Brat" },
		DisplayName = "DTI x Brat Collection",
		Index = 1
	},
	Winter = {
		Icon = "rbxassetid://140696346741319",
		DisplayName = "Winter Collection",
		Flags = { "Christmas2024", "Winter25" },
		Index = 2
	},
	Valentines = {
		Icon = "rbxassetid://127776445797980",
		DisplayName = "Valentine's Collection",
		Flags = { "Val2025", "Valentines26" },
		Index = 3
	},
	Petal = {
		Icon = "rbxassetid://93066017514112",
		DisplayName = "Petal Collection",
		Flags = { "PetalUpdate", "Spring26" },
		Index = 4
	},
	Culture = {
		Icon = "rbxassetid://73150193629286",
		DisplayName = "Cultural Collection",
		Flags = { "WorldCultureUpdate" },
		Index = 5
	},
	Summer25 = {
		Icon = "rbxassetid://87968506379622",
		DisplayName = "Summer Collection",
		Flags = { "Summer25" },
		Index = 6
	},
	Gaga = {
		Icon = "rbxassetid://92274279863223",
		DisplayName = "DTI x Lady Gaga Collection",
		Flags = { "LadyGaga" },
		Index = 7
	},
	Halloween = {
		Icon = "rbxassetid://100897106691685",
		DisplayName = "Halloween Collection",
		Flags = { "Halloween25" },
		Index = 8
	},
	Wicked = {
		Icon = "rbxassetid://99476716770127",
		DisplayName = "DTI x Wicked Collection",
		Flags = { "Wicked" },
		Index = 9
	},
	KATSEYE = {
		Icon = "rbxassetid://91413500961017",
		DisplayName = "DTI x KATSEYE Collection",
		Flags = { "Katseye" },
		Index = 10
	}
}

local function MatchesFlag(clothingCell)
	if Filtering.CurrentFlag == nil then
		return true
	end

	if clothingCell.Metadata then
		if clothingCell.Metadata.Chest then
			return clothingCell.Metadata and clothingCell.Metadata.Chest == Filtering.CurrentFlag
		end

		if clothingCell.Metadata.Flag then
			local flag = type(clothingCell.Metadata.Flag) == "table" and clothingCell.Metadata.Flag
				or { clothingCell.Metadata.Flag }

			if not Filtering.Flags[Filtering.CurrentFlag] then
				return false
			end

			for _, v2 in ipairs(flag) do
				if table.find(Filtering.Flags[Filtering.CurrentFlag].Flags, v2) then
					return true
				end
			end

			return false
		end
	end

	if Item.Category[Filtering.CurrentFlag] then
		return clothingCell.Category and clothingCell.Category == Filtering.CurrentFlag
	end
end

local function norm(value) -- 4 equivalent calls inferred from this helper
	return (value:lower():gsub("[%p%s]", ""))
end

local function MatchesSearch(data, current_Search)
	local v2 = norm(current_Search) -- inferred equivalent call

	if not data.Aliases then
		return norm(data.Name):find(v2, 1, true) ~= nil -- inferred equivalent call
	end

	local aliases = data.Aliases
	table.insert(aliases, data.Name)

	if data.Metadata and data.Metadata.Chest then
		table.insert(aliases, data.Metadata.Chest)
	end

	for _, alias in ipairs(aliases) do
		if norm(alias):find(v2, 1, true) then -- inferred equivalent call
			return true
		end
	end

	return norm(data.Name):find(v2, 1, true) ~= nil -- inferred equivalent call
end

local function MatchesSearchFilter(clothingCell) -- 1 equivalent call inferred from this helper
	if Filtering.Current_Search:match("^%s*$") then
		return true
	end

	return (MatchesSearch(clothingCell, Filtering.Current_Search))
end

function Filtering.ApplyFilters()
	for _, frame in ipairs(dressingBooths.Frame.Tabs.Items:GetChildren()) do
		if not frame:IsA("Frame") then
			continue
		end

		local clothingCell = Filtering.ClothingCells[frame]

		if clothingCell then
			frame.Visible = MatchesType(clothingCell)
				and MatchesFlag(clothingCell)
				and MatchesSearchFilter(clothingCell) -- inferred equivalent call
		end
	end

	UpdateTitle()
end

function Filtering.ByType(currentType)
	Filtering.CurrentType = currentType
	Filtering.ApplyFilters()
end

function Filtering.Search(current_Search)
	Filtering.Current_Search = current_Search
	Filtering.ApplyFilters()
end

return Filtering