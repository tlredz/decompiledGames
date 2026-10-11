local GuiService = game:GetService("GuiService")
local Navigation = {
	link = function(p, items)
		local v = {}

		for _, item in items do
			for _, row in item.Rows do
				local v2 = {}

				for _, v3 in row do
					if v3.Button.Root.Selectable then
						table.insert(v2, v3)
					end
				end

				if #v2 > 0 then
					table.insert(v, v2)
				end
			end
		end

		for k, v2 in v do
			for k2, v3 in v2 do
				local root = v3.Button.Root
				root.NextSelectionLeft = v2[math.max(1, k2 - 1)].Button.Root
				root.NextSelectionRight = v2[math.min(#v2, k2 + 1)].Button.Root
				local nextSelectionUp

				if k == 1 then
					nextSelectionUp = p.Close.Root
				else
					nextSelectionUp = v[k - 1][math.min(k2, #v[k - 1])].Button.Root
				end

				root.NextSelectionUp = nextSelectionUp
				local nextSelectionDown

				if k == #v then
					nextSelectionDown = root
				else
					nextSelectionDown = v[k + 1][math.min(k2, #v[k + 1])].Button.Root
				end

				root.NextSelectionDown = nextSelectionDown
			end
		end

		local root = p.Close.Root
		local nextSelectionDown

		if v[1] then
			nextSelectionDown = v[1][1].Button.Root
		else
			nextSelectionDown = p.Close.Root
		end

		root.NextSelectionDown = nextSelectionDown
	end
}

function Navigation.attach(p, instance, p2, items)
	Navigation.link(p, p2)

	local function reveal(item)
		local v = item.Root.AbsolutePosition.Y - instance.AbsolutePosition.Y + instance.CanvasPosition.Y
		local v2 = v + item.Root.AbsoluteSize.Y
		local y = instance.CanvasPosition.Y

		if v < y then
			y = v - 8
		elseif y + instance.AbsoluteWindowSize.Y < v2 then
			y = v2 - instance.AbsoluteWindowSize.Y + 8
		end

		instance.CanvasPosition = Vector2.new(
			0,
			(math.clamp(y, 0, (math.max(0, instance.AbsoluteCanvasSize.Y - instance.AbsoluteWindowSize.Y))))
		)
	end

	local selectedObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
		if not p.IsOpen then
			return
		end

		for _, item in items do
			if GuiService.SelectedObject ~= item.Button.Root then
				continue
			end

			reveal(item)
			break
		end
	end)
	instance.Destroying:Connect(function()
		selectedObjectChangedConnection:Disconnect()
	end)
end

return Navigation