local Players = game:GetService("Players")
local PopupCursor = {
	attach = function(parent)
		local textButton = Instance.new("TextButton")
		textButton.Name = "PopupCursor"
		textButton.Text = ""
		textButton.Modal = true
		textButton.BackgroundTransparency = 1
		textButton.BorderSizePixel = 0
		textButton.Active = false
		textButton.AutoButtonColor = false
		textButton.Selectable = false
		textButton.Visible = true
		textButton.Size = UDim2.fromScale(0.001, 0.001)
		textButton.Parent = parent
		return textButton
	end
}

function PopupCursor.screen(name: string)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = name
	screenGui.ResetOnSpawn = false
	screenGui.Enabled = false
	PopupCursor.attach(screenGui)
	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return screenGui
end

function PopupCursor.prompt(callback, ...)
	local screen = PopupCursor.screen("NativePromptCursor")
	screen.Enabled = true
	local v = table.pack(pcall(callback, ...))
	screen:Destroy()
	return table.unpack(v, 1, v.n)
end

return PopupCursor