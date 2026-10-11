local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local DigConfig = require(ReplicatedStorage.Shared.DigConfig)
local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()
local Targeting = {}
local PersonalFind = require(script.Parent.PersonalFind)

local function getMine() -- 3 equivalent calls inferred from this helper
	local runtimeMap = workspace:FindFirstChild("RuntimeMap")
	return runtimeMap and runtimeMap:FindFirstChild(DigConfig.MineName)
end

local function boundaryHit(p) -- 2 equivalent calls inferred from this helper
	local mine = getMine() -- inferred equivalent call
	local parent = p and mine and p.Instance.Parent

	if parent then
		if p.Instance:GetAttribute("MineBoundary") == true then
			parent = p.Instance:IsDescendantOf(mine)
		else
			parent = false
		end
	end

	return parent
end

local function validHit(p, head, p2, p3)
	if not p or not p3 and (p.Position - head.Position).Magnitude > DigConfig.Reach then
		return false
	end

	if p2 and boundaryHit(p) then -- inferred equivalent call
		return true
	end

	local mine = getMine() -- inferred equivalent call
	local parent = p and mine and p.Instance.Parent

	if parent then
		if p.Instance:GetAttribute("Diggable") == true then
			parent = PersonalFind.owns(p.Instance) or p.Instance:IsDescendantOf(mine)
		else
			parent = false
		end
	end

	return parent
end

function Targeting.confirm(data, p)
	local character = LocalPlayer.Character
	local head = character and character:FindFirstChild("Head")
	local currentCamera = workspace.CurrentCamera

	if not (head and currentCamera and validHit(data, head, p)) then
		return nil
	end

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = PersonalFind.exclusions()
	local position = currentCamera.CFrame.Position
	local raycastResult = workspace:Raycast(position, data.Position - data.Normal * 0.05 - position, raycastParams)

	if raycastResult and raycastResult.Instance == data.Instance and validHit(raycastResult, head, p) then
		return raycastResult
	end

	return nil
end

function Targeting.get(p, p2, p3, p4)
	local character = LocalPlayer.Character
	local head = character and character:FindFirstChild("Head")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local currentCamera = workspace.CurrentCamera

	if not (head and humanoidRootPart and currentCamera) then
		return nil
	end

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = PersonalFind.exclusions()
	local v = not p2 and (p or UserInputService.PreferredInput ~= Enum.PreferredInput.KeyboardAndMouse)
	local unitRay

	if p2 then
		unitRay = currentCamera:ScreenPointToRay(p2.X, p2.Y)
	elseif v then
		unitRay = currentCamera:ViewportPointToRay(currentCamera.ViewportSize.X / 2, currentCamera.ViewportSize.Y / 2)
	else
		unitRay = mouse.UnitRay
	end

	local direction = unitRay.Direction
	local origin = unitRay.Origin
	local raycastResult = workspace:Raycast(unitRay.Origin, unitRay.Direction * 15000, raycastParams)

	if not validHit(raycastResult, head, p3, p4) and v and not boundaryHit(raycastResult) then -- inferred equivalent call
		origin = humanoidRootPart.Position + humanoidRootPart.CFrame.LookVector * 3 + createVector(0, 2, 0)
		direction = createVector(0, -1, 0)
		raycastResult = workspace:Raycast(origin, direction * 16, raycastParams)
	end

	if validHit(raycastResult, head, p3, p4) then
		return raycastResult, direction, origin
	end

	return nil, direction, origin
end

function Targeting.depth()
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local mine = getMine() -- inferred equivalent call
	local digFrame = mine and mine:GetAttribute("DigFrame")

	if not humanoidRootPart or typeof(digFrame) ~= "CFrame" then
		return nil
	end

	local pointToObjectSpace = digFrame:PointToObjectSpace(humanoidRootPart.Position)

	if
		math.abs(pointToObjectSpace.X) <= DigConfig.Radius + 2
		and math.abs(pointToObjectSpace.Z) <= DigConfig.Radius + 2
	then
		return (math.max(0, -pointToObjectSpace.Y))
	end

	return nil
end

function Targeting.isUnderground(p)
	local depth = Targeting.depth()
	return depth ~= nil and (p or DigConfig.UndergroundUiDepth) < depth
end

return Targeting