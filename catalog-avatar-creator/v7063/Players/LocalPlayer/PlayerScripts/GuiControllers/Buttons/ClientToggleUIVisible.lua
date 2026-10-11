local StarterGui = game:GetService("StarterGui")
game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = game.Players.LocalPlayer
local buttons = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons")
local v = true
local core = true

function ToggleModel(folder, p)
	for _, descendant in pairs(folder:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			descendant.LocalTransparencyModifier = p and 0 or 1
		end
	end
end

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	StarterGui:SetCore("ChatActive", false)
end)
local tweenInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local tweenInfo2 = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local count = 0
local v2 = {
	Left = Vector2.new(-24, 0),
	Right = Vector2.new(24, 0),
	BottomLeft = Vector2.new(0, 24),
	BottomRight = Vector2.new(0, 24),
	BottomCentre = Vector2.new(0, 24),
	TopCentre = Vector2.new(0, -24),
	TopRight = Vector2.new(0, -24),
	TopBar = Vector2.new(0, -24),
	TopBarAlignedRight = Vector2.new(0, -24)
}
local positionsByGuiObject = {}
local v3 = {}

local function GetFadeProperties(instance)
	if instance.Name == "HoverTextLabel" or instance.Name == "HoverUIStroke" then
		return nil
	end

	if instance:IsA("UIStroke") then
		return { "Transparency" }
	end

	if not instance:IsA("GuiObject") then
		return nil
	end

	local v4 = { "BackgroundTransparency" }

	if instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
		table.insert(v4, "ImageTransparency")
	end

	if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
		table.insert(v4, "TextTransparency")
		table.insert(v4, "TextStrokeTransparency")
	end

	return v4
end

local function GetFadeState(p)
	local v4 = v3[p]

	if v4 then
		return v4
	end

	local numberValue = Instance.new("NumberValue")
	numberValue.Value = 0
	v4 = { Alpha = numberValue, Base = {} }
	v3[p] = v4
	numberValue.Changed:Connect(function(p2)
		for k, v5 in pairs(v4.Base) do
			for k2, v6 in pairs(v5) do
				k[k2] = v6 + (1 - v6) * p2
			end
		end
	end)
	return v4
end

local function SnapshotFade(folder, p)
	p.Base = {}

	for _, v4 in pairs({ folder, table.unpack(folder:GetDescendants()) }) do
		local fadeProperties = GetFadeProperties(v4)

		if not fadeProperties then
			continue
		end

		local v5 = {}

		for _, v6 in pairs(fadeProperties) do
			v5[v6] = v4[v6]
		end

		p.Base[v4] = v5
	end
end

local function PrepareFadeIn(p) -- 2 equivalent calls inferred from this helper
	local fadeState = GetFadeState(p)

	if fadeState.Alpha.Value == 0 then
		SnapshotFade(p, fadeState)
	end

	fadeState.Alpha.Value = 1
end

local function FadeButton(p, flag: boolean) -- 4 equivalent calls inferred from this helper
	local fadeState = GetFadeState(p)

	if flag then
		TweenService:Create(fadeState.Alpha, tweenInfo2, { Value = 0 }):Play()
		return
	end

	if fadeState.Alpha.Value == 0 then
		SnapshotFade(p, fadeState)
	end

	TweenService:Create(fadeState.Alpha, tweenInfo, { Value = 1 }):Play()
end

local function GetButtons(instance)
	local buttons2 = {}

	for _, button in pairs(instance:GetChildren()) do
		if button:IsA("GuiButton") then
			table.insert(buttons2, button)
		end
	end

	return buttons2
end

local function SlideHolder(instance, flag: boolean)
	local basePosition = instance:GetAttribute("BasePosition") or positionsByGuiObject[instance]
	local v4 = v2[instance.Name]

	if basePosition and v4 then
		TweenService:Create(instance, flag and tweenInfo2 or tweenInfo, {
			Position = flag and basePosition or basePosition + UDim2.fromOffset(v4.X, v4.Y)
		}):Play()
	end
end

local function ToggleTopbar(guiObject, flag: boolean, clone, p: number)
	local v4 = false

	for _, v5 in pairs((GetButtons(guiObject))) do
		local v6 = flag or table.find(clone or {}, v5.Name) ~= nil
		v4 = v4 or v6

		if v6 then
			if not v5.Visible then
				PrepareFadeIn(v5) -- inferred equivalent call
				v5.Visible = true
			end

			FadeButton(v5, true) -- inferred equivalent call
		elseif v5.Visible then
			FadeButton(v5, false) -- inferred equivalent call
			local v7 = v5
			task.delay(tweenInfo.Time, function()
				if count == p then
					v7.Visible = false
				end
			end)
		end
	end

	if flag then
		SlideHolder(guiObject, true)
	elseif not v4 then
		SlideHolder(guiObject, false)
	end
end

local function ToggleHolder(guiObject, flag: boolean, p: number)
	if flag then
		local v4 = not guiObject.Visible

		for _, v5 in pairs((GetButtons(guiObject))) do
			if v5.Visible then
				if v4 then
					PrepareFadeIn(v5) -- inferred equivalent call
				end

				FadeButton(v5, true) -- inferred equivalent call
			elseif v3[v5] then
				v3[v5].Alpha.Value = 0
			end
		end

		guiObject.Visible = true
		SlideHolder(guiObject, true)
	elseif guiObject.Visible then
		for _, v4 in pairs((GetButtons(guiObject))) do
			if v4.Visible then
				FadeButton(v4, false) -- inferred equivalent call
			end
		end

		SlideHolder(guiObject, false)
		task.delay(tweenInfo.Time, function()
			if count == p then
				guiObject.Visible = false
			end
		end)
	end
end

for _, guiObject in pairs(buttons:GetChildren()) do
	if guiObject:IsA("GuiObject") and guiObject.Name ~= "ScriptTemplates" then
		positionsByGuiObject[guiObject] = guiObject.Position
	end
end

function ToggleUI(flag: boolean, options, flag2: boolean?, options2)
	if v then
		core = StarterGui:GetCore("ChatActive")

		if not flag then
			StarterGui:SetCore("ChatActive", false)
		end
	elseif flag then
		StarterGui:SetCore("ChatActive", core)
	end

	v = flag
	count += 1
	local v4 = count
	local clone = table.clone(options or {})

	for _, v5 in pairs((GetButtons(buttons.TopBar.DropdownMenu.List.List))) do
		local visible = flag or table.find(clone, v5.Name) ~= nil
		v5.Visible = visible

		if not visible or table.find(clone, buttons.TopBar.DropdownMenu.Name) then
			continue
		end

		table.insert(clone, buttons.TopBar.DropdownMenu.Name)
	end

	for _, guiObject in pairs(buttons:GetChildren()) do
		if not (guiObject:IsA("GuiObject") and guiObject.Name ~= "ScriptTemplates") then
			continue
		end

		if string.find(guiObject.Name:lower(), "topbar") then
			ToggleTopbar(guiObject, flag, clone, v4)
		else
			ToggleHolder(guiObject, flag, v4)
		end
	end

	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, flag)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
	pcall(function()
		LocalPlayer.PlayerGui.Chat.DisplayOrder = 9999
	end)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, true)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Captures, true)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, flag and false)

	if UserInputService.VREnabled then
		flag2 = false
	end

	if flag then
		game.Lighting.Blur.Enabled = false
	else
		game.Lighting.Blur.Enabled = flag2 or false

		if flag2 then
			game.Lighting.Blur.Size = 0
			TweenService:Create(game.Lighting.Blur, TweenInfo.new(2), { Size = 24 }):Play()
		end
	end

	LocalPlayer.CameraMinZoomDistance = flag and 0.5 or 5

	for _, v5 in pairs(options2 or {}) do
		task.defer(ToggleModel, v5, flag)
	end
end

game.ReplicatedStorage.Events.ClientToggleUIVisible.Event:Connect(function(p, p2, p3, p4)
	ToggleUI(p, p2, p3, p4)
end)

function game.ReplicatedStorage.Events.ClientGetUIVisibility.OnInvoke()
	return v
end