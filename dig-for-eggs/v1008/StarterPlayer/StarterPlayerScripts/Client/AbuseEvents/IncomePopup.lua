local createVector = vector.create
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
return {
	show = function(p, p2)
		local billboardGui = Instance.new("BillboardGui")
		billboardGui.Name = "AbuseCashReward"
		billboardGui.Adornee = p
		billboardGui.AlwaysOnTop = true
		billboardGui.Size = UDim2.fromScale(8, 2)
		billboardGui.StudsOffsetWorldSpace = createVector(0, 4, 0)
		billboardGui.Parent = p
		local textLabel = Instance.new("TextLabel")
		local udim = UDim2.fromScale(1, 1)
		textLabel.BackgroundTransparency = 1
		textLabel.Size = udim
		local formatted = `+${FormatNumber(p2)}`
		local fredokaOne = Enum.Font.FredokaOne
		textLabel.Text = formatted
		textLabel.Font = fredokaOne
		local color = Color3.fromRGB(95, 255, 142)
		textLabel.TextScaled = true
		textLabel.TextColor3 = color
		textLabel.Parent = billboardGui
		local uiStroke = Instance.new("UIStroke")
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		uiStroke.Thickness = 0.07
		uiStroke.Parent = textLabel
		TweenService:Create(billboardGui, TweenInfo.new(1.4), {
			StudsOffsetWorldSpace = createVector(0, 8, 0)
		}):Play()
		task.delay(0.9, function()
			TweenService:Create(textLabel, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
			TweenService:Create(uiStroke, TweenInfo.new(0.5), { Transparency = 1 }):Play()
		end)
		task.delay(1.5, function()
			billboardGui:Destroy()
		end)
	end
}