local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UI = require(script.Parent.Parent.UI)
local WindowStyle = require(script.Parent.Parent.UI.Menu.WindowStyle)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
return {
	render = function(object, data, callback, p)
		if not object:Show("Welcome Back!", ProgressionConfig.CashIcon, "Gold", WindowStyle.Geometry) then
			return
		end

		WindowStyle.apply(object, "Welcome Back!", "Gold")
		UI.Panel.label({
			Parent = object.Body,
			Text = "Your pets earned Cash while you were away!",
			Position = UDim2.fromScale(0.03, 0.01),
			Size = UDim2.fromScale(0.94, 0.1),
			ZIndex = 12
		})
		local v = UI.Panel.create({
			Parent = object.Body,
			Tone = "Brown",
			Position = UDim2.fromScale(0.5, 0.38),
			Size = UDim2.fromScale(0.93, 0.46),
			ZIndex = 10
		})
		UI.Panel.label({
			Parent = v.Content,
			Text = "$" .. FormatNumber(data.Base or 0),
			TextColor = Color3.fromRGB(85, 255, 34),
			Position = UDim2.fromScale(0.05, 0.265),
			Size = UDim2.fromScale(0.9, 0.47),
			ZIndex = 15,
			StrokeColor = Color3.new()
		})
		local v2 = data.PurchaseOpen == true or data.Busy == true
		UI.Panel.label({
			Parent = object.Body,
			Text = "$" .. FormatNumber(data.Base or 0),
			Position = UDim2.fromScale(0.03, 0.68),
			Size = UDim2.fromScale(0.45, 0.08),
			ZIndex = 12
		})
		UI.Panel.label({
			Parent = object.Body,
			Text = "$" .. FormatNumber((data.Base or 0) * 3),
			TextColor = Color3.fromRGB(85, 255, 34),
			Position = UDim2.fromScale(0.52, 0.68),
			Size = UDim2.fromScale(0.45, 0.08),
			ZIndex = 12
		})
		local button = UI.Button.new({
			Parent = object.Body,
			Name = "Claim",
			Text = "Claim",
			Tone = "Green",
			Position = UDim2.fromScale(0.255, 0.8525),
			Size = UDim2.fromScale(0.44, 0.16),
			UseAspectRatio = false,
			ZIndex = 15,
			Enabled = not v2 and (data.Base or 0) > 0,
			OnActivated = function()
				callback("Claim")
			end
		})
		local button2 = UI.Button.new({
			Parent = object.Body,
			Name = "ClaimTriple",
			Text = "Claim 3x",
			Tone = "Gold",
			Position = UDim2.fromScale(0.745, 0.8525),
			Size = UDim2.fromScale(0.44, 0.16),
			UseAspectRatio = false,
			ZIndex = 15,
			Enabled = not v2 and (data.Base or 0) > 0,
			OnActivated = function()
				callback("Triple")
			end
		})
		UI.HudButtons.applyBorderStyle(button)
		UI.HudButtons.applyBorderStyle(button2)
		local text = p
			or data.PurchaseOpen and "Waiting for your purchase..."
			or data.Busy and "Processing..."
			or (data.Credits or 0) > 0 and "Saved 3x boost available"
			or nil

		if text then
			UI.Panel.label({
				Parent = object.Body,
				Text = text,
				Position = UDim2.fromScale(0.02, 0.945),
				Size = UDim2.fromScale(0.96, 0.055),
				ZIndex = 12
			})
		end

		object:Select(button.Root)
	end
}