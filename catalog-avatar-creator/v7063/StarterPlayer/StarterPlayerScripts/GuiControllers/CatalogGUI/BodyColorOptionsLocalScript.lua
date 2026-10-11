local UserInputService = game:GetService("UserInputService")
local CatalogGuiRemote = game.ReplicatedStorage.Events:WaitForChild("CatalogGuiRemote")
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local BodyColors = require(game.ReplicatedStorage.Data.BodyColors)
local Basic = BodyColors.Basic
local Advanced = BodyColors.Advanced
local catalogGUI = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI")
local scriptTemplates = catalogGUI:WaitForChild("ScriptTemplates")
local bodyColors = catalogGUI:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Catalog"):WaitForChild("MainFrames"):WaitForChild("BodyColors")
local bodyPartPicker = bodyColors.Options.BodyPartPicker

local function GetSelectedColourProperties(p)
	local result = {}

	for _, v in pairs(string.split(bodyPartPicker:GetAttribute("SelectedBodyParts") or "", ",")) do
		if CatalogModule:DoesHumanDescPropertyExist(v .. "Color") then
			result[v .. "Color"] = p
		end
	end

	return result
end

function SelectColour(p)
	if (bodyPartPicker:GetAttribute("SelectedBodyParts") or "") == "" then
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("You have not selected any body parts to recolor.")
	end

	CatalogGuiRemote:InvokeServer({
		Action = "UpdateHumanDescProperties",
		Properties = GetSelectedColourProperties(p)
	})
end

function PreviewProperties(items)
	if next(items) == nil then
		return
	end

	local bodyColors2 = catalogGUI:WaitForChild("Holder"):WaitForChild("AvatarPreview"):WaitForChild("ViewportHolder"):FindFirstChildWhichIsA(
		"BodyColors",
		true
	)

	if bodyColors2 then
		for k, item in pairs(items) do
			bodyColors2[k .. "3"] = item
		end
	end
end

function PreviewColour(p)
	PreviewProperties((GetSelectedColourProperties(p)))
end

local v = nil

function CommitPendingColour()
	if v ~= nil then
		local v2 = v
		v = nil
		SelectColour(v2)
	end
end

UserInputService.InputEnded:Connect(function(input)
	if
		input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.Keyboard
		and (input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter)
	then
		CommitPendingColour()
	end
end)

for k, backgroundColor in pairs(Basic) do
	local clone = scriptTemplates.BodyColorOption:Clone()
	clone.Button.BackgroundColor3 = backgroundColor
	clone.LayoutOrder = k
	clone:SetAttribute("IsAdvancedColour", false)
	clone.Parent = bodyColors.ColourList
	local v2 = backgroundColor
	clone.Button.Activated:Connect(function()
		SelectColour(v2)
	end)
end

for k, backgroundColor in pairs(Advanced) do
	local clone = scriptTemplates.BodyColorOption:Clone()
	clone.Button.BackgroundColor3 = backgroundColor
	clone.LayoutOrder = k
	clone:SetAttribute("IsAdvancedColour", true)
	clone.Visible = false
	clone.Parent = bodyColors.ColourList
	local v2 = backgroundColor
	clone.Button.Activated:Connect(function()
		SelectColour(v2)
	end)
end

local toggleButton = bodyColors.Options.AdvancedColors.ToggleButton
toggleButton:GetAttributeChangedSignal("Value"):Connect(function()
	for _, child in pairs(bodyColors.ColourList:GetChildren()) do
		if child.Name ~= "BodyColorOption" then
			continue
		end

		if toggleButton:GetAttribute("Value") == true then
			child.Visible = child:GetAttribute("IsAdvancedColour") or false
		else
			child.Visible = not child:GetAttribute("IsAdvancedColour")
		end
	end
end)
local LocalPlayer = game.Players.LocalPlayer
bodyColors:WaitForChild("Options"):WaitForChild("CustomColourButton").Activated:Connect(function()
	local color = Color3.fromRGB(255, 255, 255)
	local properties = {}
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		local success, appliedDescription = pcall(humanoid.GetAppliedDescription, humanoid)

		if success and appliedDescription then
			color = appliedDescription.HeadColor

			for k in pairs((GetSelectedColourProperties(color))) do
				properties[k] = appliedDescription[k]
			end
		end
	end

	local v2 = false
	game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({
		StartColor = color,
		Position = UDim2.fromScale(0.65, 0.55),
		Backdrop = true,
		OnColorChanged = function(p)
			v2 = true
			v = p
			PreviewColour(p)
		end,
		OnClosed = function(_, p)
			if not p then
				CommitPendingColour()
				return
			end

			v = nil

			if v2 and next(properties) ~= nil then
				PreviewProperties(properties)
				CatalogGuiRemote:InvokeServer({
					Action = "UpdateHumanDescProperties",
					Properties = properties
				})
			end
		end
	})
end)