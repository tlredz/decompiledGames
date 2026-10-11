local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local EggCatalog = require(Shared.EggCatalog)
local AnimalRarities = require(Shared.AnimalRarities)
local EggModel = require(Shared.EggModel)
local FormatDuration = require(Shared.FormatDuration)
local Style = require(script.Parent.Parent.UI.SidePanels.Style)
local ItemPreview = require(script.Parent.Parent.Dirt.ItemPreview)
return {
	new = function(instance, data, callback)
		instance:SetAttribute("CollectionId", data.Id)
		local panel = Style.panel({ Parent = instance, Name = data.Id, ZIndex = 20 }, "Row")
		local kind = EggCatalog.Types[data.EggType]
		local v = EggModel.create(data.EggType)
		local frame = Style.frame(
			panel.Content,
			"EggPortrait",
			UDim2.fromScale(0.015, 0.025),
			UDim2.fromScale(0.25, 0.95),
			26
		)
		local v2 = ItemPreview.mount(frame, v)
		local udim = UDim2.fromScale(0, 0)
		local udim2 = UDim2.fromScale(1, 1)
		v2.Position = udim
		v2.Size = udim2
		local label = Style.label({
			Parent = panel.Content,
			Text = kind.Name,
			Position = UDim2.fromScale(0.285, 0.08),
			Size = UDim2.fromScale(0.345, 0.45),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 25
		})
		local color = AnimalRarities.Colors[kind.Rarity]
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.5), color)
		uiGradient.Rotation = 90
		uiGradient.Parent = label
		Style.label({
			Parent = panel.Content,
			Name = "Rarity",
			Text = kind.Rarity,
			Position = UDim2.fromScale(0.285, 0.56),
			Size = UDim2.fromScale(0.345, 0.3),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 25
		})
		local panel2 = Style.panel({
			Parent = panel.Content,
			Name = "Timer",
			Position = UDim2.fromScale(0.82, 0.5),
			Size = UDim2.fromScale(0.32, 0.63),
			ZIndex = 25
		}, "Row")
		local panel3 = Style.panel({
			Parent = panel2.Content,
			Name = "Growth",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(0, 1),
			ZIndex = 26
		}, "Green")
		panel3.Outline.Enabled = false
		local label2 = Style.label({
			Parent = panel2.Content,
			Name = "Remaining",
			Size = UDim2.fromScale(0.94, 0.9),
			Position = UDim2.fromScale(0.03, 0.05),
			ZIndex = 32
		})
		local button = Style.button({
			Parent = panel.Content,
			Name = "Open",
			Text = "Open",
			Tone = "Green",
			Position = UDim2.fromScale(0.82, 0.5),
			Size = UDim2.fromScale(0.32, 0.63),
			UseAspectRatio = false,
			ZIndex = 34,
			OnActivated = function()
				callback(data.Id)
			end
		}, "Green")
		button.Root:SetAttribute("CollectionId", data.Id)
		local v3 = { Open = button }

		function v3.SetEgg(_, p)
			data = p
		end

		function v3:Update(p, p2)
			local v4 = math.max(0, data.ReadyAt - p)
			local visible

			if v4 <= 0 then
				visible = not data.Hatching
			else
				visible = false
			end

			local v5

			if self.Primary == nil then
				v5 = false
			else
				v5 = GuiService.SelectedObject == self.Primary
			end

			local root = panel2.Root
			local root2 = button.Root
			root.Visible = not visible
			root2.Visible = visible
			button:SetEnabled(visible and not p2)
			instance.Selectable = not visible
			local primary

			if visible then
				primary = button.Root
			else
				primary = instance
			end

			self.Primary = primary

			if v5 and self.Primary.Selectable then
				GuiService.SelectedObject = self.Primary
			end

			label2.Text = data.Hatching and "Opening..." or FormatDuration(v4)
			panel3.Root.Size = UDim2.fromScale(math.clamp(1 - v4 / math.max(1, data.Duration), 0, 1), 1)
		end

		v3:Update(workspace:GetServerTimeNow(), false)
		return v3
	end
}