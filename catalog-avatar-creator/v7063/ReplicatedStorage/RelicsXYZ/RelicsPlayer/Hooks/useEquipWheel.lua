local parent = script.Parent
local Shared = parent.Parent.Parent.Shared
require(Shared.EquipWheel)
local usePlayerData = require(parent.usePlayerData)

local function useEquipWheel()
	return usePlayerData("EquipWheel").EquipWheel or {}
end

return useEquipWheel