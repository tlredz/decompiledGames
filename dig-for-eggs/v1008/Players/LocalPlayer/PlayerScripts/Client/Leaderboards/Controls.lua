local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local InputMode = require(script.Parent.Parent.UI.InputMode)
local Menu = require(script.Parent.Parent.UI.Menu)
local Board = require(script.Parent.Board)
local List = require(script.Parent.List)
return {
	start = function(items)
		local v = nil
		local total = 0

		local function available() -- 2 equivalent calls inferred from this helper
			return InputMode.get() == Enum.PreferredInput.Gamepad
				and not (Menu.isAnyOpen() or GuiService.MenuIsOpen or GuiService.SelectedObject or UserInputService:GetFocusedTextBox())
		end

		RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total < 0.15 then
				return
			end

			total = 0
			v = nil
			local character = Players.LocalPlayer.Character
			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
			local currentCamera = workspace.CurrentCamera
			local magnitude = 14

			if humanoidRootPart and currentCamera and available() then -- inferred equivalent call
				for k in items do
					local vector = humanoidRootPart.Position - k.Position
					local _, v2 = currentCamera:WorldToViewportPoint(k.Position)

					if not (v2 and vector.Magnitude < magnitude and vector:Dot(k.CFrame.LookVector) > 0) then
						continue
					end

					magnitude = vector.Magnitude
					v = k
				end
			end

			for k, item in items do
				Board.glyphs(item, k == v)
			end
		end)
		ContextActionService:BindActionAtPriority("LeaderboardPages", function(_, p, p2)
			local v2 = v and items[v]

			if not v2 then
				return Enum.ContextActionResult.Pass
			end

			if available() then -- inferred equivalent call
				if p == Enum.UserInputState.Begin then
					List.page(v2.List, p2.KeyCode == Enum.KeyCode.ButtonL1 and -1 or 1)
				end

				return Enum.ContextActionResult.Sink
			end

			return Enum.ContextActionResult.Pass
		end, false, 3100, Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1)
	end
}