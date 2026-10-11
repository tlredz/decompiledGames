local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Menu = require(script.Parent.Parent.UI.Menu)
local PopupCursor = require(script.Parent.Parent.UI.PopupCursor)
return {
	bind = function(object)
		local screen = PopupCursor.screen("SettingsDropdownCursor")
		local v = { Dismissible = true, IsOpen = false }

		function v:Hide()
			object:deselect("Menu")
		end

		object.toggled:Connect(function(p)
			if p and not Menu.acquire(v) then
				object:deselect("Menu")
				return
			end

			local v2 = screen
			v.IsOpen = p
			v2.Enabled = p

			if not p then
				Menu.release(v)
			end
		end)
		ContextActionService:BindActionAtPriority("SettingsDropdownBack", function(_, p)
			if v.IsOpen and not GuiService.MenuIsOpen then
				if p == Enum.UserInputState.Begin then
					v:Hide()
				end

				return Enum.ContextActionResult.Sink
			else
				return Enum.ContextActionResult.Pass
			end
		end, false, 3000, Enum.KeyCode.ButtonB)
		GuiService.MenuOpened:Connect(function()
			v:Hide()
		end)
	end
}