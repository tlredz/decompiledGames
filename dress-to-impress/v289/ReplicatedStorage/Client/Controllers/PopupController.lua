local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local Spring = require(ReplicatedStorage.LocalModules.Spring)
local Player = require(ReplicatedStorage.Utilities.Player)
local playerGui = Player.GetPlayerGui()
local Popup = ReplicatedStorage.Assets.UI.Templates.Popup
local popups = playerGui:WaitForChild("Popups")
local PopupController = { Name = "PopupController" }
local v = {
	Teleport = {
		buttonTxt = { Close = "Teleport" },
		buttonAmount = 1
	}
}

function PopupController.Init(_) end

function PopupController.Start(_) end

function PopupController.Prompt(_, text: string, p: string, duration: number?, callback)
	local v2 = v[p]

	if not v2 then
		return
	end

	local clone = Popup:Clone()
	clone.LayoutOrder = 0
	clone.Content.TextLabel.Text = text

	for k, text2 in pairs(v2.buttonTxt) do
		clone.Content.Options[k].Label.Text = text2
	end

	clone.Content.Options.Accept.Visible = v2.buttonAmount > 1

	if v2.buttonAmount > 1 then
		ButtonHandler(clone.Content.Options.Accept, callback)
	end

	ButtonHandler(clone.Content.Options.Close, function()
		if v2.buttonAmount == 1 then
			callback()
		end

		PopupController:ClosePopup(clone)
	end)
	clone.Parent = popups:FindFirstChild("Container")
	task.wait(0.05)
	Spring.target(clone.Content, 1, 3, { Position = UDim2.fromScale(0.025, 0.5) })

	if duration then
		task.delay(duration, function()
			PopupController:ClosePopup(clone)
		end)
	end

	return clone
end

function PopupController:ClosePopup(instance)
	Spring.target(instance:FindFirstChild("Content"), 1, 3, {
		Position = UDim2.fromScale(0.025, 0.5)
	})
	task.wait(0.2)
	instance:Destroy()
end

return PopupController