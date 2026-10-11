local TweenService = game:GetService("TweenService")
local UI = require(script.Parent.Parent.UI)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
local CashBurst = require(script.Parent.CashBurst)
local object = setmetatable({}, { __mode = "k" })

local function stopTweens(p)
	for _, tween in p.Tweens do
		tween:Cancel()
		tween:Destroy()
	end

	table.clear(p.Tweens)
end

local function tween(p, p2, tweenInfo, p3) -- 3 equivalent calls inferred from this helper
	local tween2 = TweenService:Create(p2, tweenInfo, p3)
	table.insert(p.Tweens, tween2)
	tween2:Play()
end

local function create(parent)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SaleReward"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	local sibling = Enum.ZIndexBehavior.Sibling
	screenGui.DisplayOrder = 90
	screenGui.ZIndexBehavior = sibling
	screenGui.Parent = parent
	local label = UI.Panel.label({
		Parent = screenGui,
		Name = "CashAmount",
		Text = "",
		TextColor = Color3.fromRGB(80, 255, 27),
		StrokeColor = Color3.fromRGB(8, 35, 12),
		StrokeThickness = 0.065,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.36),
		Size = UDim2.fromScale(0.68, 0.105),
		ZIndex = 110
	})
	label.Font = Enum.Font.GothamBlack
	label.Active = false
	label.Interactable = false
	label.Selectable = false
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = label
	local v = {
		Gui = screenGui,
		Label = label,
		Scale = uiScale,
		Total = 0,
		Revision = 0,
		Tweens = {}
	}
	object[parent] = v
	screenGui.Destroying:Connect(function()
		stopTweens(v)

		if object[parent] == v then
			object[parent] = nil
		end
	end)
	return v
end

return {
	play = function(parent, value, p)
		if not parent or type(value) ~= "number" or value ~= value or value <= 0 or value == 1e999 then
			return
		end

		local v = object[parent]

		if not (v and v.Gui.Parent) then
			v = create(parent)
		end

		stopTweens(v)
		v.Total += value
		v.Revision += 1
		local revision = v.Revision
		local label = v.Label
		local uiStroke = label:FindFirstChildOfClass("UIStroke")
		label.Text = `+${FormatNumber(v.Total)}`
		label.TextTransparency = 0
		label.Position = UDim2.fromScale(0.5, 0.36)

		if uiStroke then
			uiStroke.Transparency = 0
		end

		v.Scale.Scale = 0.65
		tween(v, v.Scale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { -- inferred equivalent call
			Scale = 1
		})
		CashBurst.play(v.Gui, p)
		task.delay(1.5, function()
			if v.Revision ~= revision or not v.Gui.Parent then
				return
			end

			tween(v, label, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { -- inferred equivalent call
				TextTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.33)
			})

			if uiStroke then
				tween(v, uiStroke, TweenInfo.new(0.45), { Transparency = 1 }) -- inferred equivalent call
			end
		end)
		task.delay(2, function()
			if v.Revision == revision and v.Gui.Parent then
				v.Gui:Destroy()
			end
		end)
	end
}