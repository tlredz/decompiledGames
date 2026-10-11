local photoshootStudio = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PhotoshootStudio")
local scriptTemplates = photoshootStudio:WaitForChild("ScriptTemplates")
local PhotoshootStudioMain = require(script.Parent.Parent.PhotoshootStudioMain)
local scrollingFrame = photoshootStudio:WaitForChild("Holder"):WaitForChild("OptionFrames"):WaitForChild("EditScene"):WaitForChild("ScrollingFrame")
scrollingFrame.Background.Browse.Activated:Connect(function()
	PhotoshootStudioMain.SelectOptionFrame("Backgrounds")
end)
scrollingFrame.RigChanger:GetAttributeChangedSignal("Value"):Connect(function()
	PhotoshootStudioMain:SetCharacterRigType(Enum.HumanoidRigType[scrollingFrame.RigChanger:GetAttribute("Value") or "R15"])
end)

local function BindColorPicker(p, ref)
	p.BackgroundColor3 = PhotoshootStudioMain.SceneConfigs[ref]
	p.Activated:Connect(function()
		local sceneConfig = PhotoshootStudioMain.SceneConfigs[ref]
		game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({
			StartColor = sceneConfig,
			Position = UDim2.new(0, 5, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			OnColorChanged = function(backgroundColor)
				PhotoshootStudioMain.SceneConfigs[ref] = backgroundColor
				p.BackgroundColor3 = backgroundColor
				PhotoshootStudioMain:UpdateScene()
			end,
			OnClosed = function(_, p2)
				if p2 then
					PhotoshootStudioMain.SceneConfigs[ref] = sceneConfig
					p.BackgroundColor3 = sceneConfig
					PhotoshootStudioMain:UpdateScene()
				end
			end,
			Ref = ref
		})
	end)
end

local changeColor = scrollingFrame.PropColor.ChangeColor
changeColor.BackgroundColor3 = PhotoshootStudioMain.SceneConfigs.PropColor
local ref = "PropColor"
changeColor.Activated:Connect(function()
	local sceneConfig = PhotoshootStudioMain.SceneConfigs[ref]
	game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({
		StartColor = sceneConfig,
		Position = UDim2.new(0, 5, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		OnColorChanged = function(backgroundColor)
			PhotoshootStudioMain.SceneConfigs[ref] = backgroundColor
			changeColor.BackgroundColor3 = backgroundColor
			PhotoshootStudioMain:UpdateScene()
		end,
		OnClosed = function(_, p)
			if p then
				PhotoshootStudioMain.SceneConfigs[ref] = sceneConfig
				changeColor.BackgroundColor3 = sceneConfig
				PhotoshootStudioMain:UpdateScene()
			end
		end,
		Ref = ref
	})
end)
local changeColor2 = scrollingFrame.FloorColor.ChangeColor
changeColor2.BackgroundColor3 = PhotoshootStudioMain.SceneConfigs.FloorColor
local ref2 = "FloorColor"
changeColor2.Activated:Connect(function()
	local sceneConfig = PhotoshootStudioMain.SceneConfigs[ref2]
	game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({
		StartColor = sceneConfig,
		Position = UDim2.new(0, 5, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		OnColorChanged = function(backgroundColor)
			PhotoshootStudioMain.SceneConfigs[ref2] = backgroundColor
			changeColor2.BackgroundColor3 = backgroundColor
			PhotoshootStudioMain:UpdateScene()
		end,
		OnClosed = function(_, p)
			if p then
				PhotoshootStudioMain.SceneConfigs[ref2] = sceneConfig
				changeColor2.BackgroundColor3 = sceneConfig
				PhotoshootStudioMain:UpdateScene()
			end
		end,
		Ref = ref2
	})
end)
local changeColor3 = scrollingFrame.ParticleColor.ChangeColor
changeColor3.BackgroundColor3 = PhotoshootStudioMain.SceneConfigs.ParticleColor
local ref3 = "ParticleColor"
changeColor3.Activated:Connect(function()
	local sceneConfig = PhotoshootStudioMain.SceneConfigs[ref3]
	game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({
		StartColor = sceneConfig,
		Position = UDim2.new(0, 5, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		OnColorChanged = function(backgroundColor)
			PhotoshootStudioMain.SceneConfigs[ref3] = backgroundColor
			changeColor3.BackgroundColor3 = backgroundColor
			PhotoshootStudioMain:UpdateScene()
		end,
		OnClosed = function(_, p)
			if p then
				PhotoshootStudioMain.SceneConfigs[ref3] = sceneConfig
				changeColor3.BackgroundColor3 = sceneConfig
				PhotoshootStudioMain:UpdateScene()
			end
		end,
		Ref = ref3
	})
end)
local changeColor4 = scrollingFrame.SpotlightColor.ChangeColor
changeColor4.BackgroundColor3 = PhotoshootStudioMain.SceneConfigs.SpotlightColor
local ref4 = "SpotlightColor"
changeColor4.Activated:Connect(function()
	local sceneConfig = PhotoshootStudioMain.SceneConfigs[ref4]
	game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({
		StartColor = sceneConfig,
		Position = UDim2.new(0, 5, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		OnColorChanged = function(backgroundColor)
			PhotoshootStudioMain.SceneConfigs[ref4] = backgroundColor
			changeColor4.BackgroundColor3 = backgroundColor
			PhotoshootStudioMain:UpdateScene()
		end,
		OnClosed = function(_, p)
			if p then
				PhotoshootStudioMain.SceneConfigs[ref4] = sceneConfig
				changeColor4.BackgroundColor3 = sceneConfig
				PhotoshootStudioMain:UpdateScene()
			end
		end,
		Ref = ref4
	})
end)

local function BindSlider(instance, p, value) -- 16 equivalent calls inferred from this helper
	instance:GetAttributeChangedSignal("Value"):Connect(function()
		PhotoshootStudioMain.SceneConfigs[p or instance.Name] = instance:GetAttribute("Value") * (value or 1)
		PhotoshootStudioMain:UpdateScene()
	end)
end

BindSlider(scrollingFrame.ParticleSize, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.ParticleTransparency, nil, 0.01) -- inferred equivalent call
BindSlider(scrollingFrame.ParticleCount, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.ParticleSpreadAngle, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.ParticleLightEmission, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.ParticleSpeed, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.ParticleRotSpeed, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.ParticleTimeScale, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.SpotlightAngle, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.SpotlightBrightness, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.SpotlightRange, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.SpotlightPosition, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.CameraOffsetX, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.CameraOffsetY, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.CameraOffsetZ, nil, nil) -- inferred equivalent call
BindSlider(scrollingFrame.CameraFOV, nil, nil) -- inferred equivalent call
local names = {}

for _, child in pairs(scriptTemplates.ParticleEffectImages:GetChildren()) do
	local clone = scriptTemplates.ParticleButton:Clone()
	clone.Image = child.Texture
	clone.Parent = scrollingFrame.ParticleEffects
	clone.LayoutOrder = child:GetAttribute("LayoutOrder") or 0
	local v = child
	clone.Activated:Connect(function()
		PhotoshootStudioMain.SceneConfigs.ParticleTexture = clone.Image
		PhotoshootStudioMain:UpdateScene()
		local RunService = game:GetService("RunService")

		if RunService:IsStudio() then
			table.insert(names, v.Name)
			print("\"" .. table.concat(names, "\", \"") .. "\"")
		end
	end)
end

return {}