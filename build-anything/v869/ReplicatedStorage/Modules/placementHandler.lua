local PlacementHandler = {}
PlacementHandler.__index = PlacementHandler
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()
local Blocks = ReplicatedStorage:WaitForChild("Blocks")
local Built = workspace:WaitForChild("Built")
local Baseplate = workspace:WaitForChild("Baseplate")
local v = nil
local child = nil
local clone = nil
local renderSteppedConnection = nil
local cframe = CFrame.new()

local function snapToGrid(x, z) -- 6 equivalent calls inferred from this helper
	return math.round(x / 4) * 4, math.round(z / 4) * 4
end

local function withinDistance(position) -- 2 equivalent calls inferred from this helper
	return ((LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart").Position - position).Magnitude <= 30
end

local function isAlive() -- 2 equivalent calls inferred from this helper
	return (LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):FindFirstChild("Humanoid").Health > 0
end

local function getPlayerFacingAngle() -- 2 equivalent calls inferred from this helper
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return 0
	end

	local _, v2, _ = currentCamera.CFrame:ToEulerAnglesYXZ()
	return math.round(math.deg(v2) / 90) * 90
end

local function calculatePlacementPosition()
	if not (mouse.Target and child) then
		return nil
	end

	local target = mouse.Target
	local v2, v3 = snapToGrid(mouse.Hit.X, mouse.Hit.Z) -- inferred equivalent call

	if target and target:IsDescendantOf(Built) then
		local targetSurface = mouse.TargetSurface
		local vector = nil

		if targetSurface == Enum.NormalId.Top then
			vector = Vector3.new(0, target.Size.Y / 2 + child.Size.Y / 2, 0)
		elseif targetSurface == Enum.NormalId.Bottom then
			vector = Vector3.new(0, -(target.Size.Y / 2 + child.Size.Y / 2), 0)
		elseif targetSurface == Enum.NormalId.Front then
			vector = Vector3.new(0, 0, -(target.Size.Z / 2 + child.Size.Z / 2))
		elseif targetSurface == Enum.NormalId.Back then
			vector = Vector3.new(0, 0, target.Size.Z / 2 + child.Size.Z / 2)
		elseif targetSurface == Enum.NormalId.Left then
			vector = Vector3.new(-(target.Size.X / 2 + child.Size.X / 2), 0, 0)
		elseif targetSurface == Enum.NormalId.Right then
			vector = Vector3.new(target.Size.X / 2 + child.Size.X / 2, 0, 0)
		end

		local vectorToWorldSpace = target.CFrame:VectorToWorldSpace(vector)
		local v4 = target.Position + vectorToWorldSpace
		local v5, v6 = snapToGrid(v4.X, v4.Z) -- inferred equivalent call
		local v7 = select(2, target.CFrame:ToEulerAnglesYXZ())
		return CFrame.new(v5, v4.Y, v6) * cframe * CFrame.Angles(0, v7, 0)
	else
		local vector = Vector3.new(v2, Baseplate.Position.Y + Baseplate.Size.Y / 2 + child.Size.Y / 2, v3)
		local v4, v5 = snapToGrid(vector.X, vector.Z) -- inferred equivalent call
		local playerFacingAngle = getPlayerFacingAngle() -- inferred equivalent call
		return CFrame.new(v4, vector.Y, v5) * cframe * CFrame.Angles(0, math.rad(playerFacingAngle), 0)
	end
end

local function updatePreview()
	if not (clone and child) then
		return
	end

	local target = mouse.Target

	if not target then
		clone.Parent = nil
		return
	end

	if not isAlive() then -- inferred equivalent call
		PlacementHandler:cancel()
		return
	end

	if LocalPlayer.Character and not LocalPlayer.Character:FindFirstChild((tostring(v))) then
		PlacementHandler:cancel()
		return
	end

	local cframe2 = nil

	if target:IsDescendantOf(Built) then
		cframe2 = target.CFrame
	else
		local v2 = calculatePlacementPosition()

		if v2 then
			cframe2 = v2 * CFrame.new(0, -4, 0)
		end
	end

	if not cframe2 then
		clone.Parent = nil
		return
	end

	clone.CFrame = cframe2
	clone.Parent = workspace
	local v2 = calculatePlacementPosition()

	if v2 and withinDistance(v2.Position) then -- inferred equivalent call
		return
	end
end

function PlacementHandler.place(_, object)
	if not (v and child and mouse.Target) then
		return
	end

	local target = mouse.Target;
	(LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
	local v2, v3 = snapToGrid(mouse.Hit.X, mouse.Hit.Z) -- inferred equivalent call
	print(target)
	local v4

	if target and target:IsDescendantOf(Built) then
		local targetSurface = mouse.TargetSurface
		local vector = nil

		if targetSurface == Enum.NormalId.Top then
			vector = Vector3.new(0, target.Size.Y / 2 + child.Size.Y / 2, 0)
		elseif targetSurface == Enum.NormalId.Bottom then
			vector = Vector3.new(0, -(target.Size.Y / 2 + child.Size.Y / 2), 0)
		elseif targetSurface == Enum.NormalId.Front then
			vector = Vector3.new(0, 0, -(target.Size.Z / 2 + child.Size.Z / 2))
		elseif targetSurface == Enum.NormalId.Back then
			vector = Vector3.new(0, 0, target.Size.Z / 2 + child.Size.Z / 2)
		elseif targetSurface == Enum.NormalId.Left then
			vector = Vector3.new(-(target.Size.X / 2 + child.Size.X / 2), 0, 0)
		elseif targetSurface == Enum.NormalId.Right then
			vector = Vector3.new(target.Size.X / 2 + child.Size.X / 2, 0, 0)
		end

		local vectorToWorldSpace = target.CFrame:VectorToWorldSpace(vector)
		local v5 = target.Position + vectorToWorldSpace
		local v6, v7 = snapToGrid(v5.X, v5.Z) -- inferred equivalent call
		local v8 = select(2, target.CFrame:ToEulerAnglesYXZ())
		v4 = CFrame.new(v6, v5.Y, v7) * cframe * CFrame.Angles(0, v8, 0)
	else
		local vector = Vector3.new(v2, Baseplate.Position.Y + Baseplate.Size.Y / 2 + child.Size.Y / 2, v3)
		local v5, v6 = snapToGrid(vector.X, vector.Z) -- inferred equivalent call
		local playerFacingAngle = getPlayerFacingAngle() -- inferred equivalent call
		v4 = CFrame.new(v5, vector.Y, v6) * cframe * CFrame.Angles(0, math.rad(playerFacingAngle), 0)
	end

	if not isAlive() then -- inferred equivalent call
		print("Player is not alive")
	elseif withinDistance(v4.Position) then -- inferred equivalent call
		object:InvokeServer(v, v4, Baseplate)
	else
		print("Too far away to place block!")
	end
end

function PlacementHandler.activate(_, p, _, p2)
	v = p
	child = Blocks:FindFirstChild((tostring(p)))
	Baseplate = p2 or workspace:WaitForChild("Baseplate")

	if not child then
		return
	end

	cframe = child.CFrame - child.CFrame.Position
	local previewBlock = Blocks:FindFirstChild("PreviewBlock")

	if previewBlock then
		clone = previewBlock:Clone()
		renderSteppedConnection = RunService.RenderStepped:Connect(updatePreview)
	end
end

function PlacementHandler:cancel()
	v = nil
	child = nil
	cframe = CFrame.new()
	mouse.TargetFilter = nil

	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	if clone then
		clone:Destroy()
		clone = nil
	end
end

function PlacementHandler.new()
	local v2 = {}
	setmetatable(v2, PlacementHandler)
	v2.grid = 4
	v2.itemlocation = Blocks
	return v2
end

return PlacementHandler