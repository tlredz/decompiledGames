local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Audio = require(script.Parent.Parent.Audio)
local DirtBlock = require(Shared.DirtBlock)
local MaterialCatalog = require(Shared.MaterialCatalog)
local FormatNumber = require(Shared.FormatNumber)
local UI = require(script.Parent.Parent.UI)
local ItemPreview = require(script.Parent.ItemPreview)
local PickupLayout = require(script.Parent.PickupLayout)
return {
	new = function()
		local parent = PickupLayout.create("DirtEarned", 2)
		local canvasGroup = Instance.new("CanvasGroup")
		canvasGroup.Name = "Popup"
		canvasGroup.BackgroundTransparency = 1
		canvasGroup.Active = false
		canvasGroup.Interactable = false
		canvasGroup.Selectable = false
		local vector = Vector2.new(0.5, 0.5)
		local udim = UDim2.fromScale(0.5, 0.5)
		canvasGroup.AnchorPoint = vector
		canvasGroup.Position = udim
		canvasGroup.Size = UDim2.fromScale(1, 1)
		canvasGroup.Parent = parent
		local frame = Instance.new("Frame")
		frame.Name = "DirtReward"
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Active = false
		frame.Interactable = false
		frame.Selectable = false
		local vector2 = Vector2.new(0.5, 0.5)
		local udim2 = UDim2.fromScale(0.5, 0.5)
		frame.AnchorPoint = vector2
		frame.Position = udim2
		frame.Size = UDim2.fromScale(0.8556, 0.7626)
		frame.ZIndex = 5
		frame.Parent = canvasGroup
		local v = DirtBlock.create()
		local frame2 = Instance.new("Frame")
		frame2.Name = "DirtIcon"
		frame2.BackgroundTransparency = 1
		local vector3 = Vector2.new(0.5, 0.5)
		local udim3 = UDim2.fromScale(0.15, 0.5)
		frame2.AnchorPoint = vector3
		frame2.Position = udim3
		frame2.Size = UDim2.fromScale(0.27, 0.94)
		frame2.ZIndex = 6
		frame2.Parent = frame
		frame2.Active = false
		frame2.Interactable = false
		frame2.Selectable = false
		local v2 = ItemPreview.mount(frame2, v)
		local udim4 = UDim2.fromScale(0, 0)
		local udim5 = UDim2.fromScale(1, 1)
		v2.Position = udim4
		v2.Size = udim5
		local label = UI.Panel.label({
			Parent = frame,
			Name = "Amount",
			Text = "",
			Tone = "Brown",
			TextColor = Color3.fromRGB(255, 239, 181),
			Position = UDim2.fromScale(0.3, 0.12),
			Size = UDim2.fromScale(0.67, 0.76),
			StrokeThickness = 0.06,
			ZIndex = 6
		})
		local uiScale = Instance.new("UIScale")
		uiScale.Parent = canvasGroup
		local v3 = 0
		local v4 = -1e999
		local v5 = 0
		local v6 = nil
		local tweens = {}

		local function tween(p, tweenInfo, p2) -- 2 equivalent calls inferred from this helper
			local tween2 = TweenService:Create(p, tweenInfo, p2)
			table.insert(tweens, tween2)
			tween2:Play()
		end

		return {
			Show = function(_, value, p)
				if type(value) ~= "number" or value ~= value or value <= 0 or value == 1e999 then
					return
				end

				local kind = MaterialCatalog.Types[p]

				if p ~= nil and not kind then
					return
				end

				local now = os.clock()
				local v7

				if now - v4 < 0.85 then
					v7 = p == v6
				else
					v7 = false
				end

				if p ~= v6 then
					v2:Destroy()
					local mount = ItemPreview.mount
					local create = DirtBlock.create
					local v8

					if kind then
						v8 = kind.Color
					end

					v2 = mount(frame2, create(v8))
					local v9 = v2
					local v10 = v2
					local udim6 = UDim2.fromScale(0, 0)
					local udim7 = UDim2.fromScale(1, 1)
					v9.Position = udim6
					v10.Size = udim7
				end

				v6 = p
				v3 = (not v7 and 0 or v3) + value
				local v8 = v5 + 1
				v4 = now
				v5 = v8
				local v9 = v5

				for _, v10 in tweens do
					v10:Cancel()
				end

				table.clear(tweens)
				local v10 = canvasGroup
				parent.Visible = true
				v10.GroupTransparency = 0
				local v11 = uiScale
				canvasGroup.Position = UDim2.fromScale(0.5, 0.5)
				v11.Scale = v7 and 0.94 or 0.75
				label.Text = `+{FormatNumber(v3)} {not kind and "Dirt" or kind.Name}`
				tween(uiScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { -- inferred equivalent call
					Scale = 1
				})
				Audio.play("DirtPickup")
				task.delay(0.65, function()
					if v5 ~= v9 then
						return
					end

					tween(canvasGroup, TweenInfo.new(0.2), { -- inferred equivalent call
						GroupTransparency = 1,
						Position = UDim2.fromScale(0.5, 0.42)
					})
					task.delay(0.2, function()
						if v5 == v9 then
							parent.Visible = false
						end
					end)
				end)
			end
		}
	end
}