local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)

if CatalogCategories.Christmas.VisibilityCriteria() then
	script.Parent:WaitForChild("Animation Packs"):WaitForChild("CategoryName")
	script.Parent:WaitForChild("Clothing"):WaitForChild("CategoryName")
	script.Parent["Animation Packs"].CategoryName.Text = script.Parent.Clothing.CategoryName.Text
	script.Parent["Animation Packs"].Icon.Image = script.Parent.Clothing.Icon.Image
	script.Parent["Animation Packs"]:SetAttribute("CategoryName", script.Parent.Clothing:GetAttribute("CategoryName"))
	script.Parent["Animation Packs"]:SetAttribute(
		"SubcategoryName",
		script.Parent.Clothing:GetAttribute("SubcategoryName")
	)
	script.Parent.Clothing:SetAttribute("CategoryName", "Christmas")
	script.Parent.Clothing:SetAttribute("SubcategoryName", "All")
	script.Parent.Clothing.CategoryName.Text = "CHRISTMAS"
	script.Parent.Clothing.Icon.Image = "rbxassetid://6169034516"

	for _, guiObject in pairs(script.Parent:GetChildren()) do
		if not (guiObject:IsA("GuiObject") and guiObject:FindFirstChild("UIGradient") and guiObject:FindFirstChild("Icon")) then
			continue
		end

		if not guiObject.Icon:IsA("ImageLabel") then
			continue
		end

		guiObject.Icon.Visible = false
	end

	script.Parent.Clothing.Name = "Christmas"
	script.Parent["Animation Packs"].Name = "Clothing"
end