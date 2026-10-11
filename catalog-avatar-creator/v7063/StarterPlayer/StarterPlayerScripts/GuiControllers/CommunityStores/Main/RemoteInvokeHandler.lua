local CommunityStoresRemoteFunction = game.ReplicatedStorage.Events:WaitForChild("CommunityStoresRemoteFunction")
local holder = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores"):WaitForChild("Holder")
local frames = holder:WaitForChild("Main"):WaitForChild("Frames")
local viewStore = frames:WaitForChild("ViewStore")
local storeAnalytics = frames:WaitForChild("StoreAnalytics")
local sponsorStore = frames:WaitForChild("SponsorStore")
local ViewStoreHandler = require(script.Parent.ViewStoreHandler)
local DeeplinkHandler = require(script.Parent.DeeplinkHandler)

CommunityStoresRemoteFunction.OnClientInvoke = function(p)
	if p.Action == "GetCurrentlyOpenStoreInfo" then
		warn("Client Invoked to GetCurrentlyOpenStoreInfo from Remote")

		if holder.Visible and (viewStore.Visible or storeAnalytics.Visible or sponsorStore.Visible) then
			return ViewStoreHandler.CURRENT_STORE_INFO
		end
	elseif p.Action == "DeeplinkToStore" then
		warn("Client Invoked to DeeplinkToStore", p.UserId)
		return DeeplinkHandler:DeeplinkToStore(p.UserId)
	end
end

function game.ReplicatedStorage.Events.ClientGetCurrentlyOpenStoreInfo.OnInvoke()
	if holder.Visible and (viewStore.Visible or storeAnalytics.Visible or sponsorStore.Visible) then
		return ViewStoreHandler.CURRENT_STORE_INFO
	end
end

return {}