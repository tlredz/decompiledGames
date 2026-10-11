local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
local CommandNetworkingTestClientExecutor = {
	PayloadType = module.strictInterface({ Text = module.string })
}

local function displayChatMessage(text: string, p: string?)
	if p then
		text = `[{p}] {text}`
	end

	if TextChatService.ChatVersion == Enum.ChatVersion.LegacyChatService then
		StarterGui:SetCore("ChatMakeSystemMessage", {
			Text = text,
			Color = Color3.fromRGB(249, 217, 56)
		})
	else
		TextChatService.TextChannels.RBXSystem:DisplaySystemMessage(`<font color="rgb(249, 217, 56)">{text}</font>`)
	end
end

function CommandNetworkingTestClientExecutor.Start(data)
	local payload = data.Payload
	print("CommandNetworkingTest:Start (Client)", payload)
	displayChatMessage(payload.Text, "Networking Test")
	local shoutUpdateConnection = data.Server.ShoutUpdate:Connect(function(p)
		print("[Client] Received shout update:", p.Text)
		displayChatMessage(p.Text, "Update")
	end)
	data.Janitor:Add(shoutUpdateConnection)
	local v = data.Server.Volume:Observe(function(p: number)
		print(`[Client] Volume changed: {oldVolume} → {p}`)
	end)
	data.Janitor:Add(v)
	local v2 = data.Server.ShoutCount:Observe(function(p: number)
		print(`[Client] Shout count is now: {p}`)
	end)
	data.Janitor:Add(v2)
	task.delay(2, function()
		data.Server.UserReaction:Fire({ Emoji = "👍", Message = "Great shout!" })
	end)
	task.delay(3, function()
		print("[Client] Calling GetShoutHistory...")
		data.Server:GetShoutHistory(10):andThen(function(p)
			print("[Client] History response:", p)
		end):catch(function(p)
			warn("[Client] GetShoutHistory failed:", p)
		end)
		print("[Client] Calling RequestRepeat...")
		data.Server:RequestRepeat("User clicked button"):andThen(function(p)
			print("[Client] Repeat response:", p)
		end):catch(function(p)
			warn("[Client] RequestRepeat failed:", p)
		end)
		local v3, v4 = data.Server:GetShoutHistory(5):await()

		if v3 then
			print("[Client] History (await):", v4)
		else
			warn("[Client] Failed to get history:", v4)
		end
	end)
	task.delay(1, function()
		local v3 = data.Server.Volume:Get()
		print(`[Client] Current volume: {v3}`)
	end)
end

function CommandNetworkingTestClientExecutor.Stop(_)
	print("CommandNetworkingTest:Stop (Client)")
end

return CommandNetworkingTestClientExecutor