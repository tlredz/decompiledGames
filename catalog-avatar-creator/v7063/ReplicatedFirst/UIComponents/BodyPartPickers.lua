local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local color = Color3.fromRGB(255, 255, 255)
local color2 = Color3.fromRGB(110, 110, 110)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local v = {
	Head = "HeadColor3",
	Torso = "TorsoColor3",
	LeftArm = "LeftArmColor3",
	RightArm = "RightArmColor3",
	LeftLeg = "LeftLegColor3",
	RightLeg = "RightLegColor3"
}

local function GetUnselectedColour(p) -- 1 equivalent call inferred from this helper
	local hsv, v2, v3 = p:ToHSV()
	return Color3.fromHSV(hsv, v2 * 0.25, v3 * 0.35)
end

function SetupBodyPartPicker(instance)
	local buttons = {}
	local backgroundColor3s = {}
	local v2 = {}
	local v3 = {}
	local colors = {}
	local v4 = {}
	local flag = false

	local function GetSelectedOptionNames()
		local result = {}

		for k in pairs(buttons) do
			if v4[k] then
				table.insert(result, k)
			end
		end

		table.sort(result)
		return result
	end

	local function UpdateAttribute() -- 3 equivalent calls inferred from this helper
		flag = true
		instance:SetAttribute("SelectedBodyParts", table.concat(GetSelectedOptionNames(), ","))
		flag = false
	end

	local function UpdateButtonVisuals(p)
		local folder = buttons[p]
		local v5 = v4[p]
		local backgroundColor = v5 and v3[p]

		if not backgroundColor then
			backgroundColor = GetUnselectedColour(v3[p]) -- inferred equivalent call
		end

		TweenService:Create(folder, tweenInfo, { BackgroundColor3 = backgroundColor }):Play()
		local uiStroke = folder:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			TweenService:Create(uiStroke, tweenInfo, {
				Color = v5 and color or colors[p]
			}):Play()
		end

		for _, guiObject in pairs(folder:GetDescendants()) do
			if guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton") then
				TweenService:Create(guiObject, tweenInfo, {
					ImageColor3 = v5 and Color3.fromRGB(255, 255, 255) or color2
				}):Play()
			end
		end
	end

	local function UpdateAllButtonVisuals() -- 3 equivalent calls inferred from this helper
		for k in pairs(buttons) do
			UpdateButtonVisuals(k)
		end
	end

	local function RefreshBaseColours()
		local syncToCharacterColours = instance:GetAttribute("SyncToCharacterColours") ~= false

		for k in pairs(buttons) do
			v3[k] = syncToCharacterColours and v2[k] or backgroundColor3s[k]
		end

		UpdateAllButtonVisuals() -- inferred equivalent call
	end

	local function ApplyFromAttribute()
		local selectedBodyParts = instance:GetAttribute("SelectedBodyParts")

		if selectedBodyParts == "All" then
			for k in pairs(buttons) do
				v4[k] = true
			end

			UpdateAttribute() -- inferred equivalent call
		else
			local v5 = {}

			for _, v6 in pairs(string.split(selectedBodyParts or "", ",")) do
				v5[v6] = true
			end

			for k in pairs(buttons) do
				v4[k] = v5[k] or false
			end
		end

		UpdateAllButtonVisuals() -- inferred equivalent call
	end

	for _, button in pairs(instance:GetChildren()) do
		if not button:IsA("GuiButton") then
			continue
		end

		local v5 = string.gsub(button.Name, " ", "")
		buttons[v5] = button
		backgroundColor3s[v5] = button.BackgroundColor3
		v3[v5] = button.BackgroundColor3
		local uiStroke = button:FindFirstChildOfClass("UIStroke")
		colors[v5] = uiStroke and uiStroke.Color
		button.Activated:Connect(function()
			v4[v5] = not v4[v5]
			UpdateButtonVisuals(v5)
			UpdateAttribute() -- inferred equivalent call
		end)
	end

	if instance:GetAttribute("SelectedBodyParts") == nil then
		for k in pairs(buttons) do
			v4[k] = true
		end

		UpdateAttribute() -- inferred equivalent call
		UpdateAllButtonVisuals() -- inferred equivalent call
	else
		ApplyFromAttribute()
	end

	instance:GetAttributeChangedSignal("SelectedBodyParts"):Connect(function()
		if flag then
			return
		end

		ApplyFromAttribute()
	end)

	if instance:GetAttribute("SyncToCharacterColours") == nil then
		instance:SetAttribute("SyncToCharacterColours", true)
	end

	instance:GetAttributeChangedSignal("SyncToCharacterColours"):Connect(RefreshBaseColours)

	local function ApplyCharacterColours(bodyColors) -- 2 equivalent calls inferred from this helper
		for k, v5 in pairs(v) do
			if buttons[k] then
				v2[k] = bodyColors[v5]
			end
		end

		RefreshBaseColours()
	end

	local connections = {}

	local function BindCharacter(character)
		for _, connection in pairs(connections) do
			connection:Disconnect()
		end

		table.clear(connections)
		task.spawn(function()
			local bodyColors = character:WaitForChild("Body Colors", 10)

			if not bodyColors then
				return
			end

			ApplyCharacterColours(bodyColors) -- inferred equivalent call
			table.insert(connections, bodyColors.Changed:Connect(function()
				ApplyCharacterColours(bodyColors) -- inferred equivalent call
			end))
		end)
	end

	local characterAddedConnection = LocalPlayer.CharacterAdded:Connect(BindCharacter)

	if LocalPlayer.Character then
		BindCharacter(LocalPlayer.Character)
	end

	instance.Destroying:Connect(function()
		characterAddedConnection:Disconnect()

		for _, connection in pairs(connections) do
			connection:Disconnect()
		end
	end)
end

CollectionService:GetInstanceAddedSignal("BodyPartPicker"):Connect(SetupBodyPartPicker)

for _, v2 in pairs(CollectionService:GetTagged("BodyPartPicker")) do
	SetupBodyPartPicker(v2)
end