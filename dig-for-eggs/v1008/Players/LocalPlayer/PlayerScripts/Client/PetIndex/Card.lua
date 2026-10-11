local UI = require(script.Parent.Parent.UI)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnimalCatalog = require(ReplicatedStorage.Shared.AnimalCatalog)
local Style = require(script.Parent.Style)
local AnimalPortrait = require(script.Parent.Parent.UI.AnimalPortrait)
local Details = require(script.Parent.Details)
local Card = { details = Details.create, refreshDetails = Details.refresh }

function Card.create(parent, p, selectionOrder, callback)
	local button = UI.Button.new({
		Parent = parent,
		Name = p,
		Text = "",
		Tone = "Neutral",
		Size = UDim2.fromScale(0.226, 0.96),
		Position = UDim2.fromScale(0.125 + (selectionOrder - 1) % 4 * 0.25, 0.5),
		UseAspectRatio = false,
		ZIndex = 14,
		SelectionOrder = selectionOrder,
		OnActivated = function()
			callback(p)
		end
	})
	local button2 = Style.button(button, AnimalCatalog[p].Rarity)
	local badge = button2.Badge
	local badge2 = button2.Badge
	local udim = UDim2.fromScale(0.16, 0.17)
	local udim2 = UDim2.fromScale(0.87, 0.86)
	badge.Size = udim
	badge2.Position = udim2
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	local fitWithinMaxSize = Enum.AspectType.FitWithinMaxSize
	uiAspectRatioConstraint.AspectRatio = 0.94
	uiAspectRatioConstraint.AspectType = fitWithinMaxSize
	uiAspectRatioConstraint.Parent = button.Root
	local visual = button.Root.Visual
	local frame = Style.frame(visual, "Animal", 0.025, 0.14, 0.95, 0.84, 20)
	local frame2 = Style.frame(visual, "GroundShadow", 0.16, 0.88, 0.68, 0.055, 19)
	frame2.BackgroundColor3 = Color3.new(0, 0, 0)
	frame2.BackgroundTransparency = 0.76
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame2
	return {
		Button = button,
		Surface = button2,
		Name = Style.label({
			Parent = visual,
			Text = "???",
			Position = UDim2.fromScale(0.025, 0.025),
			Size = UDim2.fromScale(0.95, 0.19),
			ZIndex = 24
		}),
		Picture = frame,
		Species = p
	}
end

function Card:refresh(p, p2)
	local unlocked = p.Unlocked and p.Unlocked[self.Species] == true
	local v = p.Claimed and p.Claimed[self.Species] == true
	local outline = self.Surface.Outline
	local color

	if self.Species == p2 then
		color = Color3.new(1, 1, 1)
	else
		color = Color3.new(0, 0, 0)
	end

	outline.Color = color
	self.Surface.Outline.Thickness = self.Species == p2 and 0.022 or 0.016
	self.Name.Text = not unlocked and "???" or AnimalCatalog[self.Species].DisplayName
	self.Button:SetBadge(unlocked and not v and "!" or nil)

	if self.Unlocked ~= unlocked then
		self.Unlocked = unlocked
		self.Picture:ClearAllChildren()
		AnimalPortrait.mount(self.Picture, self.Species, unlocked)
	end
end

return Card