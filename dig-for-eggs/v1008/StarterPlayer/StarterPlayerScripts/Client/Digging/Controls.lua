local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local UI = require(script.Parent.Parent.UI)
local PlotIncomeNotice = require(script.Parent.PlotIncomeNotice)
local Events = require(script.Parent.Parent.Announcements.Events)
local FrenzyGuide = require(script.Parent.FrenzyGuide)
local GuideTargets = require(script.Parent.Parent.UI.GuideTargets)
local v = {
	Surface = { Text = "SURFACE", Tone = "Purple", Icon = UI.HudIcons.Surface, Order = 3 },
	Plot = { Text = "PLOT", Tone = "Gold", Icon = UI.HudIcons.Plot, Order = 1 },
	Sell = { Text = "SELL", Tone = "Green", Icon = UI.HudIcons.Sell, Order = 2 },
	DigSite = { Text = "DIG SITE", Tone = "Blue", Icon = UI.HudIcons.DigSite, Order = 3 }
}
return {
	new = function(callback)
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		local digControls = playerGui:FindFirstChild("DigControls")

		if digControls then
			digControls:Destroy()
		end

		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "DigControls"
		screenGui.ResetOnSpawn = false
		screenGui.IgnoreGuiInset = false
		local sibling = Enum.ZIndexBehavior.Sibling
		screenGui.DisplayOrder = 10
		screenGui.ZIndexBehavior = sibling
		screenGui.Parent = playerGui
		local frame = Instance.new("Frame")
		local vector = Vector2.new(0.5, 0)
		frame.Name = "Travel"
		frame.BackgroundTransparency = 1
		frame.AnchorPoint = vector
		local udim = UDim2.fromScale(0.5, 0.012)
		local size = UI.HudButtons.size(UDim2.fromScale(0.375, 1))
		frame.Position = udim
		frame.Size = size
		frame.Parent = screenGui
		local guiInset, v2 = GuiService:GetGuiInset()
		local v3 = (1920 - guiInset.X - v2.X) * 0.375
		local v4 = (1080 - guiInset.Y - v2.Y) * (7 / 135)
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		local aspectRatio = v3 / v4
		local fitWithinMaxSize = Enum.AspectType.FitWithinMaxSize
		uiAspectRatioConstraint.AspectRatio = aspectRatio
		uiAspectRatioConstraint.AspectType = fitWithinMaxSize
		uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Width
		uiAspectRatioConstraint.Parent = frame
		local v5 = PlotIncomeNotice.new(frame)
		local v6 = nil
		local flag = nil

		local function available(p) -- 3 equivalent calls inferred from this helper
			return v6 ~= nil and (p == "Plot" or p == "Sell" or p == v6)
		end

		local function activate(p)
			if not flag and available(p) then -- inferred equivalent call
				if UI.Menu.isAnyOpen() or GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() then
					return
				end

				callback(p)
			end
		end

		local buttons = {}

		for _, name in { "Plot", "Sell", "Surface", "DigSite" } do
			local v7 = v[name]
			local v8 = name
			local button = UI.Button.new({
				Parent = frame,
				Name = name,
				Text = v7.Text,
				Tone = v7.Tone,
				Icon = v7.Icon,
				Visible = false,
				LayoutOrder = v7.Order,
				Position = UDim2.fromScale(0.5 + (v7.Order - 2) * (211 / 600), 0.5),
				Size = UDim2.fromScale(89 / 300, 1),
				UseAspectRatio = false,
				GroupIconWithText = true,
				IconTextGap = name == "Surface" and 0.22 or nil,
				OnActivated = function()
					local v9 = v8

					if not flag then
						if not available(v9) then -- inferred equivalent call
							return
						end

						if not (UI.Menu.isAnyOpen() or GuiService.MenuIsOpen) then
							if UserInputService:GetFocusedTextBox() then
								return
							else
								callback(v9)
							end
						end
					end
				end
			})
			UI.HudButtons.applyStyle(button)
			buttons[name] = button
			GuideTargets.register("Travel" .. name, button)
			UI.ControllerMenu.register(name, button)
		end

		local v7 = FrenzyGuide.new(buttons.DigSite)
		local v8 = {
			Update = function(self, p, p2)
				if flag then
					return
				end

				screenGui.Enabled = not UI.Menu.isAnyOpen()
				Events.setAtDigSite(p2 ~= nil)
				v5:Update(p == "DigSite" and screenGui.Enabled)
				local v8

				if p == "DigSite" then
					v8 = p2 == nil
				else
					v8 = false
				end

				local v9 = v7:Update(v8)

				if p == v6 then
					if v9 then
						UI.ControllerMenu.refresh()
					end
				else
					v6 = p

					for k, v10 in buttons do
						local v11 = available(k) -- inferred equivalent call
						v10:SetVisible(v11)
						v10:SetEnabled(v11)
						local root = v10.Root
						local root2 = v10.Root
						root.NextSelectionLeft = nil
						root2.NextSelectionRight = nil
					end

					if v6 then
						buttons.Plot.Root.NextSelectionRight = buttons.Sell.Root
						local root = buttons.Sell.Root
						local root2 = buttons.Sell.Root
						local root3 = buttons.Plot.Root
						local root4 = buttons[v6].Root
						root.NextSelectionLeft = root3
						root2.NextSelectionRight = root4
						buttons[v6].Root.NextSelectionLeft = buttons.Sell.Root
						local v10

						if v6 == "Surface" then
							v10 = buttons.DigSite.Root
						else
							v10 = buttons.Surface.Root
						end

						if GuiService.SelectedObject == v10 then
							GuiService.SelectedObject = buttons[v6].Root
						end
					end

					UI.ControllerMenu.refresh()
				end
			end,
			Destroy = function(self)
				if flag then
					return
				end

				flag = true
				v5:Destroy()
				v7:Destroy()

				for _, v8 in buttons do
					v8:Destroy()
				end

				screenGui:Destroy()
			end
		}
		return (setmetatable(v8, {
			__call = function(_, ...)
				v8:Update(...)
			end
		}))
	end
}