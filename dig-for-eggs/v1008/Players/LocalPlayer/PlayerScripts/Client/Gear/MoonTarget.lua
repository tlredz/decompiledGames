local createVector = vector.create
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local MoonTotemConfig = require(Shared.MoonTotemConfig)
local GearConfig = require(Shared.GearConfig)
local PlotUpgradeConfig = require(Shared.PlotUpgradeConfig)
return {
	get = function(p, p2)
		local localPlayer = Players.LocalPlayer
		local currentCamera = workspace.CurrentCamera
		local humanoidRootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		local assignedPlotIndex = localPlayer:GetAttribute("AssignedPlotIndex")
		local runtimeMap = workspace:FindFirstChild("RuntimeMap")
		local plots = runtimeMap and runtimeMap:FindFirstChild("Plots")
		local child

		if type(assignedPlotIndex) == "number" then
			child = plots and plots:FindFirstChild(string.format("Plot%02d", assignedPlotIndex))
		else
			child = false
		end

		local lawn = child and child:FindFirstChild("Lawn")

		if
			not currentCamera
			or not humanoidRootPart
			or not lawn
			or child:GetAttribute("ClaimedUserId") ~= localPlayer.UserId
		then
			return nil
		end

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.FilterDescendantsInstances = { lawn }
		local v = not p and (p2 or UserInputService.PreferredInput ~= Enum.PreferredInput.KeyboardAndMouse)
		local unitRay

		if p then
			unitRay = currentCamera:ScreenPointToRay(p.X, p.Y)
		elseif v then
			unitRay = currentCamera:ViewportPointToRay(
				currentCamera.ViewportSize.X / 2,
				currentCamera.ViewportSize.Y / 2
			)
		else
			unitRay = localPlayer:GetMouse().UnitRay
		end

		local raycastResult = workspace:Raycast(unitRay.Origin, unitRay.Direction * 15000, raycastParams)

		if
			v
			and (not raycastResult or (raycastResult.Position - humanoidRootPart.Position).Magnitude > GearConfig.Reach)
		then
			raycastResult = workspace:Raycast(
				humanoidRootPart.Position + humanoidRootPart.CFrame.LookVector * 4 + createVector(0, 2, 0),
				createVector(-0, -16, -0),
				raycastParams
			)
		end

		if
			not raycastResult
			or raycastResult.Normal.Y < 0.9
			or (raycastResult.Position - humanoidRootPart.Position).Magnitude > GearConfig.Reach
		then
			return nil
		end

		local plotFrame = child:GetAttribute("PlotFrame")
		local plotSize = child:GetAttribute("PlotSize")

		if typeof(plotFrame) ~= "CFrame" or type(plotSize) ~= "number" then
			return nil
		end

		local pointToObjectSpace = plotFrame:PointToObjectSpace(raycastResult.Position)
		local bounds = PlotUpgradeConfig.bounds(plotSize, MoonTotemConfig.Footprint)

		if
			pointToObjectSpace.X < bounds.x0
			or pointToObjectSpace.X > bounds.x1
			or pointToObjectSpace.Z < bounds.z0
			or pointToObjectSpace.Z > bounds.z1
		then
			return nil
		end

		return raycastResult.Position
	end
}