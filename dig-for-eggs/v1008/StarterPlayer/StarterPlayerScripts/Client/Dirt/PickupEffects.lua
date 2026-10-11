local Audio = require(script.Parent.Parent.Audio)
local ItemPopup = require(script.Parent.ItemPopup)
local PickupEffects = {}

function PickupEffects.collectEgg(value, p)
	Audio.play("EggPickup")
	Audio.rarity(p)
	ItemPopup.show(1, value or "Egg")
end

function PickupEffects.collectItem(p, p2, p3)
	Audio.play("OrePickup")
	Audio.rarity(p3)
	ItemPopup.show(1, p, p2)
end

return PickupEffects