local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local v = game:GetService("AvatarCreationService")
local InsertService = game:GetService("InsertService")
local HttpService = game:GetService("HttpService")
local Config = require(script.Parent:WaitForChild("Config"))
local PromptSuggestions = require(script.Parent:WaitForChild("Config"):WaitForChild("PromptSuggestions"))
local AvatarItemCreationRemotes = script.Parent:WaitForChild("AvatarItemCreationRemotes")
local RequestGeneration = AvatarItemCreationRemotes:WaitForChild("RequestGeneration")
local GenerationResult = AvatarItemCreationRemotes:WaitForChild("GenerationResult")
local UpdateFit = AvatarItemCreationRemotes:WaitForChild("UpdateFit")
local RequestPublish = AvatarItemCreationRemotes:WaitForChild("RequestPublish")
local PublishResult = AvatarItemCreationRemotes:WaitForChild("PublishResult")
local DiscardPreview = AvatarItemCreationRemotes:WaitForChild("DiscardPreview")
local SetRig = AvatarItemCreationRemotes:WaitForChild("SetRig")
local parent2 = AvatarItemCreationRemotes:WaitForChild("RigResult")
local SetAccessoryType = AvatarItemCreationRemotes:WaitForChild("SetAccessoryType")
local SetInStudio = AvatarItemCreationRemotes:WaitForChild("SetInStudio")
local ReportAssetModeration = AvatarItemCreationRemotes:WaitForChild("ReportAssetModeration")
v.AvatarAssetModerationCompleted:Connect(function(p: number, p2)
	ReportAssetModeration:FireServer(p, p2 == Enum.ModerationStatus.ReviewedApproved)
end)
local LocalPlayer = Players.LocalPlayer
v = LocalPlayer:WaitForChild("PlayerGui")
local accessoryType = Config.AccessoryTypes[1]
local Background = Config.Colors.Background
local Panel = Config.Colors.Panel
local Elevated = Config.Colors.Elevated
local rbxassetfontsfamiliesMontserratjson = Font.new(
	"rbxasset://fonts/families/Montserrat.json",
	Enum.FontWeight.Regular
)
local rbxassetfontsfamiliesMontserratjson2 = Font.new(
	"rbxasset://fonts/families/Montserrat.json",
	Enum.FontWeight.Medium
)
local rbxassetfontsfamiliesMontserratjson3 = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local Accent = Config.Colors.Accent
local AccentSecondary = Config.Colors.AccentSecondary
local Text = Config.Colors.Text
local MutedText = Config.Colors.MutedText
local Warning = Config.Colors.Warning
local Error = Config.Colors.Error

local function round(parent, p: number) -- 11 equivalent calls inferred from this helper
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, p)
	uiCorner.Parent = parent
end

local function makeLabel(frame, text: string, size: UDim2, textSize: number, color: Color3?) -- 14 equivalent calls inferred from this helper
	local textLabel = Instance.new("TextLabel")
	textLabel.Size = size
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = rbxassetfontsfamiliesMontserratjson2
	textLabel.TextSize = textSize
	textLabel.TextColor3 = color or Text
	textLabel.Text = text
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextWrapped = true
	textLabel.Parent = frame
	return textLabel
end

local function makeButton(parent, text: string, size: UDim2, backgroundColor: Color3) -- 6 equivalent calls inferred from this helper
	local textButton = Instance.new("TextButton")
	textButton.Size = size
	textButton.BackgroundColor3 = backgroundColor
	textButton.FontFace = rbxassetfontsfamiliesMontserratjson3
	textButton.TextSize = 16
	textButton.TextColor3 = Text
	textButton.Text = text
	textButton.AutoButtonColor = true
	textButton.Parent = parent
	round(textButton, 8) -- inferred equivalent call
	return textButton
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AvatarItemCreationGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = v
local frame = Instance.new("Frame")
frame.Name = "MainPanel"
frame.Size = UDim2.fromOffset(300, 0)
frame.AutomaticSize = Enum.AutomaticSize.Y
frame.AnchorPoint = Vector2.new(1, 0.5)
frame.Position = UDim2.new(1, -16, 0.5, 0)
frame.BackgroundColor3 = Background
frame.BackgroundTransparency = 0.05
frame.Active = true
frame.Visible = false
frame.Parent = screenGui
v = Instance.new("UICorner")
v.CornerRadius = UDim.new(0, 12)
v.Parent = frame
v = Instance.new("UIPadding")
v.PaddingTop = UDim.new(0, 12)
v.PaddingBottom = UDim.new(0, 12)
v.PaddingLeft = UDim.new(0, 12)
v.PaddingRight = UDim.new(0, 12)
v.Parent = frame
v = Instance.new("UIListLayout")
v.Padding = UDim.new(0, 8)
v.SortOrder = Enum.SortOrder.LayoutOrder
v.Parent = frame
v = UDim2.new(1, 0, 0, 26)
local label = makeLabel(frame, "Create an Accessory", v, 22) -- inferred equivalent call
label.FontFace = rbxassetfontsfamiliesMontserratjson3
label.LayoutOrder = 1
v = UDim2.new(1, 0, 0, 18)
local v2 = Instance.new("TextLabel")
v2.Size = v
v2.BackgroundTransparency = 1
v2.FontFace = rbxassetfontsfamiliesMontserratjson2
v2.TextSize = 15
v2.TextColor3 = MutedText or Text
v2.Text = "Accessory type"
v2.TextXAlignment = Enum.TextXAlignment.Left
v2.TextWrapped = true
v2.Parent = frame
v2.LayoutOrder = 2
local frame2 = Instance.new("Frame")
frame2.Size = UDim2.new(1, 0, 0, 128)
frame2.BackgroundTransparency = 1
frame2.LayoutOrder = 3
frame2.Parent = frame
v = Instance.new("UIGridLayout")
v.CellSize = UDim2.new(0.5, -4, 0, 26)
v.CellPadding = UDim2.new(0, 8, 0, 8)
v.SortOrder = Enum.SortOrder.LayoutOrder
v.Parent = frame2
local v3 = {}

local function refreshTypeButtons() -- 2 equivalent calls inferred from this helper
	for k, v4 in v3 do
		v4.BackgroundColor3 = k == accessoryType.Id and Accent or Elevated
	end
end

local flag = false
local v4 = nil
local v5 = nil
local size = vector.create(1, 1, 1)
local v6 = {
	scaleX = 1,
	scaleY = 1,
	scaleZ = 1,
	posX = 0,
	posY = 0,
	posZ = 0,
	rotX = 0,
	rotY = 0,
	rotZ = 0
}
local flag2 = false
local v7 = false
local now = 0
local connections = {}
local flag3 = false
local flag4 = false

for k, accessoryType2 in Config.AccessoryTypes do
	local text = accessoryType2.DisplayName
	local udim = UDim2.new()
	local textButton = Instance.new("TextButton")
	textButton.Size = udim
	textButton.BackgroundColor3 = Elevated
	textButton.FontFace = rbxassetfontsfamiliesMontserratjson3
	textButton.TextSize = 16
	textButton.TextColor3 = Text
	textButton.Text = text
	textButton.AutoButtonColor = true
	textButton.Parent = frame2
	text = Instance.new("UICorner")
	text.CornerRadius = UDim.new(0, 8)
	text.Parent = textButton
	textButton.LayoutOrder = k
	textButton.TextSize = 15
	v3[accessoryType2.Id] = textButton
	local v8 = accessoryType2
	textButton.Activated:Connect(function()
		accessoryType = v8
		refreshTypeButtons() -- inferred equivalent call
	end)
end

refreshTypeButtons() -- inferred equivalent call
v = UDim2.new(1, 0, 0, 18)
v2 = Instance.new("TextLabel")
v2.Size = v
v2.BackgroundTransparency = 1
v2.FontFace = rbxassetfontsfamiliesMontserratjson2
v2.TextSize = 15
v2.TextColor3 = MutedText or Text
v2.Text = "Describe your accessory"
v2.TextXAlignment = Enum.TextXAlignment.Left
v2.TextWrapped = true
v2.Parent = frame
v2.LayoutOrder = 4
local textBox = Instance.new("TextBox")
textBox.Size = UDim2.new(1, 0, 0, 70)
textBox.BackgroundColor3 = Panel
textBox.FontFace = rbxassetfontsfamiliesMontserratjson
textBox.TextSize = 16
textBox.TextColor3 = Text
textBox.PlaceholderText = "e.g. "
textBox.PlaceholderColor3 = MutedText
textBox.Text = ""
textBox.TextWrapped = true
textBox.MultiLine = false
textBox.ClearTextOnFocus = false
textBox.TextXAlignment = Enum.TextXAlignment.Left
textBox.TextYAlignment = Enum.TextYAlignment.Top
textBox.LayoutOrder = 5
textBox.Parent = frame
v = Instance.new("UICorner")
v.CornerRadius = UDim.new(0, 8)
v.Parent = textBox
v = Instance.new("UIPadding")
v.PaddingTop = UDim.new(0, 8)
v.PaddingLeft = UDim.new(0, 8)
v.PaddingRight = UDim.new(0, 8)
v.Parent = textBox
task.spawn(function()
	while true do
		if textBox.Text == "" then
			local promptSuggestion = PromptSuggestions[math.random(#PromptSuggestions)]

			for i = 1, #promptSuggestion do
				textBox.PlaceholderText = "e.g. " .. string.sub(promptSuggestion, 1, i)
				task.wait(0.045)
			end

			task.wait(2.5)

			for i = #promptSuggestion - 1, 0, -1 do
				textBox.PlaceholderText = "e.g. " .. string.sub(promptSuggestion, 1, i)
				task.wait(0.03825)
			end

			task.wait(0.4)
		else
			task.wait(0.5)
		end
	end
end)
v = UDim2.new(1, 0, 0, 18)
v2 = Instance.new("TextLabel")
v2.Size = v
v2.BackgroundTransparency = 1
v2.FontFace = rbxassetfontsfamiliesMontserratjson2
v2.TextSize = 15
v2.TextColor3 = MutedText or Text
v2.Text = "Reference image (recommended)"
v2.TextXAlignment = Enum.TextXAlignment.Left
v2.TextWrapped = true
v2.Parent = frame
v2.LayoutOrder = 6
v2.Visible = Config.ImageInputEnabled ~= false
v = Instance.new("Frame")
v.Size = UDim2.new(1, 0, 0, 30)
v.BackgroundTransparency = 1
v.LayoutOrder = 7
v.Visible = Config.ImageInputEnabled ~= false
v.Parent = frame
local textBox2 = Instance.new("TextBox")
textBox2.Size = UDim2.new(1, -108, 1, 0)
textBox2.BackgroundColor3 = Panel
textBox2.FontFace = rbxassetfontsfamiliesMontserratjson
textBox2.TextSize = 16
textBox2.TextColor3 = Text
textBox2.PlaceholderText = "enter id or browse"
textBox2.PlaceholderColor3 = MutedText
textBox2.Text = ""
textBox2.ClearTextOnFocus = false
textBox2.TextXAlignment = Enum.TextXAlignment.Left
textBox2.Parent = v
v2 = Instance.new("UICorner")
v2.CornerRadius = UDim.new(0, 8)
v2.Parent = textBox2
v2 = Instance.new("UIPadding")
v2.PaddingLeft = UDim.new(0, 8)
v2.PaddingRight = UDim.new(0, 8)
v2.Parent = textBox2
v2 = UDim2.fromOffset(100, 30)
local textButton = Instance.new("TextButton")
textButton.Size = v2
textButton.BackgroundColor3 = Elevated
textButton.FontFace = rbxassetfontsfamiliesMontserratjson3
textButton.TextSize = 16
textButton.TextColor3 = Text
textButton.Text = "Browse"
textButton.AutoButtonColor = true
textButton.Parent = v
v = Instance.new("UICorner")
v.CornerRadius = UDim.new(0, 8)
v.Parent = textButton
textButton.Position = UDim2.new(1, -100, 0, 0)

local function parseImageId(value: string) -- 1 equivalent call inferred from this helper
	local match = value:match("%d+")

	if match then
		return (tonumber(match))
	end

	return nil
end

v = UDim2.new(1, 0, 0, 36)
local textButton2 = Instance.new("TextButton")
textButton2.Size = v
textButton2.BackgroundColor3 = Accent
textButton2.FontFace = rbxassetfontsfamiliesMontserratjson3
textButton2.TextSize = 16
textButton2.TextColor3 = Text
textButton2.Text = "Generate"
textButton2.AutoButtonColor = true
textButton2.Parent = frame
v = Instance.new("UICorner")
v.CornerRadius = UDim.new(0, 8)
v.Parent = textButton2
textButton2.LayoutOrder = 8
local frame3 = Instance.new("Frame")
frame3.Size = UDim2.new(1, 0, 0, 18)
frame3.BackgroundColor3 = Panel
frame3.Visible = false
frame3.LayoutOrder = 9
frame3.ClipsDescendants = true
frame3.Parent = frame
v = Instance.new("UICorner")
v.CornerRadius = UDim.new(0, 6)
v.Parent = frame3
local frame4 = Instance.new("Frame")
frame4.Size = UDim2.new(0, 0, 1, 0)
frame4.BackgroundColor3 = Accent
frame4.BorderSizePixel = 0
frame4.Parent = frame3
v = Instance.new("UICorner")
v.CornerRadius = UDim.new(0, 6)
v.Parent = frame4
local textLabel = Instance.new("TextLabel")
textLabel.Size = UDim2.new(1, 0, 1, 0)
textLabel.BackgroundTransparency = 1
textLabel.FontFace = rbxassetfontsfamiliesMontserratjson3
textLabel.TextSize = 13
textLabel.TextColor3 = Text
textLabel.Text = "0%"
textLabel.Parent = frame3
v = UDim2.new(1, 0, 0, 0)
local label2 = makeLabel(frame, "", v, 15, MutedText) -- inferred equivalent call
label2.AutomaticSize = Enum.AutomaticSize.Y
label2.TextWrapped = true
label2.Visible = false
v = Instance.new("UIPadding")
v.PaddingTop = UDim.new(0, 10)
v.Parent = label2
label2.LayoutOrder = 10
label2.TextYAlignment = Enum.TextYAlignment.Top
local parent3 = nil

local function setStatus(text: string, color: Color3?) -- 9 equivalent calls inferred from this helper
	label2.Text = text
	label2.TextColor3 = color or MutedText
	label2.Visible = text ~= ""

	if parent3 then
		parent3.Text = text
		parent3.TextColor3 = color or MutedText
		parent3.Visible = text ~= ""
	end
end

v = utf8.char(10024) .. " Enhance Prompt"
v2 = UDim2.new(1, 0, 0, 26)
local textButton3 = Instance.new("TextButton")
textButton3.Size = v2
textButton3.BackgroundColor3 = Elevated
textButton3.FontFace = rbxassetfontsfamiliesMontserratjson3
textButton3.TextSize = 16
textButton3.TextColor3 = Text
textButton3.Text = v
textButton3.AutoButtonColor = true
textButton3.Parent = frame
v = Instance.new("UICorner")
v.CornerRadius = UDim.new(0, 8)
v.Parent = textButton3
textButton3.LayoutOrder = 6
textButton3.TextSize = 14
local flag5 = false
local v8 = false
textButton3.Activated:Connect(function()
	if flag5 then
		return
	end

	if #textBox.Text:gsub("^%s+", ""):gsub("%s+$", "") == 0 then
		local v9 = Warning
		label2.Text = "Type a short idea first, then enhance it."
		label2.TextColor3 = v9 or MutedText
		label2.Visible = true

		if parent3 then
			parent3.Text = "Type a short idea first, then enhance it."
			parent3.TextColor3 = v9 or MutedText
			parent3.Visible = true
		end
	else
		flag5 = true

		if not v8 then
			v8 = true
			pcall(function()
				local StarterGui = game:GetService("StarterGui")
				StarterGui:SetCore("SendNotification", {
					Title = "Notice",
					Text = "Enhancing sometimes improves results, and sometimes doesn't.",
					Duration = 6,
					Icon = "rbxassetid://113542972361529"
				})
			end)
		end

		textButton3.Text = "Enhancing..."
		task.spawn(function()
			local success, result, text = pcall(function()
				return AvatarItemCreationRemotes:WaitForChild("EnhancePrompt"):InvokeServer(
					textBox.Text,
					accessoryType.Id
				)
			end)
			flag5 = false
			textButton3.Text = utf8.char(10024) .. " Enhance Prompt"

			if success then
				if result and typeof(text) == "string" then
					textBox.Text = text
					local v9 = AccentSecondary
					label2.Text = "Prompt enhanced — tweak it or hit Generate."
					label2.TextColor3 = v9 or MutedText
					label2.Visible = true

					if parent3 then
						parent3.Text = "Prompt enhanced — tweak it or hit Generate."
						parent3.TextColor3 = v9 or MutedText
						parent3.Visible = true
					end
				else
					setStatus(tostring(text), Warning) -- inferred equivalent call
				end
			else
				local v9 = Error
				label2.Text = "Enhancement failed — try again."
				label2.TextColor3 = v9 or MutedText
				label2.Visible = true

				if parent3 then
					parent3.Text = "Enhancement failed — try again."
					parent3.TextColor3 = v9 or MutedText
					parent3.Visible = true
				end
			end
		end)
	end
end)
local v9 = 1
local v10 = 1
local flag6 = false
local rigDescriptions = script.Parent:WaitForChild("Assets"):WaitForChild("RigDescriptions")
local frame5 = Instance.new("Frame")
frame5.Name = "MannequinSelector"
frame5.Size = UDim2.fromOffset(108, 134)
frame5.AnchorPoint = Vector2.new(0, 0.5)
frame5.Position = UDim2.new(0, 16, 0.5, 0)
frame5.BackgroundColor3 = Background
frame5.BackgroundTransparency = 1
frame5.Active = true
frame5.Visible = false
frame5.Parent = screenGui
v = Instance.new("UICorner")
v.CornerRadius = UDim.new(0, 12)
v.Parent = frame5
v = script.Parent:WaitForChild("Assets"):WaitForChild("RigButtonTemplate"):Clone()
v.Name = "RigButton"
v.Size = UDim2.new(1, -12, 1, -34)
v.Position = UDim2.fromOffset(6, 6)
v.AutoButtonColor = true
v.Parent = frame5
v2 = v:FindFirstChildOfClass("ViewportFrame")
v2.Active = false
local v11 = v2:FindFirstChildOfClass("LocalScript")

if v11 then
	v11:Destroy()
end

local worldModel = v2:FindFirstChildOfClass("WorldModel") or v2
v11 = worldModel:FindFirstChild("PlaceholderCharacter")

if v11 then
	v11:Destroy()
end

local camera = Instance.new("Camera")
camera.CameraType = Enum.CameraType.Scriptable
camera.FieldOfView = 40
camera.Parent = v2
v2.CurrentCamera = camera
v2 = Config.RigOptions[1].DisplayName
v11 = UDim2.new(1, -12, 0, 20)
local label3 = makeLabel(frame5, v2, v11, 15) -- inferred equivalent call
label3.Position = UDim2.new(0, 6, 1, -26)
label3.TextXAlignment = Enum.TextXAlignment.Center
local v12 = nil

local function updateRigPreview(id: string) -- 2 equivalent calls inferred from this helper
	task.spawn(function()
		local folder = nil

		if id == "MyAvatar" then
			local character = LocalPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if humanoid then
				local success, result = pcall(function()
					return humanoid:GetAppliedDescription()
				end)

				if success and result then
					local success2, result2 = pcall(function()
						return Players:CreateHumanoidModelFromDescription(result, Enum.HumanoidRigType.R15)
					end)

					if success2 then
						folder = result2
					end
				end
			end
		else
			local humanoidDescription = rigDescriptions:FindFirstChild(id)

			if humanoidDescription and humanoidDescription:IsA("HumanoidDescription") then
				local success, result = pcall(function()
					return Players:CreateHumanoidModelFromDescription(
						humanoidDescription:Clone(),
						Enum.HumanoidRigType.R15
					)
				end)

				if success then
					folder = result
				end
			end
		end

		if not folder then
			return
		end

		local humanoid = folder:FindFirstChildOfClass("Humanoid")

		if humanoid then
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			humanoid.EvaluateStateMachine = false
		end

		for _, descendant in folder:GetDescendants() do
			if descendant:IsA("BasePart") or not descendant:IsA("BaseScript") then
				continue
			end

			descendant.Enabled = false
		end

		folder:PivotTo(CFrame.new())

		if v12 then
			v12:Destroy()
		end

		v12 = folder
		folder.Parent = worldModel
		local head = folder:FindFirstChild("Head")

		if head and head:IsA("BasePart") then
			camera.CFrame = CFrame.lookAt(
				head.Position + head.CFrame.LookVector * 3.5 + vector.create(0, 0.25, 0),
				head.Position
			)
		else
			local boundingBox, v13 = folder:GetBoundingBox()
			local position = boundingBox.Position
			local v14 = math.max(v13.Y, v13.X) * 1.15
			camera.CFrame = CFrame.lookAt(position + Vector3.new(0, 0, -v14), position)
		end

		local humanoid2 = folder:FindFirstChildOfClass("Humanoid")
		local idleAnimation = script.Parent:WaitForChild("Assets"):FindFirstChild("IdleAnimation")

		if humanoid2 and idleAnimation and idleAnimation:IsA("Animation") then
			local v13 = humanoid2:FindFirstChildOfClass("Animator")

			if not v13 then
				v13 = Instance.new("Animator")
				v13.Parent = humanoid2
			end

			pcall(function()
				local track = v13:LoadAnimation(idleAnimation)
				track.Looped = true
				track:Play()
			end)
		end
	end)
end

RunService.Heartbeat:Connect(function()
	local v13 = v12

	if not (v13 and v13.Parent) then
		return
	end

	local head = v13:FindFirstChild("Head")

	if head and head:IsA("BasePart") then
		camera.CFrame = CFrame.lookAt(
			head.Position + head.CFrame.LookVector * 3.5 + vector.create(0, 0.25, 0),
			head.Position
		)
	end
end)
v2 = UDim2.new(1, 0, 0, 30)
local textButton4 = Instance.new("TextButton")
textButton4.Size = v2
textButton4.BackgroundColor3 = Elevated
textButton4.FontFace = rbxassetfontsfamiliesMontserratjson3
textButton4.TextSize = 16
textButton4.TextColor3 = Text
textButton4.Text = "Fit Accessory >"
textButton4.AutoButtonColor = true
textButton4.Parent = frame
v2 = Instance.new("UICorner")
v2.CornerRadius = UDim.new(0, 8)
v2.Parent = textButton4
textButton4.LayoutOrder = 12
textButton4.Visible = false
v.Activated:Connect(function()
	if flag6 then
		return
	end

	flag6 = true
	v9 = v9 % #Config.RigOptions + 1
	local rigOption = Config.RigOptions[v9]
	label3.Text = "Loading..."
	SetRig:FireServer(rigOption.Id)
end)
parent2.OnClientEvent:Connect(function(flag7: boolean, text: string)
	flag6 = false

	if flag7 then
		for k, rigOption in Config.RigOptions do
			if rigOption.Id ~= text then
				continue
			end

			v9 = k
			v10 = k
			break
		end
	else
		v9 = v10
		setStatus(text, Warning) -- inferred equivalent call
	end

	local rigOption = Config.RigOptions[v10]
	label3.Text = rigOption.DisplayName
	updateRigPreview(rigOption.Id) -- inferred equivalent call
end)
updateRigPreview(Config.RigOptions[1].Id) -- inferred equivalent call
local frame6 = Instance.new("Frame")
frame6.Name = "FitPanel"
frame6.Size = UDim2.fromOffset(280, 0)
frame6.AutomaticSize = Enum.AutomaticSize.Y
frame6.AnchorPoint = Vector2.new(1, 0.5)
frame6.Position = UDim2.new(1, -16, 0.5, 0)
frame6.BackgroundColor3 = Background
frame6.BackgroundTransparency = 0.05
frame6.Active = true
frame6.Visible = false
frame6.Parent = screenGui
v = Instance.new("UICorner")
v.CornerRadius = UDim.new(0, 12)
v.Parent = frame6
v = Instance.new("UIPadding")
v.PaddingTop = UDim.new(0, 12)
v.PaddingBottom = UDim.new(0, 12)
v.PaddingLeft = UDim.new(0, 12)
v.PaddingRight = UDim.new(0, 12)
v.Parent = frame6
v = Instance.new("UIListLayout")
v.Padding = UDim.new(0, 6)
v.SortOrder = Enum.SortOrder.LayoutOrder
v.Parent = frame6
v = UDim2.new(1, 0, 0, 24)
parent2 = Instance.new("TextLabel")
parent2.Size = v
parent2.BackgroundTransparency = 1
parent2.FontFace = rbxassetfontsfamiliesMontserratjson2
parent2.TextSize = 20
parent2.TextColor3 = Text
parent2.Text = "Fit Accessory"
parent2.TextXAlignment = Enum.TextXAlignment.Left
parent2.TextWrapped = true
parent2.Parent = frame6
parent2.FontFace = rbxassetfontsfamiliesMontserratjson3
parent2.LayoutOrder = 1
textButton4.Activated:Connect(function()
	if flag then
		local v13 = Warning
		label2.Text = "Hold on — still generating. The fit step opens when it's done."
		label2.TextColor3 = v13 or MutedText
		label2.Visible = true

		if parent3 then
			parent3.Text = "Hold on — still generating. The fit step opens when it's done."
			parent3.TextColor3 = v13 or MutedText
			parent3.Visible = true
		end
	elseif v4 then
		frame.Visible = false
		frame6.Visible = true
	else
		local v13 = Warning
		label2.Text = "Generate something first, then fit it here."
		label2.TextColor3 = v13 or MutedText
		label2.Visible = true

		if parent3 then
			parent3.Text = "Generate something first, then fit it here."
			parent3.TextColor3 = v13 or MutedText
			parent3.Visible = true
		end
	end
end)
local v13 = {}

local function getRigAttachment(p: string)
	local v14 = v13[p]

	if v14 and v14:IsDescendantOf(workspace) then
		return v14
	end

	v13[p] = nil
	local avatarItemCreationRigs = workspace:FindFirstChild("AvatarItemCreationRigs")
	local folder = avatarItemCreationRigs and avatarItemCreationRigs:FindFirstChild(`{LocalPlayer.Name}_Rig`)

	if not folder then
		return nil
	end

	for _, attachment in folder:GetDescendants() do
		if not (attachment:IsA("Attachment") and attachment.Name == p) then
			continue
		end

		v13[p] = attachment
		break
	end

	return v13[p]
end

local function applyFitLocally()
	local v14 = v4
	local v15 = v5

	if not (v14 and v15) then
		return
	end

	v14.Size = size * Vector3.new(v6.scaleX, v6.scaleY, v6.scaleZ)
	local avatarItemCreationWeld = v14:FindFirstChild("AvatarItemCreationWeld")
	local rigAttachment = getRigAttachment(v15.CharacterAttachment)

	if
		avatarItemCreationWeld
		and avatarItemCreationWeld:IsA("Weld")
		and rigAttachment
		and avatarItemCreationWeld.Part0 == rigAttachment.Parent
	then
		avatarItemCreationWeld.C0 = rigAttachment.CFrame * CFrame.new(v6.posX, v6.posY, v6.posZ) * CFrame.Angles(
			math.rad(v6.rotX),
			math.rad(v6.rotY),
			(math.rad(v6.rotZ))
		)
	end
end

local v14 = nil
local v15 = {
	vector.create(-1, -1, -1),
	vector.create(1, -1, -1),
	vector.create(-1, 1, -1),
	vector.create(1, 1, -1),
	vector.create(-1, -1, 1),
	vector.create(1, -1, 1),
	vector.create(-1, 1, 1),
	vector.create(1, 1, 1)
}
local v16 = {}

local function getBoundsCandidates(id: string)
	local v17 = v16[id]

	if v17 then
		return v17
	end

	local attribute = AvatarItemCreationRemotes:GetAttribute(`BoundsCandidates_{id}`)

	if typeof(attribute) ~= "string" then
		return nil
	end

	local success, result = pcall(function()
		return HttpService:JSONDecode(attribute)
	end)

	if not success or typeof(result) ~= "table" then
		return nil
	end

	local result2 = {}

	for _, v18 in result do
		table.insert(result2, {
			Name = v18.Name,
			Size = Vector3.new(v18.Size[1], v18.Size[2], v18.Size[3]),
			Offset = Vector3.new(v18.Offset[1], v18.Offset[2], v18.Offset[3])
		})
	end

	v16[id] = result2
	return result2
end

local v17 = nil

local function updateBoundsIndicator()
	local parent = v4
	local v18 = v5

	if not (parent and v18) then
		return
	end

	local boundsCandidates = getBoundsCandidates(v18.Id)
	local rigAttachment = getRigAttachment(v18.CharacterAttachment)

	if not boundsCandidates or #boundsCandidates == 0 or not rigAttachment then
		v17 = nil
		return
	end

	local v19 = CFrame.new(v6.posX, v6.posY, v6.posZ) * CFrame.Angles(
		math.rad(v6.rotX),
		math.rad(v6.rotY),
		(math.rad(v6.rotZ))
	)
	local v20 = rigAttachment.WorldCFrame * v19
	local v21 = size * Vector3.new(v6.scaleX, v6.scaleY, v6.scaleZ) / 2
	local v22 = 1e999
	local v23 = 1e999
	local v24 = nil
	local v25 = nil
	local flag7 = false

	for _, boundsCandidate in boundsCandidates do
		local rigAttachment2 = getRigAttachment(boundsCandidate.Name)

		if not rigAttachment2 then
			continue
		end

		local magnitude = (rigAttachment2.WorldCFrame.Position - v20.Position).Magnitude

		if magnitude < v22 then
			v25 = boundsCandidate
			v22 = magnitude
		end

		local v26 = rigAttachment2.WorldCFrame:Inverse() * v20
		local v27 = boundsCandidate.Offset - boundsCandidate.Size / 2
		local v28 = boundsCandidate.Offset + boundsCandidate.Size / 2
		local flag8 = true

		for _, v29 in v15 do
			local v30 = v26 * (v29 * v21)

			if not (v30.X < v27.X - 0.01 or v30.Y < v27.Y - 0.01 or v30.Z < v27.Z - 0.01 or v30.X > v28.X + 0.01 or v30.Y > v28.Y + 0.01 or v30.Z > v28.Z + 0.01) then
				continue
			end

			flag8 = false
			break
		end

		if not flag8 then
			continue
		end

		flag7 = true

		if not (magnitude < v23) then
			continue
		end

		v24 = boundsCandidate
		v23 = magnitude
	end

	v17 = v24 or v25

	if flag7 then
		if v14 then
			v14.Enabled = false
		end
	else
		if not v14 or v14.Parent ~= parent then
			if v14 then
				v14:Destroy()
			end

			local highlight = Instance.new("Highlight")
			highlight.FillColor = Config.Colors.Invalid
			highlight.OutlineColor = Config.Colors.Invalid
			highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			highlight.FillTransparency = 0.8
			highlight.OutlineTransparency = 0
			highlight.Parent = parent
			v14 = highlight
		end

		v14.Enabled = true
	end
end

local v18 = false
local v19 = {}

local function ensureBoundsBoxCount(p: number)
	while #v19 < p do
		local part = Instance.new("Part")
		part.Name = "UGCBoundsBox" .. #v19 + 1
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Transparency = 1
		part.CastShadow = false
		local selectionBox = Instance.new("SelectionBox")
		selectionBox.SurfaceTransparency = 1
		selectionBox.Visible = false
		selectionBox.Adornee = part
		selectionBox.Parent = part
		part.Parent = workspace
		table.insert(v19, { part = part, selection = selectionBox })
	end
end

local function updateBoundsBox()
	local v20

	if flag2 and v4 and v5 and v18 then
		v20 = getBoundsCandidates(v5.Id)
	end

	local count = 0

	if v20 then
		ensureBoundsBoxCount(#v20)

		for _, v21 in v20 do
			local rigAttachment = getRigAttachment(v21.Name)

			if not rigAttachment then
				continue
			end

			count += 1
			local v22 = v19[count]
			v22.part.Size = v21.Size
			v22.part.CFrame = rigAttachment.WorldCFrame * CFrame.new(v21.Offset)
			local v23

			if v17 == nil then
				v23 = false
			else
				v23 = v21.Name == v17.Name
			end

			v22.selection.Color3 = Accent
			v22.selection.LineThickness = v23 and 0.035 or 0.015
			v22.selection.Transparency = v23 and 0 or 0.65
			v22.selection.Visible = true
		end
	end

	for i = count + 1, #v19 do
		v19[i].selection.Visible = false
	end
end

RunService.RenderStepped:Connect(updateBoundsBox)

local function onFitChanged() -- 8 equivalent calls inferred from this helper
	applyFitLocally()
	updateBoundsIndicator()
	v7 = true
end

RunService.Heartbeat:Connect(function()
	if v7 and os.clock() - now > 0.15 then
		now = os.clock()
		v7 = false
		UpdateFit:FireServer(table.clone(v6))
	end
end)

local function clearPreviewLocal()
	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)
	v4 = nil
	v5 = nil
	textButton4.Visible = false
	v14 = nil
	frame6.Visible = false
	local imageBrowser = screenGui:FindFirstChild("ImageBrowser")

	if flag2 and not (imageBrowser and imageBrowser.Visible) then
		frame.Visible = true
	end
end

local refreshes = {}
local visible = false
local v20 = {}

local function makeSlider(frame7, layoutOrder: number, text: string, min: number, max: number, fn, fn2)
	local frame8 = Instance.new("Frame")
	frame8.Size = UDim2.new(1, 0, 0, 40)
	frame8.BackgroundTransparency = 1
	frame8.Active = true
	frame8.Visible = visible
	frame8.LayoutOrder = layoutOrder
	frame8.Parent = frame7
	table.insert(v20, frame8)
	makeLabel(frame8, text, UDim2.new(1, 0, 0, 18), 14, MutedText) -- inferred equivalent call
	local textBox3 = Instance.new("TextBox")
	textBox3.Size = UDim2.new(0, 60, 0, 18)
	textBox3.Position = UDim2.new(1, -60, 0, 0)
	textBox3.BackgroundColor3 = Panel
	textBox3.BackgroundTransparency = 0.35
	textBox3.FontFace = rbxassetfontsfamiliesMontserratjson
	textBox3.TextSize = 14
	textBox3.TextColor3 = Text
	textBox3.TextXAlignment = Enum.TextXAlignment.Right
	textBox3.ClearTextOnFocus = false
	textBox3.Parent = frame8
	round(textBox3, 4) -- inferred equivalent call
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingRight = UDim.new(0, 4)
	uiPadding.Parent = textBox3
	local frame9 = Instance.new("Frame")
	frame9.Size = UDim2.new(1, 0, 0, 8)
	frame9.Position = UDim2.new(0, 0, 0, 24)
	frame9.BackgroundColor3 = Panel
	frame9.Active = true
	frame9.Parent = frame8
	round(frame9, 4) -- inferred equivalent call
	local frame10 = Instance.new("Frame")
	frame10.BackgroundColor3 = Accent
	frame10.Parent = frame9
	round(frame10, 4) -- inferred equivalent call

	local function refresh()
		local v21 = fn()
		local v22 = math.clamp((v21 - min) / (max - min), 0, 1)
		frame10.Size = UDim2.new(v22, 0, 1, 0)

		if not textBox3:IsFocused() then
			textBox3.Text = string.format("%.2f", v21)
		end
	end

	table.insert(refreshes, refresh)
	refresh()
	textBox3.FocusLost:Connect(function()
		local text2 = tonumber(textBox3.Text)

		if text2 then
			fn2((math.clamp(text2, min, max)))
			onFitChanged() -- inferred equivalent call
		end

		refresh()
	end)
	local v21 = false

	local function applyFromX(x: number) -- 2 equivalent calls inferred from this helper
		fn2(min + math.clamp((x - frame9.AbsolutePosition.X) / frame9.AbsoluteSize.X, 0, 1) * (max - min))
		refresh()
		onFitChanged() -- inferred equivalent call
	end

	frame9.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			v21 = true
			applyFromX(input.Position.X) -- inferred equivalent call
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if
			v21
			and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
		then
			applyFromX(input.Position.X) -- inferred equivalent call
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			v21 = false
		end
	end)
	return frame8
end

local v21 = false
v = UDim2.new(1, 0, 0, 28)
local textButton5 = Instance.new("TextButton")
textButton5.Size = v
textButton5.BackgroundColor3 = Elevated
textButton5.FontFace = rbxassetfontsfamiliesMontserratjson3
textButton5.TextSize = 16
textButton5.TextColor3 = Text
textButton5.Text = "Scale: Uniform"
textButton5.AutoButtonColor = true
textButton5.Parent = frame6
v = Instance.new("UICorner")
v.CornerRadius = UDim.new(0, 8)
v.Parent = textButton5
textButton5.LayoutOrder = 3
local slider = makeSlider(frame6, 7, "Scale", 0.1, 3, function()
	return v6.scaleX
end, function(p)
	local v22 = v6
	local v23 = v6
	v6.scaleX = p
	v22.scaleY = p
	v23.scaleZ = p
end)
local slider2 = makeSlider(frame6, 8, "Scale X", 0.1, 3, function()
	return v6.scaleX
end, function(scaleX)
	v6.scaleX = scaleX
end)
local slider3 = makeSlider(frame6, 9, "Scale Y", 0.1, 3, function()
	return v6.scaleY
end, function(scaleY)
	v6.scaleY = scaleY
end)
local slider4 = makeSlider(frame6, 10, "Scale Z", 0.1, 3, function()
	return v6.scaleZ
end, function(scaleZ)
	v6.scaleZ = scaleZ
end)

local function refreshAllSliders() -- 5 equivalent calls inferred from this helper
	for _, v22 in refreshes do
		v22()
	end
end

local function setScaleMode(flag7: boolean) -- 2 equivalent calls inferred from this helper
	v21 = flag7
	textButton5.Text = flag7 and "Scale: Per-Axis" or "Scale: Uniform"
	slider.Visible = visible and not flag7
	slider2.Visible = visible and flag7
	slider3.Visible = visible and flag7
	slider4.Visible = visible and flag7

	if not flag7 then
		local v22 = v6
		local v23 = v6
		local scaleX = v6.scaleX
		local scaleX2 = v6.scaleX
		v22.scaleY = scaleX
		v23.scaleZ = scaleX2
		refreshAllSliders() -- inferred equivalent call
		onFitChanged() -- inferred equivalent call
	end
end

textButton5.Activated:Connect(function()
	setScaleMode(not v21) -- inferred equivalent call
end)
v21 = false
textButton5.Text = "Scale: Uniform"
slider.Visible = visible and true
slider2.Visible = visible and false
slider3.Visible = visible and false
slider4.Visible = visible and false
v = v6.scaleX
v2 = v6.scaleX
v6.scaleY = v
v6.scaleZ = v2

for _, v22 in refreshes do
	v22()
end

onFitChanged() -- inferred equivalent call
makeSlider(frame6, 11, "Position X", -3, 3, function()
	return v6.posX
end, function(posX)
	v6.posX = posX
end)
makeSlider(frame6, 12, "Position Y", -3, 3, function()
	return v6.posY
end, function(posY)
	v6.posY = posY
end)
makeSlider(frame6, 13, "Position Z", -3, 3, function()
	return v6.posZ
end, function(posZ)
	v6.posZ = posZ
end)
makeSlider(frame6, 14, "Rotation X", -180, 180, function()
	return v6.rotX
end, function(rotX)
	v6.rotX = rotX
end)
makeSlider(frame6, 15, "Rotation Y", -180, 180, function()
	return v6.rotY
end, function(rotY)
	v6.rotY = rotY
end)
makeSlider(frame6, 16, "Rotation Z", -180, 180, function()
	return v6.rotZ
end, function(rotZ)
	v6.rotZ = rotZ
end)

local function resetFit() -- 4 equivalent calls inferred from this helper
	local v22 = v6
	local v23 = v6
	v6.scaleX = 1
	v22.scaleY = 1
	v23.scaleZ = 1
	local v24 = v6
	local v25 = v6
	v6.posX = 0
	v24.posY = 0
	v25.posZ = 0
	local v26 = v6
	local v27 = v6
	v6.rotX = 0
	v26.rotY = 0
	v27.rotZ = 0
	refreshAllSliders() -- inferred equivalent call
	onFitChanged() -- inferred equivalent call
end

for k, v22 in v3 do
	local v23 = k
	v22.Activated:Connect(function()
		local kind = Config.GetTypeById(v23)

		if not kind or not v4 or flag3 or flag then
			return
		end

		if v5 and v5.Id == kind.Id then
			return
		end

		v5 = kind
		SetAccessoryType:FireServer(kind.Id)
		resetFit() -- inferred equivalent call
		setStatus(`Switched to {kind.DisplayName} — snapped to its attachment with a fresh fit.`, nil) -- inferred equivalent call
	end)
end

local v22 = {
	Move = "rbxassetid://128901915219390",
	Rotate = "rbxassetid://103567084191170",
	Scale = "rbxassetid://79682665440449"
}
local v23 = { Move = 0, Rotate = 0, Scale = 8 }
local frame7 = Instance.new("Frame")
frame7.Size = UDim2.new(1, 0, 0, 72)
frame7.BackgroundTransparency = 1
frame7.Active = true
frame7.LayoutOrder = 2
frame7.Parent = frame6
v = Instance.new("UIListLayout")
v.FillDirection = Enum.FillDirection.Horizontal
v.Padding = UDim.new(0, 8)
v.HorizontalAlignment = Enum.HorizontalAlignment.Center
v.SortOrder = Enum.SortOrder.LayoutOrder
v.Parent = frame7
local v24 = nil
local v25 = {}
local handles = Instance.new("Handles")
handles.Style = Enum.HandlesStyle.Movement
handles.Color3 = Accent
handles.Parent = screenGui
local arcHandles = Instance.new("ArcHandles")
arcHandles.Color3 = Accent
arcHandles.Parent = screenGui
local handles2 = Instance.new("Handles")
handles2.Style = Enum.HandlesStyle.Resize
handles2.Color3 = AccentSecondary
handles2.Parent = screenGui

local function setGizmoMode(p: string?) -- 2 equivalent calls inferred from this helper
	v24 = p

	for k, v26 in v25 do
		local backgroundColor

		if k == p then
			backgroundColor = Accent
		else
			backgroundColor = Elevated
		end

		v26.BackgroundColor3 = backgroundColor
	end

	textButton5.Visible = p == "Scale" or visible
end

for k, v26 in { "Move", "Rotate", "Scale" } do
	local imageButton = Instance.new("ImageButton")
	imageButton.Size = UDim2.fromOffset(60, 60)
	imageButton.BackgroundColor3 = Elevated
	imageButton.LayoutOrder = k
	imageButton.Parent = frame7
	round(imageButton, 8)
	local v27 = v23[v26] or 0
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.Size = UDim2.new(1, -v27 * 2, 1, -v27 * 2)
	imageLabel.Image = v22[v26]
	imageLabel.Parent = imageButton
	v25[v26] = imageButton
	local v28 = v26
	imageButton.Activated:Connect(function()
		local v29

		if v24 ~= v28 then
			v29 = v28
		end

		setGizmoMode(v29) -- inferred equivalent call
	end)
end

setGizmoMode(nil)
RunService.RenderStepped:Connect(function()
	local adornee

	if flag2 and v24 and v4 and not flag3 then
		adornee = v4
	end

	local v26 = handles
	local adornee2

	if v24 == "Move" then
		adornee2 = adornee
	end

	v26.Adornee = adornee2
	local v27 = arcHandles
	local adornee3

	if v24 == "Rotate" then
		adornee3 = adornee
	end

	v27.Adornee = adornee3
	local v28 = handles2

	if v24 ~= "Scale" then
		adornee = nil
	end

	v28.Adornee = adornee
end)
local clone = nil
local cframe = nil
local cframe2 = nil

local function captureDragStart() -- 1 equivalent call inferred from this helper
	clone = table.clone(v6)
	local v26

	if v4 then
		v26 = v4.CFrame
	end

	cframe = v26
	local v27 = v5 and getRigAttachment(v5.CharacterAttachment)
	local v28

	if v27 then
		v28 = v27.WorldCFrame
	end

	cframe2 = v28
end

local flag7 = false

local function beginGizmoDrag()
	captureDragStart() -- inferred equivalent call

	if not flag7 then
		flag7 = true
		local currentCamera = workspace.CurrentCamera

		if currentCamera then
			currentCamera.CameraType = Enum.CameraType.Scriptable
		end
	end
end

local function endGizmoDrag()
	if flag7 then
		flag7 = false
		local currentCamera = workspace.CurrentCamera

		if currentCamera then
			currentCamera.CameraType = Enum.CameraType.Custom
		end
	end
end

handles.MouseButton1Down:Connect(beginGizmoDrag)
arcHandles.MouseButton1Down:Connect(beginGizmoDrag)
handles2.MouseButton1Down:Connect(beginGizmoDrag)
handles.MouseButton1Up:Connect(endGizmoDrag)
arcHandles.MouseButton1Up:Connect(endGizmoDrag)
handles2.MouseButton1Up:Connect(endGizmoDrag)
UserInputService.InputEnded:Connect(function(input)
	if
		(input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
		and flag7
	then
		flag7 = false
		local currentCamera = workspace.CurrentCamera

		if currentCamera then
			currentCamera.CameraType = Enum.CameraType.Custom
		end
	end
end)
handles.MouseDrag:Connect(function(p, p2: number)
	local v26 = clone

	if not (v26 and cframe and cframe2) then
		return
	end

	local vectorToWorldSpace = cframe:VectorToWorldSpace(Vector3.fromNormalId(p))
	local vectorToObjectSpace = cframe2:VectorToObjectSpace(vectorToWorldSpace * p2)
	v6.posX = math.clamp(v26.posX + vectorToObjectSpace.X, -3, 3)
	v6.posY = math.clamp(v26.posY + vectorToObjectSpace.Y, -3, 3)
	v6.posZ = math.clamp(v26.posZ + vectorToObjectSpace.Z, -3, 3)
	refreshAllSliders() -- inferred equivalent call
	onFitChanged() -- inferred equivalent call
end)
arcHandles.MouseDrag:Connect(function(p, p2: number, _: number)
	local v26 = clone

	if not v26 then
		return
	end

	local eulerAnglesXYZ, v27, v28 = (CFrame.Angles(math.rad(v26.rotX), math.rad(v26.rotY), (math.rad(v26.rotZ))) * CFrame.fromAxisAngle(Vector3.fromAxis(p), p2)):ToEulerAnglesXYZ()
	local v29 = v6
	local v30 = v6
	local v31 = v6
	local rotX = math.deg(eulerAnglesXYZ)
	local rotY = math.deg(v27)
	local rotZ = math.deg(v28)
	v29.rotX = rotX
	v30.rotY = rotY
	v31.rotZ = rotZ
	refreshAllSliders() -- inferred equivalent call
	onFitChanged() -- inferred equivalent call
end)
handles2.MouseDrag:Connect(function(p, p2: number)
	local v26 = clone

	if not v26 then
		return
	end

	local vector = Vector3.fromNormalId(p)
	local v27 = math.abs(vector.X) > 0.5 and "X" or math.abs(vector.Y) > 0.5 and "Y" or "Z"
	local x

	if v27 == "X" then
		x = size.X
	elseif v27 == "Y" then
		x = size.Y
	else
		x = size.Z
	end

	if x <= 0 then
		return
	end

	local scaleX

	if v27 == "X" then
		scaleX = v26.scaleX
	elseif v27 == "Y" then
		scaleX = v26.scaleY
	else
		scaleX = v26.scaleZ
	end

	local v28 = math.clamp(scaleX + p2 / x, 0.1, 3)

	if v21 then
		if v27 == "X" then
			v6.scaleX = v28
		elseif v27 == "Y" then
			v6.scaleY = v28
		else
			v6.scaleZ = v28
		end
	else
		local v29 = v6
		local v30 = v6
		v6.scaleX = v28
		v29.scaleY = v28
		v30.scaleZ = v28
	end

	local vectorToWorldSpace = CFrame.Angles(math.rad(v26.rotX), math.rad(v26.rotY), (math.rad(v26.rotZ))):VectorToWorldSpace(vector * (x * (v28 - scaleX) / 2))
	v6.posX = math.clamp(v26.posX + vectorToWorldSpace.X, -3, 3)
	v6.posY = math.clamp(v26.posY + vectorToWorldSpace.Y, -3, 3)
	v6.posZ = math.clamp(v26.posZ + vectorToWorldSpace.Z, -3, 3)
	refreshAllSliders() -- inferred equivalent call
	onFitChanged() -- inferred equivalent call
end)
local button = makeButton(frame6, "Show Bounds", UDim2.new(1, 0, 0, 28), Elevated)
button.LayoutOrder = 5
button.Activated:Connect(function()
	v18 = not v18
	button.Text = v18 and "Hide Bounds" or "Show Bounds"
end)
local button2 = makeButton(frame6, "Sliders: Off", UDim2.new(1, 0, 0, 28), Elevated)
button2.LayoutOrder = 6
button2.Activated:Connect(function()
	visible = not visible
	button2.Text = visible and "Sliders: On" or "Sliders: Off"
	textButton5.Visible = v24 == "Scale" or visible

	for _, v26 in v20 do
		v26.Visible = visible
	end

	setScaleMode(v21) -- inferred equivalent call
end)
v = makeButton(frame6, "Reset Fit", UDim2.new(1, 0, 0, 30), Elevated)
v.LayoutOrder = 4
v2 = Instance.new("Frame")
v2.Size = UDim2.new(1, 0, 0, 8)
v2.BackgroundTransparency = 1
v2.LayoutOrder = 17
v2.Parent = frame6
v.Activated:Connect(resetFit)
local button3 = makeButton(frame6, "Publish to Roblox", UDim2.new(1, 0, 0, 36), AccentSecondary)
button3.LayoutOrder = 18
v = makeButton(frame6, "Discard", UDim2.new(1, 0, 0, 30), Config.Colors.Danger)
v.LayoutOrder = 19
v2 = Instance.new("Frame")
v2.Size = UDim2.new(1, 0, 0, 30)
v2.BackgroundTransparency = 1
v2.Active = true
v2.LayoutOrder = 19
v2.Parent = frame6
v11 = Instance.new("UIListLayout")
v11.FillDirection = Enum.FillDirection.Horizontal
v11.Padding = UDim.new(0, 8)
v11.SortOrder = Enum.SortOrder.LayoutOrder
v11.Parent = v2
v11 = makeButton(v2, "< Back", UDim2.new(0.5, -4, 1, 0), Elevated)
v11.LayoutOrder = 1
v11.Activated:Connect(function()
	setGizmoMode(nil) -- inferred equivalent call
	frame6.Visible = false
	frame.Visible = true
end)
v.Parent = v2
v.Size = UDim2.new(0.5, -4, 1, 0)
v.LayoutOrder = 2
parent3 = makeLabel(frame6, "", UDim2.new(1, 0, 0, 0), 15, MutedText)
parent3.LayoutOrder = 20
parent3.AutomaticSize = Enum.AutomaticSize.Y
parent3.TextWrapped = true
parent3.Visible = false
parent3.TextYAlignment = Enum.TextYAlignment.Top
v2 = Instance.new("UIPadding")
v2.PaddingTop = UDim.new(0, 10)
v2.Parent = parent3
local frame8 = Instance.new("Frame")
frame8.Name = "ImageBrowser"
frame8.Size = UDim2.fromOffset(460, 520)
frame8.AnchorPoint = Vector2.new(0.5, 0.5)
frame8.Position = UDim2.new(0.5, 0, 0.5, 0)
frame8.BackgroundColor3 = Background
frame8.Active = true
frame8.Visible = false
frame8.Parent = screenGui
round(frame8, 12)
v2 = makeLabel(frame8, "Browse Decals", UDim2.new(1, -60, 0, 24), 20)
v2.FontFace = rbxassetfontsfamiliesMontserratjson3
v2.Position = UDim2.fromOffset(12, 10)
v2 = Instance.new("ImageButton")
v2.Size = UDim2.fromOffset(28, 28)
v2.BackgroundTransparency = 1
v2.Image = "rbxassetid://70986256171026"
v2.Parent = frame8
v2.Position = UDim2.new(1, -40, 0, 8)
local textBox3 = Instance.new("TextBox")
textBox3.Size = UDim2.new(1, -112, 0, 30)
textBox3.Position = UDim2.fromOffset(12, 44)
textBox3.BackgroundColor3 = Panel
textBox3.FontFace = rbxassetfontsfamiliesMontserratjson
textBox3.TextSize = 16
textBox3.TextColor3 = Text
textBox3.PlaceholderText = "Search decals..."
textBox3.PlaceholderColor3 = MutedText
textBox3.Text = ""
textBox3.ClearTextOnFocus = false
textBox3.TextXAlignment = Enum.TextXAlignment.Left
textBox3.Parent = frame8
round(textBox3, 8)
v11 = Instance.new("UIPadding")
v11.PaddingLeft = UDim.new(0, 8)
v11.PaddingRight = UDim.new(0, 8)
v11.Parent = textBox3
local button4 = makeButton(frame8, "Search", UDim2.fromOffset(88, 30), Accent)
button4.Position = UDim2.new(1, -100, 0, 44)
local label4 = makeLabel(
	frame8,
	"Search for decals to use as a reference image.",
	UDim2.new(1, -24, 0, 18),
	14,
	MutedText
)
label4.Position = UDim2.fromOffset(12, 80)
local scrollingFrame = Instance.new("ScrollingFrame")
scrollingFrame.Size = UDim2.new(1, -24, 1, -152)
scrollingFrame.Position = UDim2.fromOffset(12, 100)
scrollingFrame.BackgroundTransparency = 1
scrollingFrame.BorderSizePixel = 0
scrollingFrame.CanvasSize = UDim2.new()
scrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollingFrame.ScrollingDirection = Enum.ScrollingDirection.Y
scrollingFrame.ScrollBarThickness = 6
scrollingFrame.Parent = frame8
v11 = Instance.new("UIGridLayout")
v11.CellSize = UDim2.fromOffset(100, 124)
v11.CellPadding = UDim2.fromOffset(8, 8)
v11.SortOrder = Enum.SortOrder.LayoutOrder
v11.Parent = scrollingFrame
v11 = makeButton(frame8, "< Prev", UDim2.fromOffset(80, 30), Elevated)
v11.Position = UDim2.new(0, 12, 1, -42)
local label5 = makeLabel(frame8, "Page 1", UDim2.fromOffset(100, 30), 15)
label5.Position = UDim2.new(0.5, -50, 1, -42)
label5.TextXAlignment = Enum.TextXAlignment.Center
local button5 = makeButton(frame8, "Next >", UDim2.fromOffset(80, 30), Elevated)
button5.Position = UDim2.new(1, -92, 1, -42)
local text = ""
local v26 = 0
local flag8 = false
local v27 = false
local closeBrowser

local function populateResults(items)
	for _, guiObject in scrollingFrame:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	for k, item in items do
		local imageButton = Instance.new("ImageButton")
		imageButton.BackgroundColor3 = Panel
		imageButton.Image = `rbxthumb://type=Asset&id={item.AssetId}&w=150&h=150`
		imageButton.ScaleType = Enum.ScaleType.Fit
		imageButton.LayoutOrder = k
		imageButton.Parent = scrollingFrame
		round(imageButton, 8) -- inferred equivalent call
		local textLabel2 = Instance.new("TextLabel")
		textLabel2.Size = UDim2.new(1, 0, 0, 22)
		textLabel2.Position = UDim2.new(0, 0, 1, -22)
		textLabel2.BackgroundColor3 = Background
		textLabel2.BackgroundTransparency = 0.25
		textLabel2.FontFace = rbxassetfontsfamiliesMontserratjson
		textLabel2.TextSize = 13
		textLabel2.TextColor3 = Text
		textLabel2.Text = item.Name
		textLabel2.TextTruncate = Enum.TextTruncate.AtEnd
		textLabel2.Parent = imageButton
		local v28 = item
		imageButton.Activated:Connect(function()
			textBox2.Text = tostring(v28.AssetId)
			closeBrowser()
			setStatus(`Reference image selected: {v28.Name} ({v28.AssetId})`, AccentSecondary) -- inferred equivalent call
		end)
	end
end

local v28 = {
	mode = Config.ImageBrowserMode == "OwnDecals",
	items = {},
	loaded = false,
	applyFilter = nil
}

function v28.applyFilter()
	local lower = text:lower()
	local v29 = {}

	for _, item in v28.items do
		if not (lower == "" or item.Name:lower():find(lower, 1, true)) then
			continue
		end

		table.insert(v29, item)
	end

	populateResults(v29)
	label5.Text = "Your Decals"
	label4.Text = #v28.items == 0 and "You don't have any decals yet — upload some on the Roblox website first."
		or #v29 == 0 and "No decals matched that filter."
		or `{#v29} of your decals — click one to use it.`
end

AvatarItemCreationRemotes:WaitForChild("OwnDecalsResult").OnClientEvent:Connect(function(flag9: boolean, items)
	flag8 = false
	button4.Text = "Search"

	if not flag9 then
		label4.Text = tostring(items)
		return
	end

	v28.items = {}

	if typeof(items) == "table" then
		for _, item in items do
			if typeof(item) ~= "table" then
				continue
			end

			local id = tonumber(item.Id or item.AssetId)

			if id then
				table.insert(v28.items, {
					AssetId = id,
					Name = tostring(item.Name or "Decal")
				})
			end
		end
	end

	v28.loaded = true
	v28.applyFilter()
end)

local function runSearch(p: number)
	if flag8 then
		return
	end

	if v28.mode then
		v27 = true

		if v28.loaded then
			v28.applyFilter()
			return
		end

		flag8 = true
		label4.Text = "Loading your decals..."
		button4.Text = "..."
		AvatarItemCreationRemotes:WaitForChild("RequestOwnDecals"):FireServer()
	else
		flag8 = true
		v26 = p
		v27 = true
		label4.Text = "Searching..."
		button4.Text = "..."
		task.spawn(function()
			local success, result = pcall(function()
				return InsertService:GetFreeDecalsAsync(text, p)
			end)
			flag8 = false
			button4.Text = "Search"
			label5.Text = `Page {v26 + 1}`

			if not success then
				label4.Text = `Search failed: {result}`
				return
			end

			local v29 = result[1]
			local v30 = {}

			if v29 and v29.Results then
				for _, result2 in v29.Results do
					if result2.AssetId then
						table.insert(v30, {
							Name = tostring(result2.Name),
							AssetId = result2.AssetId
						})
					end
				end
			end

			populateResults(v30)
			label4.Text = #v30 == 0 and "No results on this page." or `{#v30} results — click one to use it.`
		end)
	end
end

local v29 = ""

local function openBrowser()
	frame8.Visible = true
	frame.Visible = false
	frame6.Visible = false
	local text2 = textBox.Text:gsub("^%s+", ""):gsub("%s+$", "")

	if text2 ~= "" and text2 ~= v29 then
		local count = 0

		for _ in text2:gmatch("%S+") do
			count += 1
		end

		if count <= 3 then
			v29 = text2
			textBox3.Text = text2
			text = text2
			runSearch(0)
			return
		else
			textBox3.Text = ""
		end
	end

	if not v27 then
		runSearch(0)
	end
end

closeBrowser = function()
	frame8.Visible = false
	frame.Visible = true
	frame6.Visible = false
end

textButton.Activated:Connect(openBrowser)
v2.Activated:Connect(closeBrowser)
button4.Activated:Connect(function()
	text = textBox3.Text
	runSearch(0)
end)
textBox3.FocusLost:Connect(function(p)
	if p then
		text = textBox3.Text
		runSearch(0)
	end
end)
v11.Activated:Connect(function()
	if v26 > 0 then
		runSearch(v26 - 1)
	end
end)
button5.Activated:Connect(function()
	runSearch(v26 + 1)
end)
local v30 = (function()
	local requestCreationsFeed = AvatarItemCreationRemotes:WaitForChild("RequestCreationsFeed")
	local creationsFeedResult = AvatarItemCreationRemotes:WaitForChild("CreationsFeedResult")
	local v30 = "community"
	local v31 = {}
	local count = 0
	local frame9 = Instance.new("Frame")
	frame9.Name = "CommunityCreations"
	frame9.Size = UDim2.fromOffset(560, 480)
	frame9.AnchorPoint = Vector2.new(0.5, 0.5)
	frame9.Position = UDim2.fromScale(0.5, 0.5)
	frame9.BackgroundColor3 = Background
	frame9.BackgroundTransparency = 0.05
	frame9.Active = true
	frame9.Visible = false
	frame9.Parent = screenGui
	round(frame9, 12) -- inferred equivalent call
	local label6 = makeLabel(frame9, "Community Creations", UDim2.new(1, -60, 0, 24), 20) -- inferred equivalent call
	label6.Position = UDim2.fromOffset(12, 10)
	label6.FontFace = rbxassetfontsfamiliesMontserratjson3
	label6.TextXAlignment = Enum.TextXAlignment.Left
	local imageButton = Instance.new("ImageButton")
	imageButton.Size = UDim2.fromOffset(24, 24)
	imageButton.BackgroundTransparency = 1
	imageButton.Image = "rbxassetid://70986256171026"
	imageButton.Parent = frame9
	imageButton.Position = UDim2.new(1, -36, 0, 10)
	local frame10 = Instance.new("Frame")
	frame10.Size = UDim2.new(1, -24, 0, 30)
	frame10.Position = UDim2.fromOffset(12, 42)
	frame10.BackgroundTransparency = 1
	frame10.Parent = frame9
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.Padding = UDim.new(0, 8)
	uiListLayout.Parent = frame10
	local button6 = makeButton(frame10, "Recent", UDim2.new(0.5, -4, 1, 0), Accent) -- inferred equivalent call
	button6.LayoutOrder = 1
	local button7 = makeButton(frame10, "My Creations", UDim2.new(0.5, -4, 1, 0), Elevated) -- inferred equivalent call
	button7.LayoutOrder = 2
	local scrollingFrame2 = Instance.new("ScrollingFrame")
	scrollingFrame2.Size = UDim2.new(1, -24, 1, -140)
	scrollingFrame2.Position = UDim2.fromOffset(12, 80)
	scrollingFrame2.BackgroundTransparency = 1
	scrollingFrame2.BorderSizePixel = 0
	scrollingFrame2.ScrollBarThickness = 6
	scrollingFrame2.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollingFrame2.CanvasSize = UDim2.new()
	scrollingFrame2.Parent = frame9
	local uiGridLayout = Instance.new("UIGridLayout")
	uiGridLayout.CellSize = UDim2.fromOffset(122, 158)
	uiGridLayout.CellPadding = UDim2.fromOffset(8, 8)
	uiGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiGridLayout.Parent = scrollingFrame2
	local label7 = makeLabel(frame9, "", UDim2.new(1, -24, 0, 18), 14, MutedText) -- inferred equivalent call
	label7.Position = UDim2.new(0, 12, 1, -58)
	label7.TextXAlignment = Enum.TextXAlignment.Left
	local button8 = makeButton(frame9, "Load More", UDim2.fromOffset(120, 28), Elevated) -- inferred equivalent call
	button8.AnchorPoint = Vector2.new(0.5, 0)
	button8.Position = UDim2.new(0.5, 0, 1, -34)
	button8.Visible = false
	local frame11 = Instance.new("Frame")
	frame11.Size = UDim2.new(1, -24, 1, -54)
	frame11.Position = UDim2.fromOffset(12, 42)
	frame11.BackgroundTransparency = 1
	frame11.Visible = false
	frame11.Parent = frame9
	local button9 = makeButton(frame11, "< Back", UDim2.fromOffset(90, 28), Elevated) -- inferred equivalent call
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Size = UDim2.fromOffset(180, 180)
	imageLabel.Position = UDim2.fromOffset(0, 40)
	imageLabel.BackgroundColor3 = Panel
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.Parent = frame11
	round(imageLabel, 10) -- inferred equivalent call
	local label8 = makeLabel(frame11, "", UDim2.new(1, -196, 0, 48), 18) -- inferred equivalent call
	label8.Position = UDim2.fromOffset(196, 44)
	label8.FontFace = rbxassetfontsfamiliesMontserratjson3
	label8.TextXAlignment = Enum.TextXAlignment.Left
	label8.TextYAlignment = Enum.TextYAlignment.Top
	label8.TextWrapped = true
	local imageLabel2 = Instance.new("ImageLabel")
	imageLabel2.Size = UDim2.fromOffset(36, 36)
	imageLabel2.Position = UDim2.fromOffset(196, 92)
	imageLabel2.BackgroundColor3 = Panel
	imageLabel2.Parent = frame11
	round(imageLabel2, 18) -- inferred equivalent call
	local label9 = makeLabel(frame11, "", UDim2.new(1, -240, 0, 36), 15) -- inferred equivalent call
	label9.Position = UDim2.fromOffset(240, 92)
	label9.TextXAlignment = Enum.TextXAlignment.Left
	local label10 = makeLabel(frame11, "", UDim2.new(1, -196, 0, 16), 14, MutedText) -- inferred equivalent call
	label10.Position = UDim2.fromOffset(196, 70)
	label10.TextXAlignment = Enum.TextXAlignment.Left
	local label11 = makeLabel(frame11, "Prompt", UDim2.new(1, -196, 0, 16), 14, MutedText) -- inferred equivalent call
	label11.Position = UDim2.fromOffset(196, 144)
	label11.TextXAlignment = Enum.TextXAlignment.Left
	local label12 = makeLabel(frame11, "", UDim2.new(1, -196, 0, 64), 15) -- inferred equivalent call
	label12.Position = UDim2.fromOffset(196, 162)
	label12.TextXAlignment = Enum.TextXAlignment.Left
	label12.TextYAlignment = Enum.TextYAlignment.Top
	label12.TextWrapped = true
	local label13 = makeLabel(frame11, "Reference Image", UDim2.new(1, -196, 0, 16), 14, MutedText) -- inferred equivalent call
	label13.Position = UDim2.fromOffset(196, 250)
	label13.TextXAlignment = Enum.TextXAlignment.Left
	local imageLabel3 = Instance.new("ImageLabel")
	imageLabel3.Size = UDim2.fromOffset(84, 84)
	imageLabel3.Position = UDim2.fromOffset(196, 270)
	imageLabel3.BackgroundColor3 = Panel
	imageLabel3.ScaleType = Enum.ScaleType.Fit
	imageLabel3.Parent = frame11
	round(imageLabel3, 8) -- inferred equivalent call
	local v32 = nil
	local v37 = nil

	local function getCatalogModule() -- 2 equivalent calls inferred from this helper
		if v37 then
			return v37
		end

		local catalogModule = ReplicatedStorage:FindFirstChild("CatalogModule")

		if catalogModule and catalogModule:IsA("ModuleScript") then
			local success, result = pcall(require, catalogModule)

			if success then
				v37 = result
			end
		end

		return v37
	end

	local button10 = makeButton(frame11, "Try On", UDim2.fromOffset(180, 32), Accent) -- inferred equivalent call
	button10.Position = UDim2.fromOffset(0, 228)
	local v38 = {}

	local function refreshTryOnButton() -- 3 equivalent calls inferred from this helper
		local v39 = v32
		local assetId

		if v39 then
			assetId = tonumber(v39.AssetId)
		end

		local v40

		if assetId == nil then
			v40 = false
		else
			v40 = v38[assetId] == true
		end

		button10.Text = v40 and "Take Off" or "Try On"
		local parent = button10
		local backgroundColor

		if v40 then
			backgroundColor = Elevated
		else
			backgroundColor = Accent
		end

		parent.BackgroundColor3 = backgroundColor
	end

	button10.Activated:Connect(function()
		local v39 = v32
		local assetId

		if v39 then
			assetId = tonumber(v39.AssetId)
		else
			assetId = nil
		end

		if not assetId then
			return
		end

		if v38[assetId] then
			local catalogModule = getCatalogModule() -- inferred equivalent call

			if catalogModule then
				task.spawn(function()
					pcall(function()
						catalogModule:TakeOffItem(assetId)
					end)
				end)
			else
				print("[AvatarItemCreation] CatalogModule not found in ReplicatedStorage — cannot take off item")
			end

			v38[assetId] = nil
			refreshTryOnButton() -- inferred equivalent call
		else
			local catalogModule = getCatalogModule() -- inferred equivalent call

			if not catalogModule then
				print("[AvatarItemCreation] CatalogModule not found in ReplicatedStorage — cannot try on item")
				return
			end

			local v40 = nil

			if v39 and typeof(v39.AssetType) == "string" then
				pcall(function()
					v40 = Enum.AssetType[v39.AssetType]
				end)
			end

			if pcall(function()
				catalogModule:TryItem(assetId, Enum.AvatarItemType.Asset, v40)
			end) then
				v38[assetId] = true
				refreshTryOnButton() -- inferred equivalent call
			end
		end
	end)

	local function closeCreationDetails() -- 1 equivalent call inferred from this helper
		frame11.Visible = false
		scrollingFrame2.Visible = true
		frame10.Visible = true
		label7.Visible = true
		button8.Visible = v31[v30] ~= nil
	end

	button9.Activated:Connect(closeCreationDetails)

	local function showCreationDetails(data)
		local assetId = tonumber(data.AssetId)

		if not assetId then
			return
		end

		imageLabel.Image = `rbxthumb://type=Asset&id={assetId}&w=420&h=420`
		label8.Text = (typeof(data.Name) ~= "string" or not (#data.Name > 0)) and "Unnamed" or data.Name
		local v39 = typeof(data.Creator) ~= "table" and {} or data.Creator
		local userId = tonumber(v39.UserId)
		imageLabel2.Image = not userId and "" or `rbxthumb://type=AvatarHeadShot&id={userId}&w=100&h=100`
		label9.Text = "by " .. (typeof(v39.Username) ~= "string" and "?" or v39.Username)
		local displayName = (typeof(data.AssetType) ~= "string" or not (#data.AssetType > 0)) and "?" or data.AssetType

		for _, accessoryType2 in Config.AccessoryTypes do
			if accessoryType2.AvatarAssetType.Name ~= data.AssetType then
				continue
			end

			displayName = accessoryType2.DisplayName
			break
		end

		label10.Text = displayName .. " Accessory"
		label12.Text = "..."
		label12.TextColor3 = MutedText
		task.spawn(function()
			local success, result, v41 = pcall(function()
				return AvatarItemCreationRemotes:WaitForChild("GetCreationPrompt"):InvokeServer(assetId)
			end)

			if v32 ~= data or not frame11.Visible then
				return
			end

			if success and result and typeof(v41) == "string" and #v41 > 0 then
				label12.Text = `"{v41}"`
				label12.TextColor3 = Text
			else
				label12.Text = "No prompt available."
				label12.TextColor3 = MutedText
			end

			task.defer(function()
				local v42 = math.max(18, label12.TextBounds.Y) + 162
				label13.Position = UDim2.fromOffset(196, v42 + 4)
				imageLabel3.Position = UDim2.fromOffset(196, v42 + 24)
			end)
		end)
		local referenceImage = tonumber(data.ReferenceImage)
		local visible2 = referenceImage ~= nil
		label13.Visible = visible2
		imageLabel3.Visible = visible2

		if referenceImage then
			imageLabel3.Image = `rbxthumb://type=Asset&id={referenceImage}&w=150&h=150`
		end

		task.defer(function()
			local v42 = math.max(18, label12.TextBounds.Y) + 162
			label13.Position = UDim2.fromOffset(196, v42 + 4)
			imageLabel3.Position = UDim2.fromOffset(196, v42 + 24)
		end)
		v32 = data
		refreshTryOnButton() -- inferred equivalent call
		scrollingFrame2.Visible = false
		frame10.Visible = false
		label7.Visible = false
		button8.Visible = false
		frame11.Visible = true
	end

	local function clearCreationCards()
		for _, button11 in scrollingFrame2:GetChildren() do
			if button11:IsA("ImageButton") then
				button11:Destroy()
			end
		end
	end

	local count2 = 0

	local function addCreationCard(data)
		local assetId = tonumber(data.AssetId)

		if not assetId then
			return
		end

		count2 += 1
		local imageButton2 = Instance.new("ImageButton")
		imageButton2.Name = `Creation_{assetId}`
		imageButton2.BackgroundColor3 = Panel
		imageButton2.AutoButtonColor = true
		imageButton2.LayoutOrder = count2
		imageButton2.Parent = scrollingFrame2
		round(imageButton2, 8) -- inferred equivalent call
		local imageLabel4 = Instance.new("ImageLabel")
		imageLabel4.Size = UDim2.new(1, -8, 0, 114)
		imageLabel4.Position = UDim2.fromOffset(4, 4)
		imageLabel4.BackgroundColor3 = Elevated
		imageLabel4.Image = `rbxthumb://type=Asset&id={assetId}&w=150&h=150`
		imageLabel4.ScaleType = Enum.ScaleType.Fit
		imageLabel4.Parent = imageButton2
		round(imageLabel4, 6) -- inferred equivalent call
		local label14 = makeLabel( -- inferred equivalent call
			imageButton2,
			(typeof(data.Name) ~= "string" or not (#data.Name > 0)) and "Unnamed" or data.Name,
			UDim2.new(1, -8, 0, 16),
			14
		)
		label14.Position = UDim2.fromOffset(4, 120)
		label14.TextXAlignment = Enum.TextXAlignment.Left
		label14.TextTruncate = Enum.TextTruncate.AtEnd
		local label15 = makeLabel( -- inferred equivalent call
			imageButton2,
			"by " .. ((typeof(data.Creator) ~= "table" or typeof(data.Creator.Username) ~= "string") and "?" or data.Creator.Username),
			UDim2.new(1, -8, 0, 14),
			13,
			MutedText
		)
		label15.Position = UDim2.fromOffset(4, 138)
		label15.TextXAlignment = Enum.TextXAlignment.Left
		label15.TextTruncate = Enum.TextTruncate.AtEnd
		imageButton2.Activated:Connect(function()
			showCreationDetails(data)
		end)
	end

	local function requestFeedPage(p: string, p2: string?) -- 2 equivalent calls inferred from this helper
		count += 1
		local v39 = count
		label7.Text = "Loading..."
		button8.Visible = false
		requestCreationsFeed:FireServer(p, p2)
		task.delay(6, function()
			if count == v39 and label7.Text == "Loading..." then
				label7.Text = "That took too long — try again."
				button8.Visible = v31[v30] ~= nil
			end
		end)
	end

	local function refreshCreationsTabStyles() -- 1 equivalent call inferred from this helper
		local parent = button6
		local backgroundColor

		if v30 == "community" then
			backgroundColor = Accent
		else
			backgroundColor = Elevated
		end

		parent.BackgroundColor3 = backgroundColor
		local parent4 = button7
		local backgroundColor2

		if v30 == "mine" then
			backgroundColor2 = Accent
		else
			backgroundColor2 = Elevated
		end

		parent4.BackgroundColor3 = backgroundColor2
	end

	local function switchCreationsTab(p: string) -- 3 equivalent calls inferred from this helper
		v30 = p
		refreshCreationsTabStyles() -- inferred equivalent call
		clearCreationCards()
		count2 = 0
		v31[p] = nil
		requestFeedPage(p, nil) -- inferred equivalent call
	end

	creationsFeedResult.OnClientEvent:Connect(function(flag9: boolean, p: string, p2)
		if p ~= v30 then
			return
		end

		if flag9 then
			local v39 = (typeof(p2) ~= "table" or typeof(p2.Items) ~= "table") and {} or p2.Items

			for _, v40 in v39 do
				if typeof(v40) == "table" then
					addCreationCard(v40)
				end
			end

			local v40 = v31
			local v41

			if typeof(p2) == "table" and typeof(p2.NextCursor) == "string" then
				v41 = p2.NextCursor
			end

			v40[p] = v41
			button8.Visible = v31[p] ~= nil and #v39 > 0

			if count2 == 0 then
				label7.Text = p == "mine" and "You haven't published anything yet — go create something!"
					or "Nothing here yet — be the first to publish!"
			else
				label7.Text = ""
			end
		else
			label7.Text = tostring(p2)
			button8.Visible = v31[p] ~= nil
		end
	end)
	button6.Activated:Connect(function()
		if v30 ~= "community" then
			switchCreationsTab("community") -- inferred equivalent call
		end
	end)
	button7.Activated:Connect(function()
		if v30 ~= "mine" then
			switchCreationsTab("mine") -- inferred equivalent call
		end
	end)
	button8.Activated:Connect(function()
		local v39 = v31[v30]

		if v39 then
			requestFeedPage(v30, v39) -- inferred equivalent call
		end
	end)

	local function openCreations()
		frame9.Visible = true
		frame.Visible = false
		frame6.Visible = false
		frame8.Visible = false
		closeCreationDetails() -- inferred equivalent call
		switchCreationsTab(v30) -- inferred equivalent call
	end

	local function closeCreations()
		frame9.Visible = false
		frame.Visible = true
		frame6.Visible = false
	end

	imageButton.Activated:Connect(closeCreations)
	local button11 = makeButton(frame5, "Creations", UDim2.new(1, -12, 0, 36), Elevated) -- inferred equivalent call
	button11.Position = UDim2.new(0, 6, 1, 8)
	button11.Activated:Connect(openCreations)
	return frame9
end)()
local v31 = {}

for _, parent in { frame, frame6, frame8, v30, frame5 } do
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = parent
	table.insert(v31, uiScale)
end

local function updateUIScale() -- 1 equivalent call inferred from this helper
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	local viewportSize = currentCamera.ViewportSize
	local scale = math.clamp(math.min(viewportSize.X / 1280, viewportSize.Y / 700), 0.55, 1.4)

	for _, v32 in v31 do
		v32.Scale = scale
	end
end

local function bindViewport() -- 1 equivalent call inferred from this helper
	local currentCamera = workspace.CurrentCamera

	if currentCamera then
		currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateUIScale)
	end
end

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	bindViewport() -- inferred equivalent call
	updateUIScale() -- inferred equivalent call
end)
bindViewport()
updateUIScale()
local v32 = nil
local now2 = 0
local renderSteppedConnection = nil
local v36 = nil

local function startGenerationIndicator()
	now2 = os.clock()
	frame4.Size = UDim2.new(0, 0, 1, 0)
	textLabel.Text = "0%"
	frame3.Visible = true
	local part = Instance.new("Part")
	part.Name = "GenerationMarker"
	part.Shape = Enum.PartType.Ball
	part.Material = Enum.Material.Neon
	part.Color = Accent
	part.Size = vector.create(1, 1, 1)
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = workspace
	v36 = part
	local highlight = Instance.new("Highlight")
	highlight.FillColor = Accent
	highlight.OutlineColor = Accent
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = part
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local v37 = os.clock() - now2
		local v38 = (1 - math.pow(0.5, v37 / (math.max(Config.EstimatedGenerationSeconds, 1) / 3))) * 0.95
		frame4.Size = UDim2.new(v38, 0, 1, 0)
		textLabel.Text = string.format("%d%%", (math.floor(v38 * 100 + 0.5)))
		textButton2.Text = "Generating" .. string.rep(".", math.floor(v37 * 2) % 4)
		local v39 = v32

		if part.Parent and v39 then
			local rigAttachment = getRigAttachment(v39.CharacterAttachment)

			if rigAttachment then
				part.CFrame = rigAttachment.WorldCFrame
			end

			local v40 = math.sin(v37 * 5) * 0.5 + 0.5
			part.Transparency = v40 * 0.4 + 0.35
			part.Size = vector.create(1, 1, 1) * (v40 * 0.5 + 0.6)
			highlight.FillTransparency = v40 * 0.4 + 0.5
			highlight.OutlineTransparency = v40 * 0.5 + 0.2
		end
	end)
end

local function stopGenerationIndicator(flag9: boolean) -- 1 equivalent call inferred from this helper
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	if v36 then
		v36:Destroy()
		v36 = nil
	end

	v32 = nil

	if not flag9 then
		frame3.Visible = false
		return
	end

	frame4.Size = UDim2.new(1, 0, 1, 0)
	textLabel.Text = "100%"
	task.delay(1.2, function()
		if not flag then
			frame3.Visible = false
		end
	end)
end

textButton2.Activated:Connect(function()
	if flag or flag3 then
		return
	end

	local text2 = textBox.Text
	local v37 = textBox2.Text:gsub("%s", "")
	local v38

	if #v37 > 0 then
		v38 = parseImageId(v37) -- inferred equivalent call
	end

	if #v37 > 0 and not v38 then
		local v39 = Warning
		label2.Text = "That image ID doesn't look valid — paste the numeric asset ID."
		label2.TextColor3 = v39 or MutedText
		label2.Visible = true

		if parent3 then
			parent3.Text = "That image ID doesn't look valid — paste the numeric asset ID."
			parent3.TextColor3 = v39 or MutedText
			parent3.Visible = true
		end
	elseif #text2 == 0 and not v38 then
		local v39 = Warning
		label2.Text = "Type a description or provide an image ID first."
		label2.TextColor3 = v39 or MutedText
		label2.Visible = true

		if parent3 then
			parent3.Text = "Type a description or provide an image ID first."
			parent3.TextColor3 = v39 or MutedText
			parent3.Visible = true
		end
	elseif #text2 > Config.MaxPromptLength then
		setStatus(`Prompt exceeds max length ({#text2}/{Config.MaxPromptLength})`, Warning) -- inferred equivalent call
	else
		flag = true
		textButton4.Visible = false
		v32 = Config.GetTypeById(accessoryType.Id)
		startGenerationIndicator()
		local v39

		if #text2 > 0 and v38 then
			v39 = `"{text2}" + image {v38}`
		elseif v38 then
			v39 = `image {v38}`
		else
			v39 = `"{text2}"`
		end

		setStatus(`Generating {accessoryType.DisplayName} from {v39}\nThis usually takes under a minute...`, nil) -- inferred equivalent call
		RequestGeneration:FireServer(text2, accessoryType.Id, v38)
	end
end)
local count = 0
GenerationResult.OnClientEvent:Connect(function(flag9: boolean, part)
	if flag4 then
		flag4 = false

		if flag9 then
			DiscardPreview:FireServer()
		end
	else
		local v37 = v32
		flag = false
		textButton2.Text = "Generate"
		stopGenerationIndicator(flag9)

		if flag9 then
			count += 1
			local v38 = count
			local v39 = nil

			if typeof(part) == "Instance" and part:IsA("MeshPart") then
				v39 = part
			else
				label2.Text = "Generated! Waiting for the mesh to stream in..."
				label2.TextColor3 = MutedText
				label2.Visible = true

				if parent3 then
					parent3.Text = "Generated! Waiting for the mesh to stream in..."
					parent3.TextColor3 = MutedText
					parent3.Visible = true
				end

				local avatarItemCreationPreviews = workspace:WaitForChild("AvatarItemCreationPreviews", 10)

				if avatarItemCreationPreviews then
					local part2 = avatarItemCreationPreviews:WaitForChild(`{LocalPlayer.Name}_Preview`, 20)

					if part2 and part2:IsA("MeshPart") then
						v39 = part2
					end
				end
			end

			if count ~= v38 then
				return
			end

			if v39 then
				clearPreviewLocal()
				v4 = v39
				v5 = Config.GetTypeById(accessoryType.Id)

				if v37 and v5 and v37.Id ~= v5.Id then
					SetAccessoryType:FireServer(accessoryType.Id)
				end

				size = v39.Size
				resetFit() -- inferred equivalent call
				textButton4.Visible = true

				if frame8.Visible then
					frame6.Visible = false
				else
					frame.Visible = false
					frame6.Visible = true
				end

				table.insert(connections, v39.AncestryChanged:Connect(function(_, parent)
					if parent == nil and v4 == v39 then
						clearPreviewLocal()
					end
				end))
				local v40 = AccentSecondary
				label2.Text = "Generated! Drag the handles to fit it, then publish."
				label2.TextColor3 = v40 or MutedText
				label2.Visible = true

				if parent3 then
					parent3.Text = "Generated! Drag the handles to fit it, then publish."
					parent3.TextColor3 = v40 or MutedText
					parent3.Visible = true
				end
			else
				local v40 = Error
				label2.Text = "The generated mesh couldn't be found on your client. Please try generating again."
				label2.TextColor3 = v40 or MutedText
				label2.Visible = true

				if parent3 then
					parent3.Text = "The generated mesh couldn't be found on your client. Please try generating again."
					parent3.TextColor3 = v40 or MutedText
					parent3.Visible = true
				end
			end
		else
			setStatus(tostring(part), Error) -- inferred equivalent call
			textButton4.Visible = v4 ~= nil
		end
	end
end)
button3.Activated:Connect(function()
	if not v4 or flag3 then
		return
	end

	flag3 = true
	button3.Text = "Publishing..."
	label2.Text = "Opening the creation prompt..."
	label2.TextColor3 = MutedText
	label2.Visible = true

	if parent3 then
		parent3.Text = "Opening the creation prompt..."
		parent3.TextColor3 = MutedText
		parent3.Visible = true
	end

	RequestPublish:FireServer(table.clone(v6))
end)
PublishResult.OnClientEvent:Connect(function(flag9: boolean, text2: string)
	flag3 = false
	button3.Text = "Publish to Roblox"

	if flag9 then
		clearPreviewLocal()
		setStatus(text2, AccentSecondary) -- inferred equivalent call
	else
		setStatus(text2, Warning) -- inferred equivalent call
	end
end)
v.Activated:Connect(function()
	if flag3 then
		return
	end

	DiscardPreview:FireServer()
	clearPreviewLocal()
	resetFit() -- inferred equivalent call
	label2.Text = "Discarded. Generate something new!"
	label2.TextColor3 = MutedText
	label2.Visible = true

	if parent3 then
		parent3.Text = "Discarded. Generate something new!"
		parent3.TextColor3 = MutedText
		parent3.Visible = true
	end
end)
local formatted = `{LocalPlayer.Name}_Rig`

local function faceCameraToRigFront(model, currentCamera)
	local humanoidRootPart = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart

	if not (humanoidRootPart and humanoidRootPart:IsA("BasePart")) then
		return
	end

	local cframe3 = humanoidRootPart.CFrame
	local v37 = math.clamp((currentCamera.CFrame.Position - cframe3.Position).Magnitude, 6, 16)
	local v38 = cframe3.Position + cframe3.LookVector * v37 + Vector3.new(0, v37 * 0.2, 0)
	currentCamera.CFrame = CFrame.lookAt(v38, cframe3.Position)
end

local function playRigMood(instance, parent)
	local v37 = parent:FindFirstChildOfClass("Animator")

	if not v37 then
		v37 = Instance.new("Animator")
		v37.Parent = parent
	end

	for _, v38 in v37:GetPlayingAnimationTracks() do
		if v38.Name == "RigMood" then
			return
		end
	end

	local animate = instance:FindFirstChild("Animate") or instance:WaitForChild("Animate", 5)
	local mood = animate and animate:FindFirstChild("mood")
	local animation = mood and mood:FindFirstChildOfClass("Animation")

	if not animation or animation.AnimationId == "" or not instance.Parent then
		return
	end

	pcall(function()
		local track = v37:LoadAnimation(animation)
		track.Name = "RigMood"
		track.Priority = Enum.AnimationPriority.Core
		track.Looped = true
		track:Play()
	end)
end

local function focusCameraOnRig(model, flag9: boolean?)
	if not flag2 then
		return
	end

	if model and model:IsA("Model") then
		task.spawn(function()
			local humanoid = model:FindFirstChildOfClass("Humanoid") or model:WaitForChild("Humanoid", 10)
			local currentCamera = workspace.CurrentCamera

			if humanoid and humanoid:IsA("Humanoid") and currentCamera and model.Parent then
				currentCamera.CameraSubject = humanoid
				currentCamera.CameraType = Enum.CameraType.Custom
				task.spawn(playRigMood, model, humanoid)

				if flag9 then
					model:WaitForChild("HumanoidRootPart", 10)
					RunService.RenderStepped:Wait()

					if flag2 and model.Parent and workspace.CurrentCamera == currentCamera then
						faceCameraToRigFront(model, currentCamera)
					end
				end
			end
		end)
	end
end

task.spawn(function()
	local avatarItemCreationRigs = workspace:WaitForChild("AvatarItemCreationRigs")
	avatarItemCreationRigs.ChildAdded:Connect(function(model)
		if model.Name == formatted then
			if not flag2 then
				return
			end

			if model then
				if not model:IsA("Model") then
					return
				end

				local flag9 = true
				task.spawn(function()
					local humanoid = model:FindFirstChildOfClass("Humanoid") or model:WaitForChild("Humanoid", 10)
					local currentCamera = workspace.CurrentCamera

					if humanoid and humanoid:IsA("Humanoid") and currentCamera and model.Parent then
						currentCamera.CameraSubject = humanoid
						currentCamera.CameraType = Enum.CameraType.Custom
						task.spawn(playRigMood, model, humanoid)

						if flag9 then
							model:WaitForChild("HumanoidRootPart", 10)
							RunService.RenderStepped:Wait()

							if flag2 and model.Parent and workspace.CurrentCamera == currentCamera then
								faceCameraToRigFront(model, currentCamera)
							end
						end
					end
				end)
			end
		end
	end)
	local model, v37 = avatarItemCreationRigs:FindFirstChild(formatted)

	if not flag2 then
		return
	end

	if model then
		if not model:IsA("Model") then
			return
		end

		task.spawn(function()
			local humanoid = model:FindFirstChildOfClass("Humanoid") or model:WaitForChild("Humanoid", 10)
			local currentCamera = workspace.CurrentCamera

			if humanoid and humanoid:IsA("Humanoid") and currentCamera and model.Parent then
				currentCamera.CameraSubject = humanoid
				currentCamera.CameraType = Enum.CameraType.Custom
				task.spawn(playRigMood, model, humanoid)

				if v37 then
					model:WaitForChild("HumanoidRootPart", 10)
					RunService.RenderStepped:Wait()

					if flag2 and model.Parent and workspace.CurrentCamera == currentCamera then
						faceCameraToRigFront(model, currentCamera)
					end
				end
			end
		end)
	end
end)
LocalPlayer.CharacterAdded:Connect(function()
	task.spawn(function()
		task.wait(0.5)
		local avatarItemCreationRigs = workspace:FindFirstChild("AvatarItemCreationRigs")

		if avatarItemCreationRigs then
			local model, v37 = avatarItemCreationRigs:FindFirstChild(formatted)

			if not flag2 then
				return
			end

			if model then
				if not model:IsA("Model") then
					return
				end

				task.spawn(function()
					local humanoid = model:FindFirstChildOfClass("Humanoid") or model:WaitForChild("Humanoid", 10)
					local currentCamera = workspace.CurrentCamera

					if humanoid and humanoid:IsA("Humanoid") and currentCamera and model.Parent then
						currentCamera.CameraSubject = humanoid
						currentCamera.CameraType = Enum.CameraType.Custom
						task.spawn(playRigMood, model, humanoid)

						if v37 then
							model:WaitForChild("HumanoidRootPart", 10)
							RunService.RenderStepped:Wait()

							if flag2 and model.Parent and workspace.CurrentCamera == currentCamera then
								faceCameraToRigFront(model, currentCamera)
							end
						end
					end
				end)
			end
		end
	end)
end)
local formatted2 = `{LocalPlayer.Name}_Preview`

local function hideLocally(instance)
	if instance:IsA("BasePart") then
		instance.LocalTransparencyModifier = 1
	elseif instance:IsA("Decal") or instance:IsA("Texture") then
		instance.Transparency = 1
	end
end

local folders = {}

local function applyOwnVisibility(instance)
	local v37 = not flag2

	if instance:IsA("BasePart") then
		instance.LocalTransparencyModifier = v37 and 1 or 0
	elseif instance:IsA("Decal") or instance:IsA("Texture") then
		instance.Transparency = v37 and 1 or 0
	end
end

local function refreshOwnVisibility()
	for i = #folders, 1, -1 do
		local folder = folders[i]

		if folder.Parent then
			local v37 = not flag2

			if folder:IsA("BasePart") then
				folder.LocalTransparencyModifier = v37 and 1 or 0
			elseif folder:IsA("Decal") or folder:IsA("Texture") then
				folder.Transparency = v37 and 1 or 0
			end

			for _, descendant in folder:GetDescendants() do
				local v38 = not flag2

				if descendant:IsA("BasePart") then
					descendant.LocalTransparencyModifier = v38 and 1 or 0
				elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
					descendant.Transparency = v38 and 1 or 0
				end
			end
		else
			table.remove(folders, i)
		end
	end
end

local function watchContainer(instance)
	local function handleChild(folder)
		if folder.Name == formatted or folder.Name == formatted2 then
			table.insert(folders, folder)
			local v37 = not flag2

			if folder:IsA("BasePart") then
				folder.LocalTransparencyModifier = v37 and 1 or 0
			elseif folder:IsA("Decal") or folder:IsA("Texture") then
				folder.Transparency = v37 and 1 or 0
			end

			for _, descendant in folder:GetDescendants() do
				local v38 = not flag2

				if descendant:IsA("BasePart") then
					descendant.LocalTransparencyModifier = v38 and 1 or 0
				elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
					descendant.Transparency = v38 and 1 or 0
				end
			end

			folder.DescendantAdded:Connect(applyOwnVisibility)
		else
			if folder:IsA("BasePart") then
				folder.LocalTransparencyModifier = 1
			elseif folder:IsA("Decal") or folder:IsA("Texture") then
				folder.Transparency = 1
			end

			for _, descendant in folder:GetDescendants() do
				if descendant:IsA("BasePart") then
					descendant.LocalTransparencyModifier = 1
				elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
					descendant.Transparency = 1
				end
			end

			folder.DescendantAdded:Connect(hideLocally)
		end
	end

	instance.ChildAdded:Connect(handleChild)

	for _, child in instance:GetChildren() do
		handleChild(child)
	end
end

task.spawn(function()
	watchContainer(workspace:WaitForChild("AvatarItemCreationRigs"))
	watchContainer(workspace:WaitForChild("AvatarItemCreationPreviews"))
end)
local ToggleOpen = script.Parent:WaitForChild("ToggleOpen")
local OnToggled = script.Parent:WaitForChild("OnToggled")

local function focusCameraOnCharacter() -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local currentCamera = workspace.CurrentCamera

	if humanoid and currentCamera then
		currentCamera.CameraSubject = humanoid
	end
end

local clone2 = nil

local function spawnLocalPodium()
	if clone2 and clone2.Parent then
		return
	end

	local fittingPodium = script.Parent:WaitForChild("Assets"):FindFirstChild("FittingPodium")

	if fittingPodium then
		clone2 = fittingPodium:Clone()
		clone2.Parent = workspace
	end
end

local function removeLocalPodium() -- 1 equivalent call inferred from this helper
	if clone2 then
		clone2:Destroy()
		clone2 = nil
	end
end

local function openStudio(text2: string?)
	if typeof(text2) == "string" then
		if #text2:gsub("%s", "") > 0 then
			textBox.Text = text2
		else
			textBox.Text = ""
		end
	end

	if flag2 then
		return
	end

	flag2 = true
	SetInStudio:FireServer(true)
	GuiService.TouchControlsEnabled = false
	local clientToggleUIVisible = ReplicatedStorage.Events:FindFirstChild("ClientToggleUIVisible")

	if clientToggleUIVisible and clientToggleUIVisible:IsA("BindableEvent") then
		clientToggleUIVisible:Fire(false)
	end

	frame8.Visible = false
	v30.Visible = false
	frame5.Visible = true
	local fittingPodium = not (clone2 and clone2.Parent)
		and script.Parent:WaitForChild("Assets"):FindFirstChild("FittingPodium")

	if fittingPodium then
		clone2 = fittingPodium:Clone()
		clone2.Parent = workspace
	end

	frame.Visible = true
	frame6.Visible = false
	refreshOwnVisibility()
	updateBoundsIndicator()
	local avatarItemCreationRigs = workspace:FindFirstChild("AvatarItemCreationRigs")

	if avatarItemCreationRigs then
		local model = avatarItemCreationRigs:FindFirstChild(formatted)

		if flag2 and model and model:IsA("Model") then
			local flag9 = true
			task.spawn(function()
				local humanoid = model:FindFirstChildOfClass("Humanoid") or model:WaitForChild("Humanoid", 10)
				local currentCamera = workspace.CurrentCamera

				if humanoid and humanoid:IsA("Humanoid") and currentCamera and model.Parent then
					currentCamera.CameraSubject = humanoid
					currentCamera.CameraType = Enum.CameraType.Custom
					task.spawn(playRigMood, model, humanoid)

					if flag9 then
						model:WaitForChild("HumanoidRootPart", 10)
						RunService.RenderStepped:Wait()

						if flag2 and model.Parent and workspace.CurrentCamera == currentCamera then
							faceCameraToRigFront(model, currentCamera)
						end
					end
				end
			end)
		end
	end

	OnToggled:Fire(true)
end

local function closeStudio()
	if not flag2 then
		return
	end

	flag2 = false
	SetInStudio:FireServer(false)
	GuiService.TouchControlsEnabled = true
	local clientToggleUIVisible = ReplicatedStorage.Events:FindFirstChild("ClientToggleUIVisible")

	if clientToggleUIVisible and clientToggleUIVisible:IsA("BindableEvent") then
		clientToggleUIVisible:Fire(true)
	end

	frame.Visible = false
	frame6.Visible = false
	frame8.Visible = false
	v30.Visible = false
	frame5.Visible = false

	if flag then
		flag4 = true
		flag = false
		textButton2.Text = "Generate"
		stopGenerationIndicator(false) -- inferred equivalent call
	end

	if v14 then
		v14.Enabled = false
	end

	removeLocalPodium() -- inferred equivalent call
	refreshOwnVisibility()
	focusCameraOnCharacter() -- inferred equivalent call
	OnToggled:Fire(false)
end

ToggleOpen.Event:Connect(function(flag9: boolean, text2: string?)
	if flag9 then
		openStudio(text2)
	else
		closeStudio()
	end
end)
v = Instance.new("ImageButton")
v.Size = UDim2.fromOffset(24, 24)
v.BackgroundTransparency = 1
v.Image = "rbxassetid://70986256171026"
v.Parent = label
v.Position = UDim2.new(1, -24, 0, 0)
v.Activated:Connect(function()
	ToggleOpen:Fire(false)
end)
v = Instance.new("ImageButton")
v.Size = UDim2.fromOffset(24, 24)
v.BackgroundTransparency = 1
v.Image = "rbxassetid://70986256171026"
v.Parent = parent2
v.Position = UDim2.new(1, -24, 0, 0)
v.Activated:Connect(function()
	if not flag3 then
		DiscardPreview:FireServer()
		clearPreviewLocal()
		resetFit() -- inferred equivalent call
		label2.Text = ""
		label2.TextColor3 = MutedText
		label2.Visible = false

		if parent3 then
			parent3.Text = ""
			parent3.TextColor3 = MutedText
			parent3.Visible = false
		end
	end

	ToggleOpen:Fire(false)
end)

if game.PlaceId == 90645325222168 then
	local button6 = makeButton(screenGui, "Create Accessories (test entry)", UDim2.fromOffset(230, 36), Accent)
	button6.AnchorPoint = Vector2.new(0.5, 0)
	button6.Position = UDim2.new(0.5, 0, 0, 12)
	button6.Activated:Connect(function()
		ToggleOpen:Fire(true)
	end)
	ToggleOpen.Event:Connect(function(flag9: boolean)
		button6.Visible = not flag9
	end)
end