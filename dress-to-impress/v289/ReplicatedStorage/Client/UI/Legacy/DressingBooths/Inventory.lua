local Inventory = {}
game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Client = ReplicatedStorage.Client
local Content = ReplicatedStorage.Content
local Controllers = Client.Controllers
local LocalModules = ReplicatedStorage.LocalModules
local Packages = ReplicatedStorage.Packages
local Utilities = ReplicatedStorage.Utilities
require(Packages.Janitor)
local TransactionController = require(Controllers.TransactionController)
local StatisticController = require(Controllers.StatisticController)
local DataController = require(Controllers.DataController)
require(Controllers.InventoryController)
local Registry = require(Content.Item.Registry)
local TweenController = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("TweenController"))
require(Controllers.NotificationController)
local Player = require(Utilities.Player)
require(Content.Ranks)
local Sound = require(Utilities.Sound)
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local remoteEvent = GetRemoteEvent("EquipItem")
local remoteEvent2 = GetRemoteEvent("FavoriteItem")
local remoteEvent3 = GetRemoteEvent("ToggleWalkPacks")
local playerGui = Player.GetPlayerGui()
local dressingBooths = playerGui:WaitForChild("DressingBooths")
local v = DataController:WaitForMyReplica()
local Filtering = require(script.Parent.Filtering)
Filtering.ClothingCells = {}
Filtering.WalkPackCells = {}
local frame = dressingBooths:WaitForChild("Frame")
local items = frame:WaitForChild("Tabs"):WaitForChild("Items")
local walkPacks = frame.Tabs:WaitForChild("WalkPacks")
local template = walkPacks.Template
template.Parent = script
local template2 = items.Template
template2.Parent = script
local template3 = frame.Seasonal.ScrollingFrame.Template
template3.Parent = script

local function CreateClothingCell(data, p, p2)
	if items:FindFirstChild(data.Name) then
		return
	end

	local clone = template2:Clone()
	clone.Name = data.Name
	clone.ImageLabel.Image = data.Render[2]
	clone.Label.Text = data.Aliases and data.Aliases[1] or data.Name
	clone.Parent = items
	Filtering.ClothingCells[clone] = data
	clone.LayoutOrder = p2 - p
	clone:SetAttribute("BaseOrder", clone.LayoutOrder)
	local vipExclusive = data.Metadata and data.Metadata.VIPExclusive

	if vipExclusive then
		clone.Button.Image = vipExclusive and "rbxassetid://137098612998525" or "rbxassetid://137561984818183"
		clone.Label.UIStroke.Color = Color3.fromRGB(255, 185, 20)

		if not StatisticController.OwnsVIP() then
			local clone_2 = dressingBooths.VIPLock:Clone()
			clone_2.Parent = clone
		end
	end

	clone.Button.Activated:Connect(function()
		if playerGui["Color Window"].Enabled then
			return
		end

		Sound.byName("Click")({ Parent = workspace })

		if vipExclusive and not StatisticController.OwnsVIP() then
			TransactionController:PromptPurchase(647191068, Enum.InfoType.GamePass)
		else
			remoteEvent:FireServer(data.Name)
		end
	end)
	clone.Favorite.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		local fav = clone.Favorite:GetAttribute("Fav")
		remoteEvent2:FireServer(data.Name, fav == true and "Delete" or "Save")
	end)
end

local function CreateWalkPackCell(data, p)
	if walkPacks:FindFirstChild(data.Name) then
		return
	end

	local clone = template:Clone()
	clone.Name = data.Name
	clone.Icon.Image = data.Render[1]
	clone.ItemName.Text = data.Metadata and data.Metadata.DisplayName or data.Name
	clone.Parent = walkPacks
	Filtering.WalkPackCells[clone] = data
	clone.LayoutOrder = -p

	if data.Metadata and data.Metadata.CustomSizePos then
		clone.Icon.Size = data.Metadata.CustomSizePos[1]
		clone.Icon.Position = data.Metadata.CustomSizePos[2]
	end

	for _, button in pairs(clone.Equip:GetChildren()) do
		if not button:IsA("GuiButton") then
			continue
		end

		local v2 = button
		button.Activated:Connect(function()
			if playerGui["Color Window"].Enabled then
				return
			end

			Sound.byName("Click")({ Parent = workspace })
			remoteEvent3:FireServer(data.Name, v2.Name)
		end)
		TweenController.ButtonTween_Size(button, 0.98, 1.06, button.UIScale, TweenInfo.new(0.5, Enum.EasingStyle.Back))
	end
end

function UpdateWalkPackOptions()
	for k, walkPackCell in pairs(Filtering.WalkPackCells) do
		k.Equip.Idle.Label.Text = v.Data.EquippedIdle == walkPackCell.Name and "Unequip Idle" or "Equip Idle"
		k.Equip.Walk.Label.Text = v.Data.EquippedWalk == walkPackCell.Name and "Unequip Walk" or "Equip Walk"
	end
end

function Inventory.init()
	for k, v2 in v.Data.Inventory do
		local v3 = Registry:Get(v2.Name)

		if not v3 then
			continue
		end

		if v3.Type == "Clothing" then
			CreateClothingCell(v3, k, 25000)
		elseif v3.Type == "WalkPack" then
			CreateWalkPackCell(v3, k)
		end
	end

	v:ListenToArrayInsert("Inventory", function(p, p2)
		local v2 = Registry:Get(p2.Name)

		if not v2 then
			return
		end

		if v2.Type == "Clothing" then
			CreateClothingCell(v2, p, 25000)
		elseif v2.Type == "WalkPack" then
			CreateWalkPackCell(v2, p)
		end
	end)

	for _, v2 in { "EquippedIdle", "EquippedWalk" } do
		v:ListenToChange(v2, function()
			UpdateWalkPackOptions()
		end)
	end

	UpdateWalkPackOptions()
	local v2 = {}

	for _, entry in Registry:GetAll() do
		if entry.Metadata and entry.Metadata.Free and not entry.Metadata.Flag then
			CreateClothingCell(entry, 1, 70000)
		elseif entry.Metadata and entry.Metadata.Flag then
			local flag = type(entry.Metadata.Flag) == "table" and entry.Metadata.Flag or { entry.Metadata.Flag }
			local flag2 = false

			for _, v3 in ipairs(flag) do
				if not (v.Data[v3] or v.Data.Flags[v3]) then
					continue
				end

				flag2 = true
				break
			end

			if flag2 then
				local index = 1

				for _, flag3 in pairs(Filtering.Flags) do
					for _, v3 in ipairs(flag) do
						if not table.find(flag3.Flags, v3) then
							continue
						end

						index = flag3.Index
						break
					end
				end

				if not entry.Metadata.RequiresOwnership then
					v2[index] = v2[index] or {}
					table.insert(v2[index], { entry = entry, index = index })
				end
			end
		end
	end

	for _, list in pairs(v2) do
		table.sort(list, function(a, b)
			local v3 = a.entry.Aliases and a.entry.Aliases[1] or a.entry.Name
			local v4 = b.entry.Aliases and b.entry.Aliases[1] or b.entry.Name

			if a.entry.Metadata and a.entry.Metadata.VIPExclusive then
				v3 = "A-" .. v3
			end

			if b.entry.Metadata and b.entry.Metadata.VIPExclusive then
				v4 = "A-" .. v4
			end

			return v3 < v4
		end)
	end

	local v3 = {}

	for k in pairs(v2) do
		table.insert(v3, k)
	end

	table.sort(v3)

	for _, v4 in ipairs(v3) do
		local v5 = v2[v4]

		for _, v6 in ipairs(v5) do
			CreateClothingCell(v6.entry, v6.index, 50000)
		end
	end

	for _, flag in pairs(Filtering.Flags) do
		if v.Data[flag.Flag] == nil and v.Data.Flags[flag.Flag] == nil then
		end
	end

	local searchBar = frame.SearchBar
	local byType = frame.ByType
	searchBar.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
		Filtering.Search(searchBar.TextBox.Text)
	end)
	searchBar.Clear.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		searchBar.TextBox.Text = ""
	end)

	for _, button in pairs(byType:GetChildren()) do
		if not button:IsA("GuiButton") then
			continue
		end

		local v4 = button
		button.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })
			Filtering.SwitchTab("Items")

			if Filtering.CurrentType == v4.Name then
				Filtering.ByType("All")
			else
				Filtering.ByType(v4.Name)
			end

			for _, button2 in pairs(byType:GetChildren()) do
				if button2:IsA("GuiButton") then
					button2.ImageTransparency = Filtering.CurrentType == button2.Name and 0.5 or 0
				end
			end
		end)
		TweenController.ButtonTween_Size(button, 0.97, 1.2, button.UIScale)
	end

	local function UpdateButton(instance, p)
		for _, button in pairs(instance:GetChildren()) do
			if not button:IsA("GuiButton") then
				continue
			end

			local imageTransparency = button ~= p and 1 or button.Parent == frame.Category and 0.45 or 0.25
			TweenService:Create(button.SelectionMark, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
				ImageTransparency = imageTransparency
			}):Play()
		end
	end

	for k, flag in pairs(Filtering.Flags) do
		local clone = template3:Clone()
		clone.Icon.Image = flag.Icon
		clone.LayoutOrder = flag.Index
		clone.Parent = frame.Seasonal.ScrollingFrame
		local currentFlag = k
		clone.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })
			Filtering.SwitchTab("Items")
			Filtering.CurrentFlag = currentFlag
			UpdateButton(frame.Seasonal.ScrollingFrame, clone)
			UpdateButton(frame.Category, clone)
			Filtering.ApplyFilters()
		end)
		clone.MouseEnter:Connect(function()
			TweenService:Create(clone.UIScale, TweenInfo.new(0.45, Enum.EasingStyle.Back), {
				Scale = 1
			}):Play()
		end)
		clone.MouseLeave:Connect(function()
			TweenService:Create(clone.UIScale, TweenInfo.new(0.45, Enum.EasingStyle.Back), {
				Scale = 0.92
			}):Play()
		end)
	end

	for _, button in pairs(frame.Category:GetChildren()) do
		if not button:IsA("GuiButton") then
			continue
		end

		local v4 = button
		button.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })
			Filtering.SwitchTab("Items")

			if v4.Name == "General" then
				Filtering.CurrentFlag = nil
			else
				Filtering.CurrentFlag = v4.Name
			end

			UpdateButton(frame.Seasonal.ScrollingFrame, v4)
			UpdateButton(frame.Category, v4)
			Filtering.ApplyFilters()
		end)
		local v5 = button
		button.MouseEnter:Connect(function()
			TweenService:Create(v5.Icon, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
				Rotation = 16
			}):Play()
			TweenService:Create(v5, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
				Size = UDim2.fromScale(0.191, 1.115)
			}):Play()
		end)
		local v6 = button
		button.MouseLeave:Connect(function()
			TweenService:Create(v6.Icon, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Rotation = 0 }):Play()
			TweenService:Create(v6, TweenInfo.new(0.5, Enum.EasingStyle.Back), {
				Size = UDim2.fromScale(0.191, 1)
			}):Play()
		end)
	end

	local _ = { Off = "rbxassetid://130510487608781", On = "rbxassetid://91962455001177" }

	local function UpdateFavorites()
		local favoriteItems = v.Data.FavoriteItems

		for k, clothingCell in pairs(Filtering.ClothingCells) do
			local index = table.find(favoriteItems, clothingCell.Name)
			local baseOrder = k:GetAttribute("BaseOrder")

			if index then
				baseOrder = -1000000 + baseOrder or baseOrder
			end

			k.LayoutOrder = baseOrder
			k.Favorite:SetAttribute("Fav", index and true or nil)
			k.Favorite.Image = index and "rbxassetid://91962455001177" or "rbxassetid://130510487608781"
		end
	end

	UpdateFavorites()
	remoteEvent2.OnClientEvent:Connect(UpdateFavorites)
end

return Inventory