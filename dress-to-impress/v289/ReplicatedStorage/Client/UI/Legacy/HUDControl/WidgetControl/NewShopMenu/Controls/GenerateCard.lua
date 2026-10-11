local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Controllers = ReplicatedStorage.Client.Controllers
local Shop = ReplicatedStorage.Assets.UI.Templates.Shop
local SeasonController = require(Controllers.SeasonController)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local Currency = SeasonController.Current.Currency
return function(data)
	local clone

	if data.Currency and data.Currency == Currency then
		clone = Shop.ItemTemplateSeasonal:Clone()
		clone.LayoutOrder = -1000000 + data.Price
	else
		clone = Shop.ItemTemplate:Clone()

		if data.Metadata and data.Metadata.LayoutOrder then
			clone.LayoutOrder = -data.Metadata.LayoutOrder
		end
	end

	clone.ItemName.Text = data.Aliases and data.Aliases[1] or data.Name

	if typeof(data.Render) == "table" and #data.Render >= 3 then
		local clone2 = Shop.RenderOptionsTemplate:Clone()
		clone2.Parent = clone.Icon
		local renderOptionButtonTemplate = Shop.RenderOptionButtonTemplate

		for i, _ in ipairs(data.Render) do
			if i == 1 then
				continue
			end

			local clone3 = renderOptionButtonTemplate:Clone()
			clone3.Parent = clone2
			clone3.Image = data.Render[i]
			local v = i
			clone3.Activated:Connect(function()
				Sound.byName("Click")({ Parent = workspace })

				for _, button in ipairs(clone2:GetChildren()) do
					if not button:IsA("ImageButton") then
						continue
					end

					button.UIStroke.Color = Color3.fromRGB(255, 255, 255)
					button.UIStroke.Transparency = 0.5
				end

				clone3.UIStroke.Color = Color3.fromRGB(244, 75, 204)
				clone3.UIStroke.Transparency = 0
				clone.Icon.Image = data.Render[v]
			end)
		end
	else
		clone.Icon.Image = typeof(data.Render) == "table" and data.Render[2] or data.Render
	end

	clone.Name = data.Name
	return clone
end