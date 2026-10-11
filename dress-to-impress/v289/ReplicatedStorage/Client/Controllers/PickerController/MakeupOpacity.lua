local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MakeupOpacity = {
	MakeupEvent = require(ReplicatedStorage.Packages.Signal).new()
}

function MakeupOpacity.Load(_, instance)
	local makeupOpacity = instance:WaitForChild("MakeupOpacity")
	local flag = false

	local function updateDragger(p: number, _: number)
		local guiInset, _ = GuiService:GetGuiInset()
		local v = math.clamp(
			math.floor(p - makeupOpacity.AbsolutePosition.X - guiInset.X) / makeupOpacity.AbsoluteSize.X,
			0,
			1
		)
		makeupOpacity.Dragger.Position = UDim2.fromScale(v, 0.5)
		makeupOpacity.Dragger.Percentage.Text = math.round(v * 100) .. "%"
		makeupOpacity.BG.Size = UDim2.fromScale(v, 0.6)
		MakeupOpacity.MakeupEvent:Fire(v)
	end

	makeupOpacity.MouseButton1Up:Connect(function()
		flag = false
	end)
	makeupOpacity.MouseLeave:Connect(function()
		flag = false
	end)
	makeupOpacity.MouseButton1Down:Connect(function(p: number, p2: number)
		flag = true
		updateDragger(p, p2)
	end)
	makeupOpacity.MouseMoved:Connect(function(p: number, p2: number)
		if flag then
			updateDragger(p, p2)
		end
	end)
end

return MakeupOpacity