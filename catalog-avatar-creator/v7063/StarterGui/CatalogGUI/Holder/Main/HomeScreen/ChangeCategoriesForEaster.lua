local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local visibilityCriteria = CatalogCategories.Easter.VisibilityCriteria()

if os.time() <= 1776822144 then
	local clothing = script.Parent:WaitForChild("Clothing")
	clothing.Visible = false
	local makeup = script.Parent:WaitForChild("Makeup")
	makeup.Visible = true
elseif visibilityCriteria and script.Parent:WaitForChild("Clothing").Visible then
	script.Parent:WaitForChild("Animation Packs"):WaitForChild("CategoryName")
	script.Parent:WaitForChild("Clothing"):WaitForChild("CategoryName")
	script.Parent["Animation Packs"].CategoryName.Text = script.Parent.Clothing.CategoryName.Text
	script.Parent["Animation Packs"].Icon.Image = script.Parent.Clothing.Icon.Image
	script.Parent["Animation Packs"]:SetAttribute("CategoryName", script.Parent.Clothing:GetAttribute("CategoryName"))
	script.Parent["Animation Packs"]:SetAttribute(
		"SubcategoryName",
		script.Parent.Clothing:GetAttribute("SubcategoryName")
	)
	script.Parent.Clothing:SetAttribute("CategoryName", "Easter")
	script.Parent.Clothing:SetAttribute("SubcategoryName", "All")
	script.Parent.Clothing.CategoryName.Text = "EASTER"
	script.Parent.Clothing.Icon.Image = "rbxassetid://8406515325"
	script.Parent.Clothing.Name = "Easter"
	script.Parent["Animation Packs"].Name = "Clothing"
end