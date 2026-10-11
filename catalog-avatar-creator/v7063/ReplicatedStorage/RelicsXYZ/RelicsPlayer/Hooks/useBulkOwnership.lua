local Shared = script:FindFirstAncestor("RelicsXYZ").Shared
local parent = script.Parent
local useGamePasses = require(parent.useGamePasses)
local usePlayerData = require(parent.usePlayerData)
local React = require(Shared.React)
local Trove = require(Shared.Trove)
local Ownership = require(Shared.Ownership)
require(Shared.GamePasses)
local Marketplace = require(Shared.Marketplace)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function useBulkOwnership(callback, p)
	local v = React.useMemo(function()
		if type(callback) == "function" then
			return callback()
		end

		return callback
	end, p)
	local v2 = usePlayerData()
	local unlocks = v2.Auras.Unlocks
	local receipts = v2.Receipts
	local v3 = useGamePasses({ AssetType = "AURA", IncludeExpired = true, IncludeInactive = true })
	local v4 = React.useMemo(function()
		local bulkGet = Ownership.BulkGet(v3, function(p2)
			return p2.Name:gsub(" [Aa][Uu][Rr][Aa]", "")
		end)
		local result = {}

		for _, v4 in bulkGet do
			result[Ownership.KeyOf(v4.Id, v4.InfoType)] = v4.Key
		end

		return result
	end, { v3 })
	local v5 = React.useMemo(function()
		local result = {}

		for _, v5 in ipairs(v) do
			if typeof(v5) ~= "table" then
				continue
			end

			local id = v5.Id
			local infoType = v5.InfoType

			if type(id) ~= "number" or id <= 0 or infoType == nil then
				continue
			end

			table.insert(result, v5)
		end

		return result
	end, { v })
	local state, setState = React.useState({})
	React.useEffect(function()
		if #v5 == 0 or not LocalPlayer then
			return
		end

		local v6 = true
		local v7 = Marketplace.BulkResolveOwnership(LocalPlayer, v5):andThen(function(p2)
			if not v6 then
				return
			end

			local v7 = {}

			for i, v8 in ipairs(v5) do
				local key = Ownership.KeyOf(v8.Id, v8.InfoType)
				local v9 = v4[key]

				if v9 and unlocks[v9] then
					v7[v8.Key or key] = true
				else
					local key2 = v8.Key or key

					if not v7[key2] then
						v7[key2] = p2[i] or false
					end
				end
			end

			setState(function(p3)
				local v8 = false

				for k, v9 in pairs(v7) do
					local v10 = p3[k] or v9 or false

					if p3[k] == v10 then
						continue
					end

					v8 = true
					break
				end

				if not v8 then
					return p3
				end

				local clone = table.clone(p3)

				for k, v9 in pairs(v7) do
					clone[k] = p3[k] or v9 or false
				end

				return clone
			end)
		end):catch(function(p2)
			warn("Bulk ownership resolve failed:", p2, v5)
		end)
		return function()
			v6 = false
			v7:cancel()
		end
	end, { v5, receipts, unlocks, v4 })
	React.useEffect(function()
		if not LocalPlayer then
			return function() end
		end

		local v6 = Trove.new()

		for _, v7 in ipairs(v5) do
			local id = v7.Id
			local infoType = v7.InfoType
			local v8 = v7
			v6:Connect(Marketplace.GetOwnershipChangedSignal(LocalPlayer, id, infoType), function()
				local key = v8.Key or Ownership.KeyOf(id, infoType)
				setState(function(p2)
					if p2[key] == true then
						return p2
					end

					local clone = table.clone(p2)
					clone[key] = true
					return clone
				end)
			end)
		end

		return function()
			v6:Clean()
		end
	end, { v5 })
	return (React.useMemo(function()
		local result = {}

		for _, v6 in ipairs(v5) do
			local key = v6.Key or Ownership.KeyOf(v6.Id, v6.InfoType)

			if not result[key] then
				result[key] = state[key]
			end
		end

		return result
	end, { v5, state }))
end

return useBulkOwnership