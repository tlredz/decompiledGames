script.Parent.Enabled = true
game.Players.LocalPlayer:GetAttributeChangedSignal("BUSY"):Connect(function()
	local busy = game.Players.LocalPlayer:GetAttribute("BUSY")
	script.Parent.Enabled = not busy
end)