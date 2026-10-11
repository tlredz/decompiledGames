local CollectionService = game:GetService("CollectionService")
local folder = Instance.new("Folder")
folder.Name = "UnrenderedGuiElements"
folder.Parent = game:GetService("ReplicatedStorage")

local function Setup(instance)
	local parent = instance.Parent
	parent.ScrollBarThickness = 12
	parent.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	parent.CanvasSize = UDim2.new(0, 0, 0, 0)
	parent.AutomaticCanvasSize = Enum.AutomaticSize[parent.ScrollingDirection.Name]
	local elementsPerRow = instance:GetAttribute("ElementsPerRow") or 4
	local v = 4

	local function CalculateRowsToRender() -- 1 equivalent call inferred from this helper
		local v2 = math.ceil(instance.AbsoluteContentSize.Y / instance.AbsoluteCellCount.Y)
		v = math.max(4, math.ceil(parent.AbsoluteSize.Y / v2) + 4)
	end

	local guiObjectsByLayoutOrder = {}
	local v2 = 0
	local v3 = 1
	local v4 = v3 + math.round(v / 2) * elementsPerRow
	local v5 = 1
	local v6 = nil

	local function UpdateCellPadding() -- 1 equivalent call inferred from this helper
		local v7 = instance.CellPadding.X.Offset + instance.CellPadding.X.Scale * parent.AbsoluteWindowSize.X
		instance.CellPadding = UDim2.new(instance.CellPadding.X.Scale, instance.CellPadding.X.Offset, 0, v7)
	end

	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateCellPadding)
	UpdateCellPadding() -- inferred equivalent call

	local function ShouldElementBeVisible(p) -- 2 equivalent calls inferred from this helper
		local layoutOrder = p.LayoutOrder
		return v3 <= layoutOrder and p.LayoutOrder <= v4
	end

	local v7 = nil

	local function UpdateVisibleElements() -- 3 equivalent calls inferred from this helper
		v7 = v7 or task.delay(0.125, function()
			v7 = nil
			local v8 = {}

			for i = v5 - v * elementsPerRow, v5 + v * elementsPerRow do
				local v9 = guiObjectsByLayoutOrder[i]

				if not v9 then
					continue
				end

				local shouldElementBeVisible = ShouldElementBeVisible(v9) -- inferred equivalent call

				if v9.Visible ~= shouldElementBeVisible then
					v8[v9] = shouldElementBeVisible
				end
			end

			local y = v6 and v6.AbsolutePosition.Y or 0

			for k, visible in pairs(v8) do
				k.Visible = visible
				k.Parent = visible and parent or folder
			end

			local v9 = v6 and -(v6.AbsolutePosition.Y - y) or 0
			parent.CanvasPosition -= Vector2.new(0, v9)
		end)
	end

	local v8 = nil
	local v9 = {}

	local function HideNewElement(guiObject) -- 1 equivalent call inferred from this helper
		table.insert(v9, guiObject)
		guiObject.Visible = false
		v8 = v8 or task.delay(1 / 7, function()
			v8 = nil

			for _, v10 in pairs(v9) do
				if not v10.Visible then
					v10.Parent = folder
				end
			end

			v9 = {}
		end)
	end

	local v10 = {}
	parent.ChildAdded:Connect(function(guiObject)
		if not v10[guiObject] and guiObject:IsA("GuiObject") then
			v10[guiObject] = true
			guiObjectsByLayoutOrder[guiObject.LayoutOrder] = guiObject
			v2 += 1
			guiObject.Visible = ShouldElementBeVisible(guiObject) -- inferred equivalent call

			if not guiObject.Visible then
				HideNewElement(guiObject) -- inferred equivalent call
			end

			guiObject.Destroying:Once(function()
				v10[guiObject] = nil
				local v11 = guiObjectsByLayoutOrder
				local layoutOrder = guiObject.LayoutOrder
				local v12

				if guiObjectsByLayoutOrder[guiObject.LayoutOrder] ~= guiObject then
					v12 = guiObjectsByLayoutOrder[guiObject.LayoutOrder] or nil
				end

				v11[layoutOrder] = v12
				v2 -= 1

				if v2 <= elementsPerRow then
					v5 = 1
					v3 = 1
					v4 = v3 + math.round(v / 2) * elementsPerRow
					parent.CanvasPosition = Vector2.new(0, 0)
				end
			end)
			UpdateVisibleElements() -- inferred equivalent call
		end
	end)

	local function CalculateNewBoundsAndUpdate()
		CalculateRowsToRender() -- inferred equivalent call
		local v11 = parent.AbsolutePosition + parent.AbsoluteSize / 2
		local v12 = 1e999
		v6 = nil

		for i = v5 - v * elementsPerRow, v5 + v * elementsPerRow do
			local v13 = guiObjectsByLayoutOrder[i]

			if not (v13 and v13.Visible and v13.Parent) then
				continue
			end

			local magnitude = (v11 - (v13.AbsolutePosition + v13.AbsoluteSize / 2)).Magnitude

			if not (magnitude < v12) then
				continue
			end

			v6 = v13
			v12 = magnitude
		end

		if v6 then
			local v13 = v6.LayoutOrder - (v6.LayoutOrder - 1) % elementsPerRow

			if v5 ~= v13 then
				v5 = v13
				v3 = v5 - elementsPerRow * math.ceil(v / 2)
				v4 = v5 + elementsPerRow * math.ceil(v / 2) - 1
			end
		end

		UpdateVisibleElements() -- inferred equivalent call
		string.match(instance:GetFullName(), "CommunityOutfits")
	end

	parent:GetPropertyChangedSignal("CanvasPosition"):Connect(CalculateNewBoundsAndUpdate)
	parent:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(CalculateNewBoundsAndUpdate)
	instance:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(CalculateNewBoundsAndUpdate)
	UpdateVisibleElements() -- inferred equivalent call
end

CollectionService:GetInstanceAddedSignal("OptimizedScrollingFrameUIGridLayout"):Connect(Setup)