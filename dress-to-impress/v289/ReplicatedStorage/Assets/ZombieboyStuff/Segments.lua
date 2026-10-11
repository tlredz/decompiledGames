local TweenService = game:GetService("TweenService")
return {
	Move = function(_, instance)
		local back = instance:WaitForChild("back")
		local v = {
			[back:WaitForChild("Left")] = {
				OffsetPos = CFrame.new(-25, 0, 0),
				OffsetAngle = CFrame.Angles(0, -0.7853981633974483, 0)
			},
			[back:WaitForChild("Right")] = {
				OffsetPos = CFrame.new(25, 0, 0),
				OffsetAngle = CFrame.Angles(0, 0.7853981633974483, 0)
			}
		}

		for k in v do
			if not v[k].OriginalCFrame then
				v[k].OriginalCFrame = k:GetPivot()
			end
		end

		for folder, v2 in v do
			local folder2 = folder

			local function light(enabled)
				for _, descendant in folder2:GetDescendants() do
					if descendant.Name == "Bro" then
						descendant.Transparency = enabled == true and 0 or 1
					elseif descendant.Name == "LightPart" then
						descendant.SurfaceLight.Enabled = enabled
					end
				end
			end

			for _, descendant in folder:GetDescendants() do
				if descendant.Name == "Bro" then
					descendant.Transparency = 1
				elseif descendant.Name == "LightPart" then
					descendant.SurfaceLight.Enabled = false
				end
			end

			folder:PivotTo(v2.OriginalCFrame)
			local v3 = v2.OriginalCFrame * v2.OffsetPos * v2.OffsetAngle
			local cframeValue = Instance.new("CFrameValue")
			cframeValue.Value = v2.OriginalCFrame
			local v4 = folder
			cframeValue.Changed:Connect(function(cframe)
				v4:PivotTo(cframe)
			end)
			TweenService:Create(cframeValue, TweenInfo.new(7.5), { Value = v3 }):Play()
			local folder3 = folder
			task.delay(8, function()
				cframeValue:Destroy()

				for _, descendant in folder3:GetDescendants() do
					if descendant.Name == "Bro" then
						descendant.Transparency = 0
					elseif descendant.Name == "LightPart" then
						descendant.SurfaceLight.Enabled = true
					end
				end
			end)
		end
	end
}