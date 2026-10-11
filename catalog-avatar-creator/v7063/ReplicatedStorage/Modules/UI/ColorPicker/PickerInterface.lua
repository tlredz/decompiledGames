local MouseMovement = require(script.Parent:WaitForChild("MouseMovement"))
local modules = {
	Circle = require(script:WaitForChild("Circle")),
	Square = require(script:WaitForChild("Square")),
	Triangle = require(script:WaitForChild("Triangle"))
}
local PickerInterface = {}
PickerInterface.__index = PickerInterface

function PickerInterface.new(colorPicker, instance)
	local self = setmetatable({}, PickerInterface)
	self.ColorPicker = colorPicker
	self.Instance = instance
	self.PickerModes = {}
	self:Init()
	return self
end

function PickerInterface:GetPickerMode(p)
	if not self.PickerModes[p] and modules[p] then
		self.PickerModes[p] = modules[p].new(self.ColorPicker, self.Instance)
	end

	return self.PickerModes[p]
end

function PickerInterface:SetPickerMode(currentPickerMode)
	self.CurrentPickerMode = currentPickerMode

	if not self.PickerModes[currentPickerMode] and modules[currentPickerMode] then
		self.PickerModes[currentPickerMode] = modules[currentPickerMode].new(self.ColorPicker, self.Instance)
	end

	self:UpdateVisibility()
end

function PickerInterface:UpdateVisibility()
	for k, pickerMode in self.PickerModes do
		pickerMode:SetVisible(self.CurrentPickerMode == k)
	end
end

function PickerInterface:UpdateSelectFrame()
	local selection = self.Instance:WaitForChild("Select")
	local pickerMode = self:GetPickerMode(self.CurrentPickerMode)

	if pickerMode then
		selection.Position = pickerMode:GetPointerPositionFromColor(self.ColorPicker:GetHSV())

		if self.CurrentPickerMode == "Circle" then
			local _, _, v = self.ColorPicker:GetHSV()
			selection.ImageColor3 = Color3.fromHSV(1, 0, 0.4 + v * 0.6)
		else
			selection.ImageColor3 = Color3.fromHSV(1, 0, 1)
		end
	end
end

function PickerInterface:UpdateVisual()
	self:UpdateSelectFrame()
	local pickerMode = self:GetPickerMode(self.CurrentPickerMode)

	if pickerMode and pickerMode.UpdateVisual then
		pickerMode:UpdateVisual()
	end
end

function PickerInterface:GetRelativeMousePos()
	return (self.ColorPicker:GetMousePos() - self.Instance.AbsolutePosition) / self.Instance.AbsoluteSize
end

function PickerInterface:Init()
	self._pickerMouseMovement = MouseMovement.new(function()
		local pickerMode = self:GetPickerMode(self.CurrentPickerMode)

		if pickerMode then
			self.ColorPicker:SetHSV(pickerMode:GetColor(self:GetRelativeMousePos()))
		end
	end)
	self.Instance:WaitForChild("Button").MouseButton1Down:Connect(function()
		local pickerMode = self:GetPickerMode(self.CurrentPickerMode)

		if pickerMode then
			if pickerMode.MouseDown then
				pickerMode:MouseDown(self:GetRelativeMousePos())
			end

			self._pickerMouseMovement:Connect()
		end
	end)
end

function PickerInterface:Destroy()
	self._pickerMouseMovement:Destroy()

	if self.Instance then
		self.Instance:Destroy()
	end
end

return PickerInterface