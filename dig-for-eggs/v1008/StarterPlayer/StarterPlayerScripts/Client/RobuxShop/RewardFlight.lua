local RunService = game:GetService("RunService")
local Audio = require(script.Parent.Parent.Audio)
local InventoryTarget = require(script.Parent.Parent.Dirt.InventoryTarget)
local CounterPulse = require(script.Parent.Parent.UI.CounterPulse)

local function destination(parent, childName) -- 1 equivalent call inferred from this helper
	local parent2 = parent.Parent and parent.Parent.Parent
	local progressionHud = parent2 and parent2:FindFirstChild("ProgressionHud")
	local child = progressionHud and progressionHud:FindFirstChild(childName, true)

	if InventoryTarget.visible(child) then
		return child
	end

	return nil
end

return {
	play = function(parent, childName, image, p)
		if not parent.Parent or parent.AbsoluteSize.X <= 0 or parent.AbsoluteSize.Y <= 0 then
			return
		end

		local v = {}

		for i = 1, 6 do
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Name = "PurchaseFlight"
			imageLabel.BackgroundTransparency = 1
			imageLabel.Image = image
			imageLabel.Active = false
			imageLabel.Selectable = false
			imageLabel.Interactable = false
			local vector = Vector2.new(0.5, 0.5)
			local fit = Enum.ScaleType.Fit
			imageLabel.AnchorPoint = vector
			imageLabel.ScaleType = fit
			imageLabel.Size = UDim2.fromScale(0.055, 0.09)
			imageLabel.Visible = false
			imageLabel.ZIndex = 105
			imageLabel.Parent = parent
			local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
			uiAspectRatioConstraint.AspectRatio = 1
			uiAspectRatioConstraint.Parent = imageLabel
			local uiScale = Instance.new("UIScale")
			uiScale.Parent = imageLabel
			table.insert(v, {
				Icon = imageLabel,
				Scale = uiScale,
				Delay = (i - 1) * 0.035,
				Start = p + Vector2.new(math.sin(i * 2.4) * 0.035, math.cos(i * 2.4) * 0.04)
			})
		end

		local total = 0
		local renderSteppedConnection = nil
		local destroyingConnection = nil

		local function clean()
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end

			if destroyingConnection then
				destroyingConnection:Disconnect()
			end

			for _, v2 in v do
				v2.Icon:Destroy()
			end
		end

		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			if not parent.Parent then
				clean()
				return
			end

			total += dt
			local absoluteSize = parent.AbsoluteSize

			if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
				clean()
				return
			end

			local child = destination(parent, childName) -- inferred equivalent call
			local vector = p - Vector2.new(0, 0.12)

			if child then
				local v2 = child.AbsolutePosition + child.AbsoluteSize / 2 - parent.AbsolutePosition
				vector = Vector2.new(v2.X / absoluteSize.X, v2.Y / absoluteSize.Y)
			end

			for _, v2 in v do
				local v3 = math.clamp((total - v2.Delay) / 0.55, 0, 1)
				local v4 = v3 * v3
				local v5 = (v2.Start + vector) / 2 - Vector2.new(0, 0.16)
				local v6 = v2.Start * (1 - v4) ^ 2 + v5 * ((1 - v4) * 2 * v4) + vector * v4 * v4
				local icon = v2.Icon
				icon.Visible = total >= v2.Delay and v3 < 1
				local icon2 = v2.Icon
				local icon3 = v2.Icon
				local udim = UDim2.fromScale(v6.X, v6.Y)
				local rotation = v3 * -14
				icon2.Position = udim
				icon3.Rotation = rotation
				v2.Icon.ImageTransparency = child and 0 or v3
				v2.Scale.Scale = 1 - v3 * 0.65
			end

			if total >= 0.55 + v[#v].Delay then
				if child then
					CounterPulse.play(child, 1.2)
					Audio.play("Equip", { Volume = 0.55 })
				end

				clean()
			end
		end)
		destroyingConnection = parent.Destroying:Once(clean)
	end
}