local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local Toggle = script.Parent.Frame.Toggle
local remoteEvent = GetRemoteEvent("SyncPose")
local remoteEvent2 = GetRemoteEvent("DuoHandler")
local visible = false
local visible2 = false

local function update() -- 3 equivalent calls inferred from this helper
	ReplicatedStorage:GetAttribute("RoundState")
	script.Parent.Visible = visible
	Toggle.Checkmark.Visible = visible2
	remoteEvent:FireServer(visible2)
end

update() -- inferred equivalent call
remoteEvent2.OnClientEvent:Connect(function(_, flag: boolean)
	visible = flag
	update() -- inferred equivalent call
end)
ReplicatedStorage:GetAttributeChangedSignal("RoundState"):Connect(update)
Toggle.Activated:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	visible2 = not visible2
	update() -- inferred equivalent call
end)