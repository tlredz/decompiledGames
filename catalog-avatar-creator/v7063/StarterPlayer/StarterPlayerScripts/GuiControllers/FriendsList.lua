local LocalPlayer = game.Players.LocalPlayer
local SocialService = game:GetService("SocialService")
game:GetService("ContentProvider")
local friendsList = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("FriendsList")
local scriptTemplates = friendsList:WaitForChild("ScriptTemplates")
local main = friendsList:WaitForChild("Main")
local pageHolder = main:WaitForChild("PageHolder")
local uiPageLayout = pageHolder:WaitForChild("UIPageLayout")
local pageButtons = main:WaitForChild("PageButtons")
local inviteFriends = main:WaitForChild("InviteFriends")

function GetSortedFriendsList()
	local friendsAsync = game.Players:GetFriendsAsync(LocalPlayer.UserId)
	local v = {}
	local usernames = {}

	repeat
		local currentPage = friendsAsync:GetCurrentPage()

		for _, v2 in pairs(currentPage) do
			v[string.lower(v2.Username)] = v2
			table.insert(usernames, string.lower(v2.Username))
		end

		local isFinished = friendsAsync.IsFinished

		if not isFinished then
			friendsAsync:AdvanceToNextPageAsync()
		end
	until isFinished

	table.sort(usernames)
	local result = {}

	for _, v2 in pairs(usernames) do
		table.insert(result, v[string.lower(v2)])
	end

	return result
end

local clones = {}

local function LoadFriends()
	local v = GetSortedFriendsList()

	if #v <= 0 then
		main.NoFriendsNotice.Visible = true
		pageButtons.Visible = false
	else
		local v2 = 0

		for k, v3 in pairs(v) do
			local v4 = math.ceil(k / 6)

			if not clones[v4] then
				local clone = scriptTemplates.Page:Clone()
				clone.Name = v4
				clone.LayoutOrder = v4
				clone.Parent = pageHolder
				clones[v4] = clone
				v2 = v4
			end

			local parent = clones[v4]
			local clone = scriptTemplates.FriendButton:Clone()
			clone.Username.Text = v3.Username
			clone.PlayerImage.Image = "rbxthumb://type=Avatar&id=" .. v3.Id .. "&w=352&h=352"
			clone.Parent = parent
			clone.MouseEnter:Connect(function()
				clone.PlayerImage:TweenSize(
					UDim2.fromScale(1.2, 1.2),
					Enum.EasingDirection.Out,
					Enum.EasingStyle.Quint,
					0.35,
					true
				)
			end)
			clone.MouseLeave:Connect(function()
				clone.PlayerImage:TweenSize(
					UDim2.fromScale(1, 1),
					Enum.EasingDirection.Out,
					Enum.EasingStyle.Quint,
					0.35,
					true
				)
			end)
			local v5 = true
			local v6 = v3
			clone.Activated:Connect(function()
				if not v5 then
					return
				end

				v5 = false
				game.ReplicatedStorage.Events.ClientInspectHumanoidDescription:Fire({
					HumanoidDescription = game.Players:GetHumanoidDescriptionFromUserId(v6.Id),
					Title = v6.Username .. "'s Avatar",
					FrameToMakeVisibleAfterClosing = main
				})
				task.wait(0.5)
				v5 = true
			end)
		end

		pageButtons.Visible = v2 >= 2
	end
end

pageButtons.Next.Activated:Connect(function()
	uiPageLayout:Next()
end)
pageButtons.Previous.Activated:Connect(function()
	uiPageLayout:Previous()
end)
uiPageLayout:GetPropertyChangedSignal("CurrentPage"):Connect(function()
	pageButtons.PageNumber.Text = "Page " .. (uiPageLayout.CurrentPage and uiPageLayout.CurrentPage.Name or "N/A")
end)
task.defer(function()
	local friends = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBar"):WaitForChild("DropdownMenu"):WaitForChild("List"):WaitForChild(
		"Friends",
		5
	)

	if not friends then
		return
	end

	friends.Activated:Connect(function()
		main.Visible = not main.Visible

		if main.Visible then
			game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(friendsList)
		end
	end)
end)
main.Exit.Activated:Connect(function()
	main.Visible = false
end)
game.TextChatService.ChatCommands.Friends.Triggered:Connect(function(_, _: string)
	main.Visible = not main.Visible

	if main.Visible then
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(friendsList)
	end
end)
game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if p ~= friendsList then
		main.Visible = false
	end
end)

if SocialService:CanSendGameInviteAsync(LocalPlayer) then
	inviteFriends.Visible = true
	inviteFriends.Activated:Connect(function()
		SocialService:PromptGameInvite(LocalPlayer)
	end)
else
	inviteFriends.Visible = false
end

main:GetPropertyChangedSignal("Visible"):Once(LoadFriends)