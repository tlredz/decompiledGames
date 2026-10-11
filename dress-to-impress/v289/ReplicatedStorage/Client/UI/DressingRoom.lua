local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Player = require(ReplicatedStorage.Utilities.Player)
local Item = require(ReplicatedStorage.Content.Item.Item)
local FilterTemplate = require(ReplicatedStorage.Client.UI.DressingRoom.FilterTemplate)
local Signal = require(ReplicatedStorage.Packages.Signal)
local changingRooms = Player.GetPlayerGui():WaitForChild("ChangingRooms")
local filters = changingRooms.Frame.Filters
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local ForPairs = Fusion.ForPairs
local v = {
	Accessories = { Item.ClothingTypes.OtherAccessories },
	Pants = { Item.ClothingTypes.Pants },
	Bags = { Item.ClothingTypes.Bags },
	Dresses = { Item.ClothingTypes.Dresses, Item.ClothingTypes.Skirts },
	Hats = { Item.ClothingTypes.HatsHeadAccessories },
	Shoes = { Item.ClothingTypes.Shoes },
	Tops = { Item.ClothingTypes.Tops }
}
local v2 = {
	Accessories = "rbxassetid://97734616132667",
	Bags = "rbxassetid://137994886454530",
	Dresses = "rbxassetid://109578246193466",
	Hats = "rbxassetid://75537033806380",
	Pants = "rbxassetid://117037252913791",
	Shoes = "rbxassetid://125960692508123",
	Tops = "rbxassetid://71582544345202"
}
local DressingRoom = { FiltersChanged = Signal.new() }

function DressingRoom.Init()
	local value = Fusion.Value({})
	Hydrate(filters)({
		[Children] = ForPairs(v, function(filterType: string, _)
			return filterType, FilterTemplate({
				filterType = filterType,
				filterIcon = v2[filterType],
				onSelected = function(flag: boolean)
					local v3 = value:get()

					if flag then
						v3[filterType] = true
					else
						v3[filterType] = nil
					end

					local v4 = {}

					for k, _ in v3 do
						for _, v5 in v[k] do
							table.insert(v4, v5)
						end
					end

					value:set(v3)
					DressingRoom.FiltersChanged:Fire(v4)
				end,
				isSelected = Fusion.Computed(function()
					return value:get()[filterType] ~= nil
				end)
			})
		end, Fusion.cleanup)
	})
	return changingRooms
end

return DressingRoom