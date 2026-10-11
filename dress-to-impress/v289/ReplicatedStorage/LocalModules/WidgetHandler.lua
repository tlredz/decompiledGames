local WidgetHandler = {}
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Spring = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local blurEffect = Instance.new("BlurEffect")
blurEffect.Size = 0
blurEffect.Parent = Lighting
local v = {}
local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function getWidgetEntryByName(p)
	for k, v2 in v do
		if k.Name == p then
			return v2
		end
	end
end

function WidgetHandler:register(p, data)
	if not v[self] then
		v[self] = {
			gui = self,
			startPos = data.start,
			openPos = data.open,
			stateManager = Instance.new("BindableEvent"),
			subWidgets = {},
			blur = data.blur ~= nil,
			locked = false,
			isOpen = false,
			hideOnClose = data.onClose or false,
			ignoreClose = data.ignore or false,
			damp = data.damp or 1,
			frequency = data.frequency or 4,
			openFunction = data.openFunction
		}

		if data.open then
			v[self].openTween = TweenService:Create(self, tweenInfo, { Position = data.open })
		end

		if data.start then
			v[self].closeTween = TweenService:Create(self, tweenInfo, { Position = data.start })
		end

		v[self].gui:SetAttribute("Active", false)
		v[self].stateManager.Event:Connect(function()
			if not v[self].isOpen then
				WidgetHandler.closeUI(self)
			end
		end)

		if p then
			ButtonHandler(p, function()
				WidgetHandler.closeUI(self)
			end)
		end

		if data.start then
			self.Position = data.start
		end

		if data.onClose then
			self.Visible = false
		else
			self.Visible = true
		end

		game.UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if not gameProcessed and input.KeyCode == Enum.KeyCode.ButtonB then
				WidgetHandler.closeUI(self)
			end
		end)
	end
end

function WidgetHandler.openUI(gui, flag: boolean)
	local v2 = v[gui]
	local v3

	if typeof(gui) == "string" then
		for k, v4 in v do
			if k.Name ~= gui then
				continue
			end

			v3 = v4
			break
		end

		gui = v3.gui
	else
		v3 = v2
	end

	if v3 then
		print(v3)

		if not v3.ignoreClose then
			for k, v4 in v do
				if k == gui or v4.ignoreClose then
					continue
				end

				WidgetHandler.closeUI(k)
			end
		end

		v3.gui.Visible = true
		v3.gui:SetAttribute("Active", true)

		if v3.openFunction then
			v3.openFunction()
		end

		if v3.closeTween then
			v3.closeTween:Pause()
		end

		if v3.openTween then
			v3.openTween:Play()
		end

		if v3.blur and not flag then
			Spring.target(blurEffect, 1, 3.5, { Size = 25 })
			Spring.target(workspace.Camera, 1, 3.5, { FieldOfView = 50 })
		end
	end
end

function WidgetHandler.closeUI(value)
	local v2 = v[value]
	local v3

	if typeof(value) == "string" then
		for k, v4 in v do
			if k.Name ~= value then
				continue
			end

			v3 = v4
			break
		end

		local _gui = v3.gui
	else
		v3 = v2
	end

	if v3 then
		v3.gui:SetAttribute("Active", false)

		if v3.hideOnClose then
			v3.gui.Visible = false
		end

		if v3.openTween then
			v3.openTween:Pause()
		end

		if v3.closeTween then
			v3.closeTween:Play()
		end

		if not v3.ignoreClose and v3.blur then
			Spring.target(blurEffect, 1, 3.5, { Size = 0 })
			Spring.target(workspace.Camera, 1, 3.5, { FieldOfView = 70 })
		end
	end
end

function WidgetHandler.toggleUI(instance)
	if not v[instance] then
		return
	end

	instance:SetAttribute("Active", not instance:GetAttribute("Active"))

	if instance:GetAttribute("Active") then
		WidgetHandler.openUI(instance)
	else
		WidgetHandler.closeUI(instance)
	end
end

function WidgetHandler.getWidget(p)
	return v[p]
end

return WidgetHandler