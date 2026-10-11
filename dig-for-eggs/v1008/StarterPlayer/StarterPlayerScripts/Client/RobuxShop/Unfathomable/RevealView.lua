local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UnfathomableEggConfig = require(ReplicatedStorage.Shared.UnfathomableEggConfig)
local Style = require(script.Parent.Style)
return {
	create = function(p, p2)
		local frame = Style.frame(p.Body, "EggDelivery", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 10)
		frame.ClipsDescendants = true
		local image_2 = Style.image(
			frame,
			"Cosmos",
			UnfathomableEggConfig.Background,
			UDim2.fromScale(0.5, 0.5),
			UDim2.fromScale(1, 1),
			11
		)
		image_2.ScaleType = Enum.ScaleType.Crop
		local image = Style.image(
			frame,
			"YourEggs",
			UnfathomableEggConfig.Artwork,
			UDim2.fromScale(0.5, 0.43),
			UDim2.fromScale(0.6, 0.76),
			20
		)
		local uiScale = Instance.new("UIScale")
		uiScale.Scale = 0.1
		uiScale.Parent = image
		Style.label(frame, "Count", `×{p2.Count}`, 0.66, 0.48, 0.22, 0.24, Color3.fromRGB(255, 239, 123), 25)
		Style.label(
			frame,
			"Caption",
			`{p2.Count} UNFATHOMABLE {p2.Count == 1 and "EGG" or "EGGS"} ADDED!`,
			0.025,
			0.78,
			0.95,
			0.1,
			nil,
			25
		)
		return { Root = frame, Egg = image, Scale = uiScale }
	end
}