if not workspace:GetAttribute("ServerType") then
	workspace:GetAttributeChangedSignal("ServerType"):Wait()
end

if workspace:GetAttribute("ServerType") == "Showdown" then
	return
end

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local renderRadius = 29
local RenderStorage = ReplicatedStorage.RenderStorage
local LowQualityRender = ReplicatedStorage.LowQualityRender
local items = workspace:WaitForChild("Equippables"):WaitForChild("Items")
local RenderReference = ReplicatedStorage.Assets.RenderReference
local LocalPlayer = Players.LocalPlayer
local Octree = require(script.Octree)
local v = Octree.new()
local v2 = false
local v3 = {}

local function LoadMesh(parent) -- 3 equivalent calls inferred from this helper
	if v3[parent].loaded == true then
		return
	end

	v3[parent].loaded = true

	if v3[parent].loadModel.Parent ~= parent then
		v3[parent].loadModel.Parent = parent
	end

	if v3[parent].offloadModel then
		v3[parent].offloadModel.Parent = nil
	end
end

local function OffLoadMesh(k) -- 1 equivalent call inferred from this helper
	if v3[k].loaded == false then
		return
	end

	v3[k].loaded = false
	v3[k].loadModel.Parent = nil

	if v3[k].offloadModel then
		v3[k].offloadModel.Parent = workspace
	end
end

local function unregisterItem(model) -- 1 equivalent call inferred from this helper
	if v3[model] and v3[model].offloadModel then
		v3[model].offloadModel:Destroy()
	end

	v3[model] = nil
end

local function registerItem(model)
	if not model:IsA("Model") then
		warn(model)
		return
	end

	if not model:FindFirstChild("LoadedVersion") then
		print("no loadedversion", model)
		return
	end

	if model:FindFirstChild("IGNORE") then
		return
	end

	if v3[model] then
		print("already meshdata", model)
		return
	end

	if not LocalPlayer.Character then
		LocalPlayer.CharacterAdded:Wait():WaitForChild("HumanoidRootPart")
	end

	task.defer(function()
		v:CreateNode(model:WaitForChild("Interact").Position, model)
		local loadModel = model.LoadedVersion.Value
		local v4 = LowQualityRender:FindFirstChild(model.Name)

		if not v4 then
			v4 = Instance.new("Model")

			for _, part in loadModel:GetDescendants() do
				if not (part:IsA("BasePart") or part:IsA("MeshPart")) or part.Transparency >= 0.5 then
					continue
				end

				local part2 = Instance.new("Part")
				part2.Size = part.Size
				part2.Color = part.Color
				part2.Anchored = true
				part2.CanQuery = false
				part2.CanCollide = false
				part2.FrontSurface = Enum.SurfaceType.Smooth
				part2.BottomSurface = Enum.SurfaceType.Smooth
				part2.TopSurface = Enum.SurfaceType.Smooth
				part2.LeftSurface = Enum.SurfaceType.Smooth
				part2.RightSurface = Enum.SurfaceType.Smooth
				part2.BackSurface = Enum.SurfaceType.Smooth
				part2.CFrame = part.CFrame
				part2.Parent = v4
			end
		end

		v4.Parent = workspace
		v3[model] = {
			loaded = false,
			loadModel = loadModel,
			offloadModel = v4,
			defaultCF = loadModel:GetPivot()
		}
		LoadMesh(model) -- inferred equivalent call
	end)
	local forceRenderChangedConnection = model:GetAttributeChangedSignal("ForceRender"):Connect(function()
		if model:GetAttribute("ForceRender") then
			LoadMesh(model) -- inferred equivalent call
		end
	end)
	model.AncestryChanged:Connect(function()
		if model.Parent == nil and forceRenderChangedConnection then
			forceRenderChangedConnection:Disconnect()
			forceRenderChangedConnection = nil
			unregisterItem(model) -- inferred equivalent call
		end
	end)
end

if not items:GetAttribute("Ready") then
	items:GetAttributeChangedSignal("Ready"):Wait()
end

task.wait()
local lastTime = os.clock()

for _, child in items:GetChildren() do
	registerItem(child)
end

items.ChildAdded:Connect(function(child)
	registerItem(child)
end)
local _ = os.clock() - lastTime
local position = vector.create(0, 0, 0)

local function Render()
	position = LocalPlayer.Character
		and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		and LocalPlayer.Character.HumanoidRootPart.Position

	if not position then
		warn("LastPosition not found")
		return
	end

	renderRadius = LocalPlayer:GetAttribute("RenderRadius") or renderRadius
	local nearest = v:GetNearest(position, renderRadius)
	local v4 = {}

	for _, v5 in nearest do
		table.insert(v4, v5.Object)
	end

	for k, _ in v3 do
		if table.find(v4, k) or k:GetAttribute("ForceRender") then
			LoadMesh(k) -- inferred equivalent call
		else
			OffLoadMesh(k) -- inferred equivalent call
		end
	end
end

LocalPlayer:GetAttributeChangedSignal("RenderRadius"):Connect(Render)
CollectionService:GetInstanceAddedSignal("ItemOfWeek"):Connect(function(parent)
	v2 = true
	registerItem(parent)
end)
CollectionService:GetInstanceRemovedSignal("ItemOfWeek"):Connect(function(_) end)

while task.wait(0.1) do
	if not (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) then
		continue
	end

	if (position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude >= 5 or v2 then
		v2 = v2 and false
		Render()
	else
		task.wait(0.5)
	end
end