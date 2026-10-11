local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local StringFormat = require(ReplicatedStorage.Utilities.StringFormat)
local Player = require(ReplicatedStorage.Utilities.Player)
local TutorialController = require(ReplicatedStorage.Client.Controllers.TutorialController)
local tanningBooths = workspace:WaitForChild("IWT"):WaitForChild("Stations"):WaitForChild("TanningBooths")
local LocalPlayer = Players.LocalPlayer
local tanningBooths2 = Player.GetPlayerGui():WaitForChild("IWT"):WaitForChild("TanningBooths")
local fade = tanningBooths2:WaitForChild("Fade")
local frame = tanningBooths2:WaitForChild("Frame")
local v = { Open = UDim2.fromScale(0.995, 0.5), Close = UDim2.fromScale(1.15, 0.5) }
local remoteEvent = GetRemoteEvent("ChangeSkintone")
local remoteEvent2 = GetRemoteEvent("VitiligoSkin")
LocalPlayer.PlayerGui:WaitForChild("Color Window")
local remoteEvent3 = GetRemoteEvent("EjectPlayerFromStation")
local timer = tanningBooths2:WaitForChild("Timer")

function StartTimer(instance)
	if ReplicatedStorage:GetAttribute("DisableTimers") then
		return
	end

	timer.TextLabel.TextColor3 = Color3.new(1, 1, 1)
	timer.TextLabel.Visible = true

	for i = ReplicatedStorage:GetAttribute("StationTimer") or workspace:GetAttribute("ServerType") == "Freeplay" and 180 or timer.TimeLimit.Value, 0, -1 do
		if i <= 5 then
			TweenService:Create(timer.TextLabel, TweenInfo.new(0.5), {
				TextColor3 = Color3.new(1, 0, 0)
			}):Play()
		end

		timer.TextLabel.Text = StringFormat:SecondsToTime(i)

		if
			not LocalPlayer.Character
			or Players:GetPlayerByUserId(instance:GetAttribute("Interactee") or 0) ~= LocalPlayer
		then
			break
		end

		task.wait(1)

		if
			not LocalPlayer.Character
			or Players:GetPlayerByUserId(instance:GetAttribute("Interactee") or 0) ~= LocalPlayer
		then
			break
		end
	end

	remoteEvent3:FireServer()
	timer.TextLabel.Visible = false
end

local v2 = {}

local function initBooth(child)
	local cframe = child:WaitForChild("CameraCFrame").CFrame

	if v2[child] then
		return
	end

	v2[child] = {}
	v2[child].AttributeChanged = child:GetAttributeChangedSignal("Interactee"):Connect(function()
		if Players:GetPlayerByUserId(child:GetAttribute("Interactee") or 0) == LocalPlayer then
			task.defer(function()
				local myReplica = DataController:GetMyReplica()

				if myReplica and not myReplica.Data.Flags.TanningBooths then
					local function callback() end
				end
			end)
			workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
			local tween = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.5), {
				CFrame = cframe
			})
			tween:Play()
			frame.Position = v.Close
			frame.Visible = true
			fade.BackgroundTransparency = 1
			fade.Visible = true
			TweenService:Create(fade, TweenInfo.new(0.5), { BackgroundTransparency = 0.5 }):Play()
			TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Position = v.Open
			}):Play()
			local interacteeChangedConnection = nil
			interacteeChangedConnection = child:GetAttributeChangedSignal("Interactee"):Connect(function()
				interacteeChangedConnection:Disconnect()

				if tween then
					tween:Cancel()
				end

				timer.TextLabel.Visible = false
				fade.Visible = false
				frame.Visible = false
				_G.SetSettings.Camera()
				TutorialController:swapText(false)
			end)
			TutorialController:swapText(true)
			StartTimer(child)
		end
	end)
	v2[child].AncestryChanged = child.AncestryChanged:Connect(function()
		if child.Parent == nil then
			for _, connection in v2[child] do
				connection:Disconnect()
			end

			v2[child] = nil
		end
	end)
end

for _, child in pairs(tanningBooths:GetChildren()) do
	initBooth(child)
end

tanningBooths.ChildAdded:Connect(initBooth)

for _, image in pairs(frame.Frame:GetChildren()) do
	if not image:IsA("ImageLabel") then
		continue
	end

	local v3 = image
	image.Button.MouseButton1Click:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		remoteEvent:FireServer(v3.Button.BackgroundColor3)
		TutorialController:Advance(0)
	end)
end

local PickerController = require(ReplicatedStorage.Client.Controllers.PickerController)
frame:WaitForChild("Color Wheel").MouseButton1Click:Connect(function()
	Sound.byName("Click")({ Parent = workspace })
	PickerController:NewTarget(nil, nil, nil, { "Skin Color", LocalPlayer.Character.Head.Color })
end)
local vitiligo = frame:WaitForChild("Vitiligo")

for _, button in pairs(vitiligo:GetChildren()) do
	if not button:IsA("ImageButton") then
		continue
	end

	local v3 = button
	button.MouseButton1Click:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		remoteEvent2:FireServer(v3.Name)

		for _, button2 in pairs(vitiligo:GetChildren()) do
			if button2:IsA("ImageButton") then
				button2.Size = button2 == v3 and UDim2.fromScale(0.315, 1.667) or UDim2.fromScale(0.252, 1.333)
			end
		end
	end)
end