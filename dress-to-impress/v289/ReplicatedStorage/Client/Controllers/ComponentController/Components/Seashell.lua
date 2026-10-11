local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Component = require(ReplicatedStorage.Packages.Component)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
require(ReplicatedStorage.Utilities.Player)
local remoteEvent = GetRemoteEvent("ShowSeashellPlaced")
local v = Component.new({
	Tag = "Seashell",
	Ancestors = { workspace },
	Extensions = {}
})

function v.Construct(p)
	local clickDetector = p.Instance:WaitForChild("ClickDetector")
	local highlight = Instance.new("Highlight")
	highlight.Name = "HoveredHighlight"
	highlight.Adornee = p.Instance
	highlight.Enabled = false
	highlight.FillTransparency = 1
	highlight.OutlineColor = Color3.fromRGB(255, 179, 222)
	highlight.OutlineTransparency = 0
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Parent = p.Instance
	clickDetector.MouseHoverEnter:Connect(function()
		highlight.Enabled = true
	end)
	clickDetector.MouseHoverLeave:Connect(function()
		highlight.Enabled = false
	end)
end

function v:FillSeashellPlaced()
	local seashellType = self.Instance:GetAttribute("SeashellType")

	if not seashellType then
		return
	end

	local filledSeashell = self.Instance:FindFirstChild("FilledSeashell")

	if not filledSeashell then
		return
	end

	TweenService:Create(filledSeashell, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 0
	}):Play()
	TweenService:Create(self.Instance, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 1
	}):Play()

	for _, v2 in v:GetAll() do
		if v2.Instance:GetAttribute("SeashellType") ~= seashellType or v2.Instance:GetAttribute("IsPlacer") then
			continue
		end

		v2.Instance.CanQuery = false
		v2.Instance.CanCollide = false
		v2.Instance.Transparency = 1
	end
end

remoteEvent.OnClientEvent:Connect(function(p)
	local v2 = v:FromInstance(p)

	if not v2 then
		return
	end

	v2:FillSeashellPlaced()
end)
return v