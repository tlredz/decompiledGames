local Audio = require(script.Parent.Parent.Audio)
return {
	create = function(parent, object)
		local textButton = Instance.new("TextButton")
		textButton.Name = "TileBuy"
		textButton.Text = ""
		textButton.BackgroundTransparency = 1
		textButton.AutoButtonColor = false
		textButton.BorderSizePixel = 0
		textButton.Selectable = false
		textButton.Size = UDim2.fromScale(1, 1)
		textButton.ZIndex = object.Root.ZIndex - 1
		textButton.Parent = parent

		local function refresh()
			local visible = object.Root.Interactable and object.Root.Visible
			local v = textButton
			textButton.Active = visible
			v.Interactable = visible
		end

		local interactableChangedConnection = object.Root:GetPropertyChangedSignal("Interactable"):Connect(refresh)
		local visibleChangedConnection = object.Root:GetPropertyChangedSignal("Visible"):Connect(refresh)
		textButton.Activated:Connect(function(p)
			if not textButton.Interactable then
				return
			end

			object:Activate(p and p.UserInputType == Enum.UserInputType.Touch and "Touch" or "Pointer", p)
		end)
		textButton.MouseEnter:Connect(function()
			if textButton.Interactable then
				Audio.play("Hover")
			end
		end)
		textButton.Destroying:Once(function()
			interactableChangedConnection:Disconnect()
			visibleChangedConnection:Disconnect()
		end)
		local visible = object.Root.Interactable and object.Root.Visible
		textButton.Active = visible
		textButton.Interactable = visible
		return textButton
	end
}