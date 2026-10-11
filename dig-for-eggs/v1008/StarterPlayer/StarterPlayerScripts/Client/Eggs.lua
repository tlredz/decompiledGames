local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Targeting = require(script.Targeting)
local Visuals = require(script.Visuals)
local Audio = require(script.Parent.Audio)
local Menu = require(script.Parent.UI.Menu)
local TouchGuard = require(script.Parent.Digging.TouchGuard)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local eggRemotes = ReplicatedStorage:WaitForChild("EggRemotes")
		local plant = eggRemotes:WaitForChild("Plant")
		local effect = eggRemotes:WaitForChild("Effect")
		local planted = workspace:WaitForChild("RuntimeEggs"):WaitForChild("Planted")
		local now = -1e999
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "EggControls"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 20
		screenGui.Parent = localPlayer:WaitForChild("PlayerGui")
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = "PlacementMessage"
		textLabel.AnchorPoint = Vector2.new(0.5, 1)
		local udim = UDim2.fromScale(0.5, 0.74)
		local udim2 = UDim2.fromScale(0.65, 0.04)
		textLabel.Position = udim
		textLabel.Size = udim2
		textLabel.BackgroundTransparency = 1
		textLabel.TextScaled = true
		local fredokaOne = Enum.Font.FredokaOne
		local color = Color3.fromRGB(255, 233, 190)
		textLabel.Font = fredokaOne
		textLabel.TextColor3 = color
		textLabel.Text = ""
		textLabel.Parent = screenGui
		local uiStroke = Instance.new("UIStroke")
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		uiStroke.Thickness = 0.06
		uiStroke.Parent = textLabel
		local count = 0

		local function feedback(text)
			Audio.play("Error")
			count += 1
			local v = count
			local v2 = textLabel
			local textColor

			if text == "Leave space between eggs" then
				textColor = Color3.fromRGB(255, 50, 50)
			else
				textColor = Color3.fromRGB(255, 233, 190)
			end

			v2.TextColor3 = textColor
			textLabel.Text = text
			task.delay(1.6, function()
				if v == count then
					textLabel.Text = ""
				end
			end)
		end

		Visuals.start(planted, effect, feedback)
		effect.OnClientEvent:Connect(function(p, text)
			if p == "Error" then
				feedback(text)
			end
		end)

		local function plant2(p, p2)
			if
				not Targeting.held()
				or Menu.blocksWorldInput()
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
				plant:FireServer(v2)
			else
				feedback("Choose clear ground on your plot")
			end
		end

		UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if not gameProcessed and input.UserInputType == Enum.UserInputType.MouseButton1 then
				plant2()
			end
		end)
		UserInputService.TouchTapInWorld:Connect(function(p, p2)
			if not p2 then
				plant2(p)
			end
		end)
		ContextActionService:BindAction("PlantEgg", function(_, p)
			if not Targeting.held() then
				return Enum.ContextActionResult.Pass
			end

			if p == Enum.UserInputState.Begin then
				plant2(nil, true)
			end

			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.ButtonR2)
		plant.OnClientEvent:Connect(function(p, text)
			if p then
				Audio.play("Plant")
			else
				feedback(text)
			end
		end)
	end
}