local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Signal = require(Packages.Signal)
local Janitor = require(Packages.Janitor)
local DropDownTemplate = ReplicatedStorage.Assets.UI.Templates.DropDownTemplate
local DropDownUtil = {}
DropDownUtil.__index = DropDownUtil

function DropDownUtil:ToggleMenu(flag: boolean?)
	local visible = flag or not self.DropDown.Menu.Visible
	self.DropDown.Menu.Visible = visible
end

function DropDownUtil:CleanOptions()
	for _, option in self.Options do
		option:Destroy()
	end

	self.Options = {}
end

function DropDownUtil:SetLabel(text)
	self.DropDown.Toggle.Label.Text = text
end

function DropDownUtil:AddOption(text: string, callback, _: number?, flag: boolean?)
	local clone = self.DropDown.Menu.ScrollingFrame.Template:Clone()
	clone.Visible = true
	clone.TextLabel.Text = text
	clone.Activated:Connect(function()
		self:SetLabel(text)
		callback(flag)
		self:ToggleMenu(false)
	end)

	if flag then
		clone:SetAttribute("Default", true)
	end

	clone.Parent = self.ScrollingFrame
	table.insert(self.Options, clone)
end

function DropDownUtil:Destroy()
	self.Janitor:Cleanup()
end

function DropDownUtil.new()
	local object = setmetatable({}, DropDownUtil)
	object.MenuSwapped = Signal.new()
	object.Janitor = Janitor.new()
	object.DropDown = DropDownTemplate:Clone()
	object.Janitor:Add(object.DropDown)
	object.ScrollingFrame = object.DropDown.Menu.ScrollingFrame
	object.Options = {}
	object.Janitor:Add(object.DropDown.Toggle.Activated:Connect(function()
		object:ToggleMenu()
	end), "Disconnect")
	return object
end

return DropDownUtil