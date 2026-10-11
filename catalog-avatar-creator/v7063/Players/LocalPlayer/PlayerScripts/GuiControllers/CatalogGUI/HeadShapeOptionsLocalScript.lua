local AvatarEditorService = game:GetService("AvatarEditorService")
local LocalPlayer = game.Players.LocalPlayer
local CatalogGuiRemote = game.ReplicatedStorage.Events:WaitForChild("CatalogGuiRemote")
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local catalogGUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI")
local scriptTemplates = catalogGUI:WaitForChild("ScriptTemplates")
local headShapes = catalogGUI:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Catalog"):WaitForChild("MainFrames"):WaitForChild("HeadShapes")
local shapesList = headShapes:WaitForChild("ShapesList")
local statusLabel = headShapes:WaitForChild("StatusLabel")
local headShapeOption = scriptTemplates:WaitForChild("HeadShapeOption")
local v = false
local v2 = false
local v3 = ""

local function GetAppliedHeadShape(humanoidDescription)
	if not humanoidDescription then
		local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		humanoidDescription = humanoid and humanoid:FindFirstChildOfClass("HumanoidDescription")
	end

	if not humanoidDescription then
		return ""
	end

	for _, v4 in pairs(humanoidDescription:QueryDescendants("BodyPartDescription")) do
		if v4.BodyPart == Enum.BodyPart.Head then
			return v4.HeadShape or ""
		end
	end

	return ""
end

local function UpdateHighlights()
	for _, child in pairs(shapesList:GetChildren()) do
		if child.Name == "HeadShapeOption" then
			child.Button.SelectionStroke.Enabled = child:GetAttribute("HeadShape") == v3
		end
	end
end

local function GetAppliedHeadId() -- 1 equivalent call inferred from this helper
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	local humanoidDescription = humanoid and humanoid:FindFirstChildOfClass("HumanoidDescription")
	return humanoidDescription and humanoidDescription.Head or 0
end

local function DoesHeadSupportShapes(p: number) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return ItemDetailsFetcher:GetItemDetails(p, Enum.AvatarItemType.Asset, 2)
	end)

	if success and typeof(result) == "table" and result.SupportsHeadShapes ~= nil then
		return result.SupportsHeadShapes == true
	end

	return true
end

local flag = false

local function SelectShape(headShape: string)
	if headShape ~= "" then
		local appliedHeadId = GetAppliedHeadId() -- inferred equivalent call

		if appliedHeadId == 0 then
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Equip a face first before changing your head shape!")
		end

		if flag then
			return
		end

		flag = true
		local doesHeadSupportShapes = DoesHeadSupportShapes(appliedHeadId) -- inferred equivalent call
		flag = false

		if not doesHeadSupportShapes then
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Your current face doesn't support head shapes. Try equipping a Roblox-created face!")
		end
	end

	CatalogGuiRemote:InvokeServer({ Action = "SetHeadShape", HeadShape = headShape })
end

local v4 = {
	"Blockhead",
	"Cheeks",
	"Chiseled",
	"ClassicFemaleV2",
	"ClassicMaleV2",
	"CoolThing",
	"Default",
	"EraserHead",
	"FatHead",
	"FlatTop",
	"GoldenKorbloxGeneral",
	"GoldenMrRobot",
	"KnightOfChivalry",
	"KnightOfCourage",
	"ManHead",
	"MercilessNinja",
	"MrToilet",
	"Narrow",
	"NeoClassicFemaleV2",
	"NeoClassicMaleV2",
	"Paragon",
	"Peabrain",
	"Perfection",
	"RobloxClassic",
	"Roll",
	"Roundy",
	"RoxBox",
	"StrongJaw",
	"TheEngineer",
	"Trim",
	"WomanHead"
}

local function PrettifyShapeName(value: string) -- 2 equivalent calls inferred from this helper
	return (string.gsub(value, "(%l)([%u%d])", "%1 %2"))
end

local toggleButton = headShapes.Parent.Parent:WaitForChild("BottomRightButtons"):WaitForChild("ShowUnownedHeadShapesToggle"):WaitForChild("ToggleButton")
local v5 = 0
local v6 = nil
local v7 = nil
local v8 = false

local function UpdateUnownedVisibility()
	local visible = toggleButton:GetAttribute("Value") == true

	for _, child in pairs(shapesList:GetChildren()) do
		if child.Name == "HeadShapeOption" and child:GetAttribute("Unowned") then
			child.Visible = visible
		end
	end

	if visible then
		v8 = true
	end

	if v7 then
		v7.Visible = not (visible or v8)
	end

	if v5 == 0 and v6 then
		v6.Visible = visible
	end
end

local function CreateOption(text: string, headShape: string, layoutOrder: number, flag2: boolean?) -- 1 equivalent call inferred from this helper
	local clone = headShapeOption:Clone()
	clone.Button.Text = text
	clone:SetAttribute("HeadShape", headShape)
	clone.LayoutOrder = layoutOrder

	if flag2 then
		clone:SetAttribute("Unowned", true)
		clone.Button.BackgroundColor3 = clone.Button.BackgroundColor3:Lerp(Color3.new(0, 0, 0), 0.45)
		clone.Button.TextTransparency = 0.35
		clone.Visible = toggleButton:GetAttribute("Value") == true
	end

	clone.Parent = shapesList
	clone.Button.Activated:Connect(function()
		SelectShape(headShape)
	end)
	return clone
end

local function CreateShowUnownedPrompt()
	local clone = headShapeOption:Clone()
	clone.Name = "ShowUnownedPrompt"
	clone.LayoutOrder = 999
	clone.Button.Text = v5 == 0 and "Show Unowned Head Shapes" or "Show Unowned"
	clone.Button.BackgroundColor3 = Color3.fromRGB(85, 170, 255)
	clone.Parent = shapesList
	clone.Button.Activated:Connect(function()
		toggleButton:SetAttribute("Value", true)
	end)
	return clone
end

local function LoadShapes()
	if v or v2 then
		return
	end

	v2 = true
	statusLabel.Text = "Loading head shapes..."
	local success, result = pcall(function()
		return AvatarEditorService:GetHeadShapesAsync()
	end)
	v2 = false

	if success and typeof(result) == "table" then
		v = true
		local clone = headShapeOption:Clone()
		clone.Button.Text = "None"
		clone:SetAttribute("HeadShape", "")
		clone.LayoutOrder = 0
		clone.Parent = shapesList
		local v9
		v9 = ""
		clone.Button.Activated:Connect(function()
			SelectShape(v9)
		end)
		v6 = clone
		local v10 = {}
		local count = 0

		for i, v11 in ipairs(result) do
			if not (typeof(v11) == "string" and v11 ~= "") then
				continue
			end

			v10[v11] = true
			count += 1
			CreateOption(PrettifyShapeName(v11), v11, i) -- inferred equivalent call
		end

		v5 = count
		v7 = CreateShowUnownedPrompt()

		for i, v11 in ipairs(v4) do
			if not v10[v11] then
				CreateOption(PrettifyShapeName(v11), v11, 1000 + i, true) -- inferred equivalent call
			end
		end

		if count == 0 then
			statusLabel.Text = "You don't own any head shapes. They come from classic heads you own. Head shapes only take effect with faces that support shape swapping."
		else
			statusLabel.Text = "Head shapes only take effect with faces that support shape swapping."
		end

		UpdateUnownedVisibility()
		UpdateHighlights()
	else
		warn("GetHeadShapesAsync Error:", result)
		statusLabel.Text = "Failed to load head shapes. Reopen this page to retry."
	end
end

local v9 = false
toggleButton:GetAttributeChangedSignal("Value"):Connect(function()
	if toggleButton:GetAttribute("Value") == true and not v9 then
		v9 = true
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"⚠️ Unowned head shapes cannot be purchased or saved onto your Roblox avatar.",
			5
		)
	end

	UpdateUnownedVisibility()
end)

local function OnCharacterAdded(character) -- 1 equivalent call inferred from this helper
	character:WaitForChild("Humanoid").ApplyDescriptionFinished:Connect(function(p)
		v3 = GetAppliedHeadShape(p)
		UpdateHighlights()
	end)
	v3 = GetAppliedHeadShape()
	UpdateHighlights()
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	OnCharacterAdded(LocalPlayer.Character) -- inferred equivalent call
end

headShapes:GetPropertyChangedSignal("Visible"):Connect(function()
	if headShapes.Visible then
		LoadShapes()
	end
end)

if headShapes.Visible then
	LoadShapes()
end