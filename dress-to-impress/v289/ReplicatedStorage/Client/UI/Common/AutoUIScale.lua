local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local New = Fusion.New
local Hydrate = Fusion.Hydrate
local Cleanup = Fusion.Cleanup
local value = Fusion.Value
return function(data)
	local scale = value(1)
	local v = New("UIScale")({ Parent = data.parent })

	local function computeScale(x: number, y: number, ignoreGuiInset: boolean)
		if not ignoreGuiInset then
			local v2 = y - GuiService:GetGuiInset().Y
			y = v2 < 1 and 1 or v2
		end

		local resolution = data.resolution
		local dominantAxis = data.dominantAxis or 0.5
		local minScale = data.minScale or 0.1
		local v2 = math.log(x / resolution.X, 2)
		return (math.max(2 ^ (v2 + (math.log(y / resolution.Y, 2) - v2) * dominantAxis), minScale))
	end

	local screenGui = v:FindFirstAncestorWhichIsA("ScreenGui") or v:FindFirstAncestorWhichIsA("DockWidgetPluginGui")
	local absoluteSizeChangedConnection = nil

	if screenGui then
		local ignoreGuiInset = not screenGui:IsA("DockWidgetPluginGui") and screenGui.IgnoreGuiInset

		local function update() -- 1 equivalent call inferred from this helper
			local absoluteSize = screenGui.AbsoluteSize
			scale:set((computeScale(absoluteSize.X, absoluteSize.Y, ignoreGuiInset)))
		end

		update() -- inferred equivalent call
		absoluteSizeChangedConnection = screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	else
		absoluteSizeChangedConnection = v.AncestryChanged:Connect(function(_, _)
			local screenGui2 = v:FindFirstAncestorWhichIsA("ScreenGui")
				or v:FindFirstAncestorWhichIsA("DockWidgetPluginGui")

			if screenGui2 then
				absoluteSizeChangedConnection:Disconnect()
				local ignoreGuiInset = not screenGui2:IsA("DockWidgetPluginGui") and screenGui2.IgnoreGuiInset

				local function update() -- 1 equivalent call inferred from this helper
					local absoluteSize = screenGui2.AbsoluteSize
					scale:set((computeScale(absoluteSize.X, absoluteSize.Y, ignoreGuiInset)))
				end

				update() -- inferred equivalent call
				absoluteSizeChangedConnection = screenGui2:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
			end
		end)
	end

	return Hydrate(v)({
		Scale = scale,
		[Cleanup] = function()
			if absoluteSizeChangedConnection then
				absoluteSizeChangedConnection:Disconnect()
			end
		end
	}), scale
end