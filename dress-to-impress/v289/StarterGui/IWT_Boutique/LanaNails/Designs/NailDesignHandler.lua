local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Nails = require(ReplicatedStorage:WaitForChild("Content"):WaitForChild("Nails"))
local Sound = require(ReplicatedStorage.Utilities.Sound)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local LocalPlayer = Players.LocalPlayer
local Template = script:WaitForChild("Template")
local ScrollingFrame = script.Parent:WaitForChild("ScrollingFrame")
local lanaNails = workspace:WaitForChild("IWT"):WaitForChild("Stations"):WaitForChild("LanaNails")
local NailChanged = ReplicatedStorage.Assets.UI.Legacy.NailChanged
local remoteEvent = GetRemoteEvent("ChangeNailStyle")

local function getStation()
	for _, child in lanaNails:GetChildren() do
		if Players:GetPlayerByUserId(child:GetAttribute("Interactee") or 0) == LocalPlayer then
			return child
		end
	end
end

for k, nail in Nails do
	local clone = Template:Clone()
	clone.LayoutOrder = k
	clone.Icon.Image = nail.RenderImage
	clone.Name = nail.NailType
	local v = nail
	clone.Button.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		NailChanged:Fire()
		remoteEvent:FireServer(v.NailType)
		local station = getStation()

		if station then
			station.FX:FindFirstChild("Effect", true):Emit(10)
		end
	end)
	clone.Parent = ScrollingFrame
end