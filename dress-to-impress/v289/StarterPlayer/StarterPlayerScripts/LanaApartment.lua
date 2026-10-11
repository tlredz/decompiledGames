if not workspace:GetAttribute("ServerType") then
	workspace:GetAttributeChangedSignal("ServerType"):Wait()
end

if workspace:GetAttribute("ServerType") == "Freeplay" then
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local CollectionService = game:GetService("CollectionService")
	local TweenService = game:GetService("TweenService")
	local Players = game:GetService("Players")
	local _localPlayer = Players.LocalPlayer
	local lanaApt = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("LanaApt")
	local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
	local CinematicController = require(ReplicatedStorage.Client.Controllers.CinematicController)
	local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
	require(ReplicatedStorage.Utilities.GetRemoteFunction)
	DataController:WaitForMyReplica()
	local remoteEvent = GetRemoteEvent("TeleportEvent")
	local random = Random.new()
	local Doors = require(script:WaitForChild("Doors"))
	Doors.Setup()
	local Elevator = require(script:WaitForChild("Elevator"))
	Elevator.Setup()
	local Secrets = require(script:WaitForChild("Secrets"))
	Secrets.Setup()
	local lobbyInteractables = workspace:FindFirstChild("! Lobby Interactables")
	local ObjectAnimations = require(script:FindFirstChild("ObjectAnimations"))

	local function PlaySFX(instance, parent, flag: boolean)
		if not (instance and parent) then
			return
		end

		local clone = instance:Clone()
		clone.PlayOnRemove = true
		clone.Parent = parent

		if flag then
			clone.PlaybackSpeed = random:NextNumber(0.9, 1.1)
		end

		clone:Destroy()
	end

	local function SetupObjectAnimation(part) -- 1 equivalent call inferred from this helper
		local function HandleAnim()
			local objectAnimation = part:FindFirstChild("ObjectAnimation")

			if not objectAnimation then
				return
			end

			local animateObject = part:GetAttribute("AnimateObject")
			local objectAnimation2 = ObjectAnimations[part.Name]

			if not objectAnimation2 then
				return
			end

			if animateObject then
				if objectAnimation2.On then
					objectAnimation2.On(part, objectAnimation)
				end
			elseif objectAnimation2.Off then
				objectAnimation2.Off(part, objectAnimation)
			end
		end

		HandleAnim()
		part:GetAttributeChangedSignal("AnimateObject"):Connect(HandleAnim)
	end

	if lobbyInteractables then
		for _, child in pairs(lobbyInteractables:GetChildren()) do
			for _, part in pairs(child:GetChildren()) do
				if part:IsA("BasePart") and part:HasTag("AnimateObject") then
					SetupObjectAnimation(part) -- inferred equivalent call
				end
			end
		end
	end

	local sound = Instance.new("Sound", script)
	sound.SoundId = "rbxassetid://127695054527755"
	sound.Volume = 0.5
	local sound2 = Instance.new("Sound", script)
	sound2.SoundId = "rbxassetid://81271667433130"
	sound2.Volume = 0.5
	remoteEvent.OnClientEvent:Connect(function(flag: boolean)
		if flag then
			CinematicController:StartBlackout(0.7, false, Color3.new(0, 0, 0))
			sound:Play()
		else
			sound2:Play()
			CinematicController:EndBlackout(0.7)
		end
	end)

	local function setupDrawer(instance)
		if not instance:GetAttribute("OGPos") then
			instance:SetAttribute("OGPos", instance:GetPivot())
		end

		instance:GetAttributeChangedSignal("Toggle"):Connect(function()
			if instance:GetAttribute("Toggle") then
				local cframeValue = Instance.new("CFrameValue")
				cframeValue.Value = instance:GetAttribute("OGPos")
				local v = instance:GetAttribute("OGPos") + instance:GetAttribute("OGPos").LookVector * -1.5
				local tween = TweenService:Create(
					cframeValue,
					TweenInfo.new(1.25, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ Value = v }
				)
				cframeValue.Changed:Connect(function()
					instance:PivotTo(cframeValue.Value)
				end)
				tween:Play()
			else
				local cframeValue = Instance.new("CFrameValue")
				cframeValue.Value = instance:GetPivot()
				local ogPos = instance:GetAttribute("OGPos")
				local tween = TweenService:Create(
					cframeValue,
					TweenInfo.new(1.25, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ Value = ogPos }
				)
				cframeValue.Changed:Connect(function()
					instance:PivotTo(cframeValue.Value)
				end)
				tween:Play()
			end
		end)
	end

	for _, v in CollectionService:GetTagged("drawer") do
		setupDrawer(v)
	end

	CollectionService:GetInstanceAddedSignal("drawer"):Connect(setupDrawer)

	local function SetupCandle(folder) -- 1 equivalent call inferred from this helper
		local function SetLights()
			if folder:GetAttribute("On") then
				local lightCandle = lanaApt.SFX:FindFirstChild("LightCandle")
				local parent = folder

				if lightCandle and parent then
					local clone = lightCandle:Clone()
					clone.PlayOnRemove = true
					clone.Parent = parent
					clone:Destroy()
				end
			end

			for _, light in folder:GetDescendants() do
				if light:IsA("PointLight") or light:IsA("SpotLight") then
					TweenService:Create(light, TweenInfo.new(1), {
						Brightness = not folder:GetAttribute("On") and 0 or light:GetAttribute("OGBrightness") or 1,
						Range = not folder:GetAttribute("On") and 0 or light:GetAttribute("OGRange") or 5
					}):Play()
				end
			end
		end

		folder:GetAttributeChangedSignal("On"):Connect(SetLights)
		SetLights()
	end

	for _, v in CollectionService:GetTagged("Candle") do
		SetupCandle(v) -- inferred equivalent call
	end

	CollectionService:GetInstanceAddedSignal("Candle"):Connect(SetupCandle)
end