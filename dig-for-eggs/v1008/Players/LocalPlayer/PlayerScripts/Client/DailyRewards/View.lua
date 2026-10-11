local UI = require(script.Parent.Parent.UI)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DailyRewardsConfig = require(ReplicatedStorage.Shared.DailyRewardsConfig)
local WindowStyle = require(script.Parent.Parent.UI.Menu.WindowStyle)
local Cards = require(script.Parent.Cards)
local Presentation = require(script.Parent.Presentation)
local View = { Geometry = WindowStyle.Geometry }

function View.create(data, onActivated)
	WindowStyle.apply(data, "DAILY REWARDS", "Gold")
	local frame = Instance.new("Frame")
	local udim = UDim2.fromScale(1, 1)
	local body = data.Body
	frame.Name = "DailyRewardWeek"
	frame.BackgroundTransparency = 1
	frame.Size = udim
	frame.Parent = body
	local cards = {}

	for i = 1, 7 do
		cards[i] = Cards.create(frame, data.Gui, i)
	end

	local label = UI.Panel.label({
		Parent = frame,
		Name = "RewardStatus",
		Text = "Loading your rewards...",
		Position = UDim2.fromScale(0.015, 0.851),
		Size = UDim2.fromScale(0.495, 0.1),
		ZIndex = 20,
		StrokeColor = Color3.new(0, 0, 0),
		StrokeThickness = 0.045
	})
	local button = UI.Button.new({
		Parent = frame,
		Name = "ClaimDailyReward",
		Text = "LOADING",
		Tone = "Green",
		Position = UDim2.fromScale(0.757, 0.906),
		Size = UDim2.fromScale(0.445, 0.12),
		UseAspectRatio = false,
		GamepadKeyCode = Enum.KeyCode.ButtonA,
		Enabled = false,
		ZIndex = 25,
		OnActivated = onActivated
	})
	data.Close.Root.NextSelectionDown = button.Root
	button.Root.NextSelectionUp = data.Close.Root
	return { Root = frame, Cards = cards, Status = label, Claim = button }
end

function View.refresh(data, data2, p, p2, p3)
	for k, card in data.Cards do
		local v

		if data2 then
			v = data2.Rewards[k]
		else
			v = DailyRewardsConfig.Rewards[k]
		end

		if v then
			Cards.refresh(card, v, data2)
		end
	end

	data.Status.Text = p2 or Presentation.status(data2, p3)
	data.Claim:SetLoading(p)
	data.Claim:SetEnabled(data2 ~= nil and data2.CanClaim and not p)
	data.Claim:SetText(not data2 and "LOADING" or not data2.CanClaim and "COME BACK TOMORROW" or `CLAIM DAY {data2.Day}`)
end

return View