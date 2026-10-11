local Players = game:GetService("Players")
local SocialService = game:GetService("SocialService")
local GroupService = game:GetService("GroupService")
local PopupCursor = require(script.Parent.PopupCursor)
local flag = false
local NativePrompts = {}

function NativePrompts.eventSignup(p)
	return PopupCursor.prompt(function()
		return SocialService:PromptRsvpToEventAsync(p)
	end)
end

function NativePrompts.feedback()
	return PopupCursor.prompt(function()
		return SocialService:PromptFeedbackSubmissionAsync()
	end)
end

function NativePrompts.joinGroup(p)
	return PopupCursor.prompt(function()
		return GroupService:PromptJoinAsync(p)
	end)
end

function NativePrompts.start()
	if flag then
		return
	end

	flag = true
	local localPlayer = Players.LocalPlayer
	local screen = PopupCursor.screen("PurchasePromptCursor")
	local v = { "ProductPurchaseOpen", "PassPurchaseOpen", "OfflinePurchaseOpen" }

	local function refresh()
		local enabled = false

		for _, attributeName in v do
			if localPlayer:GetAttribute(attributeName) ~= true then
				continue
			end

			enabled = true
			break
		end

		screen.Enabled = enabled
	end

	for _, v2 in v do
		localPlayer:GetAttributeChangedSignal(v2):Connect(refresh)
	end

	refresh()
end

return NativePrompts