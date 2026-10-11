local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("CollectionService")
require(game.ReplicatedStorage.Utilities.Sound)
require(ReplicatedStorage.Packages.Signal)
local colorWindow = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Color Window")
local EditorMenuUtil = require(ReplicatedStorage.Utilities.EditorMenuUtil)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
return {
	Load = function(_, callback)
		local maid = Janitor.new()
		local v = EditorMenuUtil.new({
			["Custom Palette"] = {
				Default = true,
				LayoutOrder = 1,
				ButtonText = "",
				Properties = {
					PaletteColor = {
						LayoutOrder = 1,
						Alias = "Palette Color",
						Type = "ColorPicker",
						Default = Color3.fromRGB(255, 246, 240)
					}
				}
			}
		})
		maid:Add(v, "Destroy")
		maid:Add(v.ValueChanged:Connect(function(_, _, p)
			callback(p)
		end), "Disconnect")
		v.Frame.Parent = colorWindow
		v.Frame.Toggle:Destroy()
		v.Ovre.Left:Destroy()
		v.Frame.Position = UDim2.new(0, 0, 0.5, 0)
		v.Frame.Size = UDim2.new(0.386, 0, 0.569, 0)
		v.Frame.AnchorPoint = Vector2.new(0, 0.5)
		v:RequestColor(v.Inputs["Custom Palette"].PaletteColor, nil, {}, true)
		v:ToggleColorPicker(true, "Custom Palette", v.Sections, true)
		v.Frame.Visible = true
		return maid, v
	end
}