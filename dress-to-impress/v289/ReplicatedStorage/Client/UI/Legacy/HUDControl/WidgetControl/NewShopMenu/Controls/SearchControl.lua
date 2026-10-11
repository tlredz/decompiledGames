local SearchControl = {}
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PageControl = require(script.Parent.PageControl)
local Signal = require(ReplicatedStorage.Packages.Signal)
local background = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Shop"):WaitForChild("Background")
background:WaitForChild("Pages")
local textBox = background:WaitForChild("Topbar"):WaitForChild("Searchbar"):WaitForChild("TextBox")
SearchControl.SearchChanged = Signal.new()

function SearchControl.init(_: string)
	textBox:GetPropertyChangedSignal("Text"):Connect(function()
		SearchControl.SearchChanged:Fire(textBox.Text)
	end)
	PageControl.PageChanged:Connect(function()
		textBox.Text = ""
	end)
end

task.spawn(SearchControl.init)
return SearchControl