local createVector = vector.create
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EggConfig = require(ReplicatedStorage.Shared.EggConfig)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local Equipment = require(ReplicatedStorage2.Shared.Equipment)
local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()
local Targeting = {
	held = function()
		return Equipment.plantableEgg(LocalPlayer.Character)
	end
}

local function valid(raycastResult)
	if not raycastResult or raycastResult.Normal.Y < 0.9 then
		return false
	end

	local parent = raycastResult.Instance.Parent
	local parent2 = parent and parent.Parent

	if parent and parent.Name == "Lawn" and parent2 and parent2:GetAttribute("ClaimedUserId") == LocalPlayer.UserId then
		return math.abs(parent2:GetAttribute("PlotFrame"):PointToObjectSpace(raycastResult.Position).Y) < 0.6
	end

	return false
end

function Targeting.get(p, p2)
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local currentCamera = workspace.CurrentCamera

	if not (humanoidRootPart and currentCamera) then
		return nil
	end

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { character }
	local v = p2 or not p and UserInputService.PreferredInput ~= Enum.PreferredInput.KeyboardAndMouse
	local unitRay

	if p then
		unitRay = currentCamera:ScreenPointToRay(p.X, p.Y)
	elseif v then
		unitRay = currentCamera:ViewportPointToRay(currentCamera.ViewportSize.X / 2, currentCamera.ViewportSize.Y / 2)
	else
		unitRay = mouse.UnitRay
	end

	local raycastResult = workspace:Raycast(unitRay.Origin, unitRay.Direction * 512, raycastParams)

	if not valid(raycastResult) and v then
		raycastResult = workspace:Raycast(
			humanoidRootPart.Position + humanoidRootPart.CFrame.LookVector * 4 + createVector(0, 2, 0),
			createVector(-0, -1, -0) * (EggConfig.ControllerProbeDepth + 4),
			raycastParams
		)
	end

	if valid(raycastResult) then
		return raycastResult.Position
	end

	return nil
end

return Targeting