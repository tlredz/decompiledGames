local RunService = game:GetService("RunService")
local WorldLabel = require(script.Parent.WorldLabel)
return {
	attach = function(folder, instance, data)
		local parts = {}

		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") then
				table.insert(parts, part)
			end
		end

		local v = folder:GetAttribute("ItemId") == "Potion" or folder:GetAttribute("ItemId") == "Gear"
		local item = WorldLabel.item
		local v2 = {
			Name = "HeldItemInfo",
			Parent = instance,
			Adornee = instance,
			ItemName = 0,
			EffectText = 0,
			EffectColor = 0,
			Rarity = 0,
			SellPrice = 0,
			MaxDistance = 55
		}
		local itemName

		if v then
			itemName = data.Name
		end

		v2.ItemName = itemName
		local effectText

		if v then
			effectText = data.Label
		end

		v2.EffectText = effectText
		local effectColor

		if v then
			effectColor = Color3.fromRGB(table.unpack(data.Color))
		end

		v2.EffectColor = effectColor
		v2.Rarity = data.Rarity
		v2.SellPrice = data.SellPrice
		local v3 = item(v2)
		v3.AlwaysOnTop = false
		local v4 = 0.4 + v3.Size.Y.Scale / 2
		local renderSteppedConnection = nil

		local function update() -- 1 equivalent call inferred from this helper
			local currentCamera = workspace.CurrentCamera

			if not currentCamera or (currentCamera.CFrame.Position - instance.Position).Magnitude > v3.MaxDistance then
				return
			end

			v3.StudsOffsetWorldSpace = WorldLabel.worldOffsetAbove(parts, instance, v4)
		end

		local function refresh()
			local parent = folder.Parent
			local v5 = parent
				and parent:IsA("Model")
				and parent:FindFirstChildOfClass("Humanoid")
				and folder:IsDescendantOf(workspace)
				and instance.Parent == folder
			v3.Enabled = v5 and true or false

			if v5 then
				update() -- inferred equivalent call

				if not renderSteppedConnection then
					renderSteppedConnection = RunService.RenderStepped:Connect(update)
				end
			elseif renderSteppedConnection then
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			end
		end

		local ancestryChangedConnection = folder.AncestryChanged:Connect(refresh)
		refresh()
		return {
			destroy = function()
				ancestryChangedConnection:Disconnect()

				if renderSteppedConnection then
					renderSteppedConnection:Disconnect()
				end

				v3:Destroy()
			end
		}
	end
}