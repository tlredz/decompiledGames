local createVector = vector.create
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local Menu = require(script.Parent.Parent.UI.Menu)
local Hud = require(script.Parent.Parent.BottomCutscene.Hud)
local PersonalFind = require(script.Parent.Parent.Digging.PersonalFind)
local Session = {}
local v = nil

function Session.stop()
	if v then
		v.finish()
	end
end

function Session.finds(finds)
	if v then
		v.Finds = finds
	end
end

function Session.play(p, p2, onCharacterRemoving)
	Session.stop()
	local localPlayer = Players.LocalPlayer
	local currentCamera = workspace.CurrentCamera

	if not currentCamera or currentCamera.CameraType == Enum.CameraType.Scriptable then
		return false
	end

	local v2 = {
		Type = currentCamera.CameraType,
		Subject = currentCamera.CameraSubject,
		Frame = currentCamera.CFrame,
		Focus = currentCamera.Focus,
		Icon = UserInputService.MouseIconEnabled
	}
	local v3 = { Dismissible = false, Finds = nil }
	local connections = {}
	local v4 = nil
	local flag = false
	local flag2 = false
	local v5 = nil

	local function finish()
		if flag then
			return
		end

		flag = true

		for _, connection in connections do
			connection:Disconnect()
		end

		RunService:UnbindFromRenderStep("NewPlayerWatchCamera")
		ContextActionService:UnbindAction("NewPlayerWatchMovement")
		Menu.release(v3)
		v = nil

		if flag2 then
			localPlayer:SetAttribute("WatchSpectating", nil)
			PersonalFind.stopObserving()

			if v4 then
				v4()
			end

			local currentCamera2 = workspace.CurrentCamera

			if currentCamera2 then
				local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")

				if v2.Subject and v2.Subject.Parent then
					humanoid = v2.Subject
				end

				currentCamera2.CameraSubject = humanoid
				currentCamera2.CameraType = v2.Type

				if currentCamera2 == currentCamera then
					local frame = v2.Frame
					local focus = v2.Focus
					currentCamera2.CFrame = frame
					currentCamera2.Focus = focus
				end
			end

			local v6 = UserInputService
			local v7 = UserInputService
			local default = Enum.MouseBehavior.Default
			local icon = v2.Icon
			v6.MouseBehavior = default
			v7.MouseIconEnabled = icon
		end
	end

	v3.finish = finish
	v3.Hide = onCharacterRemoving

	if not Menu.acquire(v3) then
		return false
	end

	v = v3
	local success, result = xpcall(function()
		flag2 = true
		localPlayer:SetAttribute("WatchSpectating", true)
		v4 = Hud.hide(localPlayer.PlayerGui, p2.Gui)
		local v6 = UserInputService
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		v6.MouseIconEnabled = true
		ContextActionService:BindActionAtPriority("NewPlayerWatchMovement", function()
			return Enum.ContextActionResult.Sink
		end, false, 5000, table.unpack(Enum.PlayerActions:GetEnumItems()))
		table.insert(connections, localPlayer.CharacterRemoving:Connect(onCharacterRemoving))
		table.insert(connections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(onCharacterRemoving))
		RunService:BindToRenderStep("NewPlayerWatchCamera", Enum.RenderPriority.Camera.Value - 1, function()
			local success, result = xpcall(function()
				local playerByUserId = Players:GetPlayerByUserId(p)
				local character = playerByUserId and playerByUserId.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

				if humanoidRootPart and humanoid and humanoid.Health > 0 then
					local v7 = currentCamera
					currentCamera.CameraType = Enum.CameraType.Custom
					v7.CameraSubject = humanoid

					if v5 ~= humanoid then
						currentCamera.CFrame = CFrame.lookAt(
							humanoidRootPart.Position + createVector(0, 8, 16),
							humanoidRootPart.Position + createVector(0, 2, 0)
						)
						v5 = humanoid
					end
				else
					currentCamera.CameraType = Enum.CameraType.Scriptable
				end

				local humanoid2 = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")

				if humanoid2 then
					humanoid2:Move(createVector(0, 0, 0), false)
					humanoid2.Jump = false
				end
			end, debug.traceback)

			if not success then
				finish()
				onCharacterRemoving()
				warn(`Spectating stopped safely: {result}`)
			end
		end)
		local total = 0
		table.insert(connections, RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total < 0.25 then
				return
			end

			total = 0
			PersonalFind.observe(v3.Finds)
		end))
	end, debug.traceback)

	if success then
		return true
	end

	finish()
	warn(`Could not start spectating: {result}`)
	return false
end

return Session