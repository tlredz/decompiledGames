local ImageDisplay = {}
local communityStores = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores")
local scriptTemplates = communityStores:WaitForChild("ScriptTemplates")
local parentModule = require(script.Parent.Parent.Parent)
require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local configureImageDisplay = communityStores:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Prompts"):WaitForChild("ConfigureImageDisplay")
local list = configureImageDisplay:WaitForChild("Options"):WaitForChild("List")
local v = {
	Images = "rbxassetid://12455473978,rbxassetid://12456771966,rbxassetid://12456790899",
	HeaderText = "",
	CornerRadiusScale = 0.05,
	CycleTime = 5,
	DisplayHeightScale = 0.3
}

local function GetImageURLsFromInputString(value)
	local v2 = string.gsub(value, "%D+", ",")
	local result = {}
	local v3 = false

	for _, v4 in pairs(string.split(v2, ",")) do
		local v5 = tonumber(v4)

		if not (v5 and v5 > 100) then
			continue
		end

		local productInfo = ItemDetailsFetcher:GetProductInfo(v5, false, 1, false)

		if not productInfo then
			continue
		end

		if productInfo.AssetTypeId == Enum.AssetType.Image.Value then
			table.insert(result, "rbxassetid://" .. v5)
		elseif productInfo.AssetTypeId == Enum.AssetType.Decal.Value then
			v3 = true
		end
	end

	return result, v3
end

function ImageDisplay.New(_, data)
	setmetatable(data, { __index = v })
	local clone = scriptTemplates.SectionAssets.ImageDisplay:Clone()
	local main = clone:WaitForChild("Main")
	local configuration = Instance.new("Configuration", clone)
	configuration.Name = "Configs"
	configuration:SetAttribute("HeaderText", data.HeaderText)
	configuration:SetAttribute("Images", data.Images)
	configuration:SetAttribute("CornerRadiusScale", data.CornerRadiusScale)
	configuration:SetAttribute("CycleTime", data.CycleTime)
	configuration:SetAttribute("DisplayHeightScale", data.DisplayHeightScale)
	clone.LayoutOrder = data.LayoutOrder

	local function Reload()
		for _, guiObject in pairs(main.PageHolder:GetChildren()) do
			if guiObject:IsA("GuiObject") then
				guiObject:Destroy()
			end
		end

		clone.Header.HeaderText.Text = configuration:GetAttribute("HeaderText")
		main.SizeConstraint = Enum.SizeConstraint.RelativeXX
		main.Size = UDim2.fromScale(1, configuration:GetAttribute("DisplayHeightScale"))
		local v2 = string.split(configuration:GetAttribute("Images"), ",")

		for k, image in pairs(v2) do
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Size = UDim2.fromScale(1, 1)
			imageLabel.ScaleType = Enum.ScaleType.Fit
			imageLabel.BackgroundTransparency = 1
			imageLabel.BorderSizePixel = 0
			imageLabel.LayoutOrder = k
			imageLabel.Image = image
			imageLabel.Parent = main.PageHolder
			local uiCorner = Instance.new("UICorner", imageLabel)
			uiCorner.CornerRadius = UDim.new(configuration:GetAttribute("CornerRadiusScale"), 0)
		end

		main.Next.Visible = #v2 > 1
		main.Previous.Visible = #v2 > 1
	end

	local lastTime = tick()
	local RunService = game:GetService("RunService")
	local heartbeatConnection = RunService.Heartbeat:Connect(function()
		if tick() - lastTime > math.max(1, configuration:GetAttribute("CycleTime")) then
			lastTime = tick()

			if main.Next.Visible then
				main.PageHolder.UIPageLayout:Next()
			end
		end
	end)
	main.Next.Activated:Connect(function()
		lastTime = tick()
		main.PageHolder.UIPageLayout:Next()
	end)
	main.Previous.Activated:Connect(function()
		lastTime = tick()
		main.PageHolder.UIPageLayout:Previous()
	end)
	main.Destroying:Once(function()
		heartbeatConnection:Disconnect()
	end)
	clone:GetAttributeChangedSignal("Reload"):Connect(Reload)
	clone:SetAttribute("Reload", 1)
	clone:GetAttributeChangedSignal("IsRendered"):Connect(function()
		if clone:GetAttribute("IsRendered") then
			main.PageHolder.Visible = true
		else
			main.PageHolder.Visible = false
		end
	end)
	return clone
end

function ImageDisplay.Serialize(_, p)
	local attributes = p.Configs:GetAttributes()
	attributes.Type = script.Name
	attributes.LayoutOrder = p.LayoutOrder
	return attributes
end

local connections = {}

local function StopConfiguring() -- 5 equivalent calls inferred from this helper
	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	configureImageDisplay.Visible = false
	table.clear(connections)
end

function ImageDisplay.Configure(_, instance)
	StopConfiguring() -- inferred equivalent call
	parentModule:DisplayPrompt(configureImageDisplay)

	local function AddImage(image: string, value: number) -- 2 equivalent calls inferred from this helper
		local clone = list.Images.UIListLayout.ImageButton:Clone()
		clone.Image = image
		clone.LayoutOrder = value or 0
		clone.Activated:Connect(function()
			ModalPrompt.Prompt({
				Title = "Delete image?",
				Text = "Would you like to delete this image?",
				Buttons = {
					{ Text = "Cancel" },
					{
						Text = "Delete",
						OnClick = function()
							clone:Destroy()
						end
					}
				}
			})
		end)
		clone.Parent = list.Images
	end

	list.ImageHeightSlider:SetAttribute(
		"Value",
		instance.Configs:GetAttribute("DisplayHeightScale") * 100 or instance.Configs:GetAttribute("OriginalValue")
	)
	list.RoundedCornersSlider:SetAttribute(
		"Value",
		instance.Configs:GetAttribute("CornerRadiusScale") * 100 or list.RoundedCornersSlider:GetAttribute("OriginalValue")
	)

	for _, button in pairs(list.Images:GetChildren()) do
		if button:IsA("GuiButton") and button.Image ~= "" then
			button:Destroy()
		end
	end

	for k, v2 in pairs(string.split(instance.Configs:GetAttribute("Images"), ",")) do
		AddImage(v2, k) -- inferred equivalent call
	end

	table.insert(connections, list.ApplyChangesOrDeleteSection.Apply.Activated:Once(function()
		local buttons = {}

		for _, button in pairs(list.Images:GetChildren()) do
			if button:IsA("ImageButton") and button.Image ~= "" then
				table.insert(buttons, button)
			end
		end

		table.sort(buttons, function(a, b)
			return a.AbsolutePosition.X < b.AbsolutePosition.X
		end)
		local images = {}

		for _, v2 in pairs(buttons) do
			table.insert(images, v2.Image)
		end

		instance.Configs:SetAttribute("CornerRadiusScale", list.RoundedCornersSlider:GetAttribute("Value") / 100)
		instance.Configs:SetAttribute("DisplayHeightScale", list.ImageHeightSlider:GetAttribute("Value") / 100)
		instance.Configs:SetAttribute("Images", table.concat(images, ","))
		instance:SetAttribute("Reload", instance:GetAttribute("Reload") + 1)
		StopConfiguring() -- inferred equivalent call
	end))
	table.insert(connections, list.ApplyChangesOrDeleteSection.Delete.Activated:Connect(function()
		ModalPrompt.Prompt({
			Title = "Delete section?",
			Text = "Are you sure you would like to delete this section?",
			Buttons = {
				{ Text = "Cancel" },
				{
					Text = "Delete",
					OnClick = function()
						StopConfiguring() -- inferred equivalent call
						instance:Destroy()
					end
				}
			}
		})
	end))
	table.insert(connections, configureImageDisplay.Options.Exit.Activated:Once(function()
		StopConfiguring() -- inferred equivalent call
	end))
	table.insert(connections, configureImageDisplay:GetPropertyChangedSignal("Visible"):Once(function()
		StopConfiguring() -- inferred equivalent call
	end))
	table.insert(connections, list.RoundedCornersSlider:GetAttributeChangedSignal("Value"):Connect(function()
		for _, button in pairs(list.Images:GetChildren()) do
			if button:IsA("ImageButton") and button.Image ~= "" then
				button.UICorner.CornerRadius = UDim.new(list.RoundedCornersSlider:GetAttribute("Value") / 100, 0)
			end
		end
	end))
	table.insert(connections, list.Images.AddImage.Activated:Connect(function()
		local v2 = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
			PromptText = "Enter link to Roblox Image",
			PlaceHolderText = "Enter link(s)",
			FramePosition = UDim2.fromScale(0.65, 0.5)
		})

		if v2 then
			local v3, v4 = GetImageURLsFromInputString(v2)

			if v4 then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
					"You can find your uploaded images at: <b>Development Items > Images</b> on <font color=\"#96f6ff\"><b>create.roblox.com/creations</b></font>",
					8
				)
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
					"An <font color=\"#00ff00\"><b>Image Id</b></font> is required, which is <font color=\"#ffbb00\"><b><u>NOT</u></b></font> the same as a <font color=\"#ff0000\">Decal Id</font>.",
					6
				)
			end

			for _, v5 in pairs(v3) do
				AddImage(v5) -- inferred equivalent call
			end
		end
	end))
end

return ImageDisplay