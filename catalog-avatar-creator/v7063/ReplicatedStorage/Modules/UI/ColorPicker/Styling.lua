local Styling = {
	applyStyleColor = function(p, p2, p3, p4)
		if p4.Color then
			p[p2] = p4.Color
		end

		if p4.Transparency then
			p[p3] = p4.Transparency
		end
	end
}

function Styling.stylize(p, data)
	local instance = p.Instance

	if data.BackgroundColor then
		Styling.applyStyleColor(instance.Background, "BackgroundColor3", "BackgroundTransparency", data.BackgroundColor)
	end

	if data.AccentColor then
		Styling.applyStyleColor(instance.Topbar, "BackgroundColor3", "BackgroundTransparency", data.AccentColor)
		Styling.applyStyleColor(instance.Middle.Options, "BackgroundColor3", "BackgroundTransparency", data.AccentColor)
		Styling.applyStyleColor(instance.Palette, "BackgroundColor3", "BackgroundTransparency", data.AccentColor)
	end

	if data.TextColor then
		for _, descendant in instance:GetDescendants() do
			if descendant:IsDescendantOf(instance.Picker) then
				continue
			end

			if descendant:IsA("TextLabel") or descendant:IsA("TextBox") then
				Styling.applyStyleColor(descendant, "TextColor3", "TextTransparency", data.TextColor)
			elseif descendant:IsA("ImageLabel") or descendant:IsA("ImageButton") then
				Styling.applyStyleColor(descendant, "ImageColor3", "ImageTransparency", data.TextColor)
			end
		end

		if instance:FindFirstChild("Resize") and instance.Resize:FindFirstChild("Frame") then
			instance.Resize.Frame.BackgroundColor3 = data.TextColor.Color
		end
	end

	if data.RoundedCorners == false then
		for _, uiCorner in instance:GetDescendants() do
			if uiCorner:IsA("UICorner") then
				uiCorner:Destroy()
			end
		end
	end
end

function Styling.stylizeSlider(folder, data)
	if data.AccentColor then
		Styling.applyStyleColor(folder.Input, "BackgroundColor3", "BackgroundTransparency", data.AccentColor)
	end

	if data.TextColor then
		Styling.applyStyleColor(folder.Input.TextBox, "TextColor3", "TextTransparency", data.TextColor)
	end

	if data.RoundedCorners == false then
		for _, uiCorner in folder:GetDescendants() do
			if uiCorner:IsA("UICorner") then
				uiCorner:Destroy()
			end
		end
	end
end

return Styling