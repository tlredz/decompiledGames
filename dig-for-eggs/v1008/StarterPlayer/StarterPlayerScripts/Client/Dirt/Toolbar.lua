local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Previews = require(script.Parent.Previews)
local ItemPreview = require(script.Parent.ItemPreview)
local Types = Previews.Types

local function decorate(parent, text)
	local kind = Types[text]
	local v

	if not (kind.image and kind.image ~= "") then
		v = kind.create()
	end

	if not (v or kind.image) then
		return nil
	end

	local frame = Instance.new("Frame")
	frame.Name = "ItemStack"
	frame:SetAttribute("ItemName", text)
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	frame.Active = false
	frame.ZIndex = 3
	frame.Parent = parent

	if kind.image and kind.image ~= "" then
		local imageLabel = Instance.new("ImageLabel")
		local image = kind.image
		imageLabel.Name = "PotionArt"
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = image
		local udim = UDim2.fromScale(1, 1)
		local fit = Enum.ScaleType.Fit
		imageLabel.Size = udim
		imageLabel.ScaleType = fit
		imageLabel.ZIndex = 3
		imageLabel.Parent = frame
	else
		ItemPreview.mount(frame, v, kind.distance, kind.zoom)
	end

	local function label(name, position, size, text2)
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = name
		textLabel.BackgroundTransparency = 1
		textLabel.Position = position
		textLabel.Size = size
		textLabel.Text = text2
		textLabel.TextScaled = true
		textLabel.Font = Enum.Font.FredokaOne
		textLabel.TextColor3 = Color3.fromRGB(255, 248, 226)
		textLabel.ZIndex = 4
		textLabel.Parent = frame
		local uiStroke = Instance.new("UIStroke")
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		uiStroke.Thickness = 0.065
		uiStroke.Color = Color3.fromRGB(49, 31, 20)
		uiStroke.Parent = textLabel
		return textLabel
	end

	local parent2 = label("Count", UDim2.fromScale(0.49, 0.58), UDim2.fromScale(0.46, 0.3), "")
	parent2.TextXAlignment = Enum.TextXAlignment.Right
	local uiScale = Instance.new("UIScale")
	uiScale.Name = "PopScale"
	uiScale.Parent = parent2
	return frame
end

return {
	start = function()
		local backpackGui = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("BackpackGui")
		local v = {}

		local function watch(label)
			if not label:IsA("TextLabel") or label.Name ~= "ToolName" or v[label] then
				return
			end

			local v2 = false

			local function refresh()
				v2 = false

				if not label.Parent then
					return
				end

				local parent = label.Parent
				local text, v3 = label.Text:match("^(.-) %[%s*x(%d+)%]$")
				local v4 = tonumber(v3)

				if not text and Types[label.Text] then
					text = label.Text
					v4 = 1
				end

				local itemStack = parent:FindFirstChild("ItemStack")
				local v5 = itemStack and itemStack:GetAttribute("ItemName") ~= text

				if v5 then
					itemStack:Destroy()
					itemStack = nil
				end

				if v4 and Types[text] then
					local v6 = itemStack or decorate(parent, text)

					if not v6 then
						label.Visible = true
						return
					end

					label.Visible = false
					local count = v6.Count
					count.Visible = v4 > 1
					local text2 = not (v4 > 1) and "" or `x{v4}`

					if count.Text ~= text2 then
						local v7 = tonumber(count.Text:match("%d+")) or 0
						count.Text = text2

						if v7 < v4 then
							count.PopScale.Scale = 1.25
							TweenService:Create(count.PopScale, TweenInfo.new(0.22, Enum.EasingStyle.Back), {
								Scale = 1
							}):Play()
						end
					end
				elseif itemStack or v5 then
					if itemStack then
						itemStack:Destroy()
					end

					local icon = parent:FindFirstChild("Icon")
					label.Visible = not icon or icon.Image == ""
				end
			end

			local function queue() -- 1 equivalent call inferred from this helper
				if not v2 then
					v2 = true
					task.defer(refresh)
				end
			end

			local v3 = {
				label:GetPropertyChangedSignal("Text"):Connect(queue),
				label:GetPropertyChangedSignal("Visible"):Connect(queue)
			}
			v[label] = { Refresh = queue }
			label.Destroying:Once(function()
				for _, connection in v3 do
					connection:Disconnect()
				end

				v[label] = nil
			end)
			queue() -- inferred equivalent call
		end

		local flag = false
		Previews.Changed:Connect(function()
			if flag then
				return
			end

			flag = true
			task.defer(function()
				flag = false

				for _, v2 in v do
					v2.Refresh()
				end
			end)
		end)
		backpackGui.DescendantAdded:Connect(watch)

		for _, descendant in backpackGui:GetDescendants() do
			watch(descendant)
		end
	end
}