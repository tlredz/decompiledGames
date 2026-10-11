local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TouchGuard = require(script.Parent.TouchGuard)
return {
	new = function(callback, callback2, callback3)
		local v = nil
		local v2 = nil
		local v3 = nil
		local v4 = nil
		local v5 = false
		local v6 = false
		local v7 = false
		local now = 0
		local v8 = false
		local v9 = {}
		local ancestryChangedConnection = nil
		local diedConnection = nil
		local v10 = {
			cancel = function()
				if callback3 then
					callback3()
				end

				v = nil
				v2 = nil
				v3 = nil
				v4 = nil
				v8 = false
				v7 = false
				v6 = false

				if ancestryChangedConnection then
					ancestryChangedConnection:Disconnect()
					ancestryChangedConnection = nil
				end

				if diedConnection then
					diedConnection:Disconnect()
					diedConnection = nil
				end
			end
		}

		local function resetInput()
			v10.cancel()
			table.clear(v9)
		end

		local function trackTouch(p)
			if
				GuiService.MenuIsOpen
				or (p.UserInputType ~= Enum.UserInputType.Touch or not TouchGuard.isWorld(p.Position))
			then
				return
			end

			v9[p] = true
			local count = 0

			for _ in v9 do
				count += 1
			end

			if count > 1 and not v6 then
				v10.cancel()
			end

			return count == 1
		end

		local function touchStill() -- 3 equivalent calls inferred from this helper
			return (v.Position - v3).Magnitude <= 20 and TouchGuard.isWorld(v.Position)
		end

		local function availableTool()
			local character = Players.LocalPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if
				GuiService.MenuIsOpen
				or UserInputService:GetFocusedTextBox()
				or not humanoid
				or humanoid.Health <= 0
			then
				return nil
			end

			local v11 = callback()

			if v11 and v11.Enabled then
				return v11
			end

			return nil
		end

		local function strike(p) -- 3 equivalent calls inferred from this helper
			local position

			if v3 and v8 then
				position = v.Position
			else
				position = v3
			end

			if v3 and v8 and (position - v3).Magnitude > 20 then
				v4 = nil
			end

			if callback2(v5, position, v4, v7, v6, p) then
				v4 = nil
				v7 = true
			end
		end

		function v10.begin(p, p2, p3, p4)
			local v11 = p.UserInputType == Enum.UserInputType.Touch

			if v11 and not (p4 or trackTouch(p)) or v then
				return
			end

			local character = Players.LocalPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local v12

			if not (GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() or not humanoid or humanoid.Health <= 0) then
				v12 = callback()

				if not (v12 and v12.Enabled) then
					v12 = nil
				end
			end

			if not v12 then
				return
			end

			v = p
			v2 = v12
			v5 = p2
			v6 = p4 == true
			local v13

			if v11 and not v6 then
				v13 = p.Position
			end

			v3 = v13

			if not v3 then
				p3 = nil
			end

			v4 = p3
			now = os.clock()
			v8 = false
			ancestryChangedConnection = v12.AncestryChanged:Connect(function()
				if callback() ~= v2 then
					v10.cancel()
				end
			end)
			diedConnection = Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid").Died:Connect(v10.cancel)

			if not v11 or v6 then
				strike(nil) -- inferred equivalent call
			end

			return true
		end

		function v10.beginAssisted(p)
			v10.cancel()
			return v10.begin(p, true, nil, true)
		end

		function v10.isAssisted()
			return v6 and v ~= nil
		end

		function v10.stop(data, p)
			v9[data] = nil

			if not v then
				return
			end

			local v11

			if data.UserInputType == Enum.UserInputType.Touch or data.UserInputType ~= v.UserInputType then
				v11 = false
			else
				v11 = data.KeyCode == v.KeyCode
			end

			if data == v or v11 then
				if v3 and not (v8 or p) then
					local character = Players.LocalPlayer.Character
					local humanoid = character and character:FindFirstChildOfClass("Humanoid")
					local v12

					if not (GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() or not humanoid or humanoid.Health <= 0) then
						v12 = callback()

						if not (v12 and v12.Enabled) then
							v12 = nil
						end
					end

					if v12 == v2 and touchStill() and data.UserInputState ~= Enum.UserInputState.Cancel then -- inferred equivalent call
						strike(true) -- inferred equivalent call
					end
				end

				v10.cancel()
			end
		end

		function v10.update()
			if not v then
				return
			end

			if
				v6
				and (v.UserInputState == Enum.UserInputState.End or v.UserInputState == Enum.UserInputState.Cancel)
			then
				v10.cancel()
				return
			end

			local character = Players.LocalPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local v11

			if not (GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() or not humanoid or humanoid.Health <= 0) then
				v11 = callback()

				if not (v11 and v11.Enabled) then
					v11 = nil
				end
			end

			if v11 ~= v2 then
				v10.cancel()
				return
			end

			if v3 then
				if not TouchGuard.isWorld(v.Position) then
					v10.cancel()
					return
				end

				if not v8 and not touchStill() then -- inferred equivalent call
					v10.cancel()
					return
				end

				if os.clock() - now < 0.22 then
					return
				else
					v8 = true
				end
			end

			strike(nil) -- inferred equivalent call
		end

		UserInputService.InputEnded:Connect(v10.stop)
		UserInputService.TouchStarted:Connect(trackTouch)
		UserInputService.TouchMoved:Connect(function(p)
			if p == v and v3 then
				if TouchGuard.isWorld(p.Position) then
					if not v8 and not touchStill() then -- inferred equivalent call
						v10.cancel()
					end
				else
					v10.cancel()
				end
			end
		end)
		UserInputService.WindowFocusReleased:Connect(resetInput)
		UserInputService.TextBoxFocused:Connect(v10.cancel)
		UserInputService.GamepadDisconnected:Connect(function(p)
			if v and v.UserInputType == p then
				v10.cancel()
			end
		end)
		GuiService.MenuOpened:Connect(resetInput)
		GuiService.MenuClosed:Connect(resetInput)
		return v10
	end
}