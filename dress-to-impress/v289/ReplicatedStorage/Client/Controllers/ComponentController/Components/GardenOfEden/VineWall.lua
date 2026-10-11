local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local widgets = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Widgets")
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Component = require(ReplicatedStorage.Packages.Component)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local InterfaceController = require(ReplicatedStorage.Client.Controllers.InterfaceController)
local ToolbarController = require(ReplicatedStorage.Client.Controllers.ToolbarController)
require(ReplicatedStorage.Content.Tool)
local Computed = Fusion.Computed
local Hydrate = Fusion.Hydrate
local v = Component.new({
	Tag = "VineWall",
	Ancestors = { workspace },
	Extensions = {}
})

function v:Construct()
	self.IsHoveredOver = Fusion.Value(false)
	self.WateringCanTool = ToolbarController:BindByName("Watering Can")
	self.Janitor = Janitor.new()
	self.Wall = self.Instance:GetAttribute("WallNumber")
	self.Overlay = ReplicatedStorage.Assets.UI.Templates.GardenOfEden.Overlay:Clone()
	self.Alpha = InterfaceController:BindToAttribute(self.Instance, "Alpha", 0)

	if not self.Wall then
		error("VineWall instance must have a numeric attribute representing the wall number.")
	end

	ToolbarController.ToolEquipped:Connect(function(p)
		if p.Name == "Watering Can" then
			self:ToggleProximityPrompt(true)
		end
	end)
	ToolbarController.ToolUnequipped:Connect(function(p)
		if p.Name == "Watering Can" then
			self:ToggleProximityPrompt(false)
		end
	end)
	self:_Setup()
end

function v:ToggleProximityPrompt(enabled: boolean)
	local promptAttach = self.Instance:FindFirstChild("PromptAttach")

	if not promptAttach then
		return
	end

	local proximityPrompt = promptAttach:FindFirstChildOfClass("ProximityPrompt")

	if proximityPrompt then
		proximityPrompt.Enabled = enabled
	end
end

function v:_HydrateVinePart(p)
	local clickDetector = Instance.new("ClickDetector")
	clickDetector.MaxActivationDistance = 100
	clickDetector.CursorIcon = "none"
	clickDetector.Parent = p
	local highlight = Instance.new("Highlight")
	highlight.Adornee = p
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.FillColor = Color3.fromRGB(255, 255, 255)
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.OutlineTransparency = 0
	Fusion.Observer(self.IsHoveredOver):onChange(function()
		highlight.Parent = self.IsHoveredOver:get() and p or nil
	end)
	Fusion.Observer(self.Alpha):onChange(function()
		if self.Alpha:get() <= 0.25 then
			clickDetector.Parent = nil
			self.IsHoveredOver:set(false)
		else
			clickDetector.Parent = p
		end
	end)
	Hydrate(highlight)({
		Enabled = Computed(function()
			local v2 = self.WateringCanTool:get()

			if v2 then
				return v2.Equipped
			end

			return false
		end)
	})
	Hydrate(highlight)({
		FillTransparency = Fusion.Tween(Fusion.Computed(function()
			if self.IsHoveredOver:get() then
				return 0.9
			end

			return 1
		end), TweenInfo.new(0.2, Enum.EasingStyle.Quad)),
		OutlineTransparency = Fusion.Tween(Fusion.Computed(function()
			if self.IsHoveredOver:get() then
				return 0
			end

			return 1
		end), TweenInfo.new(0.2, Enum.EasingStyle.Quad))
	})
	Hydrate(p)({
		CanQuery = Fusion.Computed(function()
			return self.Alpha:get() > 0.25
		end)
	})
	clickDetector.MouseHoverEnter:Connect(function()
		self.IsHoveredOver:set(true)
	end)
	clickDetector.MouseHoverLeave:Connect(function()
		self.IsHoveredOver:set(false)
	end)
end

function v:_Setup()
	Hydrate(self.Overlay)({
		Position = Fusion.Computed(function()
			if not self.IsHoveredOver:get() then
				return UDim2.fromScale(0, 0)
			end

			local v2 = InterfaceController.MouseLocation:get()
			local guiInset = GuiService:GetGuiInset()
			return UDim2.fromOffset(v2.X, v2.Y + guiInset.Y)
		end),
		Text = Fusion.Computed(function()
			local v2 = math.floor(self.Alpha:get() * 100 * 10 + 0.5)
			return `Vine Wall ({string.format("%.1f", v2 / 10)})%`
		end)
	})
	Hydrate(self.Overlay)({
		Visible = Fusion.Computed(function()
			local v2 = self.WateringCanTool:get()

			if v2 then
				return self.IsHoveredOver:get() and v2.Equipped
			end

			return false
		end)
	})
	self.Overlay.Parent = widgets
	self:_ObserveAlpha()
end

function v.CanUse(p)
	return (p.Alpha:get() or 0) <= 0.25
end

function v:_ObserveAlpha()
	local instances = {}
	local v2 = {}
	local vectorsByInstance = {}
	local v3 = {}

	local function insertPart(part)
		if table.find(instances, part) then
			return
		end

		table.insert(instances, part)
		table.sort(instances, function(a, b)
			return tonumber(a.Name) < tonumber(b.Name)
		end)
		local count = #instances
		local fullHeight = part:GetAttribute("FullHeight") or part.Size.Y
		part:SetAttribute("FullHeight", fullHeight)
		vectorsByInstance[part] = Vector3.new(part.Size.X, fullHeight, part.Size.Z)
		v3[part] = (tonumber(part.Name) or count) * 0.736
		v2[part] = 0
		part.CanCollide = false
		part.CanTouch = false
		self:_HydrateVinePart(part)
		local alpha = self.Instance:GetAttribute("Alpha") or 0
		local v4 = math.floor(alpha * #instances)
		local v5 = alpha * #instances - v4

		if count <= v4 then
			v2[part] = 1
		elseif count == v4 + 1 then
			v2[part] = v5
		end
	end

	for _, part in self.Instance:WaitForChild("Vines"):GetDescendants() do
		if part:IsA("BasePart") then
			insertPart(part)
		end
	end

	self.Janitor:Add(self.Instance.Vines.DescendantAdded:Connect(function(part)
		if part:IsA("BasePart") then
			insertPart(part)
		end
	end))

	local function updateTargetScales(alpha: number)
		local count = #instances
		local v4 = math.floor(alpha * count)
		local v5 = alpha * count - v4

		for i, v6 in ipairs(instances) do
			if i <= v4 then
				v2[v6] = 1
			elseif i == v4 + 1 then
				v2[v6] = v5
			else
				v2[v6] = 0
			end
		end
	end

	self.Janitor:Add(self.Instance:GetAttributeChangedSignal("Alpha"):Connect(function()
		local alpha = self.Instance:GetAttribute("Alpha") or 0
		updateTargetScales(alpha)
	end))
	updateTargetScales(self.Instance:GetAttribute("Alpha") or 0)
	self.Janitor:Add(RunService.Heartbeat:Connect(function()
		local now = tick()

		for _, v4 in instances do
			local v5 = v2[v4]
			local v6 = vectorsByInstance[v4]
			local v7 = v3[v4]
			local v8 = 1 + math.noise(now * 0.75, v7) * 0.05
			local v9 = v5 ^ 0.5
			local vector = Vector3.new(v6.X * v9 * v8, v6.Y * v5, v6.Z * v9 * v8)
			local lerped = v4.Size:Lerp(vector, 0.15)

			if math.abs(lerped.Y - vector.Y) < 0.01 then
				lerped = vector
			end

			v4.Size = lerped
		end
	end))
end

function v.Stop(p)
	p.Janitor:Destroy()
end

return v