local TweenService = game:GetService("TweenService")
local v = {}
return {
	Bath = {
		On = function(_, instance)
			local start = instance:FindFirstChild("Start")
			local finish = instance:FindFirstChild("Finish")

			if not (start and finish) then
				return
			end

			start:SetAttribute("OriginalSize", start:GetAttribute("OriginalSize") or start.Size)
			start:SetAttribute("OriginalTransparency", start:GetAttribute("OriginalTransparency") or start.Transparency)
			start:SetAttribute("OriginalCFrame", start:GetAttribute("OriginalCFrame") or start.CFrame)
			start.Size = start:GetAttribute("OriginalSize")
			start.Transparency = start:GetAttribute("OriginalTransparency")
			start.CFrame = start:GetAttribute("OriginalCFrame")

			if v[start] then
				v[start]:Cancel()
			end

			local tween = TweenService:Create(start, TweenInfo.new(4), {
				Transparency = 0,
				Size = finish.Size,
				CFrame = finish.CFrame
			})
			v[start] = tween
			tween:Play()
			tween.Completed:Connect(function()
				v[start] = nil
			end)
		end,
		Off = function(_, instance)
			local start = instance:FindFirstChild("Start")
			local finish = instance:FindFirstChild("Finish")

			if not (start and finish) then
				return
			end

			if v[start] then
				v[start]:Cancel()
			end

			local tween = TweenService:Create(start, TweenInfo.new(1), {
				Transparency = 1,
				Size = start:GetAttribute("OriginalSize") or start.Size,
				CFrame = start:GetAttribute("OriginalCFrame") or start.CFrame
			})
			v[start] = tween
			tween:Play()
			tween.Completed:Connect(function()
				v[start] = nil
			end)
		end
	},
	Sink = {
		On = function(_, instance)
			local start = instance:FindFirstChild("Start")
			local finish = instance:FindFirstChild("Finish")

			if not (start and finish) then
				return
			end

			start:SetAttribute("OriginalSize", start:GetAttribute("OriginalSize") or start.Size)
			start:SetAttribute("OriginalTransparency", start:GetAttribute("OriginalTransparency") or start.Transparency)
			start:SetAttribute("OriginalCFrame", start:GetAttribute("OriginalCFrame") or start.CFrame)
			start.Transparency = start:GetAttribute("OriginalTransparency")
			start.CFrame = start:GetAttribute("OriginalCFrame")

			if v[start] then
				v[start]:Cancel()
			end

			local tween = TweenService:Create(start, TweenInfo.new(4), {
				Transparency = 0,
				CFrame = finish.CFrame
			})
			v[start] = tween
			tween:Play()
			tween.Completed:Connect(function()
				v[start] = nil
			end)
		end,
		Off = function(_, instance)
			local start = instance:FindFirstChild("Start")
			local finish = instance:FindFirstChild("Finish")

			if not (start and finish) then
				return
			end

			if v[start] then
				v[start]:Cancel()
			end

			local tween = TweenService:Create(start, TweenInfo.new(1), {
				Transparency = 1,
				Size = start:GetAttribute("OriginalSize") or start.Size,
				CFrame = start:GetAttribute("OriginalCFrame") or start.CFrame
			})
			v[start] = tween
			tween:Play()
			tween.Completed:Connect(function()
				v[start] = nil
			end)
		end
	},
	Toilet = {
		On = function(_, instance)
			local water = instance:FindFirstChild("Water")

			if not water then
				return
			end

			water:SetAttribute("OriginalSize", water:GetAttribute("OriginalSize") or water.Size)
			water:SetAttribute("OriginalColor", water:GetAttribute("OriginalColor") or water.Color)
			water:SetAttribute("OriginalCFrame", water:GetAttribute("OriginalCFrame") or water.CFrame)
			water:SetAttribute("OriginalTransparency", water:GetAttribute("OriginalTransparency") or water.Transparency)
			water.Size = water:GetAttribute("OriginalSize")
			water.Color = water:GetAttribute("OriginalColor")
			water.CFrame = water:GetAttribute("OriginalCFrame")
			water.Transparency = water:GetAttribute("OriginalTransparency")

			if v[water] then
				v[water]:Cancel()
			end

			local tween = TweenService:Create(water, TweenInfo.new(4), {
				Color = Color3.fromRGB(255, 188, 243),
				CFrame = water:GetAttribute("OriginalCFrame") * CFrame.new(0, 0.175, 0),
				Transparency = 0.4
			})
			v[water] = tween
			tween:Play()
			tween.Completed:Connect(function()
				v[water] = nil
			end)
		end,
		Off = function(_, instance)
			local water = instance:FindFirstChild("Water")

			if not water then
				return
			end

			if v[water] then
				v[water]:Cancel()
			end

			local tween = TweenService:Create(water, TweenInfo.new(2), {
				Color = water:GetAttribute("OriginalColor") or water.Color,
				CFrame = water:GetAttribute("OriginalCFrame") or water.CFrame,
				Transparency = water:GetAttribute("OriginalTransparency") or water.Transparency
			})
			v[water] = tween
			tween:Play()
			tween.Completed:Connect(function()
				v[water] = nil
			end)
		end
	}
}