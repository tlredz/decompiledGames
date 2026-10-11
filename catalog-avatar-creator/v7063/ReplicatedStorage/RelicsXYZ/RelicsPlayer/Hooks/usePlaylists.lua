local Shared = script:FindFirstAncestor("RelicsXYZ").Shared
local MusicData = require(Shared.MusicData)
local Ownership = require(Shared.Ownership)
local UserId = require(Shared.UserId)
local React = require(Shared.React)
local parent = script.Parent
local useSignal = require(parent.useSignal)
local useBulkOwnership = require(parent.useBulkOwnership)

local function usePlaylists(p)
	local includeInactiveUnowned = p and p.IncludeInactiveUnowned
	local state, setState = React.useState(function()
		return MusicData.GetPlaylists(p and p.PublicPlaylists)
	end)
	local state2, setState2 = React.useState({})
	useSignal(MusicData.PlaylistAdded, function(_)
		setState((MusicData.GetPlaylists(p and p.PublicPlaylists)))
	end, {})
	useSignal(MusicData.PlaylistRemoved, function(_)
		setState((MusicData.GetPlaylists(p and p.PublicPlaylists)))
	end, {})
	local ref = React.useRef({})
	React.useEffect(function()
		return function()
			for _, connection in pairs(ref.current) do
				connection:Disconnect()
			end

			table.clear(ref.current)
		end
	end, {})
	React.useEffect(function()
		local v = UserId.Get()
		local v2 = {}

		for _, v3 in ipairs(state) do
			v2[v3.Id] = true
		end

		local v3 = {}

		for _, v4 in ipairs(state) do
			if ref.current[v4.Id] then
				continue
			end

			local ownershipChangedSignal = MusicData.GetOwnershipChangedSignal(v4, v)
			v3[v4.Id] = MusicData.UserHasUnlocked(v4, v)
			local v5 = v4
			ref.current[v4.Id] = ownershipChangedSignal:Connect(function(p2)
				setState2(function(p3)
					local clone = table.clone(p3)
					clone[v5.Id] = p2
					return clone
				end)
			end)
		end

		for k, connection in pairs(ref.current) do
			if v2[k] then
				continue
			end

			connection:Disconnect()
			ref.current[k] = nil
		end

		setState2(function(items)
			local v4 = false

			for k, v5 in pairs(v3) do
				if items[k] == v5 then
					continue
				end

				v4 = true
				break
			end

			if not v4 then
				for k in pairs(items) do
					if v2[k] then
						continue
					end

					v4 = true
					break
				end
			end

			if not v4 then
				return items
			end

			local clone = table.clone(items)

			for k, v5 in pairs(v3) do
				clone[k] = v5
			end

			for k in pairs(clone) do
				if not v2[k] then
					clone[k] = nil
				end
			end

			return clone
		end)
	end, { state })
	local v = useBulkOwnership(function()
		return Ownership.BulkGet(state, function(p2)
			return `PLAYLIST:{p2.Id}`
		end)
	end, { state })
	return (React.useMemo(function()
		if includeInactiveUnowned then
			return state
		end

		local result = {}

		for _, v2 in ipairs(state) do
			local v3 = v[`PLAYLIST:{v2.Id}`]
			local v4 = state2[v2.Id]

			if v2.IsActive or v3 or v4 then
				table.insert(result, v2)
			end
		end

		return result
	end, { state, v, state2, includeInactiveUnowned }))
end

return usePlaylists