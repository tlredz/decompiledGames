return {
	Setup = function()
		local CollectionService = game:GetService("CollectionService")
		local TweenService = game:GetService("TweenService")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local RunService = game:GetService("RunService")
		local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
		local remoteEvent = GetRemoteEvent("ElevatorSequence")
		local Players = game:GetService("Players")
		local localPlayer = Players.LocalPlayer
		local PlayerModule = require(localPlayer.PlayerScripts:WaitForChild("PlayerModule"))
		local controls = PlayerModule:GetControls()
		local sfx = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("LanaApt"):WaitForChild("SFX")
		local currentCamera = workspace.CurrentCamera
		local CameraShaker = require(ReplicatedStorage.Utilities.CameraShaker)
		local Secrets = require(script.Parent.Secrets)

		local function PlaySFX(instance, instance2, p: number, duration: number)
			if not instance then
				return
			end

			local clone = instance:Clone()
			clone.Name = "TEMP_SFX"
			clone.Parent = instance2 and instance2:FindFirstChildWhichIsA("BasePart") or instance2 or sfx

			if p then
				clone:Play()
				task.delay(p - (duration or 0), function()
					if duration then
						TweenService:Create(clone, TweenInfo.new(duration), { Volume = 0 }):Play()
						task.wait(duration)
					end

					clone:Destroy()
				end)
			else
				clone.PlayOnRemove = true
				clone:Destroy()
			end
		end

		local function fn(instance)
			if not instance or instance:GetAttribute("Setup") then
				return
			end

			instance:SetAttribute("Setup", true)

			local function TweenDoor()
				local open = instance:GetAttribute("Open")
				local DOOR_1 = instance:FindFirstChild("DOOR_1")
				local DOOR_2 = instance:FindFirstChild("DOOR_2")

				if not (DOOR_1 and DOOR_2 and (DOOR_1:GetAttribute("OriginalCFrame") and DOOR_2:GetAttribute("OriginalCFrame"))) then
					return
				end

				if open then
					local elevatorDoorOpen = sfx.ElevatorDoorOpen
					local v = instance

					if elevatorDoorOpen then
						local clone = elevatorDoorOpen:Clone()
						clone.Name = "TEMP_SFX"
						clone.Parent = v and v:FindFirstChildWhichIsA("BasePart") or v or sfx
						clone.PlayOnRemove = true
						clone:Destroy()
					end

					TweenService:Create(
						DOOR_1,
						TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
						{
							CFrame = DOOR_1:GetAttribute("OriginalCFrame") * CFrame.new(0, 0, -4.875)
						}
					):Play()
					TweenService:Create(
						DOOR_2,
						TweenInfo.new(2.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0.3),
						{
							CFrame = DOOR_2:GetAttribute("OriginalCFrame") * CFrame.new(0, 0, -2.4375)
						}
					):Play()
				else
					local elevatorDoorOpen = sfx.ElevatorDoorOpen
					local v = instance

					if elevatorDoorOpen then
						local clone = elevatorDoorOpen:Clone()
						clone.Name = "TEMP_SFX"
						clone.Parent = v and v:FindFirstChildWhichIsA("BasePart") or v or sfx
						clone.PlayOnRemove = true
						clone:Destroy()
					end

					TweenService:Create(
						DOOR_1,
						TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
						{
							CFrame = DOOR_1:GetAttribute("OriginalCFrame")
						}
					):Play()
					TweenService:Create(
						DOOR_2,
						TweenInfo.new(2.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0.3),
						{
							CFrame = DOOR_2:GetAttribute("OriginalCFrame")
						}
					):Play()
				end
			end

			instance:GetAttributeChangedSignal("Open"):Connect(TweenDoor)
		end

		local heartbeatConnection = nil

		for _, v in CollectionService:GetTagged("Elevator_Door") do
			fn(v)
		end

		CollectionService:GetInstanceAddedSignal("Elevator_Door"):Connect(function(p)
			fn(p)
		end)
		remoteEvent.OnClientEvent:Connect(function(p: string)
			local character = localPlayer.Character
			local humanoid = character and character:FindFirstChild("Humanoid")

			if not (character and humanoid) then
				return
			end

			local vector = nil

			if heartbeatConnection then
				heartbeatConnection:Disconnect()
			end

			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				if not (localPlayer and localPlayer:GetAttribute("InElevator")) then
					heartbeatConnection:Disconnect()
				end

				local character2 = localPlayer.Character

				if not character2 or character2.Parent == nil then
					return
				end

				local humanoidRootPart = character2:FindFirstChild("HumanoidRootPart")

				if not (humanoidRootPart and vector) then
					return
				end

				vector = Vector3.new(vector.X, humanoidRootPart.Position.Y, vector.Z)
				local cframe = CFrame.new(character2.HumanoidRootPart.Position, vector)
				character2.HumanoidRootPart.CFrame = character2.HumanoidRootPart.CFrame:Lerp(cframe, dt * 4)
			end)
			local BOTTOM_FLOOR = workspace["! Maps"].Lobby:WaitForChild("BOTTOM_FLOOR")
			local TOP_FLOOR = workspace:WaitForChild("Freeplay"):WaitForChild("LanasApartment"):WaitForChild("ELEVATOR"):WaitForChild("TOP_FLOOR")
			local v

			if p == "TOP" then
				v = TOP_FLOOR
			elseif p == "BOTTOM" then
				v = BOTTOM_FLOOR
			end

			if p == "TOP" then
				TOP_FLOOR = BOTTOM_FLOOR
			elseif p ~= "BOTTOM" then
				TOP_FLOOR = nil
			end

			if not (v and TOP_FLOOR) then
				return
			end

			local cframe = currentCamera.CFrame
			local v2 = cframe.p - character.Head.Position
			currentCamera.CameraType = Enum.CameraType.Scriptable
			TweenService:Create(currentCamera, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				CFrame = v.OUTSIDE_CAMERA.CFrame
			}):Play()
			local beep = sfx.Beep
			local door = v.Door

			if beep then
				local clone = beep:Clone()
				clone.Name = "TEMP_SFX"
				clone.Parent = door and door:FindFirstChildWhichIsA("BasePart") or door or sfx
				clone.PlayOnRemove = true
				clone:Destroy()
			end

			v.Door:SetAttribute("Open", true)
			controls:Disable()
			humanoid:MoveTo(v.DOOR_NODE.Position)
			task.wait(2.4)
			humanoid:MoveTo(v.ENTER_POS.Position)
			task.wait(1)
			vector = v.EXIT_POS.Position
			task.wait(0.25)
			v.Door:SetAttribute("Open", false)
			task.wait(2.4)
			vector = nil
			local movingElevator = sfx.MovingElevator

			if movingElevator then
				local clone = movingElevator:Clone()
				clone.Name = "TEMP_SFX"
				clone.Parent = sfx
				clone:Play()
				local v3 = 1
				task.delay(4.5, function()
					if v3 then
						TweenService:Create(clone, TweenInfo.new(v3), { Volume = 0 }):Play()
						task.wait(v3)
					end

					clone:Destroy()
				end)
			end

			task.wait(0.5)
			currentCamera.CFrame = TOP_FLOOR.INSIDE_CAMERA.CFrame
			Secrets.ResetSecret()
			local v3 = CameraShaker.new(Enum.RenderPriority.Camera.Value + 1, function(cframe2: CFrame)
				workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * cframe2
			end)
			v3:Start()
			v3:ShakeSustain(CameraShaker.Presets.ElevatorRide)
			task.wait(4)
			v3:StopSustained(1.25)
			task.wait(1.25)
			local beep2 = sfx.Beep
			local door2 = TOP_FLOOR.Door

			if beep2 then
				local clone = beep2:Clone()
				clone.Name = "TEMP_SFX"
				clone.Parent = door2 and door2:FindFirstChildWhichIsA("BasePart") or door2 or sfx
				clone.PlayOnRemove = true
				clone:Destroy()
			end

			task.wait(0.5)
			TOP_FLOOR.Door:SetAttribute("Open", true)
			currentCamera.CFrame = TOP_FLOOR.OUTSIDE_CAMERA.CFrame
			task.wait(2.4)
			humanoid:MoveTo(TOP_FLOOR.EXIT_POS.Position)
			task.wait(1)
			TOP_FLOOR.Door:SetAttribute("Open", false)
			task.wait(1)
			local v4 = character.Head.Position + v2
			local cframe2 = CFrame.new(v4, v4 + cframe.LookVector)
			TweenService:Create(currentCamera, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				CFrame = cframe2
			}):Play()
			task.wait(1)
			currentCamera.CameraType = Enum.CameraType.Custom
			task.spawn(function()
				if
					localPlayer.Character
					and (localPlayer.Character:GetPivot().Position - TOP_FLOOR.EXIT_POS.Position).Magnitude > 3
				then
					localPlayer.Character:PivotTo(TOP_FLOOR.EXIT_POS.CFrame)
				end
			end)
			controls:Enable()
		end)

		local function SetupPlayer(object) -- 1 equivalent call inferred from this helper
			if object == localPlayer then
				return
			end

			local function UpdatePlayer(player) -- 1 equivalent call inferred from this helper
				if player:GetAttribute("InElevator") then
					if player.Character then
						player.Character.Parent = ReplicatedStorage
					end
				elseif player.Character then
					player.Character.Parent = workspace
				end
			end

			UpdatePlayer(object) -- inferred equivalent call
			object:GetAttributeChangedSignal("InElevator"):Connect(UpdatePlayer)
		end

		for _, v in pairs(Players:GetPlayers()) do
			SetupPlayer(v) -- inferred equivalent call
		end

		Players.PlayerAdded:Connect(SetupPlayer)
	end
}