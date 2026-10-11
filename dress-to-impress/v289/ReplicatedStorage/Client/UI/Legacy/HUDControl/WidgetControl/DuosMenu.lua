local DuosMenu = {}
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local Player = require(ReplicatedStorage.Utilities.Player)
local LocalPlayer = Players.LocalPlayer
local playerGui = Player.GetPlayerGui()
local Duos = ReplicatedStorage.Assets.UI.Legacy.Duos
local duos = playerGui:WaitForChild("HUD"):WaitForChild("ButtonList"):WaitForChild("Duos")
local notification = duos:WaitForChild("Notification")
local duos2 = playerGui:WaitForChild("Widgets"):WaitForChild("Duos")
duos2:SetAttribute("Active", false)
local leave = duos2:WaitForChild("Leave")
local Template = Duos:WaitForChild("Template")
local remoteEvent = GetRemoteEvent("AvailablePlayersChanged")
local remoteEvent2 = GetRemoteEvent("DuoHandler")
local remoteEvent3 = GetRemoteEvent("PlayerInvite")
local remoteEvent4 = GetRemoteEvent("WasInviteSent")
local remoteFunction = GetRemoteFunction("GetAvailablePlayers")
local boolValue = Instance.new("BoolValue")
boolValue.Value = false
local v = { YourDuo = "Your duo", Invite = "Invite", Sent = "Sent", Accept = "Accept" }
local v2 = {}
local v3 = nil

local function length(items) -- 2 equivalent calls inferred from this helper
	local count = 0

	for _, _ in items do
		count += 1
	end

	return count
end

local function addLeaveButton(_: number) -- 6 equivalent calls inferred from this helper
	leave.Visible = true
end

local function removeLeaveButton() -- 2 equivalent calls inferred from this helper
	leave.Visible = false
end

local function updateButtonTxt(p: number, text: string)
	local v4 = v2[p]

	if v4 then
		v4.Holder.Content.Button.TextButton.TextLabel.Text = text

		if text == "Your duo" then
			v4.LayoutOrder = -1
			addLeaveButton() -- inferred equivalent call
		end
	end
end

local function updateUI(p: number, p2: string)
	local v4 = tonumber(p)

	if not v4 then
		return
	end

	if p2 == "Append" then
		if v3 and v3 ~= v4 or v4 == LocalPlayer.UserId or v2[v4] then
			return
		end

		local clone = Template:Clone()
		v2[v4] = clone
		local playerByUserId = Players:GetPlayerByUserId(v4)

		if playerByUserId then
			local userThumbnailAsync, v5 = Players:GetUserThumbnailAsync(
				v4,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size48x48
			)
			local displayName = playerByUserId.DisplayName
			clone.Holder.Content.Button.TextButton.TextLabel.Text = "Invite"

			if not v5 then
				task.delay(6, function()
					if clone and clone.Parent then
						clone.Holder.Content.Image.ImageLabel.Image = v5 and userThumbnailAsync
							or clone.Holder.Content.Image.ImageLabel.Image
					end
				end)
			end

			clone.Holder.Content.Image.ImageLabel.Image = v5 and userThumbnailAsync
				or clone.Holder.Content.Image.ImageLabel.Image
			clone.Holder.Content.Username.TextLabel.Text = "@" .. displayName
			ButtonHandler(clone.Holder.Content.Button.TextButton, function()
				if not ReplicatedStorage:GetAttribute("DuosEnabled") then
					return
				end

				local text = clone.Holder.Content.Button.TextButton.TextLabel.Text

				if text == "Invite" then
					remoteEvent3:FireServer(v4, "Send")
				elseif text == "Accept" then
					remoteEvent3:FireServer(v4, "Accept")
				end
			end)
			clone.Visible = true
			clone.Parent = duos2.Current.People.ScrollingFrame
		else
			local v5 = v2[v4]

			if not v5 then
				return
			end

			v5.Holder.Content.Button.TextButton.TextLabel.Text = "Pop"

			if v.YourDuo == "Pop" then
				v5.LayoutOrder = -1
				addLeaveButton() -- inferred equivalent call
			end

			return
		end
	elseif p2 == "Pop" and v2[v4] then
		v2[v4]:Destroy()
		v2[v4] = nil
	end

	local noneFound = duos2.Current["None Found"]
	noneFound.Visible = length(v2) <= 0 -- inferred equivalent call
end

local function initUI()
	WidgetHandler.register(duos2, duos2:WaitForChild("Close"), {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5)
	})
	removeLeaveButton() -- inferred equivalent call
	ButtonHandler(leave.Button.TextButton, function()
		remoteEvent2:FireServer()
	end)
	boolValue:GetPropertyChangedSignal("Value"):Connect(function()
		if boolValue.Value then
			notification.Visible = false
		end
	end)
	local v4 = remoteFunction:InvokeServer()

	for _, v5 in v4 do
		local v6 = v5
		task.defer(function()
			updateUI(v6.UserId, "Append")
		end)
	end
end

function DuosMenu.Toggle()
	duos2:SetAttribute("Active", not duos2:GetAttribute("Active"))

	if duos2:GetAttribute("Active") then
		boolValue.Value = true
		WidgetHandler.openUI(duos2)
		local noneFound = duos2.Current["None Found"]
		noneFound.Visible = length(v2) <= 0 -- inferred equivalent call
		task.wait(0.125)
	else
		boolValue.Value = false
		WidgetHandler.closeUI(duos2)
	end
end

task.spawn(initUI)
remoteEvent.OnClientEvent:Connect(updateUI)
remoteEvent3.OnClientEvent:Connect(function(p: number)
	local v4 = v2[p]

	if v4 then
		v4.Holder.Content.Button.TextButton.TextLabel.Text = "Accept"

		if v.YourDuo == "Accept" then
			v4.LayoutOrder = -1
			addLeaveButton() -- inferred equivalent call
		end
	end
end)
remoteEvent4.OnClientEvent:Connect(function(p: number)
	local v4 = v2[p]

	if v4 then
		v4.Holder.Content.Button.TextButton.TextLabel.Text = "Sent"

		if v.YourDuo == "Sent" then
			v4.LayoutOrder = -1
			addLeaveButton() -- inferred equivalent call
		end
	end
end)
remoteEvent2.OnClientEvent:Connect(function(p: number, flag: boolean)
	if flag then
		v3 = p

		if not v2[p] then
			updateUI(p, "Append")
		end

		local v4 = v2[p]

		if v4 then
			v4.Holder.Content.Button.TextButton.TextLabel.Text = "Your duo"

			if v.YourDuo == "Your duo" then
				v4.LayoutOrder = -1
				addLeaveButton() -- inferred equivalent call
			end
		end

		if not duos2.Visible then
			notification.Visible = true
		end

		for k, _ in v2 do
			if k == p then
				continue
			end

			local v5 = tonumber(k)

			if not v5 then
				continue
			end

			if v2[v5] then
				v2[v5]:Destroy()
				v2[v5] = nil
			end

			local noneFound = duos2.Current["None Found"]
			local count = 0

			for _, _ in v2 do
				count += 1
			end

			noneFound.Visible = count <= 0
		end
	elseif not flag then
		if v3 == p then
			v3 = nil
		end

		removeLeaveButton() -- inferred equivalent call
		local v4 = v2[p]

		if v4 then
			v4.Holder.Content.Button.TextButton.TextLabel.Text = "Invite"

			if v.YourDuo == "Invite" then
				v4.LayoutOrder = -1
				addLeaveButton() -- inferred equivalent call
			end
		end

		if not duos2.Visible then
			notification.Visible = true
		end

		local v5 = remoteFunction:InvokeServer()

		for _, v6 in v5 do
			local v7 = v6
			task.defer(function()
				updateUI(v7.UserId, "Append")
			end)
		end
	end
end)
ReplicatedStorage:GetAttributeChangedSignal("DuosEnabled"):Connect(function()
	duos.Visible = ReplicatedStorage:GetAttribute("DuosEnabled") == true
end)
duos.Visible = ReplicatedStorage:GetAttribute("DuosEnabled") == true
return DuosMenu