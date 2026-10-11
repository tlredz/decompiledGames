local Players = game:GetService("Players")
local GroupService = game:GetService("GroupService")
local LocalPlayer = Players.LocalPlayer

local function promptGroupJoin()
	local isInGroup = LocalPlayer:IsInGroup(1009762711)

	if isInGroup then
		print("Already in group")
	elseif not isInGroup then
		local success, result = pcall(function()
			return GroupService:PromptJoinAsync(1009762711)
		end)

		if success then
			if result == Enum.GroupMembershipStatus.Joined then
				print("Player joined the group!")
			elseif result == Enum.GroupMembershipStatus.JoinRequestPending then
				print("Join request sent")
			elseif result == Enum.GroupMembershipStatus.AlreadyMember then
				print("Already a member")
			else
				print("Did not join or not eligible")
			end
		else
			warn("Prompt failed: ", result)
		end
	end
end

return {
	Init = function(_)
		task.spawn(function()
			task.wait(360)
			promptGroupJoin()
		end)
	end
}