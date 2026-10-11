local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local Player = require(ReplicatedStorage.Utilities.Player)
local ServerType = ReplicatedStorage.Assets.UI.Templates.ServerType
local LocalPlayer = Players.LocalPlayer
local serverTypes = Player.GetPlayerGui():WaitForChild("ServerTypes")
local remoteEvent = GetRemoteEvent("JoinServer")
local confirm = serverTypes:WaitForChild("Confirm")
local textLabel = confirm:WaitForChild("TextLabel")
local yes = confirm:WaitForChild("Yes")
local close = confirm:WaitForChild("Close")
local twoFactor = serverTypes:WaitForChild("TwoFactor")
local serverHolder = serverTypes:WaitForChild("ServerHolder")
serverHolder:SetAttribute("Active", false)
local close2 = serverHolder:WaitForChild("Background"):WaitForChild("Close")
local _3 = serverHolder.Background:WaitForChild("3")
local _2 = serverHolder.Background:WaitForChild("2")
local Template = ServerType:WaitForChild("Template")
local Place = require(ReplicatedStorage.Content:WaitForChild("Place"))
local v = {
	QuickPlay = "QuickPlay",
	Regular = "Regular",
	VIP = "VIP",
	Pro = "Pro",
	Master = "Master",
	Freeplay = "Freeplay",
	Event = "Summer Quest",
	StyleShowdownLobby = "Style Showdown",
	LGQNA = "Lady Gaga Meet & Greet",
	LinaEventLobby = "Lina Quest Lobby",
	SPECIAL = "Freeplay",
	WinterLobby = "Winter Quest Lobby",
	ValentinesLobby = "Valentine's Quest Lobby",
	Collab = "KATSEYE Quest Lobby"
}
local v2 = {
	QuickPlay = "Quick Play Server",
	Regular = "Regular Server",
	VIP = "VIP Exclusive Server",
	Pro = "Pro Exclusive Server",
	Master = "Master Exclusive Server",
	Freeplay = "Freeplay Mode",
	Event = "Summer Quest",
	LinaEventLobby = "Lina Quest Lobby",
	StyleShowdownLobby = "Style Showdown",
	LGQNA = "Lady Gaga Meet & Greet",
	WinterLobby = "Winter Quest Lobby",
	ValentinesLobby = "Valentine's Quest Lobby",
	Collab = "KATSEYE Quest Lobby",
	SPECIAL = "2024 DTI"
}
local v3 = { Collab = "Please be advised this place has flashing lights. Continue?" }
local v4 = nil

local function promptConfirm(ofType, ofType2, placeId, gameId)
	if ofType == "SPECIAL" then
		ofType = v.SPECIAL
	end

	local v5 = v[ofType]

	if not v5 then
		warn(ofType, ofType2, placeId, gameId)
		v5 = "this"
	end

	textLabel.Text = "Confirm: Are you sure you want to join " .. v5 .. " server?"
	v4 = { ofType = ofType, ofType2 = ofType2, placeId = placeId, gameId = gameId }
	WidgetHandler.openUI(confirm)
end

local function promptTwofactor(ofType) -- 1 equivalent call inferred from this helper
	if not v3[ofType] then
		return
	end

	print("opening two factor")
	twoFactor.TextLabel.Text = v3[ofType]
	WidgetHandler.openUI(twoFactor)
	return true
end

local function teleport() -- 1 equivalent call inferred from this helper
	if v4 == nil then
		return
	end

	remoteEvent:FireServer(v4.ofType, v4.ofType2, v4.placeId, v4.gameId)
end

local function initUI()
	WidgetHandler.register(serverHolder, close2, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})
	WidgetHandler.register(confirm, nil, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})
	WidgetHandler.register(twoFactor, nil, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})

	for _, image in _2:GetChildren() do
		if not image:IsA("ImageLabel") then
			continue
		end

		local v5 = image
		image.Join.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })
			promptConfirm(v5.Name)
		end)
		local v6 = image
		image.MouseEnter:Connect(function()
			TweenService:Create(v6.UIScale, TweenInfo.new(0.3), { Scale = 1.01 }):Play()
		end)
		local v7 = image
		image.MouseLeave:Connect(function()
			TweenService:Create(v7.UIScale, TweenInfo.new(0.3), { Scale = 0.98 }):Play()
		end)
	end

	serverHolder.Background["1"].Freeplay.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		promptConfirm("Freeplay")
	end)
	serverHolder:WaitForChild("SPECIAL").Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		promptConfirm("SPECIAL")
	end)
	serverHolder.SPECIAL.InputBegan:Connect(function(input)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Gamepad1
			and input.UserInputState ~= Enum.UserInputType.Touch
		then
			return
		end

		TweenService:Create(serverHolder.SPECIAL.UIScale, TweenInfo.new(0.2), { Scale = 0.9 }):Play()
	end)
	serverHolder.SPECIAL.InputEnded:Connect(function(input)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Gamepad1
			and input.UserInputState ~= Enum.UserInputType.Touch
		then
			return
		end

		TweenService:Create(serverHolder.SPECIAL.UIScale, TweenInfo.new(0.2), { Scale = 1.05 }):Play()
	end)
	serverHolder.SPECIAL.MouseEnter:Connect(function()
		TweenService:Create(serverHolder.SPECIAL.UIScale, TweenInfo.new(0.2), { Scale = 1.05 }):Play()
	end)
	serverHolder.SPECIAL.MouseLeave:Connect(function()
		TweenService:Create(serverHolder.SPECIAL.UIScale, TweenInfo.new(0.2), { Scale = 1 }):Play()
	end)
	serverHolder.Background["1"].Friends.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		serverHolder.Background["1"].Visible = false
		serverHolder.Background["2"].Visible = false
		serverHolder.Background["3"].Visible = true

		for _, frame in pairs(_3.ScrollingFrame:GetChildren()) do
			if frame:IsA("Frame") then
				frame:Destroy()
			end
		end

		_3.ScrollingFrame.Visible = false
		_3.NoFriends.Visible = true
		local success, friendsOnline = pcall(LocalPlayer.GetFriendsOnline, LocalPlayer, 200)

		if not success then
			warn(friendsOnline)
			return
		end

		for _, v5 in friendsOnline do
			if not (v5.IsOnline and v5.PlaceId) then
				continue
			end

			local v6 = nil

			for k, v7 in pairs(Place) do
				if v7 == v5.PlaceId then
					v6 = k
				end
			end

			if not v6 then
				continue
			end

			_3.ScrollingFrame.Visible = true
			_3.NoFriends.Visible = false
			local clone = Template:Clone()
			local content = clone.Content
			local userThumbnailAsync, v7 = Players:GetUserThumbnailAsync(
				v5.VisitorId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size100x100
			)
			content.HeadShot.Image = v7 and userThumbnailAsync or content.Image.ImageLabel.Image
			content.DisplayName.Text = v5.DisplayName
			content.Place.Text = v2[v6]
			local v8 = v5
			content.Join.Activated:Connect(function()
				Sound.byName("Click")({ Parent = workspace })
				promptConfirm("Friends", v6, v8.PlaceId, v8.GameId)
			end)
			clone.Parent = _3.ScrollingFrame
		end
	end)
	yes.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })

		if not promptTwofactor(v4.ofType) then -- inferred equivalent call
			teleport() -- inferred equivalent call
			WidgetHandler.closeUI(confirm)
		end
	end)
	close.Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		serverHolder:SetAttribute("Active", true)
		WidgetHandler.openUI(serverHolder)
	end)
	_3:WaitForChild("Return").Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		serverHolder.Background["1"].Visible = true
		serverHolder.Background["2"].Visible = true
		serverHolder.Background["3"].Visible = false
	end)
	twoFactor:WaitForChild("Close").Activated:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		serverHolder:SetAttribute("Active", true)
		WidgetHandler.openUI(serverHolder)
	end)
	twoFactor:WaitForChild("Yes").Activated:Connect(function()
		if v4 ~= nil then
			remoteEvent:FireServer(v4.ofType, v4.ofType2, v4.placeId, v4.gameId)
		end

		WidgetHandler.closeUI(twoFactor)
	end)
end

task.spawn(initUI)