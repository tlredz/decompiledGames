local PageControl = {}
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Packages.Signal)
local pages = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Shop"):WaitForChild("Background"):WaitForChild("Pages")
PageControl.CurrentSelection = ""
PageControl.PageChanged = Signal.new()

function PageControl.getPage()
	return PageControl.CurrentSelection
end

function PageControl.swapPage(currentSelection: string)
	if currentSelection == "YourCart" then
		return
	end

	PageControl.CurrentSelection = currentSelection

	for _, child in pages:GetChildren() do
		child.Visible = child.Name == currentSelection
	end

	PageControl.PageChanged:Fire()
end

return PageControl