local parent = script.Parent
local Players = game:GetService("Players")
local parent2 = parent.Parent
local Shared = parent2.Parent.Shared
require(Shared.RunContext)
local useMutex = require(parent.useMutex)
local useAttribute = require(parent.useAttribute)
local usePlaylists = require(parent.usePlaylists)
local Enums = require(parent2.Enums)
local UserStatus = Enums.UserStatus

local function useStatus()
	local localPlayer = Players.LocalPlayer
	local v = usePlaylists()
	local v2 = useAttribute(localPlayer, "RELICSxyz_Trial", function(p)
		return p and true or false
	end)
	local v3 = useAttribute(localPlayer, "RELICSxyz_MockFreemium", function(p)
		return p and true or false
	end)
	local v4 = useAttribute(localPlayer, "RELICSxyz_OwnsBoombox", function(p)
		return p and true or false
	end)
	local v5 = useMutex(localPlayer, "RELICSxyz_TemporaryBoombox")
	local flag = false

	for _, v6 in v do
		if not (v6.IsActive and v6.IsFree) then
			continue
		end

		flag = true
		break
	end

	if v3 then
		return UserStatus.Freemium
	end

	if v4 or v5 then
		return UserStatus.BoomboxPurchased
	end

	if v2 then
		return UserStatus.TrialMode
	end

	if flag then
		return UserStatus.Freemium
	end

	return UserStatus.None
end

return useStatus