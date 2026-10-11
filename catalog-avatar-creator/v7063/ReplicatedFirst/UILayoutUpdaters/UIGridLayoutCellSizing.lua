game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = game.Players.LocalPlayer
local v = {}

function UpdateUIGridLayout(instance, flag: boolean)
	if flag or not v[instance] then
		v[instance] = task.delay(flag and 0 or 0.2, function()
			v[instance] = nil

			if not instance.Parent then
				return
			end

			local uiPadding = instance.Parent:FindFirstChild("UIPadding")
			local uiAspectRatioConstraint = instance:FindFirstChild("UIAspectRatioConstraint")
			local x = instance.Parent:IsA("ScrollingFrame") and instance.Parent.AbsoluteCanvasSize.X
				or instance.Parent.AbsoluteSize.X

			if uiPadding then
				x = x - (uiPadding.PaddingLeft.Offset + uiPadding.PaddingRight.Offset) - (uiPadding.PaddingLeft.Scale * instance.Parent.AbsoluteSize.X + uiPadding.PaddingRight.Scale * instance.Parent.AbsoluteSize.X)
			end

			local v2 = (instance:GetAttribute("ItemsPerRow") - 1) * (instance.CellPadding.X.Offset + instance.CellPadding.X.Scale * instance.Parent.AbsoluteSize.X)
			local v3 = (x - v2) / instance:GetAttribute("ItemsPerRow")
			local v4 = instance:GetAttribute("ItemsPerRow") > 1 and v2 / (instance:GetAttribute("ItemsPerRow") - 1) or 0
			instance.CellSize = UDim2.fromOffset(
				v3,
				v3 / (uiAspectRatioConstraint and uiAspectRatioConstraint.AspectRatio or 1)
			)
			instance.CellPadding = UDim2.fromOffset(v4, v4)
		end)
	end
end

local function SetupGridLayout(instance)
	if not instance:GetAttribute("ItemsPerRow") then
		instance:SetAttribute("ItemsPerRow", 3)
	end

	instance:GetAttributeChangedSignal("ItemsPerRow"):Connect(function()
		UpdateUIGridLayout(instance, true)
	end)
	instance.Parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		UpdateUIGridLayout(instance)
	end)
	UpdateUIGridLayout(instance)

	if instance.Parent:IsA("ScrollingFrame") then
		instance.Parent:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
			UpdateUIGridLayout(instance)
		end)
		instance.Parent.AutomaticCanvasSize = Enum.AutomaticSize[instance.Parent.ScrollingDirection.Name]
		instance.Parent.CanvasSize = UDim2.new(0, 0, 0, 0)
	end
end

CollectionService:GetInstanceAddedSignal("UpdateUIGridLayoutCellSize"):Connect(SetupGridLayout)

for _, v2 in pairs(CollectionService:GetTagged("UpdateUIGridLayoutCellSize")) do
	SetupGridLayout(v2)
end