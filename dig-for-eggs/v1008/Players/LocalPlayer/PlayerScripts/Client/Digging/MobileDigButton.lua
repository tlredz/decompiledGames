local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MobileDigConfig = require(ReplicatedStorage.Shared.MobileDigConfig)
local MobileDigEligibility = require(script.Parent.MobileDigEligibility)
local MobileDigLayout = require(script.Parent.MobileDigLayout)
local Menu = require(script.Parent.Parent.UI.Menu)
local GuideTargets = require(script.Parent.Parent.UI.GuideTargets)
return {
	new = function(instance, data, callback)
		local localPlayer = Players.LocalPlayer
		local v = false
		local v2 = nil
		local v3 = nil
		local v4 = nil
		local v5 = 0
		local v6 = 0

		local function cancel() -- 6 equivalent calls inferred from this helper
			if data.isAssisted() then
				data.cancel()
			end

			v3 = nil
			callback()
		end

		local function available(p)
			local currentCamera = workspace.CurrentCamera
			local character = localPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local enabled = MobileDigEligibility.enabled() and p and p.Enabled

			if not enabled then
				return enabled
			end

			if humanoid then
				if humanoid.Health > 0 then
					if currentCamera then
						if currentCamera.CameraType == Enum.CameraType.Scriptable then
							enabled = false
						else
							enabled = not (localPlayer:GetAttribute("AfkTraining") or localPlayer:GetAttribute("WatchSpectating") or Menu.isAnyOpen() or GuideTargets.isFocused() or GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox())
						end
					else
						enabled = currentCamera
					end
				else
					enabled = false
				end
			else
				enabled = humanoid
			end

			return enabled
		end

		local function action(_, p, p2)
			if p == Enum.UserInputState.End or p == Enum.UserInputState.Cancel then
				if p == Enum.UserInputState.Cancel or p2 == v3 then
					cancel() -- inferred equivalent call
				end
			elseif
				p == Enum.UserInputState.Begin
				and not v3
				and p2.UserInputType == Enum.UserInputType.Touch
				and v2
				and v2.Visible
				and available(v4)
			then
				callback()

				if data.beginAssisted(p2) then
					v3 = p2
				end
			end

			return Enum.ContextActionResult.Sink
		end

		local function unbind() -- 3 equivalent calls inferred from this helper
			if not v then
				return
			end

			cancel() -- inferred equivalent call
			local v7 = v5 + 1
			v = false
			v2 = nil
			v5 = v7
			ContextActionService:UnbindAction(MobileDigConfig.Action)
		end

		local v7 = {
			UserInputService.InputEnded:Connect(function(input)
				if input == v3 then
					cancel() -- inferred equivalent call
				end
			end),
			UserInputService.WindowFocusReleased:Connect(cancel),
			UserInputService.TextBoxFocused:Connect(cancel),
			GuiService.MenuOpened:Connect(cancel),
			UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(unbind),
			UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(unbind),
			localPlayer:GetAttributeChangedSignal(MobileDigConfig.Attribute):Connect(unbind)
		}
		local flag = false
		local v8 = {
			Available = function(_, p)
				return available(p) == true
			end,
			Update = function(_, p)
				if flag then
					return
				end

				if p ~= v4 then
					cancel() -- inferred equivalent call
				end

				v4 = p

				if available(p) then
					local touchGui = instance:FindFirstChild("TouchGui")
					local touchControlFrame = touchGui and touchGui:FindFirstChild("TouchControlFrame")
					local jumpButton = touchControlFrame and touchControlFrame:FindFirstChild("JumpButton")

					if jumpButton and jumpButton.Visible and touchGui.Enabled then
						if v2 and not v2.Parent and v then
							cancel() -- inferred equivalent call
							local v8 = v5 + 1
							v = false
							v2 = nil
							v5 = v8
							ContextActionService:UnbindAction(MobileDigConfig.Action)
						end

						if not v then
							if os.clock() < v6 then
								return
							end

							local v8 = v5 + 1
							v = true
							v5 = v8
							local v9 = v5
							ContextActionService:BindAction(MobileDigConfig.Action, action, true)
							ContextActionService:SetTitle(MobileDigConfig.Action, "AUTO")
							ContextActionService:SetDescription(
								MobileDigConfig.Action,
								"Hold to dig down and collect nearby goods"
							)
							task.spawn(function()
								local button = ContextActionService:GetButton(MobileDigConfig.Action)

								if not v or v5 ~= v9 then
									return
								end

								if button then
									v2 = button
									local v10 = v2
									v2.Visible = false
									v10.Selectable = false
									local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
									local parent = v2
									uiAspectRatioConstraint.AspectRatio = 1
									uiAspectRatioConstraint.Parent = parent
								else
									v6 = os.clock() + 1
									unbind() -- inferred equivalent call
								end
							end)
						end

						if
							v3
							and (not data.isAssisted() or v3.UserInputState == Enum.UserInputState.End or v3.UserInputState == Enum.UserInputState.Cancel)
						then
							cancel() -- inferred equivalent call
						end

						if v2 then
							v2.Visible = MobileDigLayout.aboveJump(v2, jumpButton)
						end

						return
					end
				end

				unbind() -- inferred equivalent call
			end
		}
		instance.Destroying:Connect(function()
			flag = true
			unbind() -- inferred equivalent call

			for _, connection in v7 do
				connection:Disconnect()
			end
		end)
		return v8
	end
}