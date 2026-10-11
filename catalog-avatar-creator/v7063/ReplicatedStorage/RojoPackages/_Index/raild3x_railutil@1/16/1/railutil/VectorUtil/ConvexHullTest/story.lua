local createVector = vector.create
local parentModule = require(script.Parent.Parent)
local v = math.random(12, 20)
return function(_)
	local currentCamera = workspace.CurrentCamera
	local position = (currentCamera.CFrame + currentCamera.CFrame.LookVector * 20).Position
	local folder = Instance.new("Folder")
	folder.Name = "HullStory"
	folder.Archivable = false
	folder:AddTag("Destroy")
	local part = Instance.new("Part")
	part.Name = "PLATE"
	part.Size = createVector(60, 0.1, 60)
	part.BrickColor = BrickColor.DarkGray()
	part.Transparency = 0.5
	part.Anchored = true
	part.CanCollide = false
	part.Position = position - createVector(0, 1, 0)
	part.Locked = true
	part.Parent = folder

	for _ = 1, v do
		local part2 = Instance.new("Part")
		part2.Name = "PolygonPoint"
		part2.Size = createVector(2, 2, 2)
		part2.CanCollide = false
		part2.Anchored = true
		part2.Transparency = 0
		part2.Position = position + Vector3.new(math.random(-15, 15), 0, math.random(-15, 15))
		part2.Parent = folder
	end

	folder.Parent = workspace
	local model = Instance.new("Model")
	model.Name = "HullEdges"
	model.Parent = folder

	local function generateHull()
		model:ClearAllChildren()
		local total = 0
		local vectors = {}

		for _, child in ipairs(folder:GetChildren()) do
			if child.Name ~= "PolygonPoint" then
				continue
			end

			total += child.Position.Y
			table.insert(vectors, Vector2.new(child.Position.X, child.Position.Z))
		end

		local v2 = total / #vectors
		local convexHullGrahamScan = parentModule.Vector.calculateConvexHullGrahamScan(vectors)

		for i = 1, #convexHullGrahamScan do
			local v3 = i + 1
			local v4 = #convexHullGrahamScan < v3 and 1 or v3
			local vector = Vector3.new(convexHullGrahamScan[v4].X, v2, convexHullGrahamScan[v4].Y)
			local vector2 = Vector3.new(convexHullGrahamScan[i].X, v2, convexHullGrahamScan[i].Y)
			local line = parentModule.Draw.line(tostring(i), vector, vector2)
			line.Locked = true
			line.CanCollide = false
			line.CanQuery = false
			line.Parent = model
		end
	end

	local flag = true

	for _, child in ipairs(folder:GetChildren()) do
		if child.Name == "PolygonPoint" then
			child:GetPropertyChangedSignal("Position"):Connect(function()
				flag = true
			end)
		end
	end

	local thread = task.defer(function()
		while true do
			if flag then
				flag = false
				generateHull()
			end

			task.wait(0.05)
		end
	end)
	return function()
		task.cancel(thread)
		folder:Destroy()
	end
end