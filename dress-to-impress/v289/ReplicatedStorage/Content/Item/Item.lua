local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
require(Content.Types)
local t = require(Packages.t)
local Item = {
	Type = {
		Clothing = "Clothing",
		Hair = "Hair",
		WalkPack = "WalkPack",
		PosePack = "PosePack",
		MakeupPack = "MakeupPack",
		PatternPack = "PatternPack",
		RunwayPack = "RunwayEffectPack",
		Effect = "RunwayEffect"
	},
	Category = { Robux = "Robux", Codes = "Codes", Rewards = "Rewards", Currency = "Currency" },
	Descriptor = {
		Bangs = "Bangs",
		Feminine = "Feminine",
		Masculine = "Masculine",
		Neutral = "Neutral",
		Curly = "Curly",
		Straight = "Straight",
		Wavy = "Wavy",
		Updo = "Updo",
		Locs = "Locs",
		Braids = "Braids",
		Afro = "Afro"
	},
	ClothingTypes = {
		Pants = "Pants",
		Skirts = "Skirts",
		Tops = "Tops",
		HatsHeadAccessories = "Hats & Head Accessories",
		OtherAccessories = "Other Accessories",
		Dresses = "Dresses",
		Shoes = "Shoes",
		Bags = "Bags"
	}
}

function Item:new()
	local strictInterface = t.strictInterface({
		Name = t.string,
		Aliases = t.optional(t.array(t.string)),
		Type = t.optional(t.valueOf(Item.Type)),
		Deprecated = t.optional(t.boolean),
		Category = t.optional(t.valueOf(Item.Category)),
		Render = t.optional(t.array(t.string)),
		Metadata = t.optional(t.map(t.string, t.any))
	})
	self.Metadata = self.Metadata or {}
	local v, v2 = strictInterface(self)

	if not v then
		error(`{self.Name or self} was not created properly: {v2}`)
	end

	return self
end

return Item