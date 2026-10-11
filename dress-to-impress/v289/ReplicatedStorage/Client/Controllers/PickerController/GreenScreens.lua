local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Sound = require(game.ReplicatedStorage.Utilities.Sound)
local Signal = require(ReplicatedStorage.Packages.Signal)
local currentGreenScreen = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Color Window"):WaitForChild("CurrentGreenScreen")
local GreenScreens = { GreenScreenEvent = Signal.new() }

local function GreenScreenify(instance) -- 2 equivalent calls inferred from this helper
	instance:WaitForChild("Plus").ClickDetector.MouseClick:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		currentGreenScreen.Value = instance
		GreenScreens.GreenScreenEvent:Fire(
			instance.Screen.Color,
			instance.Screen.Attachment.PointLight.Color,
			instance.Screen.Attachment.SurfaceLight.Color
		)
	end)
end

for _, v in CollectionService:GetTagged("GreenScreen") do
	local v2 = v
	task.spawn(function()
		GreenScreenify(v2) -- inferred equivalent call
	end)
end

CollectionService:GetInstanceAddedSignal("GreenScreen"):Connect(function(instance)
	GreenScreenify(instance) -- inferred equivalent call
end)
return GreenScreens