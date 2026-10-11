local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RebirthConfig = require(ReplicatedStorage.Shared.RebirthConfig)
local UI = require(script.Parent.UI)
local Celebration = require(script.Celebration)
local Charge = require(script.Charge)
local View = require(script.View)
local Hud = require(script.Hud)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		local child = ReplicatedStorage:WaitForChild(RebirthConfig.RemoteName)
		local menu = UI.Menu.new({
			Name = "RebirthMenu",
			Title = "Rebirth",
			Icon = UI.HudIcons.Rebirth,
			HeaderTone = "Purple"
		})
		local v = nil
		local v2 = {}
		local v3 = false
		local v4 = false
		local v5 = {
			Failed = "Please try again.",
			Busy = "Please wait a moment.",
			Loading = "Loading...",
			Changed = "Your progress changed. Review and try again.",
			NotReady = "Requirements not met yet.",
			PurchasePending = "Finish your current purchase first.",
			SaveUnavailable = "Saving unavailable. Please rejoin.",
			RefreshRejoin = "Please rejoin to refresh your plot."
		}

		local function draw(p) -- 8 equivalent calls inferred from this helper
			if menu.IsOpen and v then
				View.refresh(v, v2, v3 or v4, p)
			end
		end

		local function request(p)
			if v3 or v4 then
				return
			end

			local v6 = p == "Rebirth"
			local v7 = p == "Snapshot"
			v3 = v6
			v4 = v7
			draw(v4 and "Loading..." or nil) -- inferred equivalent call

			local function submit(p2) -- 1 equivalent call inferred from this helper
				if p == "Rebirth" and not (p2 and menu.IsOpen) then
					v3 = false
				else
					task.spawn(function()
						local success, result = pcall(function()
							return child:InvokeServer(p, v2.Count)
						end)
						v3 = false
						v4 = false
						local v8 = (not success or type(result) ~= "table") and "Failed" or result.Code

						if success and type(result) == "table" and result.Count ~= nil then
							v2 = result
						end

						if v8 == "Rebirthed" then
							menu:Hide()
							Celebration.play(playerGui, result.Count)
						elseif v8 == "Locked" then
							menu:Hide()
						else
							draw(v5[v8]) -- inferred equivalent call
						end

						if menu.IsOpen and v then
							local v9

							if v2.Eligible then
								v9 = v.Button.Root
							else
								v9 = menu.Close.Root
							end

							menu:Select(v9)
						end
					end)
				end
			end

			if p == "Rebirth" then
				Charge.play(v.Button, submit)
				return
			end

			submit(true) -- inferred equivalent call
		end

		local function open()
			if localPlayer:GetAttribute("RebirthUnlocked") ~= true or v3 then
				return
			end

			if menu.IsOpen then
				menu:Hide()
				return
			end

			if not menu:Show("Rebirth", UI.HudIcons.Rebirth, "Purple", View.Geometry) then
				return
			end

			v = View.create(menu, function()
				if v2.Eligible and not v3 then
					if v4 then
						return
					end

					v3 = true
					v4 = false
					draw(v4 and "Loading..." or nil) -- inferred equivalent call
					local v6 = "Rebirth"

					local function submit(p)
						if v6 == "Rebirth" and not (p and menu.IsOpen) then
							v3 = false
						else
							task.spawn(function()
								local success, result = pcall(function()
									return child:InvokeServer(v6, v2.Count)
								end)
								v3 = false
								v4 = false
								local v7 = (not success or type(result) ~= "table") and "Failed" or result.Code

								if success and type(result) == "table" and result.Count ~= nil then
									v2 = result
								end

								if v7 == "Rebirthed" then
									menu:Hide()
									Celebration.play(playerGui, result.Count)
								elseif v7 == "Locked" then
									menu:Hide()
								else
									draw(v5[v7]) -- inferred equivalent call
								end

								if menu.IsOpen and v then
									local v8

									if v2.Eligible then
										v8 = v.Button.Root
									else
										v8 = menu.Close.Root
									end

									menu:Select(v8)
								end
							end)
						end
					end

					Charge.play(v.Button, submit)
				end
			end)

			if not v3 then
				if v4 then
					return
				end

				v3 = false
				v4 = true
				draw(v4 and "Loading..." or nil) -- inferred equivalent call
				local v6 = "Snapshot"

				local function submit(p)
					if v6 == "Rebirth" and not (p and menu.IsOpen) then
						v3 = false
					else
						task.spawn(function()
							local success, result = pcall(function()
								return child:InvokeServer(v6, v2.Count)
							end)
							v3 = false
							v4 = false
							local v7 = (not success or type(result) ~= "table") and "Failed" or result.Code

							if success and type(result) == "table" and result.Count ~= nil then
								v2 = result
							end

							if v7 == "Rebirthed" then
								menu:Hide()
								Celebration.play(playerGui, result.Count)
							elseif v7 == "Locked" then
								menu:Hide()
							else
								draw(v5[v7]) -- inferred equivalent call
							end

							if menu.IsOpen and v then
								local v8

								if v2.Eligible then
									v8 = v.Button.Root
								else
									v8 = menu.Close.Root
								end

								menu:Select(v8)
							end
						end)
					end
				end

				local v7 = "Snapshot"
				task.spawn(function()
					local success, result = pcall(function()
						return child:InvokeServer(v7, v2.Count)
					end)
					v3 = false
					v4 = false
					local v8 = (not success or type(result) ~= "table") and "Failed" or result.Code

					if success and type(result) == "table" and result.Count ~= nil then
						v2 = result
					end

					if v8 == "Rebirthed" then
						menu:Hide()
						Celebration.play(playerGui, result.Count)
					elseif v8 == "Locked" then
						menu:Hide()
					else
						draw(v5[v8]) -- inferred equivalent call
					end

					if menu.IsOpen and v then
						local v9

						if v2.Eligible then
							v9 = v.Button.Root
						else
							v9 = menu.Close.Root
						end

						menu:Select(v9)
					end
				end)
			end
		end

		local v6 = Hud.create(playerGui, open)

		local function refresh()
			local rebirthUnlocked = localPlayer:GetAttribute("RebirthUnlocked") == true
			Hud.refresh(v6, rebirthUnlocked, localPlayer:GetAttribute("RebirthEligible") == true)

			if not rebirthUnlocked then
				menu:Hide()
			elseif menu.IsOpen and not (v3 or v4) then
				v2.Power = localPlayer:GetAttribute("DigPower")
				v2.Eligible = localPlayer:GetAttribute("RebirthEligible") == true
				draw(nil) -- inferred equivalent call
			end
		end

		for _, v7 in { "RebirthUnlocked", "RebirthEligible", "DigPower" } do
			localPlayer:GetAttributeChangedSignal(v7):Connect(refresh)
		end

		ContextActionService:BindActionAtPriority("ConfirmRebirth", function(_, p)
			if
				menu.IsOpen
				and not (GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox())
				and not GuiService.SelectedObject
				and p == Enum.UserInputState.Begin
				and v
			then
				v.Button:Activate("Gamepad")
			end

			return Enum.ContextActionResult.Pass
		end, false, 3500, Enum.KeyCode.ButtonA)
		refresh()
	end
}