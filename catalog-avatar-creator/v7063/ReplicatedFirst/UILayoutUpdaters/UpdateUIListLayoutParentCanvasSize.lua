local CollectionService = game:GetService("CollectionService")
local v = {}

local function UpdateListCanvasSize(instance)
	if v[instance] ~= nil then
		return
	end

	if instance.Parent == nil then
		instance.AncestryChanged:Wait()
	end

	v[instance] = task.delay(0.2, function()
		v[instance] = nil

		if not instance.Parent then
			return
		end

		local udim = nil

		if instance.Parent.ScrollingDirection == Enum.ScrollingDirection.XY then
			udim = UDim2.fromOffset(instance.AbsoluteContentSize.X, instance.AbsoluteContentSize.Y)
		elseif instance.Parent.ScrollingDirection == Enum.ScrollingDirection.X then
			udim = UDim2.fromOffset(instance.AbsoluteContentSize.X, 0)
		elseif instance.Parent.ScrollingDirection == Enum.ScrollingDirection.Y then
			udim = UDim2.fromOffset(0, instance.AbsoluteContentSize.Y)
		end

		local uiPadding = instance.Parent:FindFirstChild("UIPadding")

		if uiPadding then
			udim += UDim2.fromOffset(
				(uiPadding.PaddingLeft.Scale + uiPadding.PaddingRight.Scale) * uiPadding.Parent.AbsoluteSize.X + uiPadding.PaddingLeft.Offset + uiPadding.PaddingRight.Offset,
				(uiPadding.PaddingTop.Scale + uiPadding.PaddingBottom.Scale) * uiPadding.Parent.AbsoluteSize.Y + uiPadding.PaddingTop.Offset + uiPadding.PaddingBottom.Offset
			)
		end

		instance.Parent.CanvasSize = udim
	end)
end

function SetupUIListLayout(instance)
	repeat
		if instance.Parent == nil or not instance.Parent:IsA("ScrollingFrame") then
			instance.AncestryChanged:Wait()
		end
	until instance.Parent and instance.Parent:IsA("ScrollingFrame")

	instance.Parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		UpdateListCanvasSize(instance)
	end)
	instance:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		UpdateListCanvasSize(instance)
	end)
	instance.Parent.ChildAdded:Connect(function()
		UpdateListCanvasSize(instance)
	end)
	instance.Parent.ChildRemoved:Connect(function()
		UpdateListCanvasSize(instance)
	end)
	instance:GetAttributeChangedSignal("UpdateLayout"):Connect(function()
		UpdateListCanvasSize(instance)
	end)
	UpdateListCanvasSize(instance)
	task.delay(1, UpdateListCanvasSize, instance)
	task.delay(3, UpdateListCanvasSize, instance)
end

CollectionService:GetInstanceAddedSignal("UpdateUIListLayoutParentCanvasSize"):Connect(SetupUIListLayout)

for _, v2 in pairs(CollectionService:GetTagged("UpdateUIListLayoutParentCanvasSize")) do
	SetupUIListLayout(v2)
end