local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DigConfig = require(ReplicatedStorage.Shared.DigConfig)
local GearPlacementGrid = require(ReplicatedStorage.Shared.GearPlacementGrid)
local Targeting = require(script.Parent.Parent.Digging.Targeting)
local PersonalFind = require(script.Parent.Parent.Digging.PersonalFind)
local Effects = require(script.Parent.Effects)
return {
	get = function(p, p2)
		local localPlayer = Players.LocalPlayer
		local character = localPlayer.Character
		local head = character and character:FindFirstChild("Head")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if not (head and humanoid) then
			return nil, false
		end

		local raycastResult, v, v2 = Targeting.get(p2, p, true, true)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = PersonalFind.exclusions()

		if not raycastResult and v and v2 then
			raycastResult = workspace:Raycast(v2, v * 15000, raycastParams)
		end

		if not raycastResult then
			return nil, false
		end

		local runtimeMap = workspace:FindFirstChild("RuntimeMap")
		local child = runtimeMap and runtimeMap:FindFirstChild(DigConfig.MineName)
		local digFrame = child and child:GetAttribute("DigFrame")
		local v3

		if typeof(digFrame) == "CFrame" then
			v3 = GearPlacementGrid.snap(digFrame, raycastResult.Position)
		end

		local v4 = v3 or raycastResult.Position
		local v5 = v4 - head.Position
		local v6

		if typeof(digFrame) == "CFrame" and child ~= nil then
			v6 = raycastResult.Instance:IsDescendantOf(child)

			if v6 then
				if
					raycastResult.Normal.Y >= 0.65
					and raycastResult.Instance:GetAttribute("TNTPlaceable") == true
					and humanoid.Health > 0
					and v5.Magnitude >= 0.1
					and localPlayer:GetAttribute("CurrenciesReady") == true
				then
					v6 = not (localPlayer:GetAttribute("DataResetting") or localPlayer:GetAttribute("DrinkingPotion") or Effects.hasPendingTNT())
				else
					v6 = false
				end
			end
		else
			v6 = false
		end

		local mineCycle = ReplicatedStorage:FindFirstChild("MineCycle")

		if v6 then
			if mineCycle == nil then
				v6 = false
			else
				v6 = not mineCycle:GetAttribute("Resetting")
					and workspace:GetServerTimeNow() < (mineCycle:GetAttribute("ResetAt") or 0)
			end
		end

		if v6 then
			local pointToObjectSpace = digFrame:PointToObjectSpace(raycastResult.Position)

			if
				math.abs(pointToObjectSpace.X) <= DigConfig.Radius
				and math.abs(pointToObjectSpace.Z) <= DigConfig.Radius
				and pointToObjectSpace.Y <= 0.1
			then
				v6 = pointToObjectSpace.Y > -DigConfig.Depth + DigConfig.CellSize
			else
				v6 = false
			end
		end

		if not v6 then
			return v4, v6
		end

		raycastParams.FilterDescendantsInstances = { character }
		local raycastResult2 = workspace:Raycast(head.Position, v5.Unit * (v5.Magnitude + 0.2), raycastParams)

		if
			raycastResult2 == nil
			or raycastResult2.Instance ~= raycastResult.Instance
			or not (raycastResult2.Normal.Y >= 0.65)
		then
			v6 = false
		else
			v6 = (raycastResult2.Position - v4).Magnitude <= 0.75
		end

		return v4, v6
	end
}