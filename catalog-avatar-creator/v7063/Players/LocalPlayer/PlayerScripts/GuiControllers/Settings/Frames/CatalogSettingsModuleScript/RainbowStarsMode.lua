local LocalPlayer = game.Players.LocalPlayer
local settings = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Settings")
local assets = settings:WaitForChild("ScriptTemplates"):WaitForChild("Assets")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local connections = {}
local v = true
local v2 = {}
local v3 = {
	LocalPlayer.PlayerGui.CatalogGUI,
	LocalPlayer.PlayerGui.SavedOutfitsV3,
	LocalPlayer.PlayerGui.CommunityOutfits,
	LocalPlayer.PlayerGui.CommunityStores,
	LocalPlayer.PlayerGui.EmotesV2,
	LocalPlayer.PlayerGui:FindFirstChild("OutfitLoader"),
	LocalPlayer.PlayerGui.Buttons
}

local function GetRootFrame(parent)
	while parent.Parent and not parent.Parent:IsA("ScreenGui") do
		parent = parent.Parent
	end

	if parent.Parent:IsA("ScreenGui") then
		return parent
	end

	return nil
end

local function AddStroke(parent, p: number?) -- 5 equivalent calls inferred from this helper
	local clone = assets.RainbowStarsModeUIStroke:Clone()
	CollectionService:AddTag(clone, script:GetFullName())
	clone.Thickness = p or clone.Thickness
	clone.Parent = parent
	return clone
end

local function AddStrokeAsOverlayFrame(parent, p: number?)
	local clone = assets.RainbowStrokeAsOverlayFrame:Clone()
	CollectionService:AddTag(clone, script:GetFullName())
	clone.RainbowStarsModeUIStroke.Thickness = p or clone.RainbowStarsModeUIStroke.Thickness
	clone.Size = p and UDim2.new(1, -p * 2, 1, -p * 2) or clone.Size
	clone.Parent = parent
	return clone
end

local function AddGradient(parent, p: number?) -- 2 equivalent calls inferred from this helper
	local clone = assets.RainbowStarsModeUIStroke.CACRainbowUIGradient:Clone()
	clone.Rotation = p or clone.Rotation
	CollectionService:AddTag(clone, script:GetFullName())
	clone.Parent = parent
	return clone
end

local function AddUICorner(parent) -- 1 equivalent call inferred from this helper
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.05, 0)
	CollectionService:AddTag(uiCorner, script:GetFullName())
	uiCorner.Parent = parent
	return uiCorner
end

local function ModifyProperty(p, p2: string, p3) -- 20 equivalent calls inferred from this helper
	if v2[p] == nil then
		v2[p] = {}
	end

	if v2[p][p2] == nil then
		v2[p][p2] = p[p2]
	end

	p[p2] = p3
end

local function AddStarsBackground(guiObject)
	local clone = assets.RainbowStarsModeBackgroundTextureCanvasGroup:Clone()
	local v4 = settings.AbsoluteSize.Y * 0.35
	clone.BackgroundTexture.TileSize = UDim2.fromOffset(v4, v4)
	local uiCorner = guiObject:FindFirstChildOfClass("UICorner")

	if uiCorner then
		local clone_2 = uiCorner:Clone()
		clone_2.Parent = clone
	end

	local tween = TweenService:Create(
		clone.BackgroundTexture,
		TweenInfo.new(15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, 0.005),
		{ Position = UDim2.fromScale(1, 1) }
	)
	local tween2 = TweenService:Create(clone, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		GroupTransparency = 0
	})
	local tween3 = TweenService:Create(clone, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		GroupTransparency = 1
	})
	tween:GetPropertyChangedSignal("PlaybackState"):Connect(function()
		if tween.PlaybackState == Enum.PlaybackState.Playing then
			tween2:Play()
			task.wait(tween.TweenInfo.Time - tween3.TweenInfo.Time)
			tween3:Play()
		end
	end)
	local rootFrame = GetRootFrame(guiObject)

	if rootFrame then
		rootFrame:GetPropertyChangedSignal("Visible"):Connect(function()
			if rootFrame.Visible then
				tween:Play()
			else
				tween:Pause()
			end
		end)

		if rootFrame.Visible then
			tween:Play()
		end
	else
		warn("No RootFrame found for GuiObject:", guiObject:GetFullName())
	end

	CollectionService:AddTag(clone, script:GetFullName())
	clone.Parent = guiObject
end

local function ApplyThemeToObject(descendant)
	if
		descendant:FindFirstAncestorWhichIsA("LuaSourceContainer")
		or descendant:FindFirstAncestor("ScriptTemplates")
	then
		return
	end

	if descendant:IsA("UIStroke") then
		local uiGradient = descendant:FindFirstChildOfClass("UIGradient")

		if uiGradient then
			ModifyProperty(uiGradient, "Color", assets.RainbowStarsModeUIStroke.CACRainbowUIGradient.Color) -- inferred equivalent call
		elseif descendant.Color == Color3.fromRGB(255, 255, 255) then
			AddGradient(descendant) -- inferred equivalent call
		end
	end

	if
		descendant.Parent:IsA("ScreenGui") and descendant:IsA("GuiObject") and descendant.Size ~= UDim2.fromScale(1, 1)
		or descendant.Parent.Parent:IsA("ScreenGui")
		and descendant.Parent:IsA("GuiObject")
		and descendant.Parent.Size == UDim2.fromScale(1, 1)
		and not descendant:IsA("GuiButton")
	then
		local v4 = {}

		if descendant:FindFirstChildOfClass("UICorner") then
			table.insert(v4, descendant)
		else
			for _, guiObject in pairs(descendant:GetChildren()) do
				if
					not guiObject:IsA("GuiObject")
					or guiObject:IsA("GuiButton")
					or guiObject.Size ~= UDim2.fromScale(1, 1)
				then
					continue
				end

				if not guiObject:FindFirstChildOfClass("UICorner") then
					continue
				end

				table.insert(v4, guiObject)
			end
		end

		for _, guiObject in pairs(v4) do
			ModifyProperty(guiObject, "BackgroundColor3", Color3.fromRGB(35, 37, 39)) -- inferred equivalent call
			ModifyProperty(guiObject, "BackgroundTransparency", 0) -- inferred equivalent call

			if guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton") then
				ModifyProperty(guiObject, "ImageTransparency", 1) -- inferred equivalent call
			end

			AddStarsBackground(guiObject)
			AddStroke(guiObject) -- inferred equivalent call
		end
	end

	if descendant:IsA("TextLabel") and descendant.TextColor3 ~= Color3.fromRGB(0, 0, 0) then
		if
			descendant.Parent:IsA("GuiButton")
			and descendant.Parent.BackgroundTransparency == 0
			and (descendant.Parent.BackgroundColor3 == Color3.fromRGB(52, 54, 56) or descendant.Parent.BackgroundColor3 == Color3.fromRGB(90, 93, 97))
		then
			ModifyProperty(descendant.Parent, "BackgroundTransparency", 1) -- inferred equivalent call
			local parent = descendant.Parent
			local clone = assets.RainbowStarsModeUIStroke:Clone()
			CollectionService:AddTag(clone, script:GetFullName())
			clone.Thickness = 2
			clone.Parent = parent
		else
			ModifyProperty(descendant, "TextColor3", Color3.fromRGB(255, 255, 255)) -- inferred equivalent call
			local clone = assets.RainbowStarsModeUIStroke.CACRainbowUIGradient:Clone()
			clone.Rotation = 5
			CollectionService:AddTag(clone, script:GetFullName())
			clone.Parent = descendant
		end
	end

	if descendant:IsA("TextBox") then
		AddStroke(descendant, assets.RainbowStarsModeUIStroke.Thickness / 2) -- inferred equivalent call
		ModifyProperty(descendant, "BackgroundTransparency", 1) -- inferred equivalent call
	end

	if
		(descendant:IsA("ImageLabel") or descendant:IsA("ImageButton"))
		and (string.match(descendant.Image, "6998183803") or string.match(descendant.Image, "6998184600"))
	then
		ModifyProperty(descendant, "ImageTransparency", 1) -- inferred equivalent call
		ModifyProperty(descendant, "BackgroundColor3", Color3.fromRGB(35, 37, 39)) -- inferred equivalent call
	end

	if descendant.Name == "RobuxIcon" and descendant.Parent.Name == "Price" then
		ModifyProperty(descendant, "ImageColor3", Color3.fromRGB(255, 255, 255)) -- inferred equivalent call
		AddGradient(descendant) -- inferred equivalent call
	elseif descendant.Name == "SelectedLine" then
		ModifyProperty(descendant, "BackgroundColor3", Color3.fromRGB(255, 255, 255)) -- inferred equivalent call
		local clone = assets.RainbowStarsModeUIStroke.CACRainbowUIGradient:Clone()
		clone.Rotation = 0
		CollectionService:AddTag(clone, script:GetFullName())
		clone.Parent = descendant
	elseif
		descendant.Name == "Categories"
		and descendant:FindFirstChild("Main")
		and descendant:FindFirstChild("Sub")
	then
		local addStroke = AddStroke(descendant) -- inferred equivalent call
		addStroke.CACRainbowUIGradient.Rotation = 5
	elseif
		descendant:IsA("UIGradient")
		and descendant.Parent:IsA("GuiButton")
		and descendant.Parent.Parent.Name == "HomeScreen"
		and descendant:IsDescendantOf(LocalPlayer.PlayerGui.CatalogGUI)
	then
		ModifyProperty(descendant, "Transparency", NumberSequence.new(1)) -- inferred equivalent call
		AddStroke(descendant.Parent) -- inferred equivalent call
	elseif
		descendant:IsA("ImageLabel")
		and descendant.Name == "AssetImage"
		and descendant.Parent:HasTag("AssetButton")
	then
		ModifyProperty(descendant, "BackgroundTransparency", 1) -- inferred equivalent call
		local clone = assets.RainbowStarsModeUIStroke:Clone()
		CollectionService:AddTag(clone, script:GetFullName())
		clone.Thickness = 2
		clone.Parent = descendant
		AddUICorner(descendant) -- inferred equivalent call
	elseif descendant.Name == "ExitBackground" then
		ModifyProperty(descendant, "Visible", false) -- inferred equivalent call
	end

	if
		descendant:IsA("Folder")
		and descendant.Name == "Fade"
		and descendant:FindFirstAncestorOfClass("ScreenGui") == LocalPlayer.PlayerGui.EmotesV2
	then
		for _, guiObject in pairs(descendant:GetChildren()) do
			if not guiObject:IsA("GuiObject") then
				continue
			end

			if guiObject:FindFirstChildOfClass("UIGradient") then
				ModifyProperty(guiObject, "BackgroundColor3", Color3.fromRGB(35, 37, 39)) -- inferred equivalent call
			else
				ModifyProperty(guiObject, "Visible", false) -- inferred equivalent call
			end
		end
	end

	if
		descendant:IsA("UIGradient")
		and descendant.Parent:IsA("GuiButton")
		and string.match(descendant.Parent.Parent.Name, "CategoryPage")
		and descendant:IsDescendantOf(LocalPlayer.PlayerGui.CommunityOutfits)
	then
		ModifyProperty(descendant, "Transparency", NumberSequence.new(1)) -- inferred equivalent call
		AddStroke(descendant.Parent) -- inferred equivalent call

		if descendant.Parent:FindFirstChild("Icon") then
			ModifyProperty(descendant.Parent.Icon, "Visible", false) -- inferred equivalent call
		end
	end

	if descendant:HasTag("CommunityOutfitButton") and not descendant:FindFirstAncestor("HomeScreen") then
		ModifyProperty(descendant, "BackgroundTransparency", 1) -- inferred equivalent call
		local clone = assets.RainbowStarsModeUIStroke:Clone()
		CollectionService:AddTag(clone, script:GetFullName())
		clone.Thickness = 2
		clone.Parent = descendant
	elseif
		descendant:HasTag("SavedOutfitButton")
		or descendant.Name == "CreateNew"
		and descendant.Parent.Name == "List"
		and descendant.Parent.Parent.Name == "Outfits"
	then
		ModifyProperty(descendant, "BackgroundTransparency", 1) -- inferred equivalent call
		local clone = assets.RainbowStrokeAsOverlayFrame:Clone()
		CollectionService:AddTag(clone, script:GetFullName())
		clone.RainbowStarsModeUIStroke.Thickness = 2
		clone.Size = UDim2.new(1, -4, 1, -4) or clone.Size
		clone.Parent = descendant
	end

	if descendant:IsA("GuiButton") and descendant:IsDescendantOf(LocalPlayer.PlayerGui.Buttons) then
		local clone = assets.RainbowStarsModeUIStroke:Clone()
		CollectionService:AddTag(clone, script:GetFullName())
		clone.Thickness = 2
		clone.Parent = descendant
	end
end

return {
	ToggleTheme = function(_, flag: boolean)
		if not v then
			return
		end

		v = false

		if flag then
			for _, folder in pairs(v3) do
				if not folder then
					continue
				end

				table.insert(connections, folder.DescendantAdded:Connect(ApplyThemeToObject))

				for _, descendant in pairs(folder:GetDescendants()) do
					ApplyThemeToObject(descendant)
				end
			end
		else
			for _, connection in pairs(connections) do
				connection:Disconnect()
			end

			connections = {}

			for _, v4 in pairs(CollectionService:GetTagged(script:GetFullName())) do
				v4:Destroy()
			end

			for k, v4 in pairs(v2) do
				for k2, v5 in pairs(v4) do
					k[k2] = v5
				end
			end
		end

		v = true
	end
}