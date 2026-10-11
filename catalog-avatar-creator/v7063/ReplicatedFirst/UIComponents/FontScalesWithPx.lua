local CollectionService = game:GetService("CollectionService")
local CurrentCamera = workspace.CurrentCamera
local viewportSizeChangedConnection = nil
local v = {}

local function GetTextObject(instance) -- 2 equivalent calls inferred from this helper
	if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
		return instance
	end

	return nil
end

local function GetNumberAttribute(instance, instance2, attributeName: string, p: number) -- 2 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)

	if type(attribute) == "number" and attribute > 0 then
		return attribute
	end

	if instance2 then
		local attribute2 = instance2:GetAttribute(attributeName)

		if type(attribute2) == "number" and attribute2 > 0 then
			return attribute2
		end
	end

	return p
end

local function GetBaseTextSize(instance)
	local fontScalesWithPxBaseSize = instance:GetAttribute("FontScalesWithPxBaseSize")

	if type(fontScalesWithPxBaseSize) == "number" and fontScalesWithPxBaseSize > 0 then
		return fontScalesWithPxBaseSize
	end

	local v2 = math.max(instance.TextSize, 1)
	instance:SetAttribute("FontScalesWithPxBaseSize", v2)
	return v2
end

local function GetTargetRoot(p)
	local parent = p.Parent

	while parent do
		if CollectionService:HasTag(parent, "FontScaleTargetRoot") then
			if parent:IsA("GuiObject") then
				return parent
			end

			return nil
		else
			parent = parent.Parent
		end
	end

	return nil
end

local function GetTargetRootDefaultReferenceHeight(instance) -- 1 equivalent call inferred from this helper
	if instance then
		local uiAspectRatioConstraint = instance:FindFirstChildWhichIsA("UIAspectRatioConstraint")

		if uiAspectRatioConstraint and uiAspectRatioConstraint.AspectRatio > 0 then
			return 1920 / uiAspectRatioConstraint.AspectRatio
		end
	end

	return 960
end

local function UpdateTextSize(instance, absoluteSize: Vector2)
	local targetRoot = GetTargetRoot(instance)

	if targetRoot then
		absoluteSize = targetRoot.AbsoluteSize
	end

	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return
	end

	local v2 = 1920
	local v3

	if targetRoot then
		v3 = GetTargetRootDefaultReferenceHeight(targetRoot) -- inferred equivalent call
	else
		v3 = 1080
	end

	v2 = GetNumberAttribute(instance, targetRoot, "FontScalesWithPxReferenceWidth", v2) -- inferred equivalent call
	v3 = GetNumberAttribute(instance, targetRoot, "FontScalesWithPxReferenceHeight", v3) -- inferred equivalent call
	local fontScalesWithPxMinScale = instance:GetAttribute("FontScalesWithPxMinScale")

	if type(fontScalesWithPxMinScale) ~= "number" or not (fontScalesWithPxMinScale > 0) then
		if targetRoot then
			local fontScalesWithPxMinScale2 = targetRoot:GetAttribute("FontScalesWithPxMinScale")
			fontScalesWithPxMinScale = (type(fontScalesWithPxMinScale2) ~= "number" or not (fontScalesWithPxMinScale2 > 0))
				and 0.75
				or fontScalesWithPxMinScale2
		else
			fontScalesWithPxMinScale = 0.75
		end
	end

	local fontScalesWithPxMaxScale = instance:GetAttribute("FontScalesWithPxMaxScale")

	if type(fontScalesWithPxMaxScale) ~= "number" or not (fontScalesWithPxMaxScale > 0) then
		if targetRoot then
			local fontScalesWithPxMaxScale2 = targetRoot:GetAttribute("FontScalesWithPxMaxScale")
			fontScalesWithPxMaxScale = (type(fontScalesWithPxMaxScale2) ~= "number" or not (fontScalesWithPxMaxScale2 > 0))
				and 1.25
				or fontScalesWithPxMaxScale2
		else
			fontScalesWithPxMaxScale = 1.25
		end
	end

	local v4 = math.clamp(
		math.min(absoluteSize.X / v2, absoluteSize.Y / v3),
		fontScalesWithPxMinScale,
		(math.max(fontScalesWithPxMinScale, fontScalesWithPxMaxScale))
	)
	instance.TextScaled = false
	local fontScalesWithPxBaseSize = instance:GetAttribute("FontScalesWithPxBaseSize")

	if type(fontScalesWithPxBaseSize) ~= "number" or not (fontScalesWithPxBaseSize > 0) then
		fontScalesWithPxBaseSize = math.max(instance.TextSize, 1)
		instance:SetAttribute("FontScalesWithPxBaseSize", fontScalesWithPxBaseSize)
	end

	instance.TextSize = math.max(1, (math.round(fontScalesWithPxBaseSize * v4)))
end

local fn

local function BindTargetRoot(guiObject)
	if guiObject:IsA("GuiObject") and not v[guiObject] then
		v[guiObject] = guiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			fn()
		end)
	end
end

local function UnbindTargetRoot(p) -- 1 equivalent call inferred from this helper
	local connection = v[p]

	if connection then
		connection:Disconnect()
		v[p] = nil
	end
end

local function BindTaggedTargetRoots() -- 1 equivalent call inferred from this helper
	for _, v2 in ipairs(CollectionService:GetTagged("FontScaleTargetRoot")) do
		BindTargetRoot(v2)
	end
end

fn = function()
	if not CurrentCamera then
		return
	end

	BindTaggedTargetRoots() -- inferred equivalent call
	local viewportSize = CurrentCamera.ViewportSize

	for _, v2 in ipairs(CollectionService:GetTagged("FontScalesWithPx")) do
		v2 = GetTextObject(v2) -- inferred equivalent call

		if v2 then
			UpdateTextSize(v2, viewportSize)
		end
	end
end

local function BindCamera(currentCamera) -- 2 equivalent calls inferred from this helper
	if viewportSizeChangedConnection then
		viewportSizeChangedConnection:Disconnect()
		viewportSizeChangedConnection = nil
	end

	CurrentCamera = currentCamera

	if CurrentCamera then
		viewportSizeChangedConnection = CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fn)
		fn()
	end
end

CollectionService:GetInstanceAddedSignal("FontScalesWithPx"):Connect(function(p)
	p = GetTextObject(p) -- inferred equivalent call

	if p and CurrentCamera then
		local targetRoot = GetTargetRoot(p)

		if targetRoot then
			BindTargetRoot(targetRoot)
		end

		UpdateTextSize(p, CurrentCamera.ViewportSize)
	end
end)
CollectionService:GetInstanceAddedSignal("FontScaleTargetRoot"):Connect(function(p)
	BindTargetRoot(p)
	fn()
end)
CollectionService:GetInstanceRemovedSignal("FontScaleTargetRoot"):Connect(function(p)
	UnbindTargetRoot(p) -- inferred equivalent call
	fn()
end)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	BindCamera(workspace.CurrentCamera) -- inferred equivalent call
end)
BindCamera(CurrentCamera) -- inferred equivalent call