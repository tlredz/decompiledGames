local parent = script.Parent.Parent
local Shared = parent.Parent.Shared
local Ownership = require(Shared.Ownership)
local GamePasses = require(Shared.GamePasses)
require(parent.State)
local React = require(Shared.React)
local components = parent.Components
local ItemInventory = require(components.ItemInventory)
local hooks = parent.Hooks
local useAuras = require(hooks.useAuras)
local useAuraData = require(hooks.useAuraData)
local useGamePasses = require(hooks.useGamePasses)
local useBulkOwnership = require(hooks.useBulkOwnership)

local function GridAuras(p)
	local v = useAuras()
	local v2 = useAuraData()
	local v3 = useGamePasses()
	local v4 = React.useMemo(function()
		local result = {}

		for k, v4 in pairs(v) do
			local limitedInfo = v4.LimitedInfo

			if limitedInfo then
				result[k] = v3[limitedInfo]
			end
		end

		return result
	end, { v3 })
	local v5 = useBulkOwnership(React.useMemo(function()
		return Ownership.BulkGet(v4)
	end, { v4 }), { v4 })
	local items = React.useMemo(function()
		local result = {}

		for k, v6 in pairs(v) do
			if not (v5[k] or not p.RequireOwnership) then
				continue
			end

			local limitedInfo = v6.LimitedInfo
			local gamePass = limitedInfo and GamePasses.FindGamePass(limitedInfo)
			local v7 = {
				Target = { RenderContext = "ItemTile", Type = "AURA", Id = k },
				Order = (1 - v6.Chance) * 1000000,
				GamePass = gamePass,
				OverrideGlowImage = p.RequireOwnership and "rbxassetid://110514908008860" or nil,
				OverrideBackgroundImage = not p.RequireOwnership and "rbxassetid://127812013490839" or nil,
				OverrideStrokeColor = 0
			}
			local overrideStrokeColor

			if not p.RequireOwnership then
				overrideStrokeColor = Color3.fromHex("#68C2B3")
			end

			v7.OverrideStrokeColor = overrideStrokeColor
			result[k] = v7
		end

		return result
	end, { v, v2, v5 })
	return React.createElement(ItemInventory, {
		[React.Tag] = p[React.Tag],
		Items = items,
		RequireOwnership = p.RequireOwnership
	})
end

return GridAuras