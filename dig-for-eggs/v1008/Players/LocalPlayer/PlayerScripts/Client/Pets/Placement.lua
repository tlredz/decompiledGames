local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Targeting = require(script.Parent.Parent.Eggs.Targeting)
local TouchGuard = require(script.Parent.Parent.Digging.TouchGuard)
local UI = require(script.Parent.Parent.UI)
local Audio = require(script.Parent.Parent.Audio)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local placePet = ReplicatedStorage:WaitForChild("PlacePet")

		local function held() -- 2 equivalent calls inferred from this helper
			local character = localPlayer.Character
			local tool = character and character:FindFirstChildOfClass("Tool")
			return tool and tool:GetAttribute("ItemId") == "Pet"
		end

		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "PetPlacement"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 20
		screenGui.Parent = localPlayer:WaitForChild("PlayerGui")
		local label = UI.Panel.label({
			Parent = screenGui,
			Name = "PlacementMessage",
			Text = "",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.7),
			Size = UDim2.fromScale(0.65, 0.04),
			ZIndex = 9
		})
		local count = 0
		local now = -1e999

		local function feedback(p, value)
			Audio.play(p and "Equip" or "Error")
			count += 1
			local v = count
			label.Text = p and "Pet equipped!" or value or "Choose grass on your plot"
			task.delay(2, function()
				if count == v then
					label.Text = ""
				end
			end)
		end

		local function place(p, p2)
			if
				not held() -- inferred equivalent call
				or UI.Menu.blocksWorldInput()
				or GuiService.MenuIsOpen
				or UserInputService:GetFocusedTextBox()
				or os.clock() - now < 0.3
			then
				return
			end

			local v = p or not p2 and UserInputService:GetMouseLocation()

			if v and not TouchGuard.isWorld(v) then
				return
			end

			now = os.clock()
			local v2 = Targeting.get(p, p2)

			if v2 then
				placePet:FireServer(v2)
				return
			end

			Audio.play("Error")
			count += 1
			local v3 = count
			label.Text = "Choose grass on your plot"
			task.delay(2, function()
				if count == v3 then
					label.Text = ""
				end
			end)
		end

		UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if not gameProcessed and input.UserInputType == Enum.UserInputType.MouseButton1 then
				place()
			end
		end)
		UserInputService.TouchTapInWorld:Connect(function(p, p2)
			if not p2 then
				place(p)
			end
		end)
		ContextActionService:BindAction("PlacePet", function(_, p)
			if not held() then -- inferred equivalent call
				return Enum.ContextActionResult.Pass
			end

			if p == Enum.UserInputState.Begin then
				place(nil, true)
			end

			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.ButtonR2)
		placePet.OnClientEvent:Connect(feedback)
	end
}