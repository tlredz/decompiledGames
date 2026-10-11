local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Slider = require(ReplicatedStorage.Components.Slider)
require(ReplicatedStorage.Utilities.ColorWheelUtil)
require(Packages.Signal)
local v = { "Bloom", "Blur", "ColorCorrection", "DepthOfField", "SunRays" }
local LightingEditor = {}
local v2 = {}

local function TempAdjustLighting(name, name2, p) -- 2 equivalent calls inferred from this helper
	if not game.Players.LocalPlayer:GetAttribute("PHOTO_MODE") then
		return
	end

	if table.find(v, name) then
		name ..= "Effect"
	end

	LightingEditor.SettingChangedSignal:Fire(name, name2, p)
end

local flag = false

local function SetupColorPicker(frame)
	local colorPreview = frame:FindFirstChild("ColorPreview")

	if not colorPreview then
		warn("No preveiw frame for ", frame.Name)
		return
	end

	local imageButton = colorPreview:FindFirstChild("ImageButton")
	imageButton.Activated:Connect(function()
		if flag then
			return
		end

		flag = true
		LightingEditor.ColorSignal:Fire(frame, imageButton)
		task.delay(1, function()
			flag = false
		end)
	end)
	imageButton:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
		TempAdjustLighting(frame.Parent.Name, frame.Name, imageButton.BackgroundColor3) -- inferred equivalent call
	end)
	frame:FindFirstChild("Reset").Button.Activated:Connect(function()
		imageButton.BackgroundColor3 = frame:GetAttribute("default")
	end)
	return imageButton
end

local function SetupSlider(frame)
	local v3 = nil
	local min = frame:GetAttribute("min")
	local max = frame:GetAttribute("max")

	local function onDragged()
		local slider = v3.slider
		local min2 = slider:GetAttribute("min")
		local max2 = slider:GetAttribute("max")
		local scale = slider.Dragger.Position.X.Scale
		local v4 = min2 + (max2 - min2) * scale
		frame.Current.Input.Text = string.format("%0.2f", v4)
		slider.Background.Size = UDim2.fromScale(scale, 1)
		TempAdjustLighting(frame.Parent.Name, frame.Name, v4) -- inferred equivalent call
	end

	v3 = Slider({
		initialPercentage = 50,
		onDragged = onDragged,
		position = UDim2.fromScale(0.355, 0.75),
		size = UDim2.fromScale(0.6, 0.4)
	})
	v3.slider.AnchorPoint = Vector2.new(0, 0.5)
	v3.slider.Parent = frame
	v3.slider:SetAttribute("min", min)
	v3.slider:SetAttribute("max", max)
	v3.slider:SetAttribute("ofType", frame.Name)
	v3.slider.Background.Size = UDim2.fromScale(v3.slider.Dragger.Position.X.Scale, 1)
	frame.Current.Input.Text = string.format("%0.2f", max / 2)
	frame.Current.Input.FocusLost:Connect(function()
		local text = tonumber(frame.Current.Input.Text)
		local v4

		if text then
			v4 = math.clamp(text, min, max)
		else
			v4 = max / 2
		end

		frame.Current.Input.Text = string.format("%.2f", v4)
		local v5 = (v4 - min) / (max - min)
		v3:set(v5)
		print(v4, v5)
		onDragged()
	end)
	frame.Reset.Button.Activated:Connect(function()
		local v4 = ((v3.slider:GetAttribute("default") or max / 2) - min) / (max - min)
		v3:set(v4)
		onDragged()
	end)
	return v3
end

function LightingEditor.LoadPrevious(_)
	print("PREVIOUS: ", v2)

	for k, v3 in pairs(v2) do
		for k2, button in pairs(v3) do
			if type(button) == "table" then
				local slider = button.slider
				local min = slider:GetAttribute("min")
				local max = slider:GetAttribute("max")
				local scale = slider.Dragger.Position.X.Scale
				local v4 = min + (max - min) * scale

				if game.Players.LocalPlayer:GetAttribute("PHOTO_MODE") then
					local v5

					if table.find(v, k) then
						v5 = k .. "Effect"
					else
						v5 = k
					end

					LightingEditor.SettingChangedSignal:Fire(v5, k2, v4)
				end
			elseif button:IsA("ImageButton") then
				local backgroundColor3 = button.BackgroundColor3

				if game.Players.LocalPlayer:GetAttribute("PHOTO_MODE") then
					local v4

					if table.find(v, k) then
						v4 = k .. "Effect"
					else
						v4 = k
					end

					LightingEditor.SettingChangedSignal:Fire(v4, k2, backgroundColor3)
				end
			end
		end
	end
end

function LightingEditor.Reset(_, items)
	warn("new default: ", items)

	for k, item in pairs(items) do
		if v2[k] then
			local v3 = v2[k]

			for k2, v4 in pairs(v3) do
				local backgroundColor = item[k2]

				if backgroundColor then
					if typeof(backgroundColor) == "Color3" then
						v4.Parent.Parent:SetAttribute("default", backgroundColor)
						v4.BackgroundColor3 = backgroundColor
					elseif type(backgroundColor) == "number" then
						v4.slider:SetAttribute("default", backgroundColor)
						local min = v4.slider:GetAttribute("min")
						local max = v4.slider:GetAttribute("max")
						v4:set((backgroundColor - min) / (max - min))
					end
				else
					warn("cannot index ", k2, " in ", k)
				end
			end
		else
			warn("no setting for ", k, " in ", v2)
		end
	end

	LightingEditor.Edited = false
end

local lightingEditor = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Photo Mode"):WaitForChild("LightingEditor")

for _, child in lightingEditor:WaitForChild("Menu"):WaitForChild("Sections"):WaitForChild("Lighting"):WaitForChild("Pages"):GetChildren() do
	local v3 = {}

	for _, frame in child:GetChildren() do
		if not frame:IsA("Frame") then
			continue
		end

		local kind = frame:GetAttribute("Type")

		if kind == "Slider" then
			v3[frame.Name] = SetupSlider(frame)
		elseif kind == "ColorPicker" then
			v3[frame.Name] = SetupColorPicker(frame)
		end
	end

	if table.find(v, child.Name) then
		v2[child.Name .. "Effect"] = v3
	else
		v2[child.Name] = v3
	end
end

lightingEditor.Reset.Visible = false
return LightingEditor