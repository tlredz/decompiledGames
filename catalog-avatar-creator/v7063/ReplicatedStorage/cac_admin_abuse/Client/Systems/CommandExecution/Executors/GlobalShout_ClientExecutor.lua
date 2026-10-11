local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("StarterGui")
game:GetService("TextChatService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
local module2 = require("@GetNameColor")
local module3 = require("@GlobalShoutUIController")
local GlobalShoutClientExecutor = {
	PayloadType = module.strictInterface({
		Username = module.string,
		HasVerifiedBadge = module.boolean,
		Message = module.string,
		Duration = module.number
	})
}

local function displayChatMessage(payload)
	local v = module2(payload.Username)
	local v2 = payload.Username .. (payload.HasVerifiedBadge and "" or "")
	module3:DisplayMessage(
		`{`<font color="{`rgb({v.R * 255 // 1}, {v.G * 255 // 1}, {v.B * 255 // 1})`}">{v2}</font>`} {payload.Message}`,
		payload.Duration
	)
end

function GlobalShoutClientExecutor.Start(p)
	local payload = p.Payload
	print("GlobalShout:Start (Client)", payload)
	displayChatMessage(payload)
end

function GlobalShoutClientExecutor.Stop(_)
	print("GlobalShout:Stop (Client)")
end

return GlobalShoutClientExecutor