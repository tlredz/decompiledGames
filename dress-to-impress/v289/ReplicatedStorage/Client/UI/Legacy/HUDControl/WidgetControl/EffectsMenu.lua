local EffectsMenu = {}
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local TweenController = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("TweenController"))
local PageControl = require(script.Parent.NewShopMenu.Controls.PageControl)
local Packs = require(script.Parent.NewShopMenu.Pages.Packs)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
require(ReplicatedStorage.Client.Controllers.NotificationController)
local Player = require(ReplicatedStorage.Utilities.Player)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Registry = require(ReplicatedStorage.Content.Item.Registry)
local Item = require(ReplicatedStorage.Content.Item.Item)
local LocalPlayer = Players.LocalPlayer
local playerGui = Player.GetPlayerGui()
local effects = playerGui:WaitForChild("HUD"):WaitForChild("Right"):WaitForChild("Bar"):WaitForChild("Effects")
local background = playerGui:WaitForChild("Shop"):WaitForChild("Background")
local widgets = playerGui:WaitForChild("Widgets")
local emotes = widgets:WaitForChild("Emotes")
local effects2 = widgets:WaitForChild("Effects")
local effectsConfirm = widgets:WaitForChild("EffectsConfirm")
effects2:SetAttribute("Active", false)
local close = effects2:WaitForChild("Close")
local template = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("Legacy"):WaitForChild("Effects"):WaitForChild("Template")
local remoteEvent = GetRemoteEvent("UseRunwayEvent")
local allWithType = Registry:GetAllWithType(Item.Type.Effect)
local v = DataController:WaitForMyReplica()
local flag = false
local name = ""

local function propmtUse() -- 1 equivalent call inferred from this helper
	if name == "" then
		return
	end

	effectsConfirm.TextLabel.Text = "WARNING: Runway Effects are set to HIDDEN. Are you sure you want to use " .. name .. " effect?"
	WidgetHandler.openUI(effectsConfirm)
end

local function populateEffects()
	for _, v2 in allWithType do
		local v3 = v.Data.RunwayEffectProps[v2.Name] or 0
		local clone = template:Clone()
		clone.Image = v2.Render[1]
		clone.Quantity.Text = "x" .. v3 .. ""
		clone.Name = v2.Name
		clone.Parent = effects2.ScrollingFrame
		clone.LayoutOrder = v2.InsertionOrder + (v3 > 0 and 0 or 1000)

		if v2.Name == "Poop" and v3 <= 0 then
			clone.Visible = false
		end

		local v4 = v2
		clone.Activated:Connect(function()
			if flag then
				return
			end

			v3 = v.Data.RunwayEffectProps[v4.Name] or 0

			if v3 > 0 then
				flag = true

				if LocalPlayer:GetAttribute("HideRunwayEffects") then
					name = v4.Name
					propmtUse() -- inferred equivalent call
				else
					remoteEvent:FireServer(v4.Name)
				end

				task.delay(0.75, function()
					flag = false
				end)
			else
				if v4.Name == "Poop" then
					return
				end

				WidgetHandler.openUI(background)
				Packs.GoTo:Fire("RunwayEffects")
				Packs.Opened:Fire()
				PageControl.swapPage("Packs")
			end
		end)
		TweenController.ButtonTween_Size(clone, 0.94, 1.1, clone.UIScale)
	end

	local function updateCanvasSize()
		local absoluteContentSize = effects2.ScrollingFrame.UIListLayout.AbsoluteContentSize
		local v2 = effects2.ScrollingFrame.UIPadding.PaddingTop.Offset + effects2.ScrollingFrame.UIPadding.PaddingBottom.Offset
		effects2.ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, absoluteContentSize.Y + v2)
	end
end

local function initUI()
	WidgetHandler.register(effects2, close, {
		start = UDim2.fromScale(0.805, 0.85),
		open = UDim2.fromScale(0.805, 0.562),
		ignore = true,
		damp = 1,
		frequency = 3,
		onClose = true
	})
	WidgetHandler.register(effectsConfirm, effectsConfirm.No, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5)
	})
	ButtonHandler(effectsConfirm.Yes, function()
		WidgetHandler.closeUI(effectsConfirm)

		if name ~= "" then
			remoteEvent:FireServer(name)
		end

		name = ""
	end)
	emotes:GetAttributeChangedSignal("Active"):Connect(function()
		if emotes:GetAttribute("Active") then
			WidgetHandler.closeUI(effects2)
		end
	end)
	ReplicatedStorage:GetAttributeChangedSignal("RoundState"):Connect(function()
		if ReplicatedStorage:GetAttribute("RoundState") == "Runway" then
			effects.Visible = true
			return
		end

		WidgetHandler.closeUI(effects2)
		effects.Visible = false
	end)
	effects.Visible = ReplicatedStorage:GetAttribute("RoundState") == "Runway"
	task.spawn(populateEffects)
	v:ListenToChange("RunwayEffectProps", function()
		for childName, runwayEffectProp in pairs(v.Data.RunwayEffectProps) do
			if not effects2.ScrollingFrame:FindFirstChild(childName) then
				continue
			end

			effects2.ScrollingFrame[childName].Quantity.Text = "x" .. runwayEffectProp

			if childName == "Poop" and runwayEffectProp <= 0 then
				effects2.ScrollingFrame.Poop.Visible = false
			end
		end
	end)
end

function EffectsMenu.Toggle()
	effects2:SetAttribute("Active", not effects2:GetAttribute("Active"))

	if effects2:GetAttribute("Active") then
		WidgetHandler.openUI(effects2)
	else
		WidgetHandler.closeUI(effects2)
	end
end

task.spawn(initUI)
return EffectsMenu