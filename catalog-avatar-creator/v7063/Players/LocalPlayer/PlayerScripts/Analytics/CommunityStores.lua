local LocalPlayer = game.Players.LocalPlayer
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local Events = game.ReplicatedStorage:WaitForChild("Events")
local holder = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores"):WaitForChild("Holder")

local function GetOpenStoreInfo()
	if not holder.Visible then
		return nil
	end

	local success, result = pcall(function()
		return Events.ClientGetCurrentlyOpenStoreInfo:Invoke()
	end)
	return success and result or nil
end

Events:WaitForChild("ClientOnItemTriedOn").Event:Connect(function(_, p, p2)
	local v

	if holder.Visible then
		local success, result = pcall(function()
			return Events.ClientGetCurrentlyOpenStoreInfo:Invoke()
		end)
		v = success and result or nil
	end

	if not v then
		return
	end

	local v2 = "Unknown"
	local source

	if typeof(p2) == "EnumItem" then
		source = p2.Name
	else
		source = p == Enum.AvatarItemType.Bundle and "Bundle" or v2
	end

	Analytics.Log("CommunityStore", { Action = "ItemTriedOn", Source = source })
end)