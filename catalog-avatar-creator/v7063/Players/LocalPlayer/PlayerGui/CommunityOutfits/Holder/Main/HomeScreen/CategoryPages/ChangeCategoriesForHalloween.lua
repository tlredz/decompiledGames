local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local visibilityCriteria = CatalogCategories.Halloween.VisibilityCriteria()
local RunService = game:GetService("RunService")

if RunService:IsStudio() or visibilityCriteria then
	script.Parent.CategoryPage.Halloween.Visible = true
	script.Parent.CategoryPage.Summer.Visible = false
	script.Parent.CategoryPage2.Summer.Visible = true
	script.Parent.CategoryPage2.Halloween.Visible = false
end