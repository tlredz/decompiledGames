local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnimalVariants = require(ReplicatedStorage.Shared.AnimalVariants)
local Panel = require(script.Parent.Panel)
local Primitives = require(script.Parent.Primitives)
local PortraitFit = require(script.Parent.PortraitFit)
local cframe = CFrame.lookAt(createVector(0, 0, 0), -(createVector(1, 0.22, 1)).Unit)

local function viewport(parent, clone, camera, zIndex, imageColor)
	local viewportFrame = Instance.new("ViewportFrame")
	local color = Color3.new(0, 0, 0)
	viewportFrame.Name = "Portrait"
	viewportFrame.BackgroundTransparency = 1
	viewportFrame.BackgroundColor3 = color
	viewportFrame.Size = UDim2.fromScale(1, 1)
	viewportFrame.ZIndex = zIndex
	viewportFrame.ImageColor3 = imageColor
	local color2 = Color3.fromRGB(205, 205, 205)
	local color3 = Color3.fromRGB(220, 220, 220)
	viewportFrame.Ambient = color2
	viewportFrame.LightColor = color3
	viewportFrame.LightDirection = createVector(-1, -1, -1)
	viewportFrame.Active = false
	viewportFrame.Interactable = false
	viewportFrame.Selectable = false
	viewportFrame.CurrentCamera = camera
	viewportFrame.Parent = parent
	clone.Parent = viewportFrame
	return viewportFrame
end

local function render(parent, folder, p, value)
	local zIndex = parent.ZIndex
	local cframe2 = CFrame.Angles(0, value or 0, 0) * cframe
	local clone = folder:Clone()
	local objectSpace = clone:GetBoundingBox():ToObjectSpace(clone:GetPivot())
	clone:PivotTo(CFrame.Angles(0, 3.141592653589793, 0) * objectSpace)
	local v = {}

	for _, descendant in clone:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false

			if descendant.Transparency < 1 then
				for i = -1, 1, 2 do
					for j = -1, 1, 2 do
						for k = -1, 1, 2 do
							table.insert(
								v,
								cframe2:PointToObjectSpace((descendant.CFrame:PointToWorldSpace(descendant.Size * Vector3.new(i, j, k) / 2)))
							)
						end
					end
				end
			end
		elseif
			descendant:IsA("LuaSourceContainer")
			or descendant:IsA("AnimationController")
			or descendant:IsA("Humanoid")
		then
			descendant:Destroy()
		end
	end

	local v2 = folder:GetAttribute("Titanic") and 1.3 or folder:GetAttribute("Huge") and 1.15 or 1
	local camera = Instance.new("Camera")
	local fieldOfView = math.deg(math.atan(0.2679491924311227 / v2) * 2)
	local vertical = Enum.FieldOfViewMode.Vertical
	camera.FieldOfView = fieldOfView
	camera.FieldOfViewMode = vertical
	camera.Parent = parent
	local v3 = {}

	if p then
		for _, offset in {
			Vector2.new(-1, -1),
			Vector2.new(1, -1),
			Vector2.new(-1, 1),
			Vector2.new(1, 1)
		} do
			table.insert(v3, {
				View = viewport(parent, clone:Clone(), camera, zIndex, Color3.new(0, 0, 0)),
				Offset = offset
			})
		end
	end

	local viewport2 = viewport
	local v4 = zIndex + 1
	local v5

	if p then
		v5 = Color3.new(1, 1, 1)
	else
		v5 = Color3.new(0, 0, 0)
	end

	local v5_2 = viewport2(parent, clone, camera, v4, v5)
	v5_2.ImageTransparency = p and 0 or 0.55

	local function resize()
		local absoluteSize = parent.AbsoluteSize

		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end

		local v6 = absoluteSize.X / absoluteSize.Y
		local solve = PortraitFit.solve(v, v6, 30, 0.9)
		camera.CFrame = cframe2 * CFrame.new(solve.X, solve.Y, solve.Z)

		for _, v7 in v3 do
			v7.View.Position = UDim2.fromScale(v7.Offset.X * 0.016 / v6, v7.Offset.Y * 0.016)
		end
	end

	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
end

return {
	mount = function(p, p2, p3, value, p4, callback)
		local fullFrame = Primitives.fullFrame("PortraitMount", p, p.ZIndex + 1)
		local label = Panel.label({
			Parent = fullFrame,
			Text = "...",
			ZIndex = fullFrame.ZIndex + 2,
			StrokeColor = Color3.new(0, 0, 0),
			StrokeThickness = 0.065
		})
		local connections = {}
		local v = true
		local v2 = false
		local v3 = false
		local folder = nil

		local function disconnect() -- 2 equivalent calls inferred from this helper
			for _, connection in connections do
				connection:Disconnect()
			end

			table.clear(connections)
		end

		fullFrame.Destroying:Once(function()
			v = false
			disconnect() -- inferred equivalent call
		end)
		task.spawn(function()
			local animalTemplates = ReplicatedStorage:WaitForChild("AnimalTemplates", 10)

			if not (v and animalTemplates) then
				return
			end

			local fn

			local function queue()
				if v3 or v2 or not v then
					return
				end

				v3 = true
				task.defer(function()
					v3 = false

					if v and not v2 then
						fn()
					end
				end)
			end

			fn = function()
				local child = animalTemplates:FindFirstChild(AnimalVariants.templateKey(p2, value or "Default"))

				if not child then
					return
				end

				if folder ~= child then
					folder = child
					table.insert(connections, folder:GetAttributeChangedSignal("DescendantCount"):Connect(queue))
				end

				local descendantCount = folder:GetAttribute("DescendantCount")

				if not descendantCount or #folder:GetDescendants() < descendantCount then
					return
				end

				v2 = true
				disconnect() -- inferred equivalent call

				local function build() -- 1 equivalent call inferred from this helper
					if not v then
						return false
					end

					label:Destroy()
					render(fullFrame, folder, p3, p4)
					return true
				end

				if callback then
					callback(build)
					return
				end

				build() -- inferred equivalent call
			end

			table.insert(connections, animalTemplates.DescendantAdded:Connect(queue))
			fn()
		end)
		return fullFrame
	end
}