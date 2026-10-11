local LocalPlayer = game.Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
local changeMakeupOrder = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ChangeMakeupOrder")
local scriptTemplates = changeMakeupOrder:WaitForChild("ScriptTemplates")
local main = changeMakeupOrder:WaitForChild("Main")
local scrollingFrame = main:WaitForChild("ScrollingFrame")
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local joined = nil

function CreateButtons()
	Clear()
	local descendants = LocalPlayer.Character.Humanoid:GetAppliedDescription():QueryDescendants("MakeupDescription")

	for _, descendant in pairs(descendants) do
		local clone = scriptTemplates.ImageButton:Clone()
		clone.LayoutOrder = -descendant.Order
		clone.Name = descendant.AssetId
		clone.ItemImage.Image = "rbxthumb://type=Asset&id=" .. descendant.AssetId .. "&w=150&h=150"
		clone:SetAttribute("AssetId", descendant.AssetId)
		CollectionService:AddTag(clone, script:GetFullName())
		clone.Parent = scrollingFrame
	end

	table.sort(descendants, function(a, b)
		return (a.Order or 0) < (b.Order or 0)
	end)
	local assetIds = {}

	for _, descendant in ipairs(descendants) do
		table.insert(assetIds, (tostring(descendant.AssetId)))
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
		local order = {}
		local assetIds = {}

		for k, v in pairs(tagged) do
			order[v:GetAttribute("AssetId")] = k
			assetIds[k] = tostring(v:GetAttribute("AssetId"))
		end

		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "UpdateMakeupOrder",
			Order = order
		})
		local joined2 = table.concat(assetIds, ",")

		if joined2 ~= joined then
			joined = joined2
			Analytics.Log("ItemsReordered", {
				Type = "Makeup",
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

local changeMakeupOrder2 = holder:WaitForChild("Main"):WaitForChild("Catalog"):WaitForChild("BottomRightButtons"):WaitForChild("ChangeMakeupOrder")
changeMakeupOrder2.Activated:Connect(function()
	ToggleOpen()
end)
changeMakeupOrder2:GetPropertyChangedSignal("Visible"):Connect(function()
	if not changeMakeupOrder2.Visible then
		ToggleOpen(false)
	end
end)