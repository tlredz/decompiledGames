local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PotionConfig = require(ReplicatedStorage.Shared.PotionConfig)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local PotionAssets = require(ReplicatedStorage2.Shared.PotionAssets)
local UI = require(script.Parent.Parent.UI)

local function clock(p) -- 1 equivalent call inferred from this helper
	local v = math.max(0, (math.ceil(p)))
	return string.format("%d:%02d", math.floor(v / 60), v % 60)
end

return {
	new = function(instance, items)
		local v = UI.Panel.create({
			Parent = instance,
			Name = "PotionTooltip",
			ZIndex = 20,
			AnchorPoint = Vector2.zero,
			Position = UDim2.fromScale(0, 0),
			Size = UI.HudButtons.size(UDim2.fromScale(0.2, 0.2), 55),
			AspectRatio = 2.2,
			CornerRadius = 0.06,
			ContentPadding = 0.07,
			StudTransparency = 0.94
		})
		local root = v.Root
		local root2 = v.Root
		root.Visible = false
		root2.Active = true
		v.Outline.Thickness = 0.012
		local content = v.Content
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Name = "Icon"
		imageLabel.BackgroundTransparency = 1
		imageLabel.ZIndex = 25
		local udim = UDim2.fromScale(0.2, 0.48)
		local udim2 = UDim2.fromScale(0, 0.02)
		imageLabel.Size = udim
		imageLabel.Position = udim2
		imageLabel.ScaleType = Enum.ScaleType.Fit
		imageLabel.Parent = content

		local function label(name, p, p2)
			return UI.Panel.label({
				Parent = content,
				Name = name,
				Position = UDim2.fromScale(0.23, p),
				Size = UDim2.fromScale(0.77, p2),
				ZIndex = 25,
				TextXAlignment = Enum.TextXAlignment.Left,
				StrokeThickness = 0.04,
				StrokeColor = Color3.fromRGB(9, 12, 22)
			})
		end

		local v2 = label("Name", 0, 0.24)
		local v3 = label("Boost", 0.27, 0.21)
		local label2 = UI.Panel.label({
			Parent = content,
			Name = "Remaining",
			Position = UDim2.fromScale(0, 0.57),
			Size = UDim2.fromScale(1, 0.19),
			ZIndex = 25,
			TextXAlignment = Enum.TextXAlignment.Left
		})
		UI.Panel.label({
			Parent = content,
			Name = "Hint",
			Text = "Drink again to extend time",
			Position = UDim2.fromScale(0, 0.83),
			Size = UDim2.fromScale(1, 0.13),
			ZIndex = 25,
			TextColor = Color3.fromRGB(196, 205, 226),
			TextXAlignment = Enum.TextXAlignment.Left
		})
		local v4 = nil
		local v5 = nil

		local function hide() -- 5 equivalent calls inferred from this helper
			local root3 = v.Root
			v4 = nil
			v5 = nil
			root3.Visible = false
		end

		local function position()
			if not v4 then
				return
			end

			local panel = items[v4].Panel
			local absoluteSize = instance.AbsoluteSize
			local absoluteSize2 = v.Root.AbsoluteSize

			if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
				return
			end

			local v6 = panel.AbsolutePosition - instance.AbsolutePosition
			local v7 = absoluteSize.Y * 0.012
			local v8 = v6.X - absoluteSize2.X - v7
			local v9 = v6.Y + (panel.AbsoluteSize.Y - absoluteSize2.Y) / 2

			if v8 < v7 then
				v8 = v6.X + panel.AbsoluteSize.X - absoluteSize2.X
				v9 = v6.Y - absoluteSize2.Y - v7
			end

			local v10 = math.clamp(v8, v7, (math.max(v7, absoluteSize.X - absoluteSize2.X - v7)))
			local v11 = math.clamp(v9, v7, (math.max(v7, absoluteSize.Y - absoluteSize2.Y - v7)))
			v.Root.Position = UDim2.fromScale(v10 / absoluteSize.X, v11 / absoluteSize.Y)
		end

		local function show(p, p2)
			local item = items[p]
			local kind = PotionConfig.Types[p]

			if not item.Panel.Visible then
				return
			end

			v4 = p
			v5 = p2
			local color = Color3.fromRGB(table.unpack(kind.Color))
			local v6 = v2
			local v7 = v3
			local v8 = v3
			local name = kind.Name
			local label3 = kind.Label
			v6.Text = name
			v7.Text = label3
			v8.TextColor3 = color
			imageLabel.Image = PotionAssets.Icons[p] or ""
			label2.Text = item.Timer.Text .. " remaining"
			v.Outline.Color = color
			v.Gradient.Color = ColorSequence.new(
				color:Lerp(Color3.fromRGB(15, 19, 34), 0.82),
				Color3.fromRGB(15, 19, 34)
			)
			v.Root.Visible = true
			position()
		end

		local connections = {}

		local function connect(object, p)
			table.insert(connections, object:Connect(p))
		end

		for k, item in items do
			local v6 = k
			table.insert(connections, item.Panel.MouseEnter:Connect(function()
				if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
					show(v6, "hover")
				end
			end))
			local v7 = k
			table.insert(connections, item.Panel.MouseLeave:Connect(function()
				if v4 == v7 and v5 == "hover" then
					hide() -- inferred equivalent call
				end
			end))
			local v8 = k
			table.insert(connections, item.Panel.SelectionGained:Connect(function()
				show(v8, "focus")
			end))
			local v9 = k
			table.insert(connections, item.Panel.SelectionLost:Connect(function()
				if v4 == v9 and v5 == "focus" then
					hide() -- inferred equivalent call
				end
			end))
			local v10 = k
			table.insert(connections, item.Panel.Activated:Connect(function(p)
				if p and p.UserInputType == Enum.UserInputType.MouseButton1 then
					return
				end

				if p and p.UserInputType ~= Enum.UserInputType.Touch then
					show(v10, "focus")
					return
				end

				if v4 ~= v10 or v5 ~= "tap" then
					show(v10, "tap")
					return
				end

				hide() -- inferred equivalent call
			end))
		end

		local function contains(p, position2) -- 2 equivalent calls inferred from this helper
			local absolutePosition = p.AbsolutePosition
			local absoluteSize = p.AbsoluteSize
			return position2.X >= absolutePosition.X
				and position2.X <= absolutePosition.X + absoluteSize.X
				and position2.Y >= absolutePosition.Y
				and position2.Y <= absolutePosition.Y + absoluteSize.Y
		end

		table.insert(connections, UserInputService.InputBegan:Connect(function(input)
			if not v4 then
				return
			end

			if
				(input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1)
				and not contains(items[v4].Panel, input.Position) -- inferred equivalent call
				and not contains(v.Root, input.Position) -- inferred equivalent call
			then
				hide() -- inferred equivalent call
			end
		end))
		instance.Destroying:Connect(function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end)
		return {
			update = function(p, p2)
				if not v4 then
					return
				end

				if p2 and items[v4].Panel.Visible and not ((p[v4] or 0) <= 0) then
					label2.Text = clock(p[v4]) .. " remaining" -- inferred equivalent call
					position()
				else
					hide() -- inferred equivalent call
				end
			end
		}
	end
}