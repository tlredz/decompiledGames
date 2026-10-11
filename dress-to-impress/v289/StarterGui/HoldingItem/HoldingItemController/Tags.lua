local CollectionService = game:GetService("CollectionService")
return {
	Init = function(_)
		local v = {}

		local function addObject(adornee)
			if v[adornee] then
				return
			end

			v[adornee] = {}
			local clickDetector = adornee:WaitForChild("ClickDetector")
			table.insert(v[adornee], clickDetector.MouseHoverEnter:Connect(function()
				script.Highlight.Adornee = adornee
			end))
			table.insert(v[adornee], clickDetector.MouseHoverLeave:Connect(function()
				script.Highlight.Adornee = nil
			end))
		end

		for _, v2 in CollectionService:GetTagged("HoldableItem") do
			task.spawn(addObject, v2)
		end

		CollectionService:GetInstanceAddedSignal("HoldableItem"):Connect(addObject)

		local function cleanObject(p)
			if not v[p] then
				return
			end

			for k, connection in v[p] do
				connection:Disconnect()
				v[p][k] = nil
			end

			v[p] = nil
		end

		CollectionService:GetInstanceRemovedSignal("HoldableItem"):Connect(cleanObject)
	end
}