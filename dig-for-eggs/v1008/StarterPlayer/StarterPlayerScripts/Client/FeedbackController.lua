local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NativePrompts = require(script.Parent.UI.NativePrompts)
local FeedbackConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FeedbackConfig"))
local flag = false

local function promptFeedback()
	if flag then
		return
	end

	flag = true
	task.spawn(function()
		local feedback, v = NativePrompts.feedback()

		if not feedback then
			warn(`Failed to prompt feedback submission: {v}`)
		end

		flag = false
	end)
end

return {
	start = function()
		local remoteEvent = ReplicatedStorage:WaitForChild(FeedbackConfig.RemoteName, 10)

		if remoteEvent and remoteEvent:IsA("RemoteEvent") then
			remoteEvent.OnClientEvent:Connect(promptFeedback)
		else
			warn(`Missing ReplicatedStorage.{FeedbackConfig.RemoteName}; feedback prompts will not open.`)
		end
	end
}