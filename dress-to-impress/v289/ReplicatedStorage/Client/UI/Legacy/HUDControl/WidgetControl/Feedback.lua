local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.LocalModules.ButtonHandler)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local GetRemoteEvent = require(ReplicatedStorage2.Utilities.GetRemoteEvent)
local Sound = require(ReplicatedStorage2.Utilities.Sound)
local PlayerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local feedback = PlayerGui:WaitForChild("Widgets"):WaitForChild("Feedback")
local feedbackOptions = feedback:WaitForChild("FeedbackOptions")
local submitFeedback = feedback:WaitForChild("SubmitFeedback")
local close = feedback:WaitForChild("Close")
local reportTheme = PlayerGui:WaitForChild("HUD").TopButtonsRight.ReportTheme

local function normalize()
	print("normalizing")

	for _, guiObject in feedbackOptions:GetChildren() do
		if guiObject:IsA("GuiObject") then
			guiObject.Checkmark.Filled.Visible = false
		end
	end

	close.UIScale.Scale = 1
	submitFeedback.UIScale.Scale = 1
end

local function initUI()
	WidgetHandler.register(feedback, nil, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true,
		openFunction = normalize
	})

	local function initFeedbackButton(button)
		if button:IsA("GuiButton") then
			local checkmark = button.Checkmark
			button.Activated:Connect(function()
				print("activated")
				checkmark.Filled.Visible = checkmark.Filled.Visible == false
			end)
			button.MouseEnter:Connect(function()
				TweenService:Create(checkmark, TweenInfo.new(0.2), {
					ImageColor3 = Color3.fromRGB(255, 161, 214)
				}):Play()
			end)
			button.MouseLeave:Connect(function()
				TweenService:Create(checkmark, TweenInfo.new(0.2), {
					ImageColor3 = Color3.fromRGB(255, 255, 255)
				}):Play()
			end)
		end
	end

	for _, child in feedbackOptions:GetChildren() do
		initFeedbackButton(child)
	end

	feedbackOptions.ChildAdded:Connect(initFeedbackButton)
	close.MouseEnter:Connect(function()
		TweenService:Create(close.UIScale, TweenInfo.new(0.2), { Scale = 1.2 }):Play()
	end)
	close.MouseLeave:Connect(function()
		TweenService:Create(close.UIScale, TweenInfo.new(0.2), { Scale = 1 }):Play()
	end)
	close.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		WidgetHandler.closeUI(feedback)
	end)
	submitFeedback.MouseEnter:Connect(function()
		TweenService:Create(submitFeedback.UIScale, TweenInfo.new(0.2), { Scale = 1.1 }):Play()
	end)
	submitFeedback.MouseLeave:Connect(function()
		TweenService:Create(submitFeedback.UIScale, TweenInfo.new(0.2), { Scale = 1 }):Play()
	end)
	submitFeedback.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		local names = {}

		for _, guiObject in feedbackOptions:GetChildren() do
			if guiObject:IsA("GuiObject") and guiObject.Checkmark.Filled.Visible == true then
				table.insert(names, guiObject.Name)
			end
		end

		if #names == 0 then
			NotificationController:Notify("Must select at least 1 reason")
			return
		end

		GetRemoteEvent("SubmitThemeFeedback"):FireServer(names)
		WidgetHandler.closeUI(feedback)
	end)
end

task.spawn(initUI)
return {}