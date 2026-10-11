local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local newPlayerWatch = ReplicatedStorage:WaitForChild("NewPlayerWatch")
		local localPlayer = Players.LocalPlayer
		local v = nil
		local v2 = nil
		local v3 = nil
		local v4 = "any"
		local count = 0
		local v5 = false
		local v6 = nil

		local function clear() -- 5 equivalent calls inferred from this helper
			count += 1
			v3 = nil
			v6 = nil

			if v2 then
				v2.stop()
			end

			if v then
				v.destroy()
				v = nil
			end
		end

		local function cancel() -- 1 equivalent call inferred from this helper
			clear() -- inferred equivalent call
			newPlayerWatch:FireServer("Stop")
		end

		local function ui(p) -- 3 equivalent calls inferred from this helper
			if v then
				return v
			end

			local View = require(script.View)

			if p ~= count then
				return nil
			end

			local v7 = View.new(cancel)

			if p == count then
				v = v7
				return v
			end

			v7.destroy()
			return nil
		end

		local function hideCommand() -- 2 equivalent calls inferred from this helper
			local cmdrClient = ReplicatedStorage:FindFirstChild("CmdrClient")

			if cmdrClient then
				local module = require(cmdrClient)
				module:Hide()
			end
		end

		newPlayerWatch.OnClientEvent:Connect(function(p, p2, value)
			if p == "Stop" then
				clear() -- inferred equivalent call

				if p2 then
					local v7 = count
					local v8 = ui(v7) -- inferred equivalent call

					if v8 then
						v8.set(p2, false)
						task.delay(6, function()
							if count == v7 then
								clear() -- inferred equivalent call
							end
						end)
					end
				end
			elseif p == "Waiting" then
				clear() -- inferred equivalent call
				v4 = value or "any"
				local v7 = count
				hideCommand() -- inferred equivalent call

				if v7 ~= count then
					return
				end

				local v8 = ui(v7) -- inferred equivalent call

				if v8 then
					v8.set(p2, false)
				end
			elseif p == "Watch" then
				clear() -- inferred equivalent call
				v3 = p2
				v4 = value or "any"
				local v7 = count
				v5 = true
				local Session = require(script.Session)
				v2 = Session
				hideCommand() -- inferred equivalent call

				if v7 ~= count then
					v5 = false
					return
				end

				local playerByUserId = Players:GetPlayerByUserId(p2)
				local v8 = ui(v7) -- inferred equivalent call

				if not v8 then
					v5 = false
					return
				end

				local set = v8.set
				local v9

				if playerByUserId then
					v9 = playerByUserId.Name
				else
					v9 = tostring(p2)
				end

				set(`Watching {v9} · {v4}`, true)

				if v2.play(p2, v, cancel) then
					if v7 == count then
						v2.finds(v6)
					else
						v2.stop()
					end
				else
					cancel() -- inferred equivalent call
					warn("Spectating couldn't start. Close your current menu/cutscene and try again.")
				end

				v5 = false
			elseif p == "Finds" and v3 and value == v3 then
				v6 = p2

				if v2 and not v5 then
					v2.finds(p2)
				end
			end
		end)
		local v7 = nil

		while localPlayer.Parent == Players do
			local v8

			if VRService.VREnabled then
				v8 = "vr"
			elseif UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
				v8 = "keyboard"
			elseif UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
				v8 = "gamepad"
			else
				v8 = "touch"
			end

			if v8 ~= v7 then
				newPlayerWatch:FireServer("Input", v8)
				v7 = v8
			end

			task.wait(1.1)
		end
	end
}