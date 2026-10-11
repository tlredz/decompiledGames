local Players = game:GetService("Players")
local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdminNoticeText = require(ReplicatedStorage.Shared.AdminNoticeText)
local bindableEvent = Instance.new("BindableEvent")
local Localization = { Changed = bindableEvent.Event }
local flag = false
local v = nil
local v2 = {}
local v3 = {
	event = "{event}",
	timer = "{timer}",
	number1 = "{number1}",
	number2 = "{number2}",
	power = "{power}",
	blocks = "{blocks}",
	amount = "{amount}",
	item = "{item}"
}

local function refresh()
	local v4 = {}
	local flag2 = false

	for k in AdminNoticeText.Entries do
		local v5 = k
		local success, result = pcall(function()
			return v:FormatByKey(v5, v3)
		end)

		if success and AdminNoticeText.valid(k, result) then
			v4[k] = result
		end

		if v2[k] ~= v4[k] then
			flag2 = true
		end
	end

	v2 = v4

	if flag2 then
		bindableEvent:Fire()
	end
end

function Localization.start()
	if flag then
		return
	end

	flag = true
	task.spawn(function()
		while not v do
			local success, result = pcall(function()
				return LocalizationService:GetTranslatorForPlayerAsync(Players.LocalPlayer)
			end)

			if success and result then
				v = result
			else
				task.wait(10)
			end
		end

		v:GetPropertyChangedSignal("LocaleId"):Connect(refresh)
		refresh()

		while true do
			task.wait(60)
			refresh()
		end
	end)
end

function Localization.render(p)
	return AdminNoticeText.render(p, function(p2)
		return v2[p2]
	end)
end

return Localization