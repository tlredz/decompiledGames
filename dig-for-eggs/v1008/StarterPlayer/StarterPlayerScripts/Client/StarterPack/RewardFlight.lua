local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local InventoryTarget = require(script.Parent.Parent.Dirt.InventoryTarget)
local Audio = require(script.Parent.Parent.Audio)

local function targetFor(parent, data) -- 1 equivalent call inferred from this helper
	local destination = data.Destination

	if destination == "Shovel" then
		return InventoryTarget.find(parent, data.Name)
	end

	local child = parent:FindFirstChild(destination == "Pets" and "CollectionButtons" or "ProgressionHud")
	return child and child:FindFirstChild(destination, true)
end

local function arrival(parent, vector, color)
	Audio.play("Equip")
	local frame = Instance.new("Frame")
	local vector2 = Vector2.new(0.5, 0.5)
	frame.BackgroundTransparency = 1
	frame.AnchorPoint = vector2
	local udim = UDim2.fromScale(vector.X, vector.Y)
	local udim2 = UDim2.fromScale(0.045, 0.045)
	frame.Position = udim
	frame.Size = udim2
	frame.ZIndex = 125
	frame.Parent = parent
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.Parent = frame
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	uiStroke.Thickness = 0.06
	uiStroke.Color = color
	uiStroke.Parent = frame
	TweenService:Create(frame, TweenInfo.new(0.35), { Size = UDim2.fromScale(0.1, 0.1) }):Play()
	TweenService:Create(uiStroke, TweenInfo.new(0.35), { Transparency = 1 }):Play()
	Debris:AddItem(frame, 0.4)
end

return {
	play = function(parent, data)
		local root = data.Root
		local scale = data.Scale

		if not (parent.Parent and root.Parent) then
			return
		end

		local absoluteSize = parent.AbsoluteSize
		local absolutePosition = parent.AbsolutePosition

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			root:Destroy()
			return
		end

		local absoluteSize2 = root.AbsoluteSize
		local v = root.AbsolutePosition + absoluteSize2 / 2 - absolutePosition
		local vector = Vector2.new(v.X / absoluteSize.X, v.Y / absoluteSize.Y)
		local udim = UDim2.fromScale(vector.X, vector.Y)
		local udim2 = UDim2.fromScale(absoluteSize2.X / absoluteSize.X, absoluteSize2.Y / absoluteSize.Y)
		root.Parent = parent
		root.Position = udim
		root.Size = udim2
		local vector2

		if data.Destination == "Shovel" then
			vector2 = Vector2.new(0.5, 0.94)
		elseif data.Destination == "Pets" then
			vector2 = Vector2.new(0.96, 0.6)
		else
			vector2 = Vector2.new(0.08, 0.9)
		end

		local total = 0
		local renderSteppedConnection = nil
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			if not (root.Parent and parent.Parent) then
				renderSteppedConnection:Disconnect()
				return
			end

			total += dt
			local v2 = math.clamp(total / 0.5, 0, 1)
			local v3 = v2 * v2
			local v4 = targetFor(parent.Parent.Parent, data) -- inferred equivalent call
			local vector3 = vector2
			local absoluteSize3 = parent.AbsoluteSize

			if InventoryTarget.visible(v4) and absoluteSize3.X > 0 and absoluteSize3.Y > 0 then
				local v5 = v4.AbsolutePosition + v4.AbsoluteSize / 2 - parent.AbsolutePosition
				vector3 = Vector2.new(v5.X / absoluteSize3.X, v5.Y / absoluteSize3.Y)
			end

			local v5 = (vector + vector3) / 2 - Vector2.new(0, 0.15)
			local v6 = vector * (1 - v3) ^ 2 + v5 * ((1 - v3) * 2 * v3) + vector3 * v3 ^ 2
			local root2 = root
			local root3 = root
			local scale2 = scale
			local udim3 = UDim2.fromScale(v6.X, v6.Y)
			local rotation = v2 * -10
			local scale3 = 1 - v2 * 0.8
			root2.Position = udim3
			root3.Rotation = rotation
			scale2.Scale = scale3

			if v2 >= 1 then
				renderSteppedConnection:Disconnect()
				root:Destroy()
				arrival(parent, vector3, data.Color)
			end
		end)
		root.Destroying:Once(function()
			renderSteppedConnection:Disconnect()
		end)
	end
}