return {
	attach = function(instance, items, p)
		local function resize()
			local x = instance.AbsoluteWindowSize.X

			for _, item in items do
				item.Root.Size = UDim2.new(0, x * 0.315, 0.97, 0)
			end

			p.Padding = UDim.new(0, x * 0.015)

			for _, child in instance:GetChildren() do
				if child.Name == "Padding" then
					child.Size = UDim2.new(0, x * 0.008, 0.97, 0)
				end
			end
		end

		instance:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(resize)
		resize()
	end
}