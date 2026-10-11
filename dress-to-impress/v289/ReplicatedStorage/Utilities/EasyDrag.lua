local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Janitor = require(ReplicatedStorage.Packages.Janitor)
return function(parent, boundingUI)
	local maid = Janitor.new()
	local uiDragDetector = Instance.new("UIDragDetector")

	if boundingUI then
		uiDragDetector.BoundingUI = boundingUI
	end

	uiDragDetector.Parent = parent
	maid:Add(uiDragDetector)
	maid:Add(uiDragDetector.DragStart:Connect(function()
		parent:SetAttribute("Dragged", true)
	end))
	maid:Add(uiDragDetector.Destroying:Connect(function()
		maid:Destroy()
	end))
end