local UI = require(script.Parent.Parent.UI)
local Dock = require(script.Parent.Parent.UI.SidePanels.Dock)
local IconRow = require(script.Parent.Parent.StarterPack.IconRow)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local Hud = {
	create = function(p, onActivated)
		local container = Dock.getContainer()
		local container2 = UI.HudButtons.getContainer(p)
		local frame = Instance.new("Frame")
		frame.Name = "PowerMultiplierOffer"
		frame.BackgroundTransparency = 1
		frame.Visible = false
		frame.LayoutOrder = 4
		frame.Parent = container2
		local button = UI.Button.new({
			Parent = frame,
			Name = "PowerMultiplier",
			Text = "",
			Icon = "",
			Tone = "Blue",
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.fromScale(1, 1),
			UseAspectRatio = false,
			OnActivated = onActivated
		})
		UI.HudButtons.applyStyle(button)
		local parent = button._refs.Scale.Parent
		local vector = Vector2.new(0, 0)
		local udim = UDim2.fromScale(0, 0)
		parent.AnchorPoint = vector
		parent.Position = udim
		local frame2 = Instance.new("Frame")
		frame2.Name = "RaysClip"
		frame2.BackgroundTransparency = 1
		frame2.ClipsDescendants = true
		frame2.Size = UDim2.fromScale(1, 1)
		frame2.ZIndex = 7
		frame2.Parent = parent
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Name = "Rays"
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = "rbxassetid://80206242703746"
		local vector2 = Vector2.new(0.5, 0.5)
		local udim2 = UDim2.fromScale(0.5, 0.45)
		imageLabel.AnchorPoint = vector2
		imageLabel.Position = udim2
		local udim3 = UDim2.fromScale(1, 2.4)
		local fit = Enum.ScaleType.Fit
		imageLabel.Size = udim3
		imageLabel.ScaleType = fit
		imageLabel.ImageTransparency = 0.75
		imageLabel.ZIndex = 7
		imageLabel.Parent = frame2
		local imageLabel2 = Instance.new("ImageLabel")
		local powerIcon = ProgressionConfig.PowerIcon
		imageLabel2.Name = "DigPowerIcon"
		imageLabel2.BackgroundTransparency = 1
		imageLabel2.Image = powerIcon
		local vector3 = Vector2.new(0.5, 0.5)
		local udim4 = UDim2.fromScale(0.5, 0.36)
		imageLabel2.AnchorPoint = vector3
		imageLabel2.Position = udim4
		local udim5 = UDim2.fromScale(0.42, 1.26)
		local fit2 = Enum.ScaleType.Fit
		imageLabel2.Size = udim5
		imageLabel2.ScaleType = fit2
		imageLabel2.Active = false
		imageLabel2.Selectable = false
		imageLabel2.Interactable = false
		imageLabel2.ZIndex = 10
		imageLabel2.Parent = parent
		local label = UI.Panel.label({
			Parent = parent,
			Name = "Multiplier",
			Text = "",
			Position = UDim2.fromScale(0.02, 0.36),
			Size = UDim2.fromScale(0.96, 0.53),
			StrokeColor = Color3.new(0, 0, 0),
			StrokeThickness = 0.075,
			ZIndex = 23
		})
		local price = IconRow.create(parent, {
			Name = "Price",
			Icon = UI.Theme.Assets.Robux,
			Text = "—",
			Position = UDim2.fromScale(0.1, 0.88),
			Size = UDim2.fromScale(0.8, 0.43),
			IconAfterText = true
		})
		local label2 = UI.Panel.label({
			Parent = frame,
			Name = "Status",
			Text = "",
			Position = UDim2.fromScale(0, 1.4),
			Size = UDim2.fromScale(1, 0.4),
			StrokeThickness = 0.065
		})
		button:SetVisible(false)
		UI.ControllerMenu.register("PowerMultiplier", button)
		return {
			Holder = frame,
			Button = button,
			Icon = imageLabel2,
			Label = label,
			Price = price,
			Status = label2,
			Dock = container
		}
	end,
	layout = function(data)
		local v = data.Status.Visible and 1.8 or 1.35
		data.Holder.Size = UDim2.fromScale(1, UI.HudButtons.ButtonSize.Y.Scale * v * 1.3)
		data.Button.Root.Size = UDim2.fromScale(1.3, 1 / v)
		data.Status.Position = UDim2.fromScale(0, 1.4 / v)
		data.Status.Size = UDim2.fromScale(1.3, 0.4 / v)
	end
}

function Hud.refresh(data, p, p2, p3, p4, text)
	local v = p ~= nil
	local text2 = not p and "" or `x{p.Multiplier} Dig Power`
	local v2 = data.Button.Root.Visible ~= v
		or data.Button.Root.Interactable ~= p3
		or data.Button.Root:GetAttribute("OfferText") ~= text2
	data.Button:SetVisible(v)
	data.Button:SetEnabled(p3)
	data.Button.Root:SetAttribute("OfferText", text2)
	data.Holder.Visible = v and data.Dock.Visible and not p4
	data.Label.Text = text2

	if p then
		if p.Multiplier <= 256 then
			p = p2 ~= nil
		else
			p = false
		end
	end

	data.Price:SetText(not p2 and "—" or `{p and "ONLY " or ""}{p2}`)
	local status = data.Status
	local status2 = data.Status
	local visible = text ~= ""
	status.Text = text
	status2.Visible = visible
	Hud.layout(data)

	if v2 then
		UI.ControllerMenu.refresh()
	end
end

return Hud