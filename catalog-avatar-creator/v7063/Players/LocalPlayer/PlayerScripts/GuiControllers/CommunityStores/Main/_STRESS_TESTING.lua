if script:GetAttribute("StressTestEnabled") then
	local v = game.ReplicatedStorage.Events.CommunityStoresRemoteFunction:InvokeServer({
		Action = "GetStoreFromId",
		Id = "1679771355:61648063",
		TrafficSource = "StressTesting"
	})
	print("Store Success:", v.Success, "Result:", v.Result, "Message:", v.Message)
end

return {}