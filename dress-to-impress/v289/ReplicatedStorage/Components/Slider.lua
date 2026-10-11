local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Packages = ReplicatedStorage.Packages
local Janitor = require(Packages.Janitor)
local SliderTemplate = ReplicatedStorage.Assets.UI.Templates.SliderTemplate
local v = nil

local function Slider(data)
	local maid = Janitor.new()
	local v2 = false
	local slider = maid:Add(SliderTemplate:Clone(), "Destroy")
	local dragger = slider:FindFirstChild("Dragger")
	local background = slider:FindFirstChild("Background")
	local v3 = false
	local v4 = nil

	local function updatePosition(x: number, _: number)
		local guiInset, _ = GuiService:GetGuiInset()
		local v5 = math.clamp(math.floor(x - slider.AbsolutePosition.X - guiInset.X), 0, slider.AbsoluteSize.X) / slider.AbsoluteSize.X
		dragger.Position = UDim2.fromScale(v5, 0.5)
		background.Size = UDim2.fromScale(v5, 1)
		v4 = v5

		if data.onDragged and typeof(data.onDragged) == "function" then
			data.onDragged(v5)
		elseif data.onDragged then
			warn("Slider prop onDragged must be a callback function!")
		end
	end

	local function endInput() -- 2 equivalent calls inferred from this helper
		if not v2 then
			return
		end

		if data.onEnded and typeof(data.onEnded) == "function" and v4 then
			data.onEnded(v4 * 100)
		end
	end

	maid:Add(dragger.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			v = dragger
			v3 = true
			local mouseLocation = UserInputService:GetMouseLocation()
			updatePosition(mouseLocation.X, mouseLocation.Y)
		end
	end), "Disconnect")
	maid:Add(UserInputService.InputChanged:Connect(function(input)
		if
			v3
			and v == dragger
			and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputState == Enum.UserInputState.Cancel)
		then
			updatePosition(input.Position.X, input.Position.Y)
			return
		end

		v3 = false
		endInput() -- inferred equivalent call
	end), "Disconnect")
	maid:Add(UserInputService.InputEnded:Connect(function(input)
		if
			(input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
			and v3
		then
			v3 = false
			endInput() -- inferred equivalent call
		end
	end), "Disconnect")
	maid:Add(slider.Destroying:Once(function()
		maid:Destroy()
	end), "Disconnect")

	if data.initialPercentage then
		dragger.Position = UDim2.fromScale(data.initialPercentage / 100, 0.5)
		background.Size = UDim2.fromScale(data.initialPercentage / 100, 1)
	end

	slider.Position = data.position or UDim2.fromScale(0.5, 0.5)
	slider.Size = data.size
	v2 = true
	return {
		slider = slider,
		set = function(_, p: number, flag: boolean?)
			dragger.Position = UDim2.fromScale(p, 0.5)
			background.Size = UDim2.fromScale(p, 1)

			if data.onDragged and flag ~= false then
				data.onDragged(p / 100)
			end
		end,
		cleanup = function(_)
			if Janitor.Is(maid) then
				maid:Destroy()
			end
		end
	}
end

return Slider