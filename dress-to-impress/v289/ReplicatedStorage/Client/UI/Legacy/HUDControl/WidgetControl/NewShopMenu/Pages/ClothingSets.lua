local ClothingSets = {}
game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InventoryUtil = require(ReplicatedStorage.Utilities.InventoryUtil)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local SearchControl = require(script.Parent.Parent.Controls.SearchControl)
local ButtonHandler = require(ReplicatedStorage.LocalModules.ButtonHandler)
local SetContentControl = require(script.Parent.Parent.Controls.SetContentControl)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
require(ReplicatedStorage.Client.Controllers.TransactionController)
require(ReplicatedStorage.Client.Controllers.NotificationController)
local PromptControl = require(script.Parent.Parent.Controls.PromptControl)
local PageControl = require(script.Parent.Parent.Controls.PageControl)
local GenerateCard = require(script.Parent.Parent.Controls.GenerateCard)
local Registry = require(ReplicatedStorage.Content.Item.Registry)
require(ReplicatedStorage.Content.Statistic.Registry)
local Sets = require(ReplicatedStorage.Content.Sets)
local Item = require(ReplicatedStorage.Content.Item.Item)
local v = DataController:WaitForMyReplica()
local v2 = {}

local function hasFlag(flag: string) -- 2 equivalent calls inferred from this helper
	return v.Data[flag] ~= nil or v.Data.Flags[flag] ~= nil
end

local function getSetPrice(name: string)
	local total = 0

	for _, v3 in pairs(Registry:GetAll()) do
		if v3.Metadata and v3.Metadata.Set ~= nil and v3.Metadata.Set.Name == name then
			total += v3.Metadata.Price
		end
	end

	return total
end

local function setupCard(p, name: string, state, flag: boolean)
	state.Name = name
	local generateCard = GenerateCard(state)

	if flag then
		generateCard.Price.Label.Text = getSetPrice(state.Name)
	else
		generateCard.Price.Label.Text = state.Price

		if InventoryUtil.HasItem(v.Data.Inventory, name) then
			generateCard.Owned.Visible = true
		else
			local v3 = Registry:Get(name)

			if v3 and v3.Metadata.Flag then
				generateCard.Owned.Visible = hasFlag(v3.Metadata.Flag) -- inferred equivalent call
			end
		end
	end

	if state.LayoutOrder or state.InsertionOrder then
		generateCard.LayoutOrder = state.LayoutOrder and -state.LayoutOrder or state.InsertionOrder
	end

	generateCard.Parent = p.Content

	if flag then
		generateCard.Buttons.Buy.Label.Text = "View"
	else
		generateCard.Buttons.Buy.Label.Text = InventoryUtil.HasItem(v.Data.Inventory, name) and "Owned" or "Purchase"
	end

	ButtonHandler(generateCard.Buttons.Buy, function()
		Sound.byName("Click")({ Parent = workspace })

		if flag then
			SetContentControl.displaySet(state.Name)
			PageControl.swapPage("ClothingSet")
		else
			if InventoryUtil.HasItem(v.Data.Inventory, name) then
				return
			end

			local v3 = Registry:Get(name)

			if v3 and v3.Metadata.Flag and hasFlag(v3.Metadata.Flag) then -- inferred equivalent call
				return
			end

			PromptControl.promptConfirm(name, state.Price, "Clothing")
		end
	end)
	ButtonHandler(generateCard.Buttons.ShoppingCart, function()
		Sound.byName("Click")({ Parent = workspace })

		if flag then
		end
	end)
	table.insert(v2, generateCard)
end

function ClothingSets.updateSearch(value: string)
	local v3 = string.lower(value)

	for _, v4 in v2 do
		if string.len(v3) > 0 then
			v4.Visible = string.find(string.lower(v4.Name), v3, 1, true)
		else
			v4.Visible = true
		end
	end
end

function ClothingSets.init(p, instance)
	for k, set in pairs(Sets) do
		if not set.RobuxSet then
			setupCard(p, k, set, true)
		end
	end

	for k, v3 in pairs(Registry:GetAllWithType(Item.Type.Clothing)) do
		if
			not (not v3.Metadata or v3.Metadata.Set == nil)
			or not v3.Metadata
			or v3.Metadata.Price == nil
			or v3.Metadata.WeeklyRotation
		then
			continue
		end

		setupCard(p, k, {
			Name = k,
			Render = v3.Render[2] and v3.Render or v3.Render[1],
			Price = v3.Metadata.Price,
			LayoutOrder = v3.Metadata.LayoutOrder,
			Currency = v3.Metadata.Currency,
			Aliases = v3.Aliases or nil
		}, false)
	end

	for _, button in instance:GetChildren() do
		if button:IsA("GuiButton") then
			button.Activated:Connect(function()
				Sound.byName("Click")({ Parent = workspace })
				PageControl.swapPage("Clothing")
			end)
		end
	end

	SearchControl.SearchChanged:Connect(function(p2: string)
		ClothingSets.updateSearch(p2)
	end)
end

return ClothingSets