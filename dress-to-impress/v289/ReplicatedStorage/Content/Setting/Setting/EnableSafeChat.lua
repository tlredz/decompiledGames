local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local parentModule = require(script.Parent)
local Selection = require(Content.Selection)
return parentModule.new({
	Id = script.Name,
	DisplayName = "Show SafeChat",
	Layout = 3,
	Metadata = {
		Selections = {
			Selection.new({
				Name = "Hide",
				Metadata = { LayoutOrder = 1 }
			}),
			Selection.new({
				Name = "Show",
				Metadata = { LayoutOrder = 2, Default = true }
			})
		}
	},
	OnChange = function(_, _, _: string) end,
	Type = parentModule.Type.ListSelection
})