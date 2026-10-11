local CodesMenu = {}
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
local ConfettiEffect = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ConfettiEffect"))
local Spring = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
local Registry = require(ReplicatedStorage.Content.Code.Registry)
local Registry2 = require(ReplicatedStorage.Content.Item.Registry)
local Item = require(ReplicatedStorage.Content.Item.Item)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local Sound = require(ReplicatedStorage.Utilities.Sound)
require(ReplicatedStorage.Content.Types)
local Reward = require(ReplicatedStorage.Content.Reward)
local Player = require(ReplicatedStorage.Utilities.Player)
local LocalPlayer = Players.LocalPlayer
local playerGui = Player.GetPlayerGui()
local Codes = ReplicatedStorage.Assets.UI.Legacy.Codes
local codes = playerGui:WaitForChild("Codes")
codes:SetAttribute("Active", false)
local frame = codes:WaitForChild("Frame")
local textBox = frame:WaitForChild("Background"):WaitForChild("TextBox")
local redeem = frame:WaitForChild("Background"):WaitForChild("Redeem")
local dlc = frame:WaitForChild("Background"):WaitForChild("DLC")
local dlc2 = frame:WaitForChild("DLC")
local dlcInbox = frame:WaitForChild("DLCInbox")
local background = codes:WaitForChild("Background")
local display = background:WaitForChild("Display")
background:WaitForChild("Title")
local button = background:WaitForChild("Button")
local blurEffect = Instance.new("BlurEffect")
blurEffect.Parent = script
local ToggleTemplate = Codes:WaitForChild("ToggleTemplate")
local Template = Codes:WaitForChild("Template")
Codes:WaitForChild("NewItem")
local remoteEvent = GetRemoteEvent("CodeClaimed")
GetRemoteFunction("ClaimToyCode")
local remoteFunction = GetRemoteFunction("ClaimCode")
local PhatMojoDLC = ReplicatedStorage:WaitForChild("PhatMojoDLC", 10)

if not PhatMojoDLC then
	warn("[PhatMojo DLC InboxUI] PhatMojoDLC remotes folder not found")
end

local DLC_RequestInbox = PhatMojoDLC:WaitForChild("DLC_RequestInbox", 5)
local DLC_InboxUpdate = PhatMojoDLC:WaitForChild("DLC_InboxUpdate", 5)
PhatMojoDLC:WaitForChild("DLC_RewardNotification", 5)
local DLC_RedeemReward = PhatMojoDLC:WaitForChild("DLC_RedeemReward", 5)
local DLC_RedeemCode = PhatMojoDLC:WaitForChild("DLC_RedeemCode", 5)
local DLC_RedeemResult = PhatMojoDLC:WaitForChild("DLC_RedeemResult", 5)
local template = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("Templates"):WaitForChild("DLC"):WaitForChild("Template")
local flag = false
local activatedConnection = nil
local tweenInfo = TweenInfo.new(0.5)
local allWithType = Registry2:GetAllWithType(Item.Type.MakeupPack)
local allWithType2 = Registry2:GetAllWithType(Item.Type.PatternPack)
local v = { pending = 0, processing = 0, needsVerification = 0, history = 0 }
v.pending = {}
v.processing = {}
v.needsVerification = {}
v.history = {}
local v2 = { pending = "No pending rewards", history = "No reward history yet" }
local v3 = {
	pending = Color3.fromRGB(255, 180, 50),
	processing = Color3.fromRGB(100, 150, 255),
	success = Color3.fromRGB(80, 200, 120),
	err = Color3.fromRGB(255, 80, 80)
}
local v4 = {}
local message = nil
local flag2 = false
local now = 0
local name = "pending"

local function forEach(items, callback)
	for _, item in items do
		callback(item)
	end
end

local function populateIcon(image: string, image2: string?, flag3: boolean?)
	local clone = flag3 and ToggleTemplate:Clone() or Template:Clone()
	clone.Icon.Image = image

	if image2 then
		clone.MainItem.Image = image2
	end

	clone.Parent = display
	Spring.target(clone.UIScale, 0.6, 4, { Scale = 1 })
end

local function redeemEffect(data)
	if data then
		Codes.NewItem:Play()
		background.Visible = true
		blurEffect.Size = 24
		blurEffect.Parent = Lighting
		TweenService:Create(background:WaitForChild("Backdrop"), tweenInfo, {
			ImageTransparency = 0.35
		}):Play()
		task.wait(0.05)

		if data.FakeIcon then
			local fakeIcon = data.FakeIcon
			local clone = Template:Clone()
			clone.Icon.Image = fakeIcon
			clone.Parent = display
			Spring.target(clone.UIScale, 0.6, 4, { Scale = 1 })
		elseif data.ToyCode then
			if allWithType[data.Code] then
				local image = allWithType[data.Code].Render[1]
				local clone = Template:Clone()
				clone.Icon.Image = image
				clone.Parent = display
				Spring.target(clone.UIScale, 0.6, 4, { Scale = 1 })
			elseif allWithType2[data.Code] then
				local image = allWithType2[data.Code].Render[1]
				local clone = Template:Clone()
				clone.Icon.Image = image
				clone.Parent = display
				Spring.target(clone.UIScale, 0.6, 4, { Scale = 1 })
			elseif Registry2:Get(data.Code) then
				local image = Registry2:Get(data.Code).Render[2]
				local clone = Template:Clone()
				clone.Icon.Image = image
				clone.Parent = display
				Spring.target(clone.UIScale, 0.6, 4, { Scale = 1 })
			end
		elseif data.ToggleUnlock then
			local clone = ToggleTemplate:Clone() or Template:Clone()
			clone.Icon.Image = "rbxassetid://90275488548128"
			clone.MainItem.Image = "rbxassetid://111594248037199"
			clone.Parent = display
			Spring.target(clone.UIScale, 0.6, 4, { Scale = 1 })
		else
			local v5 = Registry:Get(data.Code)

			if not v5 then
				return
			end

			for _, reward in v5.Rewards do
				if reward.Type ~= Reward.Type.Item then
					continue
				end

				local image = Registry2:Get(reward.ItemName).Render[2]
				local clone = Template:Clone()
				clone.Icon.Image = image
				clone.Parent = display
				Spring.target(clone.UIScale, 0.6, 4, { Scale = 1 })
				task.wait(0.075)
			end
		end

		task.wait(0.075)
		ConfettiEffect()
		task.wait(0.5)
	else
		background.Visible = false
		blurEffect.Size = 0
		blurEffect.Parent = script
		local backdrop = background:WaitForChild("Backdrop")
		backdrop.ImageTransparency = 1
	end
end

local function clearDisplay()
	local children = display:GetChildren()

	local function fn(frame2) -- 1 equivalent call inferred from this helper
		if frame2:IsA("Frame") then
			frame2:Destroy()
		end
	end

	for _, v5 in children do
		fn(v5) -- inferred equivalent call
	end
end

local function onRedeem(code: string, flag3: boolean, flag4: boolean, fakeIcon: string?, flag5: boolean?)
	if flag3 then
		WidgetHandler.closeUI(frame)
		task.spawn(function()
			redeemEffect({ Code = code, ToyCode = flag4, FakeIcon = fakeIcon, ToggleUnlock = flag5 })
		end)
	end

	if activatedConnection ~= nil then
		activatedConnection:Disconnect()
	end

	activatedConnection = button.Activated:Connect(function()
		activatedConnection:Disconnect()
		Sound.byName("Click")({ Parent = workspace })
		redeemEffect()
		local children = display:GetChildren()

		local function fn(frame2) -- 1 equivalent call inferred from this helper
			if frame2:IsA("Frame") then
				frame2:Destroy()
			end
		end

		for _, v5 in children do
			fn(v5) -- inferred equivalent call
		end
	end)
end

local function isValidToyCode(text: string) -- 1 equivalent call inferred from this helper
	return text:match("^[A-Za-z0-9]+$") and string.len(text) >= 10
end

local function initUI()
	WidgetHandler.register(frame, frame:WaitForChild("Close"), {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})
	task.defer(clearDisplay)
	ButtonHandler(redeem, function()
		Sound.byName("Click")({ Parent = workspace })

		if flag then
			return
		end

		flag = true
		local v5 = remoteFunction:InvokeServer(textBox.Text)

		if not (v5 and v5.Success) then
			NotificationController:Notify(v5.Response, 3)
		end

		task.wait(0.25)
		flag = false
	end)

	if UserInputService.KeyboardEnabled and UserInputService.MouseEnabled then
		ButtonHandler(dlc2.Redeem, function()
			if isValidToyCode(dlc2.TextBox.Text) then -- inferred equivalent call
				DLC_RedeemCode:FireServer(dlc2.TextBox.Text)
			else
				NotificationController:Notify("Not a valid DLC code.")
			end
		end)
		ButtonHandler(dlc2.Inbox, function()
			dlc2.Visible = false
			dlcInbox.Visible = true
		end)
		ButtonHandler(dlcInbox.Close, function()
			dlcInbox.Visible = false
			dlc2.Visible = true
		end)
		DLC_RedeemResult.OnClientEvent:Connect(function(data)
			if not data.success then
				NotificationController:Notify("Error: " .. (data.message or "Redemption failed. Please try again."))
				return
			end

			if data.type ~= "UGC" or not data.robloxCode then
				NotificationController:Notify("Toy code redeemed.")
				return
			end

			NotificationController:Notify("Success! " .. (data.message or "Code redeemed!"))
			NotificationController:Notify(
				"Your code is a UGC (Roblox Avatar) item.  Your new UGC Roblox code is: " .. data.robloxCode .. ". Redeem at Roblox.com/Redeem",
				15
			)
		end)
	end

	if UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled or UserInputService.MouseEnabled) then
		dlc2:Destroy()
		dlc2 = nil
		dlcInbox.Close:Destroy()
		dlc.TextLabel.Text = "DLC Inbox"
	end

	ButtonHandler(dlc, function()
		if dlc2 == nil then
			dlcInbox.Visible = not dlcInbox.Visible
			return
		end

		dlc2.Visible = not dlc2.Visible
		dlcInbox.Visible = false
	end)

	local function resetCheckButton() -- 3 equivalent calls inferred from this helper
		flag2 = false
		dlcInbox.CheckRewards.Label.Text = "Check For Rewards"
	end

	local function updateOptions()
		for _, child in dlcInbox.Options:GetChildren() do
			child.Chosen.Visible = string.lower(child.Name) == name
		end
	end

	local function generateVisual(data, p: string)
		local v5 = p == "pending"
		local v6 = p == "needsVerification"
		local clone = template:Clone()
		local dlcDescr = data.dlcDescr or data.dlcType or "Unknown Reward"
		local dlcQuantity = tonumber(data.dlcQuantity) or 1
		local DLC_Type = clone.Bg.DLC_Type

		if dlcQuantity > 1 then
			dlcDescr = dlcQuantity .. "x " .. dlcDescr or dlcDescr
		end

		DLC_Type.Text = dlcDescr
		local source = data.source or "unknown"
		local v7 = not data.redeemedAt and "" or tostring(data.redeemedAt):sub(1, 10)
		local text = ""

		if v5 then
			text = string.format("Via %s - Tap to redeem", source)
		elseif not v6 then
			if v7 == "" then
				text = string.format("Via %s", source)
			else
				text = string.format("Via %s - %s", source, v7)
			end
		end

		clone.Bg.Source.Text = text

		if v5 then
			clone.Bg.Status.BackgroundColor3 = Color3.fromRGB(50, 40, 20)
			clone.Bg.Status.TextColor3 = Color3.fromRGB(255, 180, 50)
			clone.Bg.StatusCorner.BackgroundColor3 = v3.pending
			clone.Bg.Status.Text = "Pending"
		elseif v6 then
			clone.Bg.Status.BackgroundColor3 = data.canRetry == true and Color3.fromRGB(50, 40, 20)
				or Color3.fromRGB(50, 30, 30)
			clone.Bg.Status.TextColor3 = data.canRetry == true and Color3.fromRGB(255, 180, 50)
				or Color3.fromRGB(255, 80, 80)
			clone.Bg.StatusCorner.BackgroundColor3 = data.canRetry == true and v3.pending or v3.err
			clone.Bg.Status.Text = data.canRetry == true and "Tap to retry delivery" or "Contact support for assistance"
		end

		return clone
	end

	local function populateOption(p: string)
		for _, v5 in v4 do
			v5:Destroy()
		end

		v4 = {}

		if not v[p] then
			return
		end

		if #v[p] <= 0 then
			dlcInbox.ScrollingFrame.Visible = false
			dlcInbox.NoContent.Visible = true
			dlcInbox.NoContent.Text = v2[p]
		else
			local v5 = p == "pending"

			if v5 then
				for _, v6 in v.needsVerification do
					local v7 = generateVisual(v6, "needsVerification")
					v7.Parent = dlcInbox.ScrollingFrame

					if v6.canRetry then
						local v8 = v6
						v7.Redeem.Activated:Connect(function()
							DLC_RedeemReward:FireServer(v8.confirmationToken)
						end)
					else
						v7.Redeem:Destroy()
					end

					table.insert(v4, v7)
				end
			end

			for _, v6 in v[p] do
				local v7 = generateVisual(v6, p)
				v7.Parent = dlcInbox.ScrollingFrame

				if v5 then
					local v8 = v6
					v7.Redeem.Activated:Connect(function()
						DLC_RedeemReward:FireServer(v8.confirmationToken)
					end)
				else
					v7.Redeem:Destroy()
				end

				table.insert(v4, v7)
			end

			dlcInbox.ScrollingFrame.Visible = true
			dlcInbox.NoContent.Visible = false
		end
	end

	populateOption("pending")
	local flag3 = false

	for _, child in dlcInbox.Options:GetChildren() do
		local v5 = child
		child.Activated:Connect(function()
			if flag3 then
				return
			end

			flag3 = true
			name = string.lower(v5.Name)
			updateOptions()
			populateOption(name)
			flag3 = false
		end)
	end

	dlcInbox.CheckRewards.Activated:Connect(function()
		if flag2 then
			return
		end

		local v5 = 30 - (os.clock() - now)

		if v5 > 0 then
			NotificationController:Notify(string.format("Wait %ds", (math.ceil(v5))), 5)
			return
		end

		flag2 = true
		now = os.clock()
		dlcInbox.CheckRewards.Label.Text = "Checking..."

		if DLC_RequestInbox then
			DLC_RequestInbox:FireServer()
		end

		task.delay(10, function()
			if flag2 then
				resetCheckButton() -- inferred equivalent call
			end
		end)
	end)

	local function update()
		pcall(function()
			dlcInbox.ScrollingFrame.CanvasSize = UDim2.fromOffset(
				0,
				dlcInbox.ScrollingFrame.UIGridLayout.AbsoluteContentSize.Y
			)
		end)
	end

	dlcInbox.ScrollingFrame.ChildAdded:Connect(update)
	dlcInbox.ScrollingFrame.ChildRemoved:Connect(update)
	DLC_InboxUpdate.OnClientEvent:Connect(function(data)
		if data then
			if data.error then
				message = data.message or "Could not check for rewards. Please try again."

				if flag2 then
					resetCheckButton() -- inferred equivalent call
				end

				if dlcInbox.Visible then
					populateOption(name)
				end
			else
				message = nil
				v = {
					pending = data.pending or {},
					processing = data.processing or {},
					needsVerification = data.needsVerification or {},
					history = data.history or {}
				}

				if dlcInbox.Visible then
					populateOption(name)
				end

				if flag2 then
					resetCheckButton() -- inferred equivalent call
				end
			end
		end
	end)
end

function CodesMenu.Toggle()
	frame:SetAttribute("Active", not frame:GetAttribute("Active"))

	if frame:GetAttribute("Active") then
		WidgetHandler.openUI(frame)
	else
		WidgetHandler.closeUI(frame)
	end
end

function CodesMenu.ForceClose()
	frame:SetAttribute("Active", false)
	WidgetHandler.closeUI(frame)
end

task.spawn(initUI)
remoteEvent.OnClientEvent:Connect(function(code: string, flag3: boolean, fakeIcon: string?, flag4: boolean?)
	onRedeem(code, true, flag3, fakeIcon, flag4)
end)
return CodesMenu