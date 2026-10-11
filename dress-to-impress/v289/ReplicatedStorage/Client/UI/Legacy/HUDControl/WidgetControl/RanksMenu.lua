local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local Ranks = require(ReplicatedStorage.Content.Ranks)
local Registry = require(ReplicatedStorage.Content.Item.Registry)
local Player = require(ReplicatedStorage.Utilities.Player)
local LocalPlayer = Players.LocalPlayer
local playerGui = Player.GetPlayerGui()
local RankMenu = ReplicatedStorage.Assets.UI.Templates.RankMenu
local widgets = playerGui:WaitForChild("Widgets")
local ranks = widgets:WaitForChild("Ranks")
ranks:SetAttribute("Active", false)
local Template = RankMenu:WaitForChild("Template")
local Tooltip = RankMenu:WaitForChild("Tooltip")
local close = ranks:WaitForChild("Close")
local content = ranks:WaitForChild("Content")
local heartbeatConnection = nil
local button = nil
local v = UserInputService.TouchEnabled and not (UserInputService.GamepadEnabled or UserInputService.KeyboardEnabled)

local function onMouseHover()
	Tooltip.Visible = true
	Tooltip.Parent = widgets
	Tooltip.Position = UDim2.fromOffset(UserInputService:GetMouseLocation().X, UserInputService:GetMouseLocation().Y)

	if heartbeatConnection then
		heartbeatConnection:Disconnect()
	end

	heartbeatConnection = RunService.Heartbeat:Connect(function()
		Tooltip.Visible = true
		Tooltip.Position = UDim2.fromOffset(
			UserInputService:GetMouseLocation().X,
			UserInputService:GetMouseLocation().Y
		)
	end)
end

local function initUI()
	WidgetHandler.register(ranks, close, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})

	if v then
		ranks:GetAttributeChangedSignal("Active"):Connect(function()
			if not ranks:GetAttribute("Active") then
				Tooltip.Visible = false
			end
		end)
	end

	for i, rank in ipairs(Ranks) do
		local clone = Template:Clone()
		clone.Content.Rank.Text = rank.Rank
		local v2

		if Ranks[i + 1] ~= nil then
			v2 = Ranks[i + 1] or nil
		end

		if v2 then
			clone.Content.StarsInput.Text = rank.Stars .. "-" .. v2.Stars
		else
			clone.Content.StarsInput.Text = rank.Stars .. "+"
		end

		local v3 = rank
		clone.Button.MouseEnter:Connect(function()
			if v3.Reward then
				local v4 = Registry:Get(v3.Reward.value)
				Tooltip.Icon.Visible = true
				Tooltip.Icon.Image = v4 == nil and "" or v4.Render[2] or ""
				Tooltip.TextLabel.Size = UDim2.fromScale(0.644, 0.387)
				Tooltip.TextLabel.Text = v3.Reward.value
			else
				Tooltip.Icon.Visible = false
				Tooltip.TextLabel.Size = UDim2.fromScale(0.947, 0.387)
				Tooltip.TextLabel.Text = "Reward Coming Soon!"
			end

			button = clone.Button
			onMouseHover()
		end)
		clone.Button.MouseLeave:Connect(function()
			task.wait(0.01)

			if button == clone.Button then
				button = nil

				if heartbeatConnection then
					heartbeatConnection:Disconnect()
				end

				Tooltip.Visible = false
				Tooltip.Parent = RankMenu
			end
		end)
		clone.Parent = content
		clone.LayoutOrder = i
	end
end

task.spawn(initUI)
return {}