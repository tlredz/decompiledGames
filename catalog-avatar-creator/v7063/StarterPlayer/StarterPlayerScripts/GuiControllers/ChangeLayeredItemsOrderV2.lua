local LocalPlayer = game.Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
local changeLayeredItemsOrderV2 = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ChangeLayeredItemsOrderV2")
local scriptTemplates = changeLayeredItemsOrderV2:WaitForChild("ScriptTemplates")
local main = changeLayeredItemsOrderV2:WaitForChild("Main")
local scrollingFrame = main:WaitForChild("ScrollingFrame")
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local joined = nil

function CreateButtons()
	Clear()
	local accessories = LocalPlayer.Character.Humanoid:GetAppliedDescription():GetAccessories(false)

	for _, accessory in pairs(accessories) do
		local clone = scriptTemplates.ImageButton:Clone()
		clone.LayoutOrder = -accessory.Order
		clone.Name = accessory.AssetId
		clone.ItemImage.Image = "rbxthumb://type=Asset&id=" .. accessory.AssetId .. "&w=150&h=150"
		clone:SetAttribute("AssetId", accessory.AssetId)
		CollectionService:AddTag(clone, script:GetFullName())
		clone.Parent = scrollingFrame
	end

	table.sort(accessories, function(a, b)
		return (a.Order or 0) < (b.Order or 0)
	end)
	local assetIds = {}

	for _, accessory in ipairs(accessories) do
		table.insert(assetIds, (tostring(accessory.AssetId)))
	end

	joined = table.concat(assetIds, ",")
	scrollingFrame:SetAttribute("Order", nil)
	scrollingFrame:SetAttribute("Reordering", nil)
end

function Clear()
	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v:Destroy()
	end
end

scrollingFrame:GetAttributeChangedSignal("Reordering"):Connect(function()
	if not scrollingFrame:GetAttribute("Reordering") then
		local tagged = CollectionService:GetTagged(script:GetFullName())
		table.sort(tagged, function(a, b)
			return a.AbsolutePosition.Y > b.AbsolutePosition.Y
		end)
		local v = {}
		local assetIds = {}

		for k, v2 in pairs(tagged) do
			v[v2:GetAttribute("AssetId")] = k
			assetIds[k] = tostring(v2:GetAttribute("AssetId"))
		end

		local accessories = LocalPlayer.Character.Humanoid:GetAppliedDescription():GetAccessories(false)

		for _, accessory in pairs(accessories) do
			accessory.Order = v[accessory.AssetId]
		end

		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "SetLayeredAccessories",
			LayeredAccessories = accessories
		})
		local joined2 = table.concat(assetIds, ",")

		if joined2 ~= joined then
			joined = joined2
			Analytics.Log("ItemsReordered", {
				Type = "LayeredClothing",
				Items = Analytics.Bucket(#tagged)
			})
		end
	end
end)
scrollingFrame:GetAttributeChangedSignal("Reordering"):Connect(function()
	local reordering = scrollingFrame:GetAttribute("Reordering")

	for _, button in pairs(scrollingFrame:GetChildren()) do
		if not button:IsA("ImageButton") then
			continue
		end

		if reordering == nil then
			button.AutoButtonColor = true
			button.ItemImage.ImageTransparency = 0
			button.BackgroundColor3 = scriptTemplates.ImageButton.BackgroundColor3
		else
			button.AutoButtonColor = false

			if button.Name == reordering then
				button.ItemImage.ImageTransparency = 0
				button.BackgroundColor3 = Color3.fromRGB(104, 108, 112)
			else
				button.ItemImage.ImageTransparency = 0.5
			end
		end
	end
end)
local visible = false

function ToggleOpen(p)
	if p == nil then
		visible = not visible
	else
		visible = p
	end

	main.Visible = visible

	if visible then
		CreateButtons()
	else
		Clear()
	end
end

local holder = LocalPlayer.PlayerGui:WaitForChild("CatalogGUI"):WaitForChild("Holder")
holder:GetPropertyChangedSignal("Visible"):Connect(function()
	if not holder.Visible then
		ToggleOpen(false)
	end
end)

local function OnCharacterAdded(instance)
	instance:WaitForChild("Humanoid").ApplyDescriptionFinished:Connect(function(_)
		if not scrollingFrame:GetAttribute("Reordering") then
			CreateButtons()
		end
	end)
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	task.defer(OnCharacterAdded, LocalPlayer.Character)
end

local changeLayeredItemsOrder = holder:WaitForChild("Main"):WaitForChild("Catalog"):WaitForChild("BottomRightButtons"):WaitForChild("ChangeLayeredItemsOrder")
changeLayeredItemsOrder.Activated:Connect(function()
	ToggleOpen()
end)
changeLayeredItemsOrder:GetPropertyChangedSignal("Visible"):Connect(function()
	if not changeLayeredItemsOrder.Visible then
		ToggleOpen(false)
	end
end)