local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)

if CatalogCategories["St. Patricks"].VisibilityCriteria() then
	script.Parent.CategoryPage.Preppy.Visible = false
	script.Parent.CategoryPage.StPatricks.Visible = true
	script.Parent.CategoryPage2.Preppy.Visible = true
	script.Parent.CategoryPage2.Christmas.Visible = false
end