local UserInputService = game:GetService("UserInputService")
game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Utilities = ReplicatedStorage.Utilities
local Packages = ReplicatedStorage.Packages
local Signal = require(Packages.Signal)
local Fabrics = require(ReplicatedStorage:WaitForChild("Content"):WaitForChild("Fabrics"))
local Sound = require(ReplicatedStorage.Utilities.Sound)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Item = require(ReplicatedStorage.Content.Item.Item)
local Registry = require(ReplicatedStorage.Content.Item.Registry)
local allWithType = Registry:GetAllWithType(Item.Type.PatternPack)
local InventoryUtil = require(ReplicatedStorage.Utilities.InventoryUtil)
local LocalPlayer = game.Players.LocalPlayer
local tweenInfo = TweenInfo.new(0.5)
local remoteEvent = GetRemoteEvent("FavoritePattern")
local colorPicker = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("Templates"):WaitForChild("ColorPicker")
local imageButton = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI").Legacy:WaitForChild("ImageButton")
local fabrics = colorPicker:WaitForChild("Fabrics")
local FabricPicker = {}
FabricPicker.__index = FabricPicker

local function reogranize(Fabrics2)
	for i = 1, math.floor(#Fabrics2 / 2) do
		local v = #Fabrics2 - i + 1
		local v2 = Fabrics2[v]
		local v3 = Fabrics2[i]
		Fabrics2[i] = v2
		Fabrics2[v] = v3
	end
end

reogranize(Fabrics)
local v = {}
local count = 0

for k, fabric in Fabrics do
	if not (type(fabric) == "table" and fabric[2]) then
		continue
	end

	if not v[fabric[2]] then
		v[fabric[2]] = {}
	end

	table.insert(v[fabric[2]], { fabric[1], k })
	count += 1
end

function FabricPicker:UpdateFavorites(list)
	if not list then
		return
	end

	for _, button in self.FabricButtons do
		if not button:IsA("ImageButton") then
			continue
		end

		local index = table.find(list, (tonumber(string.match(button.Name, "%d+"))))
		local layoutOrder = index and (10000 - index) * -1 or button:GetAttribute("Layout")

		if button:GetAttribute("PatternPack") then
			if index then
				button.Visible = true
			else
				local patternPack = button:GetAttribute("PatternPack")
				button.Visible = self.Frame:FindFirstChild(patternPack .. "_Pack"):GetAttribute("Visible")
			end
		end

		button.Favorite.Visible = index and true or false
		TweenService:Create(button.Favorite.Colored, tweenInfo, {
			ImageTransparency = index and 0 or 1
		}):Play()
		button:SetAttribute("Fav", index and true or nil)
		button.LayoutOrder = layoutOrder
	end
end

function FabricPicker:OnFabricAdded(_, p)
	if v[p.Name] ~= nil and not table.find(self.SetPacks, p.Name) then
		table.insert(self.SetPacks, p.Name)
		self:CreatePatternPackButton(p.Name, #self.SetPacks * -10)

		for _, v2 in v[p.Name] do
			self:SetupButton(v2[1], 1, p.Name)
		end
	end
end

function FabricPicker:CreatePatternPackButton(p: string, layoutOrder: number)
	self.PACK_COUNTS[p] = 0
	local visible = false
	local clone = imageButton:Clone()
	clone.Name = p .. "_Pack"
	clone.Favorite:Destroy()
	clone.LayoutOrder = layoutOrder
	clone.Image = allWithType[p].Render[1]
	clone.Arrow.Visible = false
	clone:SetAttribute("Visible", visible)
	clone.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		visible = not visible
		clone:SetAttribute("Visible", visible)
		clone.Arrow.Visible = visible

		for _, fabricButton in self.FabricButtons do
			if fabricButton:GetAttribute("PatternPack") ~= p or fabricButton:GetAttribute("Fav") then
				continue
			end

			fabricButton.Visible = visible
		end
	end)
	clone.Parent = self.Frame
end

function FabricPicker:SetupButton(p: string, layoutOrder: number, patternPack: string?)
	if patternPack then
		if table.find(self.LoggedPackPatterns, p) then
			return
		end

		table.insert(self.LoggedPackPatterns, p)

		if not self.PACK_COUNTS[patternPack] then
			self.PACK_COUNTS[patternPack] = 0
		end

		self.PACK_COUNTS[patternPack] += 1
	end

	local clone = imageButton:Clone()
	clone.Name = p

	if patternPack then
		layoutOrder = self.Frame:WaitForChild(patternPack .. "_Pack").LayoutOrder + self.PACK_COUNTS[patternPack]
			or layoutOrder
	end

	clone.LayoutOrder = layoutOrder
	clone:SetAttribute("Layout", clone.LayoutOrder)
	clone.Image = p

	if patternPack then
		clone:SetAttribute("PatternPack", patternPack)
		clone.Visible = false
	end

	clone.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })

		if UserInputService.TouchEnabled and not clone:GetAttribute("Fav") then
			if self.lastFav and self.lastFav.Parent then
				self.lastFav.Visible = false
			end

			clone.Favorite.Visible = not clone.Favorite.Visible
			self.lastFav = clone.Favorite
		end

		self.FabricSelectedEvent:Fire(p)
	end)

	if not UserInputService.TouchEnabled then
		clone.MouseEnter:Connect(function()
			clone.Favorite.Visible = true
		end)
		clone.MouseLeave:Connect(function()
			if not clone:GetAttribute("Fav") then
				clone.Favorite.Visible = false
			end
		end)
	end

	clone.Favorite.Activated:Connect(function()
		self:ToggleFavorite(clone)
	end)
	clone.Parent = self.Frame
	table.insert(self.FabricButtons, clone)
end

function FabricPicker:_LoadFabrics()
	local v2 = DataController:WaitForMyReplica()

	for _, v3 in v2.Data.Inventory do
		if v[v3.Name] == nil or table.find(self.SetPacks, v3.Name) then
			continue
		end

		table.insert(self.SetPacks, v3.Name)
		self:CreatePatternPackButton(v3.Name, #self.SetPacks * -100)

		for _, v4 in v[v3.Name] do
			self:SetupButton(v4[1], 1, v3.Name)
			self:UpdateFavorites()
		end
	end

	for k, fabric in Fabrics do
		if type(fabric) == "string" then
			self:SetupButton(fabric, k + count)
		elseif InventoryUtil.HasItem(v2.Data.Inventory, fabric[2]) then
			if not table.find(self.SetPacks, fabric[2]) then
				table.insert(self.SetPacks, fabric[2])
				self:CreatePatternPackButton(fabric[2], #self.SetPacks * -10)
			end

			self:SetupButton(fabric[1], k, fabric[2])
		end
	end

	self:UpdateFavorites(v2.Data.FavoritePatterns)
	self._janitor:Add(v2:ListenToArrayInsert("Inventory", function(p, p2)
		self:OnFabricAdded(p, p2)
	end), "Disconnect")
	self._janitor:Add(v2:ListenToChange({ "FavoritePatterns" }, function(p)
		self:UpdateFavorites(p)
	end), "Disconnect")
end

function FabricPicker:ToggleFavorite(instance)
	Sound.byName("Click")({ Parent = workspace })

	if instance:GetAttribute("Fav") ~= nil then
		remoteEvent:FireServer(instance.Name, "Delete")
	elseif #DataController:WaitForMyReplica().Data.FavoritePatterns < 20 then
		remoteEvent:FireServer(instance.Name, "Save")
	else
		NotificationController:Notify("Max number of patterns saved.", 2)
	end
end

function FabricPicker:Destroy()
	self._janitor:Destroy()
end

function FabricPicker.new()
	local object = setmetatable({}, FabricPicker)
	object._janitor = Janitor.new()
	object.FabricSelectedEvent = Signal.new()
	object._janitor:Add(object.FabricSelectedEvent)
	local clone = fabrics:Clone()
	object._janitor:Add(clone)
	object.Frame = clone
	object.Frame.Name = "Fabrics"
	object.SetPacks = {}
	object.PACK_COUNTS = {}
	object.LoggedPackPatterns = {}

	local function resizeCanvasSize() -- 1 equivalent call inferred from this helper
		object.Frame.CanvasSize = UDim2.fromOffset(0, object.Frame.UIGridLayout.AbsoluteCellSize.Y)
	end

	object.Frame.UIGridLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resizeCanvasSize)
	task.delay(0.2, function()
		if object.Frame and object.Frame.Parent then
			resizeCanvasSize() -- inferred equivalent call
		end
	end)
	object._janitor:Add(UserInputService.InputBegan:Connect(function(input, _)
		if input.KeyCode == Enum.KeyCode.ButtonR2 then
			local mouse = LocalPlayer:GetMouse()
			local guiInset = game.GuiService:GetGuiInset()
			Vector2.new(mouse.X + guiInset.X, mouse.Y + guiInset.Y)
			local playerGui = LocalPlayer:FindFirstChild("PlayerGui")

			if not playerGui then
				return
			end

			local guiObjectsAtPosition = playerGui:GetGuiObjectsAtPosition(mouse.X, mouse.Y)

			for _, v2 in guiObjectsAtPosition do
				if v2.Parent ~= object.Frame then
					continue
				end

				object:ToggleFavorite(v2)
				return
			end
		end
	end), "Disconnect")
	object.FabricButtons = {}
	object:_LoadFabrics()
	return object
end

return FabricPicker