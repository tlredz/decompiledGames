local HotbarOrder

if script then
	HotbarOrder = require(script.Parent.HotbarOrder)
else
	HotbarOrder = require("./HotbarOrder")
end

return {
	start = function(data)
		local v = HotbarOrder.new(data.MakeSlot)
		local total = 0
		return data.Heartbeat:Connect(function(dt)
			total += dt

			if total >= 0.1 then
				total = 0
				local selectedObject, v2 = v(
					data.Slots,
					data.SlotsByTool,
					data.HotbarSize,
					data.GuiService.SelectedObject,
					data.Dragging,
					data.InventoryFrame.Visible
				)

				if v2 then
					data.Refresh()
				end

				if selectedObject ~= data.GuiService.SelectedObject then
					data.GuiService.SelectedObject = selectedObject
				end
			end

			data.UpdateIcon()
		end)
	end
}