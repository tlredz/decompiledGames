local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local UnfathomableEggConfig = require(Shared.UnfathomableEggConfig)
local AnimalCatalog = require(Shared.AnimalCatalog)
local AnimalRarities = require(Shared.AnimalRarities)
local FormatNumber = require(Shared.FormatNumber)
local UI = require(script.Parent.Parent.Parent.UI)
local WindowStyle = require(script.Parent.Parent.Parent.UI.Menu.WindowStyle)
local AnimalPortrait = require(script.Parent.Parent.Parent.UI.AnimalPortrait)
local Style = require(script.Parent.Style)
local Navigation = require(script.Parent.Parent.Navigation)
local menu = nil
return {
	show = function(callback)
		local localPlayer = Players.LocalPlayer

		if localPlayer:GetAttribute(UnfathomableEggConfig.AllowedAttribute) ~= true then
			return
		end

		if not menu then
			menu = UI.Menu.new({
				Name = "UnfathomableOdds",
				Title = "PETS & ODDS",
				HeaderTone = "Blue",
				DisplayOrder = 65
			})
			localPlayer:GetAttributeChangedSignal(UnfathomableEggConfig.AllowedAttribute):Connect(function()
				if localPlayer:GetAttribute(UnfathomableEggConfig.AllowedAttribute) ~= true then
					menu:Hide()
				end
			end)
		end

		if not menu:Show("PETS & ODDS", "", "Blue", WindowStyle.Geometry) then
			return
		end

		WindowStyle.apply(menu, "PETS & ODDS", "Blue")
		Style.label(
			menu.Body,
			"Explanation",
			"Buy eggs → plant on your plot → grow for 10 seconds → hatch!",
			0.02,
			0,
			0.96,
			0.085
		)
		local scrollingFrame = Instance.new("ScrollingFrame")
		scrollingFrame.Name = "Outcomes"
		scrollingFrame.BackgroundTransparency = 1
		scrollingFrame.BorderSizePixel = 0
		local udim = UDim2.fromScale(0.01, 0.1)
		local udim2 = UDim2.fromScale(0.98, 0.68)
		scrollingFrame.Position = udim
		scrollingFrame.Size = udim2
		local udim3 = UDim2.fromScale(0, 0)
		local y = Enum.AutomaticSize.Y
		scrollingFrame.CanvasSize = udim3
		scrollingFrame.AutomaticCanvasSize = y
		local y2 = Enum.ScrollingDirection.Y
		local body = menu.Body
		scrollingFrame.ScrollingDirection = y2
		scrollingFrame.ScrollBarThickness = 5
		scrollingFrame.Parent = body
		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout.Parent = scrollingFrame
		local frames = {}

		for k, outcome in UnfathomableEggConfig.Outcomes do
			local v = AnimalCatalog[outcome.Species]
			local frame = Style.frame(
				scrollingFrame,
				outcome.Species,
				UDim2.fromScale(0, 0),
				UDim2.fromScale(0.97, 0),
				10
			)
			frame.LayoutOrder = k
			frame.Selectable = true
			frame.BackgroundColor3 = Color3.fromRGB(5, 17, 37)
			frame.BackgroundTransparency = 0.12
			local frame2 = Style.frame(frame, "Pet", UDim2.fromScale(0, 0), UDim2.fromScale(0.23, 0.97), 12)
			AnimalPortrait.mount(frame2, outcome.Species, true, "Default")
			Style.label(frame, "PetName", v.DisplayName, 0.25, 0.04, 0.51, 0.34)
			Style.label(
				frame,
				"Rarity",
				string.upper(v.Rarity),
				0.25,
				0.42,
				0.48,
				0.23,
				AnimalRarities.Colors[v.Rarity]
			)
			Style.label(frame, "Income", `${FormatNumber(v.IncomePerSecond)}/s base`, 0.25, 0.7, 0.48, 0.22)
			Style.label(frame, "Odds", outcome.Odds, 0.77, 0.2, 0.21, 0.52, Color3.fromRGB(165, 255, 245))
			table.insert(frames, frame)
		end

		local frame = Style.frame(scrollingFrame, "BottomPadding", UDim2.fromScale(0, 0), UDim2.fromScale(1, 0), 10)
		frame.LayoutOrder = #frames + 1

		local function resize()
			for _, v in frames do
				v.Size = UDim2.new(0.97, 0, 0, scrollingFrame.AbsoluteWindowSize.Y * 0.3)
			end

			frame.Size = UDim2.new(1, 0, 0, scrollingFrame.AbsoluteWindowSize.Y * 0.03)
			uiListLayout.Padding = UDim.new(0, scrollingFrame.AbsoluteWindowSize.Y * 0.025)
		end

		scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(resize)
		resize()
		Style.label(
			menu.Body,
			"FixedOdds",
			"Standard variants only · Luck boosts do not change these odds",
			0.01,
			0.8,
			0.98,
			0.07
		)
		local button = UI.Button.new({
			Parent = menu.Body,
			Name = "BackToShop",
			Text = "BACK TO SHOP",
			Tone = "Blue",
			Position = UDim2.fromScale(0.5, 0.945),
			Size = UDim2.fromScale(0.5, 0.11),
			UseAspectRatio = false,
			GamepadKeyCode = Enum.KeyCode.ButtonA,
			OnActivated = function()
				menu:Hide()
				callback()
			end
		})
		local v = {}
		local rows = {}

		for _, root in frames do
			local v2 = {
				Root = root,
				Button = { Root = root }
			}
			table.insert(v, v2)
			table.insert(rows, { v2 })
		end

		table.insert(rows, {
			{ Root = button.Root, Button = button }
		})
		Navigation.attach(menu, scrollingFrame, {
			{ Rows = rows }
		}, v)
		menu:Select(frames[1])
	end
}