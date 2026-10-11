local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local AdminContestConfig = require(Shared.AdminContestConfig)
local LiveAdminConfig = require(Shared.LiveAdminConfig)
local AbuseEventConfig = require(Shared.AbuseEventConfig)
local Menu = require(script.Parent.Parent.UI.Menu)
local WindowStyle = require(script.Parent.Parent.UI.Menu.WindowStyle)
local Button = require(script.Parent.Parent.UI.Button)
local HudButtons = require(script.Parent.Parent.UI.HudButtons)
local View = {}

function View.new()
	return {
		menu = Menu.new({
			Name = "PlayerAdminChoice",
			Title = "YOU WON ADMIN! PICK ONE EVENT",
			Icon = LiveAdminConfig.VerifiedBadgeImage,
			Dismissible = false,
			DisplayOrder = 90,
			HeaderTone = "Gold"
		}),
		buttons = {}
	}
end

function View.show(state, callback, p)
	if state.menu.IsOpen then
		return true
	end

	state.title = p == "Grant" and "YOU GOT ADMIN! PICK ONE EVENT" or "YOU WON ADMIN! PICK ONE EVENT"

	if not state.menu:Show(state.title, LiveAdminConfig.VerifiedBadgeImage, "Gold", WindowStyle.Geometry) then
		return false
	end

	WindowStyle.apply(state.menu, state.title, "Gold")
	state.buttons = {}
	local options = {}

	for _, option in AdminContestConfig.Options do
		if AbuseEventConfig.getEvent(option) then
			table.insert(options, option)
		end
	end

	local v = 1 / #options

	for k, name in options do
		local v2 = name
		local v3 = Button.new({
			Parent = state.menu.Body,
			Name = name,
			Text = AbuseEventConfig.getEvent(name).DisplayName,
			Tone = "Gold",
			Size = UDim2.fromScale(0.94, v * 0.85),
			Position = UDim2.fromScale(0.03, (k - 1) * v + v * 0.075),
			AnchorPoint = Vector2.zero,
			ZIndex = 30,
			UseAspectRatio = false,
			GamepadKeyCode = Enum.KeyCode.ButtonA,
			SelectionOrder = k,
			OnActivated = function()
				callback(v2)
			end
		})
		HudButtons.applyBorderStyle(v3)
		table.insert(state.buttons, v3)
	end

	for k, button in state.buttons do
		local root = button.Root
		local buttons = state.buttons
		local v2

		if k > 1 then
			v2 = k - 1
		else
			v2 = #state.buttons
		end

		root.NextSelectionUp = buttons[v2].Root
		button.Root.NextSelectionDown = state.buttons[not (k < #state.buttons) and 1 or k + 1].Root
	end

	state.menu:Select(state.buttons[1].Root)
	return true
end

function View.busy(data, p, p2)
	data.menu.Title.Text = p2 or p and "STARTING YOUR EVENT..." or data.title

	for _, button in data.buttons do
		button:SetEnabled(not p)
	end

	if not p and data.buttons[1] then
		data.menu:Select(data.buttons[1].Root)
	end
end

function View.hide(state)
	state.menu:Hide()

	for _, button in state.buttons do
		button:Destroy()
	end

	state.buttons = {}
end

return View