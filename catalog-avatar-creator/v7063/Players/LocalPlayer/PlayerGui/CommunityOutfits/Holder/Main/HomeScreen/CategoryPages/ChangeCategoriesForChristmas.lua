local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)

if CatalogCategories.Christmas.VisibilityCriteria() then
	script.Parent.CategoryPage.Preppy.Visible = false
	script.Parent.CategoryPage.Christmas.Visible = true
	script.Parent.CategoryPage2.Preppy.Visible = true
	script.Parent.CategoryPage2.Christmas.Visible = false
end