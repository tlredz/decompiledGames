local createVector = vector.create
local CurrentCamera = workspace.CurrentCamera
local Text = {}
Text.__index = Text

function Text.Init(ceive, propertys, request, release, retain)
	local self = setmetatable({}, Text)
	self.Ceive = ceive
	self.Propertys = propertys
	self.Request = request
	self.Release = release
	self.Retain = retain
	return self
end

function Text:Draw(vector: Vector3, p: string, p2: number?)
	local ceive = self.Ceive

	if not ceive.Enabled then
		return
	end

	if self.Propertys.AlwaysOnTop then
		local magnitude = (vector - CurrentCamera.CFrame.Position).Magnitude
		local v = ceive.PopProperty("Color3")
		ceive.PushProperty("Color3", Color3.new())
		local v2 = -(createVector(1, 1, 0)).Unit
		ceive.AOTWireframeHandle:AddText(vector + v2 * (magnitude * 0.00175), p, p2)
		ceive.PushProperty("Color3", v)
		ceive.AOTWireframeHandle:AddText(vector, p, p2)
	else
		local magnitude = (vector - CurrentCamera.CFrame.Position).Magnitude
		local v = ceive.PopProperty("Color3")
		ceive.PushProperty("Color3", Color3.new())
		local v2 = -(createVector(1, 1, 0)).Unit
		ceive.WireframeHandle:AddText(vector + v2 * (magnitude * 0.00175), p, p2)
		ceive.PushProperty("Color3", v)
		ceive.WireframeHandle:AddText(vector, p, p2)
	end

	self.Ceive.ScheduleCleaning()
end

function Text.Create(p, vector: Vector3, text: string, size: number?)
	local v = {
		Origin = vector,
		Text = text,
		Size = size,
		AlwaysOnTop = p.Propertys.AlwaysOnTop,
		Transparency = p.Propertys.Transparency,
		Color3 = p.Propertys.Color3,
		Enabled = true,
		Destroy = false
	}
	p.Retain(p, v)
	return v
end

function Text:Update(data)
	local ceive = self.Ceive
	ceive.PushProperty("AlwaysOnTop", data.AlwaysOnTop)
	ceive.PushProperty("Transparency", data.Transparency)
	ceive.PushProperty("Color3", data.Color3)
	self:Draw(data.Origin, data.Text, data.Size)
end

return Text