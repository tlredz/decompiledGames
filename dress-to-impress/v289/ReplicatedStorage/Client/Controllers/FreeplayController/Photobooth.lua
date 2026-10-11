print("LOADING PHOTOBOOTH")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
game:GetService("ContentProvider")
local Utilities = ReplicatedStorage:WaitForChild("Utilities")
local Sound = require(Utilities:WaitForChild("Sound"))
local GetRemoteEvent = require(Utilities:WaitForChild("GetRemoteEvent"))
local Maid = require(Utilities:WaitForChild("Maid"))
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local DefaultViewportConfig = require(ReplicatedStorage.Content:WaitForChild("DefaultViewportConfig"))
local ViewportStorage = ReplicatedStorage:WaitForChild("ViewportStorage")
local clone = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("Photobooth"):WaitForChild("PhotoStuff"):Clone()
clone.Parent = Players.LocalPlayer.PlayerGui
local ViewportHandler = require(script:WaitForChild("ViewportHandler"))
local PhotoStripHandler = require(script:WaitForChild("PhotoStripHandler"))
local mid = clone:WaitForChild("Mid")
local invitePlayers = mid:WaitForChild("InvitePlayers")
local people = invitePlayers:WaitForChild("Current"):WaitForChild("People")
local noneFound = invitePlayers:WaitForChild("Current"):WaitForChild("None Found")
local counter = invitePlayers:WaitForChild("Current"):WaitForChild("Counter")
local buttons = mid:WaitForChild("Buttons")
local template = invitePlayers:WaitForChild("Current"):WaitForChild("Template")
template.Visible = false
local leave = buttons:WaitForChild("Leave")
local start = buttons:WaitForChild("Start")
local approvalFrame = clone:WaitForChild("ApprovalFrame")
local cameraFrame = clone:WaitForChild("CameraFrame")
local photoBooths = workspace:WaitForChild("Freeplay"):WaitForChild("PhotoBooths")
local mouse = Players.LocalPlayer:GetMouse()
mouse.TargetFilter = workspace:WaitForChild("Freeplay")
local remoteEvent = GetRemoteEvent("StartBooth")
local remoteEvent2 = GetRemoteEvent("InvitePlayer")
local remoteEvent3 = GetRemoteEvent("LeaveBooth")
local remoteEvent4 = GetRemoteEvent("SkipCountdown")
local remoteEvent5 = GetRemoteEvent("RespondInvite")
local remoteEvent6 = GetRemoteEvent("BoothCamera")
local remoteEvent7 = GetRemoteEvent("Flash")
local remoteEvent8 = GetRemoteEvent("DisplayPhotoStrip")
local remoteEvent9 = GetRemoteEvent("RevokeInvite")
local remoteEvent10 = GetRemoteEvent("ReportPhotostrip")
local v = {
	[approvalFrame] = { open = UDim2.fromScale(0.5, 0.9), closed = UDim2.fromScale(0.5, 1.35) },
	[mid] = { open = UDim2.fromScale(0.5, 0.5), closed = UDim2.fromScale(0.5, -1) }
}
local v2 = {}
local screenGuis = {}
local v3 = {}
local scene = nil
local v4 = {}
local now = 0
local v5 = newproxy()

local function toggleUI(p, flag: boolean) -- 7 equivalent calls inferred from this helper
	if not (p and v[p]) then
		return
	end

	local v6 = v[p]

	if flag then
		if v2[p] then
			return
		end

		v2[p] = true
		p.Position = v6.closed
		p.Visible = true
		TweenService:Create(p, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			Position = v6.open
		}):Play()
	else
		if not v2[p] then
			return
		end

		v2[p] = false
		TweenService:Create(p, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			Position = v6.closed
		}):Play()
	end
end

local function unhide()
	if #screenGuis == 0 then
		return
	end

	for _, v6 in pairs(screenGuis) do
		v6.Enabled = v6:GetAttribute("PreviouslyEnabled")
		v6:SetAttribute("PreviouslyEnabled", nil)
	end

	screenGuis = {}
end

local function cleanupStrip(instance) -- 2 equivalent calls inferred from this helper
	local v6 = v3[instance]

	if CollectionService:HasTag(instance, "MyStrip") then
		CollectionService:RemoveTag(instance, "MyStrip")
	end

	if v6 then
		v6:Destroy()
	end
end

local function setupStrip(instance)
	local scene2 = instance:GetAttribute("Scene")

	if scene2 and not ViewportStorage:FindFirstChild(scene2) then
		return
	end

	local child = ViewportStorage:FindFirstChild(scene2)

	if #child:GetChildren() == 0 then
		return
	end

	cleanupStrip(instance) -- inferred equivalent call

	for _, v6 in pairs(child:GetAttributes()) do
		if tonumber(v6) ~= tonumber(Players.LocalPlayer.UserId) or CollectionService:HasTag(instance, "MyStrip") then
			continue
		end

		CollectionService:AddTag(instance, "MyStrip")
	end

	local v6 = PhotoStripHandler.new(child, true)

	for _, child2 in pairs(child:GetChildren()) do
		v6:AddImage(child2)
	end

	if not CollectionService:HasTag(instance, "MyStrip") then
		instance.Transparency = 1
	end

	v6:AddToPart(instance)
	v3[instance] = v6
end

local function FocusCam(p: number)
	local scale = cameraFrame.Middle.UIScale.Scale
	cameraFrame.Middle.UIScale.Scale = scale
	local cameraBlur = Lighting:FindFirstChild("CameraBlur")

	if cameraBlur then
		cameraBlur.Size = 0
		TweenService:Create(cameraBlur, TweenInfo.new(p * 0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			Size = 14
		}):Play()
	end

	TweenService:Create(
		cameraFrame.Middle.UIScale,
		TweenInfo.new(p * 0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
		{
			Scale = scale - 0.2
		}
	):Play()
	Sound.byName("CameraFocus")({ Parent = workspace })
	task.wait(p * 0.75)

	if cameraBlur then
		TweenService:Create(cameraBlur, TweenInfo.new(p * 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			Size = 0
		}):Play()
	end

	TweenService:Create(
		cameraFrame.Middle.UIScale,
		TweenInfo.new(p * 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
		{ Scale = scale }
	):Play()
end

return {
	Init = function(_)
		remoteEvent.OnClientEvent:Connect(function(p, instance)
			if not Players.LocalPlayer:GetAttribute("InBooth") then
				return
			end

			local maid = Maid.new()

			local function CreateButton(player)
				if not player or people.ScrollingFrame:FindFirstChild(player.Name) then
					return
				end

				local clone2 = template:Clone()
				clone2.Visible = true
				local content = clone2.Holder:WaitForChild("Content")
				content.Username.TextLabel.Text = player.DisplayName .. " (@" .. player.Name .. ")"
				local success, result, v6 = pcall(function()
					return Players:GetUserThumbnailAsync(
						player.UserId,
						Enum.ThumbnailType.HeadShot,
						Enum.ThumbnailSize.Size180x180
					)
				end)
				content.Image.ImageLabel.Image = not (success and v6 and result) and "rbxassetid://16831482746"
					or result
				clone2.Parent = people.ScrollingFrame
				local button = content.Button
				ButtonHandler(button.TextButton)
				maid:GiveTask(clone2)
				maid:GiveTask(button.TextButton.Activated:Connect(function()
					if not button:GetAttribute("Activated") then
						if player:GetAttribute("ActiveInvite") then
							button:SetAttribute("Activated", true)
							button.TextButton.Interactable = false
							button.TextButton.TextLabel.Text = "Busy"
							task.delay(3, function()
								button.TextButton.Interactable = true
								button.TextButton.TextLabel.Text = "Invite"
								button:SetAttribute("Activated", false)
							end)
							remoteEvent2:FireServer(player)
						else
							button:SetAttribute("Activated", true)
							button.TextButton.Interactable = false
							button.TextButton.TextLabel.Text = "Invited"
							remoteEvent2:FireServer(player)
						end
					end
				end))
				return button
			end

			for _, v6 in pairs(Players:GetPlayers()) do
				if v6 ~= Players.LocalPlayer then
					CreateButton(v6)
				end
			end

			maid:GiveTask(Players.PlayerAdded:Connect(function(player)
				CreateButton(player)
			end), start.Button.TextButton.Activated:Connect(function()
				remoteEvent4:FireServer()
				toggleUI(mid, false) -- inferred equivalent call
				maid:DoCleaning()
			end), leave.Button.TextButton.Activated:Connect(function()
				remoteEvent3:FireServer()
				toggleUI(mid, false) -- inferred equivalent call
				maid:DoCleaning()
			end))

			if instance then
				local function updCounter() -- 1 equivalent call inferred from this helper
					local currentPlayers = instance:GetAttribute("CurrentPlayers")
					local maxPartySize = instance:GetAttribute("MaxPartySize")

					if currentPlayers and maxPartySize then
						counter.Visible = true
						counter.TextLabel.Text = currentPlayers .. "/" .. maxPartySize .. " Players In Booth"
					end
				end

				updCounter() -- inferred equivalent call
				maid:GiveTask(instance:GetAttributeChangedSignal("CurrentPlayers"):Connect(updCounter))
			end

			toggleUI(mid, true) -- inferred equivalent call
			people.Visible = false
			noneFound.Visible = false

			if #Players:GetPlayers() > 1 then
				people.Visible = true
			else
				noneFound.Visible = true
			end

			while Players.LocalPlayer:GetAttribute("Inviting") do
				local v6 = p

				while v6 > 0 and Players.LocalPlayer:GetAttribute("Inviting") do
					start.Button.TextButton.TextLabel.Text = "Start (" .. v6 .. ")"
					task.wait(1)
					v6 -= 1
				end
			end

			maid:DoCleaning()
			local v6 = mid

			if v6 then
				if not v[v6] then
					return
				end

				local v7 = v[v6]

				if not v2[v6] then
					return
				end

				v2[v6] = false
				TweenService:Create(v6, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					Position = v7.closed
				}):Play()
			end
		end)
		remoteEvent2.OnClientEvent:Connect(function(p)
			if Players.LocalPlayer:GetAttribute("InBooth") or not p then
				return
			end

			local maid = Maid.new()
			toggleUI(approvalFrame, true) -- inferred equivalent call
			approvalFrame.Text.HeaderTextLabel.Text = p.DisplayName .. " is inviting you to a photoshoot!"
			approvalFrame.Text.HeaderTextLabel.TextLabel.Text = p.DisplayName .. " is inviting you to a photoshoot!"
			maid:GiveTask(approvalFrame.Yes.Activated:Connect(function()
				remoteEvent5:FireServer(p, true)
				toggleUI(approvalFrame, false) -- inferred equivalent call
				maid:DoCleaning()
			end))
			maid:GiveTask(approvalFrame.No.Activated:Connect(function()
				remoteEvent5:FireServer(p, false)
				toggleUI(approvalFrame, false) -- inferred equivalent call
				maid:DoCleaning()
			end))
			maid:GiveTask(remoteEvent9.OnClientEvent:Connect(function(p2)
				if p2 ~= p then
					return
				end

				toggleUI(approvalFrame, false) -- inferred equivalent call
				maid:DoCleaning()
			end))
		end)
		remoteEvent6.OnClientEvent:Connect(function(instance)
			local v6 = newproxy()
			v5 = v6

			local function ShowCamFrame(flag: boolean)
				if flag then
					for _, v7 in pairs({
						cameraFrame.BlockLeft,
						cameraFrame.BlockRight,
						cameraFrame.BlockTop,
						cameraFrame.BlockBottom
					}) do
						v7:SetAttribute("EndingPos", v7:GetAttribute("EndingPos") or v7.Position)
						v7.BackgroundTransparency = 1
						v7.Position = v7:GetAttribute("StartingPos")
					end

					for _, child in pairs(cameraFrame:GetChildren()) do
						if child:GetAttribute("Corner") then
							child.UIScale.Scale = 0
						end
					end

					cameraFrame.Middle.UIScale.Scale = 0
					cameraFrame.Visible = true

					for _, v7 in pairs({ cameraFrame.BlockLeft, cameraFrame.BlockRight }) do
						TweenService:Create(
							v7,
							TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
							{
								BackgroundTransparency = 0.2,
								Position = v7:GetAttribute("EndingPos")
							}
						):Play()
					end

					task.wait(0.85)

					for _, v7 in pairs({ cameraFrame.BlockTop, cameraFrame.BlockBottom }) do
						TweenService:Create(v7, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
							BackgroundTransparency = 0.2,
							Position = v7:GetAttribute("EndingPos")
						}):Play()
					end

					for _, child in pairs(cameraFrame:GetChildren()) do
						if child:GetAttribute("Corner") then
							TweenService:Create(
								child.UIScale,
								TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
								{ Scale = 1 }
							):Play()
						end
					end

					TweenService:Create(
						cameraFrame.Middle.UIScale,
						TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
						{ Scale = 1.5 }
					):Play()
					TweenService:Create(
						cameraFrame.PictureCounter,
						TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
						{ TextTransparency = 0 }
					):Play()
				else
					TweenService:Create(
						cameraFrame.PictureCounter,
						TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
						{ TextTransparency = 1 }
					):Play()

					for _, child in pairs(cameraFrame:GetChildren()) do
						if child:GetAttribute("Corner") then
							TweenService:Create(
								child.UIScale,
								TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
								{ Scale = 0 }
							):Play()
						end
					end

					TweenService:Create(
						cameraFrame.Middle.UIScale,
						TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
						{ Scale = 0 }
					):Play()
					task.wait(0.2)

					for _, v7 in pairs({ cameraFrame.BlockTop, cameraFrame.BlockBottom }) do
						TweenService:Create(v7, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
							BackgroundTransparency = 1,
							Position = v7:GetAttribute("EndingPos")
						}):Play()
					end

					for _, v7 in pairs({ cameraFrame.BlockLeft, cameraFrame.BlockRight }) do
						TweenService:Create(
							v7,
							TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
							{
								BackgroundTransparency = 1,
								Position = v7:GetAttribute("StartingPos")
							}
						):Play()
					end

					task.delay(0.85, function()
						if v5 == v6 then
							cameraFrame.Visible = false
						end
					end)
				end
			end

			local currentCamera = workspace.CurrentCamera

			if instance then
				local maid = Maid.new()

				for _, screenGui in pairs(Players.LocalPlayer.PlayerGui:GetChildren()) do
					if not (screenGui:IsA("ScreenGui") and screenGui.Name ~= "PhotoStuff" and screenGui.Name ~= "Widgets") then
						continue
					end

					screenGui:SetAttribute("PreviouslyEnabled", screenGui.Enabled)
					screenGui.Enabled = false
					table.insert(screenGuis, screenGui)
				end

				currentCamera.CameraType = Enum.CameraType.Scriptable
				TweenService:Create(
					currentCamera,
					TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
					{ CFrame = instance:WaitForChild("Cam").CFrame }
				):Play()
				currentCamera.FieldOfView = DefaultViewportConfig.fieldOfView
				maid:GiveTask(Players.LocalPlayer:GetAttributeChangedSignal("InBooth"):Connect(function()
					if
						not Players.LocalPlayer:GetAttribute("InBooth")
						and currentCamera.CameraType ~= Enum.CameraType.Custom
					then
						currentCamera.CameraType = Enum.CameraType.Custom
						currentCamera.FieldOfView = DefaultViewportConfig.ogfieldOfView
						unhide()
						maid:DoCleaning()
					end
				end))
				ShowCamFrame(true)
			else
				ShowCamFrame(false)
				unhide()
				currentCamera.CameraType = Enum.CameraType.Custom
				currentCamera.FieldOfView = DefaultViewportConfig.ogfieldOfView
			end
		end)
		remoteEvent7.OnClientEvent:Connect(function(p, p2)
			local countdown = cameraFrame:WaitForChild("Countdown")
			countdown.Visible = true
			local pictureCounter = cameraFrame:WaitForChild("PictureCounter")
			pictureCounter.Text = p .. " / 4"

			for i = p2, 1, -1 do
				countdown.UIScale.Scale = 0
				countdown.TextTransparency = 0
				countdown.Text = tostring(i)
				local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
				TweenService:Create(countdown.UIScale, tweenInfo, { Scale = 1 }):Play()
				TweenService:Create(countdown, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					TextTransparency = 1
				}):Play()

				if i == 1 then
					task.wait(0.25)
					task.spawn(FocusCam, 0.75)
					task.wait(0.75)
				else
					task.wait(1)
				end
			end

			Sound.byName("CameraFlash")({ Parent = workspace })
			countdown.Visible = false
		end)
		remoteEvent8.OnClientEvent:Connect(function(instance)
			if #instance:GetChildren() ~= 4 then
				return
			end

			local v6 = PhotoStripHandler.new(instance, false)

			for _, folder in pairs(instance:GetChildren()) do
				if folder:IsA("Folder") then
					v6:AddImage(folder)
				end
			end

			v6:Show()
		end)
		RunService.Heartbeat:Connect(function()
			if tick() - now < 1 then
				return
			end

			now = tick()
			local character = Players.LocalPlayer.Character

			if not (character and character:FindFirstChild("HumanoidRootPart")) then
				return
			end

			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

			for _, instance in pairs(CollectionService:GetTagged("MyStrip")) do
				if not instance then
					break
				end

				if (humanoidRootPart.Position - instance.Position).Magnitude < 45 and not v4[instance] then
					local highlight = Instance.new("Highlight")
					highlight.Parent = instance
					highlight.FillTransparency = 0.1
					highlight.OutlineTransparency = 0.1
					highlight.OutlineColor = Color3.fromRGB(157, 41, 37)
					highlight.FillColor = Color3.fromRGB(157, 41, 37)
					highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					TweenService:Create(
						highlight,
						TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, true),
						{ FillTransparency = 1, OutlineTransparency = 1 }
					):Play()
					v4[instance] = highlight
				elseif (humanoidRootPart.Position - instance.Position).Magnitude < 10 and v4[instance] then
					if CollectionService:HasTag(instance, "MyStrip") then
						CollectionService:RemoveTag(instance, "MyStrip")
					end

					v4[instance]:Destroy()
					v4[instance] = nil
				end
			end
		end)
		UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if
				gameProcessed
				or workspace:GetAttribute("SystemsDisabled")
				or Players.LocalPlayer:GetAttribute("isFocused")
				or not (Players.LocalPlayer.Character and mouse.Target)
			then
				return
			end

			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.Gamepad1
			then
				local target = mouse.Target

				if target and target:IsA("BasePart") and target.Parent:IsA("BasePart") then
					if (target.Parent.Position - Players.LocalPlayer.Character:GetPivot().Position).Magnitude > 10 then
						return
					end

					local v6 = v3[target.Parent]

					if v6 then
						v6:ZoomIn()
					end

					scene = target.Parent:GetAttribute("Scene")
				end
			end
		end)

		for _, v6 in pairs(CollectionService:GetTagged("PhotoStrip")) do
			setupStrip(v6)
		end

		CollectionService:GetInstanceAddedSignal("PhotoStrip"):Connect(setupStrip)
		CollectionService:GetInstanceRemovedSignal("PhotoStrip"):Connect(cleanupStrip)

		for _, child in pairs(photoBooths:GetChildren()) do
			local v6 = child
			task.spawn(function()
				ViewportHandler.new(v6)
			end)
		end

		for _, button in pairs(clone:GetDescendants()) do
			if button:IsA("TextButton") or button:IsA("ImageButton") then
				ButtonHandler(button)
			end
		end

		clone.Report.MouseButton1Click:Connect(function()
			if not scene then
				warn("No scene!")
				return
			end

			remoteEvent10:FireServer(scene)
			local v6 = nil

			for k, v7 in pairs(v3) do
				warn(k, v7)

				if scene ~= v7.part:GetAttribute("Scene") then
					continue
				end

				v6 = k
				break
			end

			if not v6 then
				warn("no strip for ", scene)
				return
			end

			NotificationController:Notify("Thank you for reporting!")
			cleanupStrip(v6) -- inferred equivalent call
		end)
	end
}