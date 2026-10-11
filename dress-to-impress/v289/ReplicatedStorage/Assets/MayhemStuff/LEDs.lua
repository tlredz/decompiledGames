local TweenService = game:GetService("TweenService")

local function lights(folder, enabled)
	folder.Transparency = enabled == false and 1 or 0

	for _, beam in folder:GetDescendants() do
		if beam:IsA("Beam") then
			beam.Enabled = enabled
		end
	end
end

local LEDs = {}

function LEDs.Initialize(_, instance)
	for _, part in instance:WaitForChild("LEDs"):GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end

		part.Transparency = 1

		for _, beam in part:GetDescendants() do
			if beam:IsA("Beam") then
				beam.Enabled = false
			end
		end
	end
end

function LEDs.Animate(_, instance)
	local leds = instance:WaitForChild("LEDs")
	local highlight = Instance.new("Highlight")
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.FillColor = Color3.fromRGB(255, 255, 255)
	highlight.FillTransparency = 0.4
	highlight.OutlineTransparency = 0
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Parent = leds
	TweenService:Create(highlight, TweenInfo.new(1), {
		OutlineTransparency = 1,
		FillTransparency = 1
	}):Play()
	task.delay(1, function()
		highlight:Destroy()
	end)

	for _, part in leds:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end

		part.Transparency = 0

		for _, beam in part:GetDescendants() do
			if beam:IsA("Beam") then
				beam.Enabled = true
			end
		end
	end
end

return LEDs