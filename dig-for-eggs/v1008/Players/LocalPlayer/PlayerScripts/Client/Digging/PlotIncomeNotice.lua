local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlotPresence = require(ReplicatedStorage.Shared.PlotPresence)
local OfflineRules = require(ReplicatedStorage.Shared.OfflineRules)
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
return {
	new = function(parent)
		local localPlayer = Players.LocalPlayer
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = "OfflineDailyIncome"
		textLabel.BackgroundTransparency = 1
		textLabel.AnchorPoint = Vector2.new(0.5, 0)
		local udim = UDim2.fromScale(0.5, 1.18)
		local udim2 = UDim2.fromScale(1, 0.6)
		textLabel.Position = udim
		textLabel.Size = udim2
		textLabel.Font = Enum.Font.FredokaOne
		textLabel.TextScaled = true
		textLabel.TextColor3 = Color3.fromRGB(102, 255, 68)
		textLabel.Visible = false
		textLabel.Active = false
		textLabel.Interactable = false
		textLabel.Selectable = false
		textLabel.Parent = parent
		local uiStroke = Instance.new("UIStroke")
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		local color = Color3.fromRGB(20, 17, 25)
		uiStroke.Thickness = 0.07
		uiStroke.Color = color
		uiStroke.Parent = textLabel

		local function refreshIncome() -- 1 equivalent call inferred from this helper
			local text = "$" .. FormatNumber((OfflineRules.estimate(localPlayer:GetAttribute("CashPerSecond"), 86400))) .. " / day offline"

			if textLabel.Text ~= text then
				textLabel.Text = text
			end
		end

		local cashPerSecondChangedConnection = localPlayer:GetAttributeChangedSignal("CashPerSecond"):Connect(refreshIncome)
		refreshIncome() -- inferred equivalent call
		local v = 0
		local flag = false
		return {
			Update = function(_, p)
				if flag then
					return
				end

				if p and localPlayer:GetAttribute("TutorialStage") == "Done" then
					local now = os.clock()

					if now < v then
						return
					end

					v = now + 0.2
					local ownPlot = PlotPresence.ownPlot(localPlayer)

					if textLabel.Visible ~= ownPlot then
						textLabel.Visible = ownPlot
					end
				else
					textLabel.Visible = false
					v = 0
				end
			end,
			Destroy = function(self)
				if flag then
					return
				end

				flag = true
				cashPerSecondChangedConnection:Disconnect()
				textLabel:Destroy()
			end
		}
	end
}