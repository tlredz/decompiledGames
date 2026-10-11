local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local AdminEventConfig = require(Shared.AdminEventConfig)
local Feed = require(script.Feed)
local Display = require(script.Display)
local AutoSignup = require(script.AutoSignup)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		AutoSignup.start()
		local localPlayer = Players.LocalPlayer
		local v = Display.new(localPlayer:WaitForChild("PlayerGui"))

		local function update()
			local serverTimeNow = workspace:GetServerTimeNow()
			local nextNode = Feed.next(serverTimeNow)
			local attribute = Shared:GetAttribute(AdminEventConfig.PlacementAttribute)
			local v2

			if typeof(attribute) == "CFrame" then
				v2 = nextNode
			end

			v:set(v2, attribute, serverTimeNow)
			return nextNode, serverTimeNow
		end

		local connection = Shared:GetAttributeChangedSignal(AdminEventConfig.PlacementAttribute):Connect(update)
		task.spawn(function()
			while localPlayer.Parent do
				Feed.refresh()

				if not localPlayer.Parent then
					break
				end

				local serverTimeNow = workspace:GetServerTimeNow()
				local nextNode = Feed.next(serverTimeNow)
				local attribute = Shared:GetAttribute(AdminEventConfig.PlacementAttribute)

				if typeof(attribute) ~= "CFrame" then
					nextNode = nil
				end

				v:set(nextNode, attribute, serverTimeNow)
				task.wait(AdminEventConfig.RefreshSeconds)
			end
		end)

		while localPlayer.Parent do
			local serverTimeNow = workspace:GetServerTimeNow()
			local nextNode = Feed.next(serverTimeNow)
			local attribute = Shared:GetAttribute(AdminEventConfig.PlacementAttribute)
			local v2

			if typeof(attribute) == "CFrame" then
				v2 = nextNode
			end

			v:set(v2, attribute, serverTimeNow)
			local v3

			if nextNode then
				local v4

				if nextNode.HasStarted or not (serverTimeNow < nextNode.StartsAt) then
					v4 = nextNode.EndsAt
				else
					v4 = nextNode.StartsAt
				end

				v3 = math.clamp(v4 - serverTimeNow, 0, 1)
			else
				v3 = 1
			end

			task.wait(v3)
		end

		connection:Disconnect()
		v:destroy()
	end
}