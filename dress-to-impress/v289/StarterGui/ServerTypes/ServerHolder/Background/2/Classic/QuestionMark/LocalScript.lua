local Sound = require(game.ReplicatedStorage.Utilities.Sound)
script.Parent.Activated:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	script.Parent.Frame.Visible = not script.Parent.Frame.Visible
end)