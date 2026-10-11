local createVector = vector.create
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Menu = require(script.Parent.Parent.UI.Menu)
local Selection = require(script.Parent.Parent.UI.Menu.Selection)
local Audio = require(script.Parent.Parent.Audio)
local Timeline = require(script.Parent.Timeline)
local Scene = require(script.Parent.Scene)
local View = require(script.Parent.View)
local Hud = require(script.Parent.Hud)
local ControllerCrosshair = require(script.Parent.Parent.Digging.ControllerCrosshair)
local v = nil
local Session = {}

function Session.stop()
	if v then
		v:Hide()
	end
end

function Session.play(instance, p)
	local localPlayer = Players.LocalPlayer
	local currentCamera = workspace.CurrentCamera
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	local humanoid = instance:FindFirstChildOfClass("Humanoid")

	if
		v
		or not currentCamera
		or currentCamera.CameraType == Enum.CameraType.Scriptable
		or not humanoidRootPart
		or not humanoid
		or humanoid.Health <= 0
		or GuiService.MenuIsOpen
		or UserInputService:GetFocusedTextBox()
		or Menu.isAnyOpen()
	then
		return false
	end

	local v2 = {
		Type = currentCamera.CameraType,
		Frame = currentCamera.CFrame,
		Focus = currentCamera.Focus,
		Subject = currentCamera.CameraSubject,
		Fov = currentCamera.FieldOfView,
		FovMode = currentCamera.FieldOfViewMode,
		Position = humanoidRootPart.Position,
		Icon = ControllerCrosshair.getNativeCursorEnabled(),
		Selected = GuiService.SelectedObject
	}
	local v3 = { Dismissible = false }
	local instances = {}
	local connections = {}
	local v4 = nil
	local v5 = nil
	local v6 = nil
	local flag = false
	local flag2 = false
	local v7 = false

	local function finish()
		if flag then
			return
		end

		flag = true

		for _, connection in connections do
			connection:Disconnect()
		end

		RunService:UnbindFromRenderStep("DivineDepthCamera")
		ContextActionService:UnbindAction("DivineDepthMovement")
		ContextActionService:UnbindAction("DivineDepthContinue")
		Menu.release(v3)
		v = nil

		if flag2 then
			local v8 = UserInputService
			local v9 = UserInputService
			local default = Enum.MouseBehavior.Default
			local icon = v2.Icon
			v8.MouseBehavior = default
			v9.MouseIconEnabled = icon

			if workspace.CurrentCamera == currentCamera and currentCamera.CameraType == Enum.CameraType.Scriptable then
				local character = localPlayer.Character
				local humanoid2 = character and character:FindFirstChildOfClass("Humanoid")
				local v10 = (character ~= instance or not humanoidRootPart.Parent) and createVector(0, 0, 0)
					or humanoidRootPart.Position - v2.Position
				local v11 = currentCamera
				local v12 = currentCamera
				local cframe = v2.Frame + v10
				local focus = v2.Focus + v10
				v11.CFrame = cframe
				v12.Focus = focus
				local v13 = currentCamera
				local v14 = currentCamera
				local fovMode = v2.FovMode
				local fov = v2.Fov
				v13.FieldOfViewMode = fovMode
				v14.FieldOfView = fov

				if character == instance and v2.Subject and v2.Subject.Parent then
					humanoid2 = v2.Subject
				end

				if humanoid2 then
					currentCamera.CameraSubject = humanoid2
				end

				currentCamera.CameraType = v2.Type
			end
		end

		if v5 then
			v5:Destroy()
		end

		if v6 then
			v6()
		end

		if v4 then
			v4:Destroy()
		end

		for _, v8 in instances do
			v8:Destroy()
		end

		if v2.Selected and v2.Selected.Parent and not GuiService.MenuIsOpen then
			GuiService.SelectedObject = v2.Selected
		end
	end

	local function proceed()
		if v7 and not GuiService.MenuIsOpen then
			finish()
		end
	end

	v3.Hide = finish

	if not Menu.acquire(v3) then
		return false
	end

	v = v3

	local function create(className, parent) -- 2 equivalent calls inferred from this helper
		local instance2 = Instance.new(className)
		table.insert(instances, instance2)
		instance2.Parent = parent
		return instance2
	end

	local function valid() -- 1 equivalent call inferred from this helper
		local parent

		if localPlayer.Character == instance then
			parent = instance.Parent and humanoidRootPart.Parent

			if parent then
				if humanoid.Health > 0 then
					parent = p.Parent

					if parent then
						if
							workspace.CurrentCamera == currentCamera
							and currentCamera.CameraType == Enum.CameraType.Scriptable
						then
							parent = (humanoidRootPart.Position - v2.Position).Magnitude < 12
						else
							parent = false
						end
					end
				else
					parent = false
				end
			end
		else
			parent = false
		end

		return parent
	end

	local success, result = xpcall(function()
		local instance2 = create("ScreenGui", localPlayer:FindFirstChildOfClass("PlayerGui")) -- inferred equivalent call
		assert(instance2.Parent, "PlayerGui is not ready")
		v4 = View.new(instance2, proceed)
		v6 = Hud.hide(instance2.Parent, instance2)
		GuiService.SelectedObject = nil
		v5 = Selection.new(instance2, v4.Continue.Root)
		local source = create("Model", workspace) -- inferred equivalent call
		source.Name = "LocalDivineDepthReveal"
		local v8 = Scene.new(source, instance)
		flag2 = true
		local v9 = currentCamera
		local v10 = currentCamera
		local scriptable = Enum.CameraType.Scriptable
		local vertical = Enum.FieldOfViewMode.Vertical
		v9.CameraType = scriptable
		v10.FieldOfViewMode = vertical
		local v11 = UserInputService
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		v11.MouseIconEnabled = true
		ContextActionService:BindActionAtPriority("DivineDepthMovement", function()
			return Enum.ContextActionResult.Sink
		end, false, 5000, table.unpack(Enum.PlayerActions:GetEnumItems()))
		table.insert(connections, humanoid.Died:Connect(finish))
		table.insert(connections, instance.AncestryChanged:Connect(function()
			if not instance.Parent then
				finish()
			end
		end))
		table.insert(connections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(finish))
		table.insert(connections, GuiService:GetPropertyChangedSignal("MenuIsOpen"):Connect(function()
			if v7 and not GuiService.MenuIsOpen then
				v5:Select(v4.Continue.Root)
			end
		end))
		local lastTime = os.clock()
		local v12 = false
		Audio.play("Unlock", { Volume = 0.9, Source = source })
		RunService:BindToRenderStep("DivineDepthCamera", Enum.RenderPriority.Character.Value + 1, function()
			local success, result = xpcall(function()
				local v13 = os.clock() - lastTime

				if not valid() then -- inferred equivalent call
					finish()
					return
				end

				humanoid:Move(createVector(0, 0, 0), false)
				humanoid.Jump = false
				v8:Update(v13, currentCamera)
				v4:Update(v13)

				if not v7 and Timeline.Duration <= v13 then
					v7 = true
					v4:ShowContinue()

					if not GuiService.MenuIsOpen then
						v5:Select(v4.Continue.Root)
					end

					ContextActionService:BindActionAtPriority("DivineDepthContinue", function(_, p2)
						if p2 == Enum.UserInputState.Begin and v7 and not GuiService.MenuIsOpen then
							finish()
						end

						if GuiService.MenuIsOpen then
							return Enum.ContextActionResult.Pass
						end

						return Enum.ContextActionResult.Sink
					end, false, 5100, Enum.KeyCode.ButtonA)
				end

				if not v12 and v13 >= 4.25 then
					v12 = true
					Audio.play("LegendaryFind", { Volume = 0.9, Source = source })
				end
			end, debug.traceback)

			if not success then
				finish()
				warn(`Divine depth cutscene stopped safely: {result}`)
			end
		end)
	end, debug.traceback)

	if success then
		return true
	end

	finish()
	warn(`Could not start the divine depth cutscene: {result}`)
	return false
end

return Session