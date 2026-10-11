local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TextChatService = game:GetService("TextChatService")
local Workspace = game:GetService("Workspace")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local Player = require(ReplicatedStorage.Utilities.Player)
local Queue = require(ReplicatedStorage.Utilities.Queue)
local Assets = ReplicatedStorage.Assets
local notifications = Player.GetPlayerGui():WaitForChild("Notifications")
local remoteEvent = GetRemoteEvent("Notify")
local remoteEvent2 = GetRemoteEvent("AnnounceToServer")
local remoteEvent3 = GetRemoteEvent("SendSystemMessage")
local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
local NotificationController = {
	Name = "NotificationController",
	_priorityQueue = Queue.new(),
	_normalQueue = Queue.new(),
	_currentJanitor = nil,
	_currentGuiObject = nil,
	Init = function(self)
		remoteEvent.OnClientEvent:Connect(function(data)
			self:_enqueueNormal({
				Message = data.Message,
				Duration = data.Duration,
				Type = data.Type,
				OnPressed = nil,
				HasButton = false,
				IsChat = data.IsChat
			})
		end)
		remoteEvent3.OnClientEvent:Connect(function(p: string)
			TextChatService:WaitForChild("TextChannels"):WaitForChild("RBXGeneral"):DisplaySystemMessage(p)
		end)
		self:BindToServerAnnouncement()
	end,
	BindToServerAnnouncement = function(self)
		remoteEvent2.OnClientEvent:Connect(function(p)
			self:_enqueuePriority({
				Message = p.Message,
				Duration = 10,
				Type = "Info",
				HasButton = false,
				IsChat = false
			})
		end)
	end,
	Notify = function(object, message: string, duration: number?, p: string?, onPressed, hasButton: boolean?, flag: boolean?)
		object:_enqueueNormal({
			Message = message,
			Duration = duration,
			Type = p,
			OnPressed = onPressed,
			HasButton = hasButton,
			IsChat = flag
		})
	end
}

function NotificationController:_enqueueNormal(p)
	self._normalQueue:enqueue(p)
	self:_advance()
end

function NotificationController:_enqueuePriority(p)
	if self._currentJanitor then
		self._currentJanitor:Cleanup()
		self._currentJanitor = nil
	end

	self._priorityQueue:enqueue(p)
	self:_advance()
end

function NotificationController:_advance()
	local v

	if self._priorityQueue:isEmpty() then
		if not self._normalQueue:isEmpty() then
			v = self._normalQueue:dequeue()
		end
	else
		v = self._priorityQueue:dequeue()
	end

	if v then
		self:_show(v)
	end
end

function NotificationController:_show(data)
	local maid = Janitor.new()
	self._currentJanitor = maid
	local clone = Assets.UI.Templates.Notification.NewTemplate:Clone()
	clone.LayoutOrder = os.clock() * 1000
	clone.ClipsDescendants = true
	clone.BackgroundTransparency = 1
	local label = clone.Label
	label.TextTransparency = 1
	label.UIStroke.Transparency = 1
	label.Text = data.Message
	clone.Parent = notifications:FindFirstChild("Container")
	TweenService:Create(clone, tweenInfo, { BackgroundTransparency = 0.5 }):Play()
	TweenService:Create(label, tweenInfo, { TextTransparency = 0 }):Play()
	TweenService:Create(label.UIStroke, tweenInfo, { Transparency = 0 }):Play()
	self._currentGuiObject = clone

	if data.Type == "Error" and label:FindFirstChild("UIStroke") then
		label.UIStroke.Color = Color3.fromRGB(255, 0, 4)
	elseif data.Type == "Purchase" and label:FindFirstChild("UIStroke") then
		label.UIStroke.Color = Color3.fromRGB(255, 67, 158)
	end

	if data.HasButton and data.OnPressed then
		local clone2 = Assets.UI.Templates.Notification.Button:Clone()
		clone2.Parent = label
		maid:Add(clone2.MouseButton1Click:Connect(function()
			Sound.byName("Click")({ Parent = Workspace })
			data.OnPressed()
			maid:Cleanup()
		end), "Disconnect")
	elseif data.OnPressed then
		task.defer(data.OnPressed)
	end

	if data.IsChat then
		TextChatService.TextChannels.RBXGeneral:DisplaySystemMessage(data.Message)
	end

	local tween = TweenService:Create(label, TweenInfo.new(0.5), { TextTransparency = 0 })
	local v

	if label:FindFirstChild("UIStroke") then
		v = TweenService:Create(label.UIStroke, TweenInfo.new(0.5), { Transparency = 0 })
	end

	tween:Play()

	if v then
		v:Play()
	end

	local flag = false

	local function finish()
		if flag then
			return
		end

		flag = true

		if clone and clone.Parent then
			local tween2 = TweenService:Create(clone, tweenInfo2, {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.749, 0)
			})
			tween2:Play()
			TweenService:Create(label, tweenInfo2, { TextTransparency = 1 }):Play()
			TweenService:Create(label.UIStroke, tweenInfo2, { Transparency = 1 }):Play()
			task.delay(tween2.TweenInfo.Time, function()
				if clone then
					clone:Destroy()
				end
			end)
		elseif clone then
			clone:Destroy()
		end

		self._currentJanitor = nil
		self._currentGuiObject = nil
		self:_advance()
	end

	task.delay(data.Duration or 2.5, function()
		finish()
	end)
	maid:Add(task.delay(data.Duration or 2.5, function()
		if not Janitor.Is(maid) then
			return
		end

		maid:Cleanup()
	end))
end

return NotificationController