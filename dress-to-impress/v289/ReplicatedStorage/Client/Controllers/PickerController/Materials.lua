local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local Content = ReplicatedStorage.Content
local Sound = require(game.ReplicatedStorage.Utilities.Sound)
local Signal = require(ReplicatedStorage.Packages.Signal)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local ClothingMaterials = require(ReplicatedStorage.Content:WaitForChild("ClothingMaterials"))
local Registry = require(Content.Marketplace.Gamepass.Registry)
local LocalPlayer = game.Players.LocalPlayer
local colorWindow = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Color Window")
local Materials = { MaterialChanged = Signal.new() }
local v = Registry:Get("Materials +")
local sections = colorWindow:WaitForChild("Main"):WaitForChild("Sections")
local default = sections.ClothingMaterial:WaitForChild("ScrollingFrame"):WaitForChild("Default")

function Materials.CheckForGamepassUnlock(_)
	local v2 = DataController:WaitForMyReplica()

	if table.find(v2.Data.OwnedPasses, v.GamepassId) then
		for _, child in sections.ClothingMaterial.ScrollingFrame:GetChildren() do
			if not child:FindFirstChild("Locked", true) then
				continue
			end

			local locked = child:FindFirstChild("Locked", true)
			locked.Visible = false
		end
	end
end

local function load()
	local v2 = DataController:WaitForMyReplica()

	for k, clothingMaterial in pairs(ClothingMaterials) do
		local clone = default:Clone()
		clone.Button.TextLabel.Text = clothingMaterial.Name
		clone.Parent = sections.ClothingMaterial.ScrollingFrame
		clone.LayoutOrder = clothingMaterial.Order

		if clothingMaterial.Gamepass then
			clone.Button.Locked.Visible = not table.find(v2.Data.OwnedPasses, v.GamepassId)
		end

		local v3 = clothingMaterial
		local v4 = k
		clone.Button.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })

			if v3.Gamepass and not table.find(v2.Data.OwnedPasses, v.GamepassId) then
				MarketplaceService:PromptGamePassPurchase(LocalPlayer, v.GamepassId)
			else
				Materials.MaterialChanged:Fire(v4)
			end
		end)
	end

	default.Button.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		Materials.MaterialChanged:Fire(nil)
	end)
	sections.ClothingMaterial.ScrollingFrame.ChildAdded:Connect(function()
		sections.ClothingMaterial.ScrollingFrame.CanvasSize = UDim2.fromOffset(
			0,
			sections.ClothingMaterial.ScrollingFrame.UIGridLayout.AbsoluteContentSize.Y
		)
	end)
	sections.ClothingMaterial.ScrollingFrame.CanvasSize = UDim2.fromOffset(
		0,
		sections.ClothingMaterial.ScrollingFrame.UIGridLayout.AbsoluteContentSize.Y
	)
end

task.spawn(load)
return Materials