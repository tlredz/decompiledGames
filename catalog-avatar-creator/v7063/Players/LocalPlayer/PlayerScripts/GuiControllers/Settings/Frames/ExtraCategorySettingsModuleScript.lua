local LocalPlayer = game.Players.LocalPlayer
local catalogSettings = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Settings"):WaitForChild("Holder"):WaitForChild("Frames"):WaitForChild("CatalogSettings")
local SettingsBinder = require(script.Parent.Parent.SettingsBinder)
local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)

function ToggleCategoryButtonInCatalog(childName, visible)
	local waitForChild = LocalPlayer.PlayerGui.CatalogGUI.Holder.Main.Catalog.Categories.Main:WaitForChild(childName)
	waitForChild.Visible = visible
end

local children = {}

for _, child in pairs(catalogSettings:GetChildren()) do
	if child:GetAttribute("CategoryName") then
		table.insert(children, child)
	end
end

local lastTime = os.time()

for _, v in pairs(children) do
	local categoryName = v:GetAttribute("CategoryName")
	local catalogCategory = CatalogCategories[categoryName]

	if not catalogCategory then
		continue
	end

	if catalogCategory.VisibilityCriteria and catalogCategory.VisibilityCriteria() then
		v.Visible = false
		print("Event Category:", categoryName)
	else
		SettingsBinder:BindToggleButton(v, v.Name, function(p)
			task.defer(ToggleCategoryButtonInCatalog, categoryName, p)

			if os.time() - lastTime >= 10 then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(categoryName .. " category is now " .. (p and "enabled" or "disabled") .. " in Catalog")
			end
		end)
	end
end

return true