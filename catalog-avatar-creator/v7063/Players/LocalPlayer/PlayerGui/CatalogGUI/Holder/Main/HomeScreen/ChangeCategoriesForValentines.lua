local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local visibilityCriteria = CatalogCategories.Valentines.VisibilityCriteria()
local RunService = game:GetService("RunService")
RunService:IsStudio()

if visibilityCriteria then
	script.Parent:WaitForChild("Animation Packs"):WaitForChild("CategoryName")
	script.Parent:WaitForChild("Clothing"):WaitForChild("CategoryName")
	script.Parent["Animation Packs"].CategoryName.Text = script.Parent.Clothing.CategoryName.Text
	script.Parent["Animation Packs"].Icon.Image = script.Parent.Clothing.Icon.Image
	script.Parent["Animation Packs"]:SetAttribute("CategoryName", script.Parent.Clothing:GetAttribute("CategoryName"))
	script.Parent["Animation Packs"]:SetAttribute(
		"SubcategoryName",
		script.Parent.Clothing:GetAttribute("SubcategoryName")
	)
	script.Parent.Clothing:SetAttribute("CategoryName", "Valentines")
	script.Parent.Clothing:SetAttribute("SubcategoryName", "All")
	script.Parent.Clothing.CategoryName.Text = "VALENTINES"
	script.Parent.Clothing.Icon.Image = "rbxassetid://241778280"
	script.Parent.Clothing.Icon.ImageTransparency = 0.8
	script.Parent.Accessories.UIGradient.Color = script.Parent.Clothing.UIGradient.Color
	script.Parent.Clothing.UIGradient.Color = script.UIGradient.Color
	script.Parent.Clothing.Name = "Valentines"
	script.Parent["Animation Packs"].Name = "Clothing"
end