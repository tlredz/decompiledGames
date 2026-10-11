local TweenService = game:GetService("TweenService")
local UI = require(script.Parent.Parent.Parent.UI)
local WindowStyle = require(script.Parent.Parent.Parent.UI.Menu.WindowStyle)
local Audio = require(script.Parent.Parent.Parent.Audio)
local Reward = require(script.Parent.Parent.Parent.Market.Reward)
local RevealView = require(script.Parent.RevealView)
local v = {}
local v2 = {}
local flag = false
local menu = nil

local function show(p)
	if not menu then
		menu = UI.Menu.new({
			Name = "UnfathomableDelivery",
			Title = "YOUR UNFATHOMABLE EGGS",
			HeaderTone = "Purple",
			DisplayOrder = 80
		})
	end

	while not menu:Show("YOUR UNFATHOMABLE EGGS", "", "Purple", WindowStyle.Geometry) do
		task.wait(0.25)
	end

	WindowStyle.apply(menu, "YOUR UNFATHOMABLE EGGS", "Purple")
	local v3 = RevealView.create(menu, p)
	Audio.play("Unlock")
	Reward.confetti(v3.Root)
	TweenService:Create(v3.Scale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1
	}):Play()
	local v4 = 2.5

	while menu.IsOpen and v4 > 0 do
		v4 -= task.wait((math.min(0.15, v4)))
	end

	local isOpen = menu.IsOpen
	menu:Hide()
	return isOpen
end

return {
	play = function(p, callback)
		if type(p.ReceiptId) ~= "string" or v2[p.ReceiptId] or type(p.Count) ~= "number" or p.Count < 1 then
			return
		end

		v2[p.ReceiptId] = true
		table.insert(v, p)

		if flag then
			return
		end

		flag = true
		task.spawn(function()
			local v3 = false

			while #v > 0 do
				local success, result = pcall(show, table.remove(v, 1))
				v3 = success and result

				if not success then
					warn(`Dig for Eggs: paid egg delivery animation failed: {result}`)
				end
			end

			flag = false

			if v3 and callback then
				callback()
			end
		end)
	end
}