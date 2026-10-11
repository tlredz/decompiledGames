local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Packages = ReplicatedStorage.Packages
local Utilities = ReplicatedStorage.Utilities
local Controllers = ReplicatedStorage.Client.Controllers
local ClientComm = require(ReplicatedStorage.Client.Modules.ClientComm)
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local InterfaceController = require(Controllers.InterfaceController)
local Registry = require(ReplicatedStorage.Content.LiveEvent.Registry)
require(ReplicatedStorage.Content.LiveEvent)
local Fusion = require(Packages.Fusion)
local liveEvent = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HUD"):WaitForChild("LiveEvent")
local countdownText = liveEvent:WaitForChild("CountdownText")
local LiveEventController = {
	Name = "LiveEventController",
	AwaitingEventProperty = ClientComm:GetProperty("AwaitingLiveEvent"),
	StartLiveEvent = GetRemoteEvent("StartLiveEvent"),
	InitializeLiveEventClient = GetRemoteEvent("InitializeLiveEvent")
}

function LiveEventController.Init(_)
	LiveEventController:BindStatusText()
	LiveEventController.AwaitingEventProperty:Observe(function(p)
		LiveEventController:AwaitLiveEvent(p)
	end)
	LiveEventController.StartLiveEvent.OnClientEvent:Connect(function(p: string)
		local v = Registry:Get(p)

		if v then
			LiveEventController:DoLiveEvent(v)
		else
			error(`Failed to find live event of name '{p}.'`)
		end
	end)
	LiveEventController.InitializeLiveEventClient.OnClientEvent:Connect(function(p)
		if Registry:Get(p.EventName) then
			LiveEventController:InitializeLiveEvent(p)
		else
			error(`Failed to find live event of name '{p.EventName}.'`)
		end
	end)
end

function LiveEventController:InitializeLiveEvent(p)
	local v = Registry:Get(p.EventName)

	if v then
		print(`Initializing {v.Name} on the client.`)
		v:InitializeClient(p)
	end
end

function LiveEventController:BindStatusText()
	LiveEventController.StartingTimestamp = Fusion.Value(nil)
	Fusion.Hydrate(liveEvent)({
		Visible = Fusion.Computed(function()
			return LiveEventController.StartingTimestamp:get() ~= nil
		end)
	})
	Fusion.Hydrate(countdownText)({
		Text = Fusion.Computed(function()
			if LiveEventController.StartingTimestamp:get() == nil then
				return ""
			end

			local v = LiveEventController.StartingTimestamp:get() - InterfaceController.CurrentTimestamp:get()

			if v < 0 then
				return "Event in progress"
			end

			return string.format("%02d:%02d:%02d", math.floor(v / 3600), math.floor(v / 60) % 60, v % 60)
		end),
		Visible = Fusion.Computed(function()
			return LiveEventController.StartingTimestamp:get() ~= nil
		end)
	})
end

function LiveEventController:AwaitLiveEvent(p)
	if p then
		LiveEventController.StartingTimestamp:set(p.startingTimestampUnix)
	else
		LiveEventController.StartingTimestamp:set(nil)
	end
end

function LiveEventController:DoLiveEvent(object)
	object:ExecuteClient()
end

return LiveEventController