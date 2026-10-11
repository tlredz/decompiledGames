local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)

if CatalogCategories.Valentines.VisibilityCriteria() then
	script.Parent.CategoryPage.Preppy.Visible = false
	script.Parent.CategoryPage.Valentines.Visible = true
	script.Parent.CategoryPage2.Christmas.Visible = false
	script.Parent.CategoryPage2.Preppy.Visible = true
end