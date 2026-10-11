local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local Events = ReplicatedStorage:WaitForChild("Events")
local RequestRobuxTransfer = Events:WaitForChild("RequestRobuxTransfer")
local OpenRobuxTransferUI = Events:WaitForChild("OpenRobuxTransferUI")
local mainFrame = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("RobuxTransfersGui"):WaitForChild("MainFrame")
local closeButton = mainFrame:WaitForChild("TitleBar"):WaitForChild("CloseButton")
local tabFrame = mainFrame:WaitForChild("TabFrame")
local friendsTab = tabFrame:WaitForChild("FriendsTab")
local usernameTab = tabFrame:WaitForChild("UsernameTab")
local searchBar = mainFrame:WaitForChild("SearchBar")
local searchInput = searchBar:WaitForChild("SearchInput")
local usernameInput = mainFrame:WaitForChild("UsernameInput")
local usernameBox = usernameInput:WaitForChild("UsernameBox")
local friendsList = mainFrame:WaitForChild("FriendsList")
local loadingLabel = friendsList:WaitForChild("LoadingLabel")
local noResultsLabel = friendsList:WaitForChild("NoResultsLabel")
local friendTemplate = mainFrame:WaitForChild("FriendTemplate")
local selectedUser = mainFrame:WaitForChild("SelectedFrame"):WaitForChild("SelectedUser")
local amountInput = mainFrame:WaitForChild("AmountFrame"):WaitForChild("AmountInput")
local sendButton = mainFrame:WaitForChild("SendButton")
local statusLabel = mainFrame:WaitForChild("StatusLabel")
local userPreview = mainFrame:WaitForChild("UserPreview")
local avatar = userPreview:WaitForChild("Avatar")
local displayName = userPreview:WaitForChild("DisplayName")
local username = userPreview:WaitForChild("Username")
local hint = userPreview:WaitForChild("Hint")
local notFound = userPreview:WaitForChild("NotFound")
local uiScale = mainFrame:WaitForChild("UIScale")
mainFrame.Visible = false
local CurrentCamera = workspace.CurrentCamera

local function updateScale()
	local viewportSize = CurrentCamera.ViewportSize
	uiScale.Scale = math.clamp(math.min(viewportSize.X / 1000, viewportSize.Y / 781), 0.1, 1e999)
end

local ViewportSize = CurrentCamera.ViewportSize
uiScale.Scale = math.clamp(math.min(ViewportSize.X / 1000, ViewportSize.Y / 781), 0.1, 1e999)
CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
local v = "friends"
local v2 = nil
local v3 = ""
local clones = {}
local v4 = {}

local function showStatus(text: string, flag: boolean)
	statusLabel.Text = text
	statusLabel.TextColor3 = flag and Color3.fromRGB(255, 100, 100) or Color3.fromRGB(100, 255, 130)
	statusLabel.Visible = true
	task.delay(4, function()
		if statusLabel.Text == text then
			statusLabel.Visible = false
		end
	end)
end

OpenRobuxTransferUI.Event:Connect(function(player)
	local userId = nil
	local name = nil
	local displayName2 = nil

	if typeof(player) == "Instance" and player:IsA("Player") then
		userId = player.UserId
		name = player.Name
		displayName2 = player.DisplayName
	elseif typeof(player) == "number" then
		pcall(function()
			name = Players:GetNameFromUserIdAsync(player)
		end)
		userId = player
	elseif typeof(player) == "string" then
		local v5 = string.gsub(player, "^@", "")
		pcall(function()
			userId = Players:GetUserIdFromNameAsync(v5)
		end)

		if userId then
			name = v5
		end
	end

	if userId and name then
		if not displayName2 then
			displayName2 = name
			pcall(function()
				local nameFromUserIdAsync = Players:GetNameFromUserIdAsync(userId)

				if nameFromUserIdAsync then
					displayName2 = nameFromUserIdAsync
				end
			end)
		end

		mainFrame.Visible = true
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(not mainFrame.Visible, { "PromptRobuxTransfers" })
		switchTab("username")
		usernameBox.Text = name
		setSelectedRecipient(userId, displayName2, name)
		showPreviewUser(userId, displayName2, name)
	else
		mainFrame.Visible = true
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(not mainFrame.Visible, { "PromptRobuxTransfers" })
		switchTab("username")
		showPreviewNotFound()
		showStatus("User not found.", true)
	end
end)

function setSelectedRecipient(p: number?, p2: string, p3: string)
	v2 = p

	if p then
		v3 = p2
		selectedUser.Text = p2 .. " (@" .. p3 .. ")"
		selectedUser.TextColor3 = Color3.fromRGB(230, 230, 235)
	else
		v3 = ""
		selectedUser.Text = "Select a recipient..."
		selectedUser.TextColor3 = Color3.fromRGB(100, 100, 110)
	end
end

local function highlightEntry(clone)
	for _, v5 in clones do
		v5.BackgroundColor3 = Color3.fromRGB(46, 48, 50)
	end

	clone.BackgroundColor3 = Color3.fromRGB(90, 93, 97)
end

local function clearFriendEntries() -- 1 equivalent call inferred from this helper
	for _, v5 in clones do
		v5:Destroy()
	end

	clones = {}
end

local function createFriendEntry(data)
	local clone = friendTemplate:Clone()
	clone.Name = "Friend_" .. data.Id
	clone.Visible = true
	clone.Parent = friendsList
	local displayName = clone:FindFirstChild("DisplayName")
	displayName.Text = data.DisplayName
	local username = clone:FindFirstChild("Username")
	username.Text = "@" .. data.Username
	local avatar2 = clone:FindFirstChild("Avatar")
	local success, result = pcall(function()
		return `rbxthumb://type=Avatar&id={data.Id}&w=150&h=150`
	end)

	if success and result then
		avatar2.Image = result
	end

	local onlineDot = clone:FindFirstChild("OnlineDot")

	if onlineDot then
		onlineDot.BackgroundColor3 = data.IsOnline and Color3.fromRGB(0, 176, 111) or Color3.fromRGB(90, 93, 97)
	end

	clone.MouseButton1Click:Connect(function()
		highlightEntry(clone)
		setSelectedRecipient(data.Id, data.DisplayName, data.Username)
	end)
	table.insert(clones, clone)
	return clone
end

local function filterFriends(text: string)
	local v5 = string.lower(text)
	local v6 = false

	for _, v7 in clones do
		if text == "" then
			v7.Visible = true
			v6 = true
		else
			local text2 = string.lower(v7:FindFirstChild("DisplayName").Text)
			local text3 = string.lower(v7:FindFirstChild("Username").Text)
			local v8 = string.find(text2, v5, 1, true) or string.find(text3, v5, 1, true)
			v7.Visible = v8 ~= nil

			if v8 then
				v6 = true
			end
		end
	end

	noResultsLabel.Visible = not v6 and text ~= ""
end

local function loadFriends()
	loadingLabel.Visible = true
	noResultsLabel.Visible = false
	clearFriendEntries() -- inferred equivalent call
	local success, result = pcall(function()
		local friendsAsync = Players:GetFriendsAsync(LocalPlayer.UserId)

		while true do
			local currentPage = friendsAsync:GetCurrentPage()

			for _, v5 in currentPage do
				table.insert(v4, {
					Id = v5.Id,
					Username = v5.Username,
					DisplayName = v5.DisplayName or v5.Username,
					IsOnline = v5.IsOnline
				})
			end

			if friendsAsync.IsFinished then
				break
			else
				friendsAsync:AdvanceToNextPageAsync()
			end
		end
	end)
	loadingLabel.Visible = false

	if success and #v4 > 0 then
		table.sort(v4, function(a, b)
			if a.IsOnline == b.IsOnline then
				return string.lower(a.DisplayName) < string.lower(b.DisplayName)
			end

			return a.IsOnline
		end)

		for _, v5 in v4 do
			createFriendEntry(v5)
		end
	else
		if success then
			noResultsLabel.Text = "No friends found."
		else
			warn("[RobuxTransfers] Failed to load friends:", result)
			noResultsLabel.Text = "Failed to load friends."
		end

		noResultsLabel.Visible = true
	end
end

local function resetPreview() -- 1 equivalent call inferred from this helper
	avatar.Image = ""
	avatar.Visible = false
	displayName.Text = ""
	displayName.Visible = false
	username.Text = ""
	username.Visible = false
	notFound.Visible = false
	hint.Visible = true
end

function showPreviewUser(p: number, text: string, p2: string)
	hint.Visible = false
	notFound.Visible = false
	avatar.Visible = true
	displayName.Visible = true
	username.Visible = true
	displayName.Text = text
	username.Text = "@" .. p2
	local success, result = pcall(function()
		return Players:GetUserThumbnailAsync(p, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
	end)

	if success and result then
		avatar.Image = result
	end
end

function showPreviewNotFound()
	hint.Visible = false
	avatar.Visible = false
	displayName.Visible = false
	username.Visible = false
	notFound.Visible = true
end

function switchTab(p: string)
	v = p
	setSelectedRecipient(nil, "", "")

	if p == "friends" then
		friendsTab.BackgroundColor3 = Color3.fromRGB(90, 93, 97)
		friendsTab.TextColor3 = Color3.fromRGB(255, 255, 255)
		usernameTab.BackgroundColor3 = Color3.fromRGB(52, 54, 56)
		usernameTab.TextColor3 = Color3.fromRGB(180, 180, 180)
		searchBar.Visible = true
		usernameInput.Visible = false
		friendsList.Visible = true
		userPreview.Visible = false
	else
		usernameTab.BackgroundColor3 = Color3.fromRGB(90, 93, 97)
		usernameTab.TextColor3 = Color3.fromRGB(255, 255, 255)
		friendsTab.BackgroundColor3 = Color3.fromRGB(52, 54, 56)
		friendsTab.TextColor3 = Color3.fromRGB(180, 180, 180)
		searchBar.Visible = false
		usernameInput.Visible = true
		friendsList.Visible = false
		userPreview.Visible = true
		resetPreview() -- inferred equivalent call
	end
end

task.defer(function()
	local promptRobuxTransfers = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBarAlignedRight"):WaitForChild(
		"PromptRobuxTransfers",
		5
	)

	if not promptRobuxTransfers then
		return
	end

	promptRobuxTransfers.Activated:Connect(function()
		mainFrame.Visible = not mainFrame.Visible

		if mainFrame.Visible and #clones == 0 then
			task.spawn(loadFriends)
		end

		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(not mainFrame.Visible, { "PromptRobuxTransfers" })
	end)
	local parent = promptRobuxTransfers.Parent

	local function updateToggleButtonVisibility() -- 1 equivalent call inferred from this helper
		if LocalPlayer.HasRobloxSubscription then
			promptRobuxTransfers.Parent = parent
		else
			promptRobuxTransfers.Parent = script
		end
	end

	updateToggleButtonVisibility() -- inferred equivalent call
	LocalPlayer:GetPropertyChangedSignal("HasRobloxSubscription"):Connect(updateToggleButtonVisibility)
end)
closeButton.Activated:Connect(function()
	mainFrame.Visible = false
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
end)
friendsTab.MouseButton1Click:Connect(function()
	switchTab("friends")
end)
usernameTab.MouseButton1Click:Connect(function()
	switchTab("username")
end)
searchInput:GetPropertyChangedSignal("Text"):Connect(function()
	filterFriends(searchInput.Text)
end)
usernameBox.FocusLost:Connect(function(p)
	if not p then
		return
	end

	local v5 = string.gsub(usernameBox.Text, "^@", "")

	if v5 == "" then
		return
	end

	local success, result = pcall(function()
		return Players:GetUserIdFromNameAsync(v5)
	end)

	if success and result then
		local v6 = v5
		pcall(function()
			local nameFromUserIdAsync = Players:GetNameFromUserIdAsync(result)

			if nameFromUserIdAsync then
				v6 = nameFromUserIdAsync
			end
		end)
		setSelectedRecipient(result, v6, v5)
		showPreviewUser(result, v6, v5)
	else
		setSelectedRecipient(nil, "", "")
		showPreviewNotFound()
		showStatus("User not found: " .. v5, true)
	end
end)
amountInput:GetPropertyChangedSignal("Text"):Connect(function()
	local text = string.gsub(amountInput.Text, "[^%d]", "")

	if text ~= amountInput.Text then
		amountInput.Text = text
	end
end)
sendButton.MouseButton1Click:Connect(function()
	if not v2 then
		showStatus("Please select a recipient first.", true)
		return
	end

	local text = tonumber(amountInput.Text)

	if not text or text <= 0 then
		showStatus("Please enter a valid amount.", true)
		return
	end

	local v5 = math.floor(text)
	sendButton.BackgroundColor3 = Color3.fromRGB(90, 93, 97)
	sendButton.Text = "Processing..."
	local v6 = RequestRobuxTransfer:InvokeServer(v2, v5)

	if v6.Message then
		showStatus(v6.Message, not v6.Success)
	end

	sendButton.BackgroundColor3 = Color3.fromRGB(47, 217, 128)
	sendButton.Text = "Send Robux"
end)