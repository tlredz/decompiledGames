return {
	Setup = function()
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local CollectionService = game:GetService("CollectionService")
		local RunService = game:GetService("RunService")
		local Players = game:GetService("Players")
		local _localPlayer = Players.LocalPlayer
		local lanaApt = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("LanaApt")
		local clones = {}
		local v = {}

		local function PlaySFX(instance, parent)
			if not (instance and parent) then
				return
			end

			print("new ver sound2")
			local clone = instance:Clone()
			clone.Parent = parent
			clone:Play()
			clone.Ended:Wait()
			clone:Destroy()
		end

		local function Setup(instance)
			if not instance then
				return
			end

			CollectionService:RemoveTag(instance, "SwingDoor")
			local clone = instance:Clone()
			clone.Parent = instance.Parent
			task.wait()
			instance:Destroy()

			for _, part in pairs(clone:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end

			local swing = clone:FindFirstChild("Swing")

			if not swing then
				return
			end

			local pivot = swing:GetPivot()
			local rotation = math.rad(swing:GetAttribute("Rotation") or 90)
			clone:SetAttribute("CurrentRotation", rotation)
			v[clone] = {
				start_cf = pivot,
				swing = swing,
				baseRotation = rotation,
				currentAngle = 0,
				wasInRadius = false,
				didPlayClose = true
			}
			table.insert(clones, clone)
		end

		for _, v2 in pairs(CollectionService:GetTagged("SwingDoor")) do
			Setup(v2)
		end

		CollectionService:GetInstanceAddedSignal("SwingDoor"):Connect(function(p)
			Setup(p)
		end)

		local function isPositionInFrontOfCF(start_cf, position) -- 1 equivalent call inferred from this helper
			return start_cf:PointToObjectSpace(position).Z > 0
		end

		local function UpdateDoors(p)
			if #clones <= 0 then
				return
			end

			for _, v2 in pairs(clones) do
				local v3 = v[v2]

				if not v3 then
					continue
				end

				local position = v2.PrimaryPart and v2.PrimaryPart.Position

				if not position then
					continue
				end

				local v4 = 1e999
				local position2 = nil

				for _, v5 in ipairs(Players:GetPlayers()) do
					local character = v5.Character
					local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

					if not humanoidRootPart then
						continue
					end

					local magnitude = (humanoidRootPart.Position - position).Magnitude

					if not (magnitude < v4) then
						continue
					end

					position2 = humanoidRootPart.Position
					v4 = magnitude
				end

				if not position2 then
					continue
				end

				local wasInRadius = v4 < 5

				if wasInRadius and not v3.wasInRadius then
					v3.didPlayClose = false
					local swing = v2:FindFirstChild("Swing")

					if swing then
						local doorOpen = lanaApt.SFX:FindFirstChild("DoorOpen")

						if doorOpen then
							local base = swing:FindFirstChild("Base")
							task.spawn(PlaySFX, doorOpen, base)
						end

						local rotation = math.rad(swing:GetAttribute("Rotation") or 90)
						v2:SetAttribute(
							"CurrentRotation",
							isPositionInFrontOfCF(v3.start_cf, position2) and rotation or -rotation -- inferred equivalent call
						)
					end
				end

				v3.wasInRadius = wasInRadius
				local currentRotation = v2:GetAttribute("CurrentRotation") or v3.baseRotation
				local v5 = wasInRadius and currentRotation or 0
				local v6 = math.min(1, 4 * p)
				v3.currentAngle += (v5 - v3.currentAngle) * v6
				local v7 = math.abs(v3.currentAngle) <= 0.02

				if v5 == 0 and v7 and not v3.didPlayClose then
					v3.didPlayClose = true
					local swing = v2:FindFirstChild("Swing")
					local doorClose = swing and lanaApt.SFX:FindFirstChild("DoorClose")

					if doorClose then
						local base = swing:FindFirstChild("Base")
						task.spawn(PlaySFX, doorClose, base)
					end
				end

				v3.swing:PivotTo(v3.start_cf * CFrame.Angles(0, v3.currentAngle, 0))
			end
		end

		RunService.Heartbeat:Connect(UpdateDoors)
	end
}