local color = Color3.fromRGB(80, 255, 70)
return {
	new = function(p, items)
		local colors = {}
		local highlight = nil
		local v = false
		local v2 = -1e999
		local v3 = {
			update = function(p2, p3)
				if v ~= p2 then
					v = p2

					if p2 then
						for _, item in items do
							colors[item] = item.Color
							item.Color = color:Lerp(item.Color, 0.12)
						end

						highlight = Instance.new("Highlight")
						local v3 = highlight
						highlight.Name = "IncomeCharge"
						v3.Adornee = p
						local v4 = highlight
						local v5 = highlight
						local color2 = Color3.fromRGB(202, 255, 140)
						v4.FillColor = color
						v5.OutlineColor = color2
						highlight.DepthMode = Enum.HighlightDepthMode.Occluded
						local v6 = highlight
						highlight.OutlineTransparency = 0.2
						v6.Parent = p
					else
						for k, color2 in colors do
							if k.Parent then
								k.Color = color2
							end
						end

						table.clear(colors)

						if highlight then
							highlight:Destroy()
							highlight = nil
						end
					end
				end

				if highlight then
					highlight.FillTransparency = math.clamp((p3 - v2) / 0.18, 0, 1) * 0.32 + 0.18
				end
			end,
			pulse = function(p2)
				v2 = p2
			end
		}

		function v3.destroy()
			v3.update(false, 0)
		end

		return v3
	end
}