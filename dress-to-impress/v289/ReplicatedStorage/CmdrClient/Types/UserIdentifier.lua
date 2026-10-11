local Players = game:GetService("Players")
local v = {}

local function getUserId(childName: string)
	local v2 = tonumber(childName)

	if v2 and v2 > 0 and v2 % 1 == 0 then
		return v2
	end

	local lower = childName:lower()

	if v[lower] then
		return v[lower]
	end

	local player = Players:FindFirstChild(childName)

	if player and player:IsA("Player") then
		v[lower] = player.UserId
		return player.UserId
	end

	local success, userIdFromNameAsync = pcall(Players.GetUserIdFromNameAsync, Players, childName)

	if not success then
		return nil
	end

	v[lower] = userIdFromNameAsync
	return userIdFromNameAsync
end

return function(registry)
	local v2 = {
		DisplayName = "Username or User ID",
		Transform = function(p: string)
			return p, registry.Cmdr.Util.MakeFuzzyFinder(Players:GetPlayers())(p)
		end,
		ValidateOnce = function(p: string)
			return getUserId(p) ~= nil, "No player with that username or user ID could be found."
		end,
		Autocomplete = function(_: string, p)
			return registry.Cmdr.Util.GetNames(p)
		end,
		Parse = function(p: string)
			return (getUserId(p))
		end,
		Default = function(p)
			return p.Name
		end,
		ArgumentOperatorAliases = { me = ".", all = "*", others = "**", random = "?" }
	}
	registry:RegisterType("userIdentifier", v2)
	registry:RegisterType("userIdentifiers", registry.Cmdr.Util.MakeListableType(v2))
end