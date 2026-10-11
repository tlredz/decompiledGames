local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Player = require(ReplicatedStorage.Utilities.Player)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local penaltyPopup = Player.GetPlayerGui():WaitForChild("PenaltyPopup")
local remoteEvent = GetRemoteEvent("VotePenaltyEvent")
local PenaltyController = { Name = "PenaltyController", _janitor = Janitor.new() }

local function CreatePopup(p: number)
	task.delay(9, function()
		local frame = penaltyPopup:FindFirstChild("Frame")

		if not frame then
			return
		end

		local clone = frame:Clone()
		local v = "Unusual Voting Detected! You have been deducted " .. p .. " star"

		if p > 1 then
			v ..= "s"
		end

		local text = v .. ". Remember to be kind and vote fair! ❤️"
		clone.TextLabel.Text = text
		clone.Parent = penaltyPopup
		clone.Visible = true
		Sound.byName("Notification")({ Parent = workspace })
		TweenService:Create(clone, TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = clone.Position - UDim2.fromScale(0, 0.15)
		}):Play()
		task.wait(7.5)
		TweenService:Create(clone, TweenInfo.new(0.65), {
			Position = clone.Position + UDim2.fromScale(0, 0.35)
		}):Play()
		task.wait(1)
		clone:Destroy()
	end)
end

function PenaltyController.Init(_)
	remoteEvent.OnClientEvent:Connect(CreatePopup)
end

return PenaltyController