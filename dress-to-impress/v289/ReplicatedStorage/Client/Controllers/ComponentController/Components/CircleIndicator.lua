local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Component = require(ReplicatedStorage.Packages.Component)
local Trove = require(ReplicatedStorage.Utilities.Trove)
local Indicator = ReplicatedStorage.Assets.Indicator
local volleyball = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("MiniQuest"):WaitForChild("Volleyball")
local v = Component.new({
	Tag = "CircleProjection",
	Ancestors = { workspace },
	Extensions = {}
})

function v:AttachBeachVisual()
	if self.Instance:GetAttribute("Color") then
		self.NewVisual = volleyball.BlueRing:Clone()
	else
		self.NewVisual = volleyball.RedRing:Clone()
	end

	self.NewVisual.Parent = self.Circle
	self.NewVisual:PivotTo(self.Origin * CFrame.new(0.25, 0, 0) * CFrame.Angles(0, 0, 1.5707963267948966))
end

function v:Construct()
	self.Instance = self.Instance
	self.Trove = Trove.new()
	self.Diameter = self.Instance:GetAttribute("Diameter")
	self.Time = self.Instance:GetAttribute("Time")
	self.Color = self.Instance:GetAttribute("Color") or BrickColor.new("Bright red").Color
	self.SpawnTime = time()
	self.Origin = self.Instance.WorldCFrame * CFrame.new(0, 0.25, 0)
	self.Origin *= CFrame.Angles(0, 0, 1.5707963267948966)
	self.Circle = self.Trove:Clone(Indicator)
	self.Circle.SurfaceGui.Frame.BackgroundColor3 = self.Color
	self.Circle.SurfaceGui.Frame.UIStroke.Color = self.Color
	self.UI = self.Circle.SurfaceGui.Frame.Frame
	self.UI.BackgroundColor3 = self.Color
	self.UI.BackgroundTransparency = 0.75
	self.Circle.Color = self.Color
	self.Circle.CFrame = self.Origin
	self.Circle.Size = Vector3.new(0.25, self.Diameter, self.Diameter)
	self.Circle.Parent = workspace
	self.BlinkCount = 0
	local theme = self.Instance:GetAttribute("Theme")

	if theme and theme == "Summer" then
		self:AttachBeachVisual()
	end
end

function v.Start(_) end

function v.Stop(p)
	p.Trove:Destroy()
end

function v.HeartbeatUpdate(data, _: number)
	local v2 = math.clamp((time() - data.SpawnTime) / data.Time, 0, 1)
	data.UI.Size = UDim2.new(v2 + 0.05, 0, v2 + 0.05)
	data.UI.BackgroundTransparency = math.clamp(1 - v2, 0, 0.35)

	if v2 >= 1 then
		data.Instance:Destroy()
	end
end

return v