local UI = require(script.Parent.Parent.UI)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local HealthLayout = require(script.Parent.Parent.Digging.HealthLayout)
local FastForwardView = {}

function FastForwardView.layout(data, p)
	local x = data.Canvas.AbsoluteSize.X
	local y = data.Canvas.AbsoluteSize.Y

	if x <= 0 or y <= 0 then
		return
	end

	local v = HealthLayout.aboveToolbar(p, data.Canvas) or y * 0.8
	local x2 = data.Buy.Root.AbsoluteSize.X
	local y2 = data.Buy.Root.AbsoluteSize.Y
	local v2 = x2 * 0.04
	local v3 = math.max(y2 * 1.5, v)
	local v4 = (x2 + v2) / (2 * x)
	data.ShortBuy.Root.Position = UDim2.fromScale(0.5 - v4, v3 / y)
	data.Buy.Root.Position = UDim2.fromScale(0.5 + v4, v3 / y)
	data.Status.Position = UDim2.fromScale(0.5, (v3 - y2 * 1.1) / y)
	data.Status.Size = UDim2.fromScale((x2 * 2 + v2) / x, y2 * 0.4 / y)
end

function FastForwardView.create(parent, callback, options)
	local v = options or {}
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = v.Name or "FastForwardTraining"
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 15
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Enabled = false
	screenGui.Parent = parent
	local frame = Instance.new("Frame")
	frame.Name = "Layout"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = screenGui

	local function createButton(p)
		local new = UI.Button.new
		local v2 = {
			Parent = frame,
			Name = (v.ButtonName or "BuyTrainingTime") .. (p and "5" or ""),
			Tone = p and "Blue" or v.Tone or "Gold",
			Text = p and "SKIP 5 MIN" or "SKIP 30 MIN",
			Icon = v.Icon or ProgressionConfig.PowerIcon,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 0.8),
			Size = UI.HudButtons.size(UDim2.fromOffset(330, 60), 20),
			AspectRatio = 5.5,
			ZIndex = 7,
			GamepadKeyCode = 0,
			OnActivated = 0
		}
		local gamepadKeyCode

		if p then
			gamepadKeyCode = Enum.KeyCode.DPadRight
		else
			gamepadKeyCode = Enum.KeyCode.ButtonR3
		end

		v2.GamepadKeyCode = gamepadKeyCode

		function v2.OnActivated()
			callback(p and 5 or 30)
		end

		local v3 = new(v2)
		UI.HudButtons.applyStyle(v3)
		v3._refs.Aspect.AspectType = Enum.AspectType.FitWithinMaxSize
		return v3
	end

	local button = createButton(false)
	local button2 = createButton(true)
	local root = button.Root
	local root2 = button2.Root
	local root3 = button2.Root
	local root4 = button.Root
	root.NextSelectionLeft = root3
	root2.NextSelectionRight = root4
	return {
		Gui = screenGui,
		Canvas = frame,
		Buy = button,
		ShortBuy = button2,
		Status = UI.Panel.label({
			Parent = frame,
			Name = "Status",
			Tone = "Navy",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, -0.1),
			Size = UDim2.fromScale(1.25, 0.4),
			ZIndex = 8
		})
	}
end

return FastForwardView