local StarterGui = game:GetService("StarterGui")
local LocalPlayer = game.Players.LocalPlayer
local PolicyService = game:GetService("PolicyService")
local rbxSystem = game.TextChatService:WaitForChild("TextChannels"):WaitForChild("RBXSystem")

function ChatMessage(value: string, color: Color3)
	local v = value:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub("\"", "&quot;"):gsub("'", "&apos;")
	rbxSystem:DisplaySystemMessage(`<font face="Montserrat" weight="Bold" color="#{color:ToHex()}">{v}</font>`)
end

task.wait(0.5)
ChatMessage("👋 Great to see you, " .. LocalPlayer.DisplayName .. "! 😃", Color3.fromRGB(255, 85, 255))
ChatMessage("✨ Private servers are free!", Color3.fromRGB(255, 255, 0))
ChatMessage("🔎 Type \"/commands\" to view a full list of Chat Commands!", Color3.fromRGB(85, 255, 127))
ChatMessage(
	"👍 Leaving a like & favorite on our experience would be greatly appreciated! ⭐",
	Color3.fromRGB(85, 255, 255)
)
pcall(function()
	local PolicyService2 = game:GetService("PolicyService")

	if table.find(PolicyService2:GetPolicyInfoForPlayerAsync(LocalPlayer).AllowedExternalLinkReferences, "Discord") then
		ChatMessage(
			"💬 Join our Roblox Group & Discord server (discord.gg/cac) to share your outfits! 🔥",
			Color3.fromRGB(170, 170, 255)
		)
	end
end)

if game.PlaceId == 7061415250 then
	ChatMessage(
		"🚧 You are currently in Catalog Avatar Creator's TEST SERVER. Your outfits from the main game will not load here. If you are missing your outfits, then type \"/main server\" to teleport to the main game.",
		Color3.fromRGB(255, 170, 0)
	)
end

game.ReplicatedStorage.Events.ChatMessageRemoteEvent.OnClientEvent:Connect(function(p, p2)
	if
		p2
		and not table.find(PolicyService:GetPolicyInfoForPlayerAsync(LocalPlayer).AllowedExternalLinkReferences, p2)
	then
		return
	end

	ChatMessage(p.Text, p.Color)
end)
game.ReplicatedStorage.Events.SendNotificationRemoteEvent.OnClientEvent:Connect(function(p)
	StarterGui:SetCore("SendNotification", p)
end)