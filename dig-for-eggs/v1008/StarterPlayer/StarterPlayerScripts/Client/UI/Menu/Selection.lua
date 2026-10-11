local GuiService = game:GetService("GuiService")
local InputMode = require(script.Parent.Parent:WaitForChild("InputMode"))
local Selection = {}
Selection.__index = Selection

local function clear(gui) -- 2 equivalent calls inferred from this helper
	local selectedObject = GuiService.SelectedObject

	if selectedObject and selectedObject:IsDescendantOf(gui) then
		GuiService.SelectedObject = nil
	end
end

local function usable(parent, gui)
	if not (parent and parent.Selectable and parent:IsDescendantOf(gui)) then
		return false
	end

	while parent and parent ~= gui do
		if parent:IsA("GuiObject") and not parent.Visible then
			return false
		else
			parent = parent.Parent
		end
	end

	return true
end

function Selection:Select(fallback)
	self.Target = fallback

	if not self.Gui.Enabled then
		return
	end

	if InputMode.get() == Enum.PreferredInput.Gamepad then
		local v = GuiService

		if not usable(fallback, self.Gui) then
			if usable(self.Fallback, self.Gui) then
				fallback = self.Fallback
			else
				fallback = nil
			end
		end

		v.SelectedObject = fallback
	else
		clear(self.Gui) -- inferred equivalent call
	end
end

function Selection.new(gui, p)
	local object = setmetatable({ Gui = gui, Fallback = p, Target = p, Connection = nil }, Selection)
	object.Connection = InputMode.Changed:Connect(function()
		object:Select(object.Target)
	end)
	return object
end

function Selection:Clear()
	clear(self.Gui) -- inferred equivalent call
	self.Target = nil
end

function Selection:Destroy()
	self:Clear()

	if self.Connection then
		self.Connection:Disconnect()
		self.Connection = nil
	end
end

return Selection