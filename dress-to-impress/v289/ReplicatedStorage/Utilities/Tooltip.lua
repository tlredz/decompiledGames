local class = {}
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

function class.new(guiBase, value)
	local v = typeof(guiBase) == "Instance" and guiBase:IsA("GuiBase")
	assert(v, ("Invalid parameter 1 (GuiBase expected, got %s)"):format((tostring(guiBase))))
	local text = typeof(value) == "string" and value
		or class._Log("Invalid parameter for text, setting default") and "Tooltip"
	local object = setmetatable({
		Player = Players.LocalPlayer,
		Object = guiBase,
		Text = text,
		Gui = class._CreateGui(),
		Offset = UDim2.new(0, 0, 0.05, 0),
		Padding = Vector2.new(0.025, 0.125)
	}, class)
	object._MoveConnection = guiBase.MouseMoved:Connect(function()
		object:Show()
	end)
	object._LeaveConnection = guiBase.MouseLeave:Connect(function()
		object:Hide()
	end)
	return object
end

function class:Show()
	local mouseLocation = UserInputService:GetMouseLocation()
	local viewportSize = Workspace.CurrentCamera.ViewportSize
	local playerGui = self.Player:FindFirstChild("PlayerGui")

	if not playerGui then
		self._Log("PlayerGui not found in LocalPlayer")
		return
	end

	self.Gui = self.Gui == nil
		and self._Log("No Gui associated with the tooltip, creating one")
		and self._CreateGui()
		or self.Gui
	self.Gui.Name = ("Tooltip_%s"):format((tostring(self.Object)))
	local frame = self.Gui:FindFirstChildOfClass("Frame")
	assert(frame ~= nil, ("No Frame in %s found"):format((tostring(self.Gui))))
	local textLabel = frame:FindFirstChildOfClass("TextLabel")
	assert(textLabel ~= nil, ("No TextLabel in %s.Frame found"):format((tostring(self.Gui))))
	frame.Position = UDim2.new(mouseLocation.X / viewportSize.X, 0, mouseLocation.Y / viewportSize.Y, 0) + self.Offset
	textLabel.Text = self.Text
	textLabel.Size = UDim2.new(1000, 0, 1 - self.Padding.Y * 2, 0)
	frame.Size = UDim2.new(textLabel.TextBounds.X / viewportSize.X + self.Padding.X, 0, frame.Size.Y.Scale, 0)
	textLabel.Size = UDim2.new(1, 0, textLabel.Size.Y.Scale, 0)

	for _, screenGui in ipairs(playerGui:GetChildren()) do
		if screenGui:IsA("ScreenGui") and screenGui.DisplayOrder > self.Gui.DisplayOrder then
			self.Gui.DisplayOrder = screenGui.DisplayOrder + 1
		end
	end

	frame.Visible = true
	self.Gui.Parent = playerGui
	return self
end

class.show = class.Show

function class:Hide()
	self.Gui = self.Gui == nil
		and self._Log("No Gui associated with the tooltip, creating one")
		and self._CreateGui()
		or self.Gui
	local frame = self.Gui:FindFirstChildOfClass("Frame")
	assert(frame ~= nil, ("No Frame in %s found"):format((tostring(self.Gui))))
	frame.Visible = false
	self.Gui.Parent = nil
	return self
end

class.hide = class.Hide

function class:SetText(p)
	self.Text = p and tostring(p) or self._Log("Text parameter not passed, set default text") and "Tooltip"

	if self.Gui and typeof(self.Gui) == "Instance" and self.Gui:IsA("ScreenGui") and self.Gui.Parent ~= nil then
		self:Show()
	end

	return self
end

function class:SetOffset(udim)
	if not udim or typeof(udim) ~= "UDim2" or not udim then
		udim = self._Log("Offset parameter not passed, set default offset") and UDim2.new(0, 0, 0.05, 0)
	end

	self.Offset = udim

	if self.Gui and typeof(self.Gui) == "Instance" and self.Gui:IsA("ScreenGui") and self.Gui.Parent ~= nil then
		self:Show()
	end

	return self
end

function class:SetPadding(vector)
	if not vector or typeof(vector) ~= "Vector2" or not vector then
		vector = self._Log("Padding parameter not passed, set default padding") and Vector2.new(0.025, 0.125)
	end

	self.Padding = vector

	if self.Gui and typeof(self.Gui) == "Instance" and self.Gui:IsA("ScreenGui") and self.Gui.Parent ~= nil then
		self:Show()
	end

	return self
end

function class:Disconnect()
	if self._MoveConnection then
		self._MoveConnection:Disconnect()
	end

	if self._LeaveConnection then
		self._LeaveConnection:Disconnect()
	end

	self.Gui:Destroy()
	table.clear(self)
	return nil
end

class.disconnect = class.Disconnect
class.Destroy = class.Disconnect
class.destroy = class.Disconnect

function class._Log(p)
	local v = p ~= nil and tostring(p) or "Unspecified error"
	warn(("[%s Module]: %s"):format(tostring(script), v))
	return true
end

function class._CreateGui()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "Tooltip"
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 0, 0.035, 0)
	frame.BackgroundColor3 = Color3.fromRGB(222, 123, 219)
	frame.BackgroundTransparency = 0.35
	frame.AnchorPoint = Vector2.new(0, 1)
	frame.ZIndex = 10
	local uiCorner = Instance.new("UICorner", frame)
	uiCorner.CornerRadius = UDim.new(0.2, 0)
	local uiStroke = Instance.new("UIStroke", frame)
	uiStroke.Thickness = 2
	uiStroke.Transparency = 0
	uiStroke.Color = Color3.fromRGB(232, 178, 230)
	local textLabel = Instance.new("TextLabel")
	textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	textLabel.BackgroundTransparency = 1
	textLabel.Name = "HoverText"
	textLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
	textLabel.Size = UDim2.new(1, 0, 0.5, 0)
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.TextStrokeTransparency = 0
	textLabel.TextScaled = true
	textLabel.TextWrapped = true
	textLabel.Parent = frame
	frame.Parent = screenGui
	return screenGui
end

class.__index = class

function class.__newindex(p, p2, p3)
	if not pcall(function()
		local textLabel = p.Gui:FindFirstChildOfClass("Frame"):FindFirstChildOfClass("TextLabel")
		textLabel[p2] = p3
	end) then
		rawset(p, p2, p3)
	end
end

return class.new