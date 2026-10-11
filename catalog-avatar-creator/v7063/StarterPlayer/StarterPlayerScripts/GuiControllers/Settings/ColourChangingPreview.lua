local LocalPlayer = game.Players.LocalPlayer
game:GetService("CollectionService")
local customStyleCreatorFrame = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Settings"):WaitForChild("CustomStyleCreatorFrame")
local colourGroupSwatches = customStyleCreatorFrame:WaitForChild("ColourGroupSwatches")
task.defer(function()
	require(game.ReplicatedStorage.CatalogModule)
	local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
	local createDraggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(game.Players:GetHumanoidDescriptionFromUserId(LocalPlayer.UserId))
	createDraggableVPFNPC.Parent = customStyleCreatorFrame.GuiObjectsForPreview.AvatarPreviewBackground
end)
local v = {}
local v2 = {
	Color1 = { tostring(Color3.fromRGB(35, 37, 39)), (tostring(Color3.fromRGB(26, 26, 30))) },
	Color2 = {
		tostring(Color3.fromRGB(52, 54, 56)),
		tostring(Color3.fromRGB(90, 93, 97)),
		tostring(Color3.fromRGB(75, 83, 97)),
		tostring(Color3.fromRGB(46, 48, 50)),
		tostring(Color3.fromRGB(0, 176, 111)),
		tostring(Color3.fromRGB(101, 102, 104)),
		(tostring(Color3.fromRGB(47, 217, 128)))
	},
	Color3 = {}
}
local v3 = {}
local v4 = {}
local v5 = {
	Color1 = Color3.fromRGB(35, 37, 39),
	Color2 = Color3.fromRGB(52, 54, 56),
	Color3 = Color3.fromRGB(255, 255, 255)
}
local flag = false

function HasProperty(p, p2)
	local success, _ = pcall(function()
		return p[p2]
	end)
	return success
end

local function UpdateSwatches()
	for childName, v6 in pairs(v5) do
		local waitForChild = colourGroupSwatches:WaitForChild(childName)
		waitForChild.Swatch.BackgroundColor3 = v4[childName] or v6
	end
end

local function CancelColourPrompt() -- 3 equivalent calls inferred from this helper
	if flag then
		game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({ Close = true })
	end
end

local function RestoreOriginalProperties(p)
	for k, v6 in pairs(v[p]) do
		local v7 = k
		local v8 = v6
		pcall(function()
			p[v7] = v8
		end)
	end
end

function ResetColours()
	CancelColourPrompt() -- inferred equivalent call
	v4 = {}
	v3 = {}

	for k, _ in pairs(customStyleCreatorFrame:GetAttributes()) do
		if string.find(k:lower(), "color") then
			customStyleCreatorFrame:SetAttribute(k, nil)
		end
	end

	customStyleCreatorFrame:SetAttribute("Applied", false)

	for k in pairs(v) do
		if k and k.Parent then
			RestoreOriginalProperties(k)
		end
	end

	UpdateSwatches()
end

function Recolour(items, p)
	for k, v6 in pairs(p) do
		for _, instance in pairs(items) do
			if v[instance] == nil then
				continue
			end

			if
				(k == "Color1" or k == "Color2")
				and (table.find(v2[k], (tostring(v[instance].BackgroundColor3))) or k == "Color1" and instance:IsA("GuiButton") and instance:IsDescendantOf(LocalPlayer.PlayerGui.Buttons) and v[instance].BackgroundColor3 == Color3.fromRGB(0, 0, 0))
			then
				instance.BackgroundColor3 = v6
			end

			if k == "Color1" and instance:IsA("TextBox") then
				local v7 = (table.find(v2.Color1, (tostring(v[instance].BackgroundColor3))) and "Color1" or table.find(
						v2.Color2,
						(tostring(v[instance].BackgroundColor3))
					) and "Color2") == "Color1"
					and "Color2"
					or "Color1"
				instance.PlaceholderColor3 = p[v7] or instance.PlaceholderColor3
				instance.TextColor3 = p[v7] or instance.PlaceholderColor3
			end

			if
				k == "Color1"
				and instance:IsA("ImageLabel")
				and (instance.Parent.Name == "Perspective" or instance.Parent.Name == "ToggleCompactness" or instance.Parent.Name == "RemoveItems" or instance.Parent.Name == "OpenSearchOptions" or string.match(
					instance:GetFullName(),
					"Buttons.-ModerationOptions"
				))
			then
				instance.ImageColor3 = v6
			end

			if
				k == "Color2"
				and (instance:IsA("TextLabel") or instance:IsA("TextButton"))
				and not instance.Parent:FindFirstChildOfClass("UIGradient")
			then
				local backgroundColor3 = nil

				if instance:IsA("TextLabel") then
					if instance.Parent.BackgroundTransparency == 0 then
						backgroundColor3 = instance.Parent.BackgroundColor3
					else
						backgroundColor3 = false
					end
				elseif instance:IsA("TextButton") then
					backgroundColor3 = instance.BackgroundTransparency == 0 and instance.BackgroundColor3

					if not backgroundColor3 then
						backgroundColor3 = instance.Parent:IsA("GuiObject")

						if backgroundColor3 then
							if instance.Parent.BackgroundTransparency == 0 then
								backgroundColor3 = instance.Parent.BackgroundColor3
							else
								backgroundColor3 = false
							end
						end
					end
				end

				if backgroundColor3 == p.Color1 then
					instance.TextColor3 = p.Color2 or instance.TextColor3
				elseif backgroundColor3 == p.Color2 then
					instance.TextColor3 = p.Color1 or instance.TextColor3
				else
					instance.TextColor3 = p.Color2 or instance.TextColor3
				end
			end

			if instance:IsA("ImageLabel") then
				if k == "Color2" and instance:IsDescendantOf(LocalPlayer.PlayerGui.Buttons) then
					instance.ImageColor3 = v6
				end

				if instance.Name == "RobuxIcon" then
					if instance.Parent.BackgroundColor3 == p.Color2 then
						instance.ImageColor3 = p.Color1 or instance.ImageColor3
					else
						instance.ImageColor3 = p.Color2 or instance.ImageColor3
					end
				end
			end

			if instance.Parent.Name == "1" and instance.Parent.Parent.Name == "BodyScale" then
				instance.BackgroundColor3 = p.Color1 or v[instance].BackgroundColor3
			end

			if not (k == "Color3" and instance:IsA("ImageLabel")) then
				continue
			end

			if string.find(instance.Image, "6998188538") or string.find(instance.Image, "6998183803") then
				instance.Image = "rbxassetid://6998188538"
				instance.ImageColor3 = v6
			elseif string.find(instance.Image, "6998184600") or string.find(instance.Image, "6998188442") then
				instance.Image = "rbxassetid://6998188442"
				instance.ImageColor3 = v6
			end
		end
	end
end

function SaveOriginalProperties(guiObject)
	local _ = guiObject.Name == "OpenPlayerReportsMenu"

	if guiObject and guiObject.Parent and guiObject:IsA("GuiObject") and v[guiObject] == nil then
		local v6 = false

		for _, ancestorName in pairs({
			"CatalogGUI",
			"CommunityOutfits",
			"Buttons",
			"CustomStyleCreatorFrame"
		}) do
			if guiObject:FindFirstAncestor(ancestorName) or guiObject.Name == ancestorName then
				v6 = true
			end
		end

		if
			not v6
			or (guiObject:FindFirstAncestor("Chat") or guiObject:FindFirstAncestor("ProximityPrompts"))
			or guiObject:FindFirstAncestorWhichIsA("LuaSourceContainer")
		then
			return
		end

		if
			guiObject:FindFirstAncestor("ScriptTemplates")
			or (guiObject:GetAttribute("LightModeImmunity") or guiObject:GetAttribute("LightModeIgnoreList"))
		then
			return
		end

		guiObject:FindFirstAncestor("TopBar")

		if
			guiObject.Name == "Notification"
			or guiObject.Name == "ViewHumanoidDescriptionItems"
			or guiObject.Name == "RemoveOutfitItems"
			or guiObject:FindFirstAncestor("ViewHumanoidDescriptionItems")
			or guiObject:FindFirstAncestor("RemoveOutfitItems")
		then
			return
		end

		if
			guiObject.Name == "ToggleButton"
			or guiObject.Name == "Bar"
			or guiObject:FindFirstAncestor("RigChanger")
			or guiObject:FindFirstAncestor("Options")
			or guiObject:FindFirstAncestor("ToggleButton")
			or guiObject:FindFirstAncestor("Bar")
		then
			return
		end

		if
			guiObject:FindFirstAncestor("ColourPicker")
			or guiObject.Name == "SelectedCircle"
			or guiObject.Parent.Name == "SelectedCircle"
		then
			return
		end

		v[guiObject] = {
			BackgroundColor3 = guiObject.BackgroundColor3,
			PlaceholderColor3 = HasProperty(guiObject, "PlaceholderColor3") and guiObject.PlaceholderColor3,
			TextColor3 = HasProperty(guiObject, "TextColor3") and guiObject.TextColor3,
			Image = HasProperty(guiObject, "Image") and guiObject.Image,
			ImageColor3 = HasProperty(guiObject, "ImageColor3") and guiObject.ImageColor3
		}

		if v3.Color1 or v3.Color2 or v3.Color3 then
			Recolour({ guiObject }, v3)
		end
	end
end

LocalPlayer.PlayerGui.DescendantAdded:Connect(SaveOriginalProperties)

for _, descendant in pairs(LocalPlayer.PlayerGui:GetDescendants()) do
	SaveOriginalProperties(descendant)
end

local function RefreshPreview()
	for _, descendant in pairs(customStyleCreatorFrame:GetDescendants()) do
		if v[descendant] then
			RestoreOriginalProperties(descendant)
		end
	end

	Recolour(customStyleCreatorFrame:GetDescendants(), v4)
end

for childName, v6 in pairs(v5) do
	local child = colourGroupSwatches:WaitForChild(childName)
	local v7 = childName
	local v8 = v6
	child.Activated:Connect(function()
		CancelColourPrompt() -- inferred equivalent call
		local v9 = v4[v7]
		local flag2 = false
		flag = true
		game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({
			StartColor = v9 or v8,
			Position = UDim2.new(1, -5, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			OnColorChanged = function(backgroundColor)
				flag2 = true
				v4[v7] = backgroundColor
				child.Swatch.BackgroundColor3 = backgroundColor
				Recolour(customStyleCreatorFrame:GetDescendants(), v4)
			end,
			OnClosed = function(p, p2)
				flag = false

				if flag2 and not p2 then
					v4[v7] = p
				elseif flag2 then
					v4[v7] = v9
					RefreshPreview()
				end

				UpdateSwatches()
			end
		})
	end)
end

UpdateSwatches()
customStyleCreatorFrame:GetPropertyChangedSignal("Visible"):Connect(function()
	if not customStyleCreatorFrame.Visible and flag then
		game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({ Close = true })
	end
end)
customStyleCreatorFrame.Options.Apply.Activated:Connect(function()
	CancelColourPrompt() -- inferred equivalent call
	customStyleCreatorFrame.Visible = false
	v3 = v4

	for k, v6 in pairs(v3) do
		customStyleCreatorFrame:SetAttribute(k, v6)
		customStyleCreatorFrame:SetAttribute("Applied", true)
	end

	Recolour(LocalPlayer.PlayerGui:GetDescendants(), v3)
end)

function customStyleCreatorFrame.ApplyColors.OnInvoke(p)
	v4 = p
	v3 = p
	UpdateSwatches()

	for k, v6 in pairs(v3) do
		customStyleCreatorFrame:SetAttribute(k, v6)
		customStyleCreatorFrame:SetAttribute("Applied", true)
	end

	Recolour(LocalPlayer.PlayerGui:GetDescendants(), v3)
end

customStyleCreatorFrame.Options.Reset.Activated:Connect(ResetColours)

function customStyleCreatorFrame.ForceResetCustomStyle.OnInvoke()
	ResetColours()
end