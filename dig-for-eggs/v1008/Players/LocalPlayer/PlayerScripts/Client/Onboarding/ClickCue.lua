local createVector = vector.create
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Menu = require(script.Parent.Parent.UI.Menu)
local GuideTargets = require(script.Parent.Parent.UI.GuideTargets)
local ClickCueView = require(script.Parent.ClickCueView)
return {
	new = function(instance)
		local localPlayer = Players.LocalPlayer
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "TutorialClickCue"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 21
		local none = Enum.ScreenInsets.None
		screenGui.IgnoreGuiInset = true
		screenGui.ScreenInsets = none
		screenGui.Parent = instance.Parent
		local v = ClickCueView.new(screenGui)
		local v2 = nil
		local v3 = 0
		local flag = false

		local function hide() -- 3 equivalent calls inferred from this helper
			v.Root.Visible = false
			GuideTargets.setDigCue(nil, nil)
		end

		local function update()
			hide() -- inferred equivalent call
			local currentCamera = workspace.CurrentCamera
			local character = localPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if
				not v2
				or not v2.Parent
				or not v2:GetAttribute("Diggable")
				or (v2:GetAttribute("Health") or 0) <= 0
				or not instance.Enabled
				or not currentCamera
				or currentCamera.CameraType == Enum.CameraType.Scriptable
				or not humanoid
				or humanoid.Health <= 0
				or localPlayer:GetAttribute("WatchSpectating")
				or GuiService.MenuIsOpen
				or Menu.isAnyOpen()
				or GuideTargets.isFocused()
				or UserInputService:GetFocusedTextBox()
			then
				return
			end

			local worldToViewportPoint, v4 = currentCamera:WorldToViewportPoint(v2.Position + createVector(0, 1, 0) * (v2.Size.Y / 2))
			local viewportSize = currentCamera.ViewportSize

			if not v4 or worldToViewportPoint.Z <= 0 or viewportSize.X <= 0 or viewportSize.Y <= 0 then
				return
			end

			local v5 = os.clock() - v3
			local v6 = v5 % 4.2
			local v7 = math.clamp(math.min(v6 / 0.35, (3.9000000000000004 - v6) / 0.35), 0, 1)
			local v8 = v7 * v7 * (3 - v7 * 2)
			local v9 = (math.cos(v5 * 3.141592653589793 * 2 / 2.4) + 1) / 2 * 0.3 + 0.7
			v.Root.Position = UDim2.fromScale(
				worldToViewportPoint.X / viewportSize.X,
				worldToViewportPoint.Y / viewportSize.Y
			)
			v.Root.Visible = true
			v.caption(worldToViewportPoint, viewportSize)
			v.pulse(v9, v8)
			GuideTargets.setDigCue(v2, v9)
		end

		local renderSteppedConnection = RunService.RenderStepped:Connect(update)
		instance.Destroying:Connect(function()
			flag = true
			renderSteppedConnection:Disconnect()
			hide() -- inferred equivalent call
			screenGui:Destroy()
		end)
		return {
			set = function(p)
				if flag then
					return
				end

				if p ~= v2 then
					local now = os.clock()
					v2 = p
					v3 = now
				end

				if not v2 then
					hide() -- inferred equivalent call
				end
			end
		}
	end
}