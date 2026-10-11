local parent = script.Parent.Parent
local Shared = parent.Parent.Shared
local hooks = parent.Hooks
local useUgcSkins = require(hooks.useUgcSkins)
local useGamePasses = require(hooks.useGamePasses)
local usePlayerData = require(hooks.usePlayerData)
local useBulkOwnership = require(hooks.useBulkOwnership)
require(parent.State)
local React = require(Shared.React)
local Ownership = require(Shared.Ownership)
local GamePasses = require(Shared.GamePasses)
local components = parent.Components
local ItemInventory = require(components.ItemInventory)
local BoomboxPreview = require(components.BoomboxPreview)

local function GridSkins(p)
	local v = useUgcSkins()
	local v2 = useGamePasses()
	local v3 = usePlayerData("Unlocks/Skins")
	local v4 = React.useMemo(function()
		local result = {}

		for k, v4 in v do
			local limitedInfo = v4.LimitedInfo

			if limitedInfo then
				result[k] = v2[limitedInfo]
			end
		end

		return result
	end, { v2 })
	local v5 = React.useMemo(function()
		return Ownership.BulkGet(v4)
	end, { v4 })
	local v6 = useBulkOwnership(v5, { v })
	local items = React.useMemo(function()
		local result = {}
		local skins

		if v3.Unlocks and v3.Unlocks.Skins then
			skins = v3.Unlocks.Skins
		end

		for k, v7 in pairs(v) do
			if p.RequireOwnership then
				local v8 = k == "Default" or (v6[k] or false)

				if (v8 or not skins or skins[k] ~= true) and not v8 then
					continue
				end
			end

			local limitedInfo = v7.LimitedInfo
			local gamePass = limitedInfo and GamePasses.FindGamePass(limitedInfo)
			result[k] = {
				Target = { RenderContext = "ItemTile", Type = "SKIN", Id = k },
				Order = v7.ItemId,
				GamePass = gamePass,
				OverrideRender = {
					Widget = BoomboxPreview,
					Props = { Skin = k, ViewportScale = 0.75 }
				},
				OverrideGlowImage = p.RequireOwnership and "rbxassetid://91766934143856" or nil
			}
		end

		return result
	end, { v, v5, v6, v3, p.RequireOwnership })
	return React.createElement(ItemInventory, {
		[React.Tag] = p[React.Tag],
		Items = items,
		RequireOwnership = p.RequireOwnership
	})
end

return GridSkins