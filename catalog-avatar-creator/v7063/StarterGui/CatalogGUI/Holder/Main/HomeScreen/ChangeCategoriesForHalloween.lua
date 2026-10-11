local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)

if CatalogCategories.Halloween.VisibilityCriteria() then
	script.Parent:WaitForChild("Animation Packs"):WaitForChild("CategoryName")
	script.Parent:WaitForChild("Clothing"):WaitForChild("CategoryName")
	script.Parent["Animation Packs"].CategoryName.Text = script.Parent.Clothing.CategoryName.Text
	script.Parent["Animation Packs"].Icon.Image = script.Parent.Clothing.Icon.Image
	script.Parent["Animation Packs"]:SetAttribute("CategoryName", script.Parent.Clothing:GetAttribute("CategoryName"))
	script.Parent["Animation Packs"]:SetAttribute(
		"SubcategoryName",
		script.Parent.Clothing:GetAttribute("SubcategoryName")
	)
	script.Parent.Clothing:SetAttribute("CategoryName", "Halloween")
	script.Parent.Clothing:SetAttribute("SubcategoryName", nil)
	script.Parent.Clothing.CategoryName.Text = "HALLOWEEN"
	script.Parent.Clothing.Icon.Image = "rbxassetid://267774031"

	for _, guiObject in pairs(script.Parent:GetChildren()) do
		if not (guiObject:IsA("GuiObject") and guiObject:FindFirstChild("UIGradient")) then
			continue
		end

		if
			string.match(guiObject.Name, "Featured")
			or string.match(guiObject.Name, "Hair")
			or string.match(guiObject.Name, "Favorites")
			or string.match(guiObject.Name, "Faces")
		then
			guiObject.UIGradient.Color = script.HalloweenPurpleUIGradient.Color
		else
			guiObject.UIGradient.Color = script.HalloweenOrangeUIGradient.Color
		end

		if not (guiObject:FindFirstChild("Icon") and guiObject.Icon:IsA("ImageLabel")) then
			continue
		end

		guiObject.Icon.ImageColor3 = Color3.fromRGB(0, 0, 0)
		guiObject.Icon.Visible = false
	end

	script.Parent.Clothing.Name = "Halloween"
	script.Parent["Animation Packs"].Name = "Clothing"
end