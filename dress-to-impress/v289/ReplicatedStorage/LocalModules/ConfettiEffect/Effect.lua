local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Fusion = require(script.Parent:WaitForChild("Fusion"))
local New = Fusion.New
local Children = Fusion.Children
local Cleanup = Fusion.Cleanup
local value = Fusion.Value
local Computed = Fusion.Computed
local ForPairs = Fusion.ForPairs
local _ = {
	fuzz = 0.2,
	force = 30,
	forceFuzz = 20,
	drag = 0.95,
	gravity = 0.15,
	rotSpeed = 2
}
return function(p)
	local connections = {}
	local random = Random.new()
	local v = value({})

	local function fireConfetti(p2, p3, vector)
		local v2 = v:get()

		for _ = 1, p2 do
			local v3 = (vector.Unit + Vector2.new(random:NextNumber(-0.2, 0.2), random:NextNumber(-0.2, 0.2))).Unit * (30 + random:NextNumber(-20, 20))
			v2[{
				id = HttpService:GenerateGUID(),
				x = value(p3.X),
				y = value(p3.Y),
				rotation = value(random:NextInteger(0, 360)),
				life = value(5 + random:NextNumber(0, 2)),
				velocity_x = v3.X,
				velocity_y = v3.Y
			}] = true
		end

		v:set(v2)
	end

	local v2 = nil
	table.insert(connections, p.Event:Connect(function()
		fireConfetti(20, v2.AbsoluteSize * Vector2.new(0, 1), Vector2.new(1, -1))
		fireConfetti(20, v2.AbsoluteSize, Vector2.new(-1, -1))
	end))
	table.insert(connections, RunService.RenderStepped:Connect(function(dt: number)
		local v3 = v:get()

		for k in pairs(v3) do
			local v4 = k.life:get() - dt

			if v4 <= 0 then
				v3[k] = nil
			else
				k.life:set(v4)
				k.x:set(k.x:get() + k.velocity_x)
				k.y:set(k.y:get() + k.velocity_y)
				k.velocity_x *= 0.95
				k.velocity_y *= 0.95
				k.velocity_y += 0.15
				k.rotation:set(k.rotation:get() + 2)
			end
		end

		v:set(v3)
	end))
	v2 = New("Frame")({
		Name = "Confetti",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = -100,
		[Cleanup] = connections,
		[Children] = ForPairs(v, function(data)
			local number = random:NextNumber(20, 30)
			local v3 = number * random:NextNumber(0.4, 0.6)
			local color = Color3.fromRGB(255, 219, 244)
			return data.id, New("Frame")({
				Name = "Confetti",
				Position = Computed(function()
					return UDim2.fromOffset(data.x:get(), data.y:get())
				end),
				Size = UDim2.fromOffset(number, v3),
				Rotation = data.rotation,
				BackgroundColor3 = color,
				BackgroundTransparency = Computed(function()
					return 1 - math.clamp(data.life:get(), 0, 1)
				end)
			})
		end, Fusion.cleanup)
	})
	return v2
end