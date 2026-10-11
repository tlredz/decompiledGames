local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
game:GetService("Lighting")
local Content = ReplicatedStorage.Content
local parentModule = require(script.Parent)
local Selection = require(Content.Selection)
local v = {
	Low = { RenderRadius = 42 },
	Medium = { RenderRadius = 62 },
	High = { RenderRadius = 95 }
}
return parentModule.new({
	Id = "RenderRadius",
	DisplayName = "Clothing Distance",
	Layout = 0,
	Metadata = {
		Selections = {
			Selection.new({
				Name = "Low",
				Metadata = { LayoutOrder = 1 }
			}),
			Selection.new({
				Name = "Medium",
				Metadata = { LayoutOrder = 2, Default = true }
			}),
			Selection.new({
				Name = "High",
				Metadata = { LayoutOrder = 3 }
			})
		}
	},
	OnChangeLocal = function(_, value: string)
		Players.LocalPlayer:SetAttribute("RenderRadius", v[value or "Medium"].RenderRadius)
	end,
	Type = parentModule.Type.ListSelection
})