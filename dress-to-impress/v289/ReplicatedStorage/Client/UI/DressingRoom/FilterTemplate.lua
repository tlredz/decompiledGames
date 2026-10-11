local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local filterTemplate = ReplicatedStorage.Assets.UI.Templates.DressingRoom.FilterTemplate
local Fusion = require(Packages.Fusion)
local Button = require(ReplicatedStorage.Client.UI.Common.Button)
local color = Color3.fromRGB(255, 111, 231)
local color2 = Color3.fromRGB(255, 255, 255)
local Computed = Fusion.Computed
local Hydrate = Fusion.Hydrate

local function FilterTemplate(data)
	return Button(Hydrate((filterTemplate:Clone()))({
		Name = `{data.filterType}Filter`,
		Image = data.filterIcon,
		ImageColor3 = Computed(function()
			return data.isSelected:get() and color or color2
		end)
	}), {
		resizeOnInteraction = true,
		onActivated = function()
			local v = not data.isSelected:get()
			data.onSelected(v)
		end
	})
end

return FilterTemplate