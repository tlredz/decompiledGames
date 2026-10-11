local createVector = vector.create
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local Theme = require(script.Parent:WaitForChild("Theme"))
local View = require(script:WaitForChild("View"))
local Selection = require(script:WaitForChild("Selection"))
local WindowStyle = require(script:WaitForChild("WindowStyle"))
local PopupCursor = require(script.Parent.PopupCursor)
local Menu = {}
Menu.__index = Menu
local count = 0
local v = {}

function Menu.isAnyOpen()
	return next(v) ~= nil
end

function Menu.blocksWorldInput()
	for k in v do
		if not k.AllowsWorldInput then
			return true
		end
	end

	return false
end

function Menu.acquire(p)
	for k in v do
		if k ~= p and not k.Dismissible then
			return false
		end
	end

	for k in v do
		if k ~= p then
			k:Hide()
		end
	end

	v[p] = true
	return true
end

function Menu.release(p)
	v[p] = nil
end

function Menu.new(options)
	local v2 = options or {}
	count += 1
	local name = v2.Name or "Menu"
	local icon = v2.Icon or Theme.Assets.MenuHeaderIcon
	local headerTone = v2.HeaderTone or "Green"
	local parent = v2.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = name
	screenGui.DisplayOrder = v2.DisplayOrder or 50
	screenGui.Enabled = false
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	PopupCursor.attach(screenGui)
	local textButton = Instance.new("TextButton")
	textButton.Name = "Dim"
	textButton.AutoButtonColor = false
	textButton.Selectable = false
	textButton.BackgroundColor3 = Color3.new(0, 0, 0)
	textButton.BackgroundTransparency = 0.42
	textButton.BorderSizePixel = 0
	textButton.Size = UDim2.fromScale(1, 1)
	textButton.Text = ""
	textButton.ZIndex = 1
	textButton.Parent = screenGui
	local v3 = View.create({
		Parent = screenGui,
		Title = v2.Title or "MENU",
		Icon = icon,
		HeaderTone = headerTone
	})
	local closeActionName = v2.CloseActionName or `{name}Close{count}`
	local object = setmetatable({
		Gui = screenGui,
		Root = v3.Root,
		Aspect = v3.Aspect,
		Body = v3.Body,
		Title = v3.Title,
		TitleStroke = v3.TitleStroke,
		Icon = v3.Icon,
		IconEffect = v3.IconEffect,
		IconViewport = v3.IconViewport,
		Close = v3.Close,
		HeaderGradient = v3.HeaderGradient,
		HeaderOutline = v3.HeaderOutline,
		HeaderTone = headerTone,
		DefaultIcon = icon,
		CloseActionName = closeActionName,
		IsOpen = false,
		Dismissible = v2.Dismissible ~= false,
		Selection = Selection.new(screenGui, v3.Close.Root)
	}, Menu)
	v3.Close:SetVisible(object.Dismissible)
	v3.Close:SetEnabled(object.Dismissible)

	local function dismiss() -- 1 equivalent call inferred from this helper
		if object.Dismissible then
			object:Hide()
		end
	end

	v3.Close.Activated:Connect(dismiss)
	textButton.Activated:Connect(function(p)
		if p then
			local position = p.Position
			local absolutePosition = object.Root.AbsolutePosition
			local absoluteSize = object.Root.AbsoluteSize

			if
				position.X >= absolutePosition.X
				and position.X <= absolutePosition.X + absoluteSize.X
				and position.Y >= absolutePosition.Y
				and position.Y <= absolutePosition.Y + absoluteSize.Y
			then
				return
			end
		end

		dismiss() -- inferred equivalent call
	end)
	ContextActionService:BindActionAtPriority(closeActionName, function(_, p)
		if not object.IsOpen then
			return Enum.ContextActionResult.Pass
		end

		if p == Enum.UserInputState.Begin and object.Dismissible then
			object:Hide()
		end

		return Enum.ContextActionResult.Sink
	end, false, 3000, Enum.KeyCode.ButtonB)
	screenGui.Parent = parent
	return object
end

local function showModelIcon(iconViewport, instance)
	iconViewport:ClearAllChildren()
	local worldModel = Instance.new("WorldModel")
	worldModel.Parent = iconViewport
	local model = Instance.new("Model")
	model.Name = "Icon"
	local clone = instance:Clone()
	clone.Parent = model

	for _, part in model:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		part.Anchored = true
		part.CanCollide = false
	end

	model.Parent = worldModel
	local boundingBox, _ = model:GetBoundingBox()
	local objectSpace = boundingBox:ToObjectSpace(model:GetPivot())
	local v2 = instance:GetAttribute("Species") and 3.141592653589793 or 0
	model:PivotTo(CFrame.Angles(0, v2, 0) * objectSpace)
	local boundingBox2, v3 = model:GetBoundingBox()
	local v4 = math.max(v3.X, v3.Y, v3.Z, 0.5)
	local camera = Instance.new("Camera")
	camera.CFrame = CFrame.lookAt(
		boundingBox2.Position + (createVector(1, 0.5, 1)).Unit * v4 * 2.25,
		boundingBox2.Position
	)
	camera.FieldOfView = 36
	camera.Parent = iconViewport
	iconViewport.CurrentCamera = camera
end

function Menu:SetHeader(p: string?, p2, headerTone: string?)
	self.Title.Text = p or self.Title.Text
	local image = p2 or self.DefaultIcon
	local visible = typeof(image) == "Instance"
	self.IconViewport.Visible = visible

	if visible then
		self.Icon.Image = ""
		self.Icon.Visible = false
		showModelIcon(self.IconViewport, image)
	else
		self.IconViewport:ClearAllChildren()
		self.Icon.Image = image
		self.Icon.Visible = image ~= ""
	end

	self.Title.Position = UDim2.fromScale(image == "" and 0.025 or 0.115, 0.145)
	self.Title.Size = UDim2.fromScale(image == "" and 0.84 or 0.76, 0.68)
	self.IconEffect.Visible = visible or image ~= ""

	if headerTone and headerTone ~= self.HeaderTone then
		self.HeaderTone = headerTone
		local tone = Theme.getTone(headerTone)
		self.HeaderGradient.Color = tone.Gradient
		self.HeaderOutline.Color = tone.Outline
		self.TitleStroke.Color = tone.TextOutline
	end
end

function Menu:Show(p: string?, p2, p3: string?, options)
	for k in v do
		if k ~= self and not k.Dismissible then
			return false
		end
	end

	for k in v do
		if k ~= self then
			k:Hide()
		end
	end

	WindowStyle.restore(self)
	local v2 = options or {}
	self.Root.Size = v2.Size or Theme.Menu.Size
	self.Aspect.AspectRatio = v2.AspectRatio or Theme.Menu.AspectRatio

	for _, child in self.Body:GetChildren() do
		child:Destroy()
	end

	self:SetHeader(p, p2, p3)
	self.Gui.Enabled = true
	self.IsOpen = true
	v[self] = true
	self:Select(self.Close.Root)
	return true
end

function Menu:Hide()
	if not self.IsOpen then
		return
	end

	self.IsOpen = false
	v[self] = nil
	self.Gui.Enabled = false
	self.Selection:Clear()
end

function Menu:Select(p)
	if self.IsOpen then
		self.Selection:Select(p)
	end
end

function Menu:Destroy()
	v[self] = nil
	WindowStyle.restore(self)
	ContextActionService:UnbindAction(self.CloseActionName)
	self.Selection:Destroy()
	self.IsOpen = false

	if self.Gui.Parent then
		self.Gui:Destroy()
	end
end

return Menu