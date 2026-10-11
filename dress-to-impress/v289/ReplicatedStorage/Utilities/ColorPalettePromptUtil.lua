game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Client = ReplicatedStorage.Client
local Utilities = ReplicatedStorage.Utilities
local Packages = ReplicatedStorage.Packages
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local ButtonHandler = require(ReplicatedStorage.LocalModules.ButtonHandler)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local Prompt = ReplicatedStorage.Assets.UI.Templates.ColorPicker.ColorPalette.Prompt
local remoteEvent = GetRemoteEvent("ColorPaletteEvent")
local ColorPalettePromptUtil = {}
ColorPalettePromptUtil.__index = ColorPalettePromptUtil
local v = {
	Export = "Do you want to export this color palette?",
	Import = "Do you want to import this color palette?",
	Rename = "Do you want to rename this color palette?",
	Delete = "Do you want to delete this color palette?"
}

function ColorPalettePromptUtil:PromptUser(promptType: string, guid: string, newName: string?)
	self.PromptType = promptType
	self.Prompt.Desc.Text = v[promptType]
	self.GUID = guid
	self.NewName = newName
	WidgetHandler.openUI(self.Prompt)
end

function ColorPalettePromptUtil.new()
	local object = setmetatable({}, ColorPalettePromptUtil)
	object.Prompt = Prompt:Clone()
	WidgetHandler.register(object.Prompt, object.Prompt.Options.Cancel, {
		start = UDim2.fromScale(0.5, -1.5),
		open = UDim2.fromScale(0.5, 0.5)
	})
	object.PromptType = ""
	object.GUID = ""
	object.NewName = nil
	ButtonHandler(object.Prompt.Options.Confirm, function()
		WidgetHandler.closeUI(object.Prompt)
		local v2 = object.NewName ~= nil and { GUID = object.GUID, Name = object.NewName } or object.GUID
		remoteEvent:FireServer(object.PromptType, v2)
		object.PromptType = ""
		object.GUID = ""
		object.NewName = nil
	end)
	return object
end

return ColorPalettePromptUtil