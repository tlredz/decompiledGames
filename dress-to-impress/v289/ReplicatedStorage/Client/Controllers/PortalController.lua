local createVector = vector.create
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local LocalPlayer = Players.LocalPlayer
local eventPortal = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Widgets"):WaitForChild("EventPortal")
local flag = false
local eventPortal2 = ReplicatedStorage:WaitForChild("InterfaceEvents"):WaitForChild("EventPortal")
local remoteEvent = GetRemoteEvent("EVENT_TELEPORT")
local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local v = nil
local Maid = require(ReplicatedStorage.Utilities.Maid)
local v2 = Maid.new()
local v3 = {
	Lina = "Lina Quest?",
	Halloween = "Halloween Quest?",
	Winter = "Winter Quest?",
	Freeplay = "Freeplay Lobby?",
	Valentines = "Valentine's Quest?",
	Katseye = "KATSEYE Quest?"
}
local PortalController = { Name = "EventPortalController" }

local function togglePrompt(flag2: boolean) -- 3 equivalent calls inferred from this helper
	if flag2 then
		WidgetHandler.openUI(eventPortal)
	else
		WidgetHandler.closeUI(eventPortal)
	end
end

togglePrompt(false) -- inferred equivalent call

local function InitPortal(instance) -- 1 equivalent call inferred from this helper
	local kind = instance:GetAttribute("Type")
	instance:WaitForChild("Trigger").Touched:Connect(function(otherPart)
		if not otherPart:IsDescendantOf(LocalPlayer.Character) then
			return
		end

		eventPortal.TextLabel.Text = "Confirm: Are you sure you want to join the " .. v3[kind]
		togglePrompt(true) -- inferred equivalent call
		v = instance
	end)
end

function PortalController.Init(_)
	WidgetHandler.register(eventPortal, nil, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5)
	})

	for _, v4 in ipairs(CollectionService:GetTagged("EventPortal")) do
		local v5 = v4
		task.spawn(function()
			InitPortal(v5) -- inferred equivalent call
		end)
	end

	CollectionService:GetInstanceAddedSignal("EventPortal"):Connect(function(instance)
		local kind = instance:GetAttribute("Type")
		instance:WaitForChild("Trigger").Touched:Connect(function(otherPart)
			if not otherPart:IsDescendantOf(LocalPlayer.Character) then
				return
			end

			eventPortal.TextLabel.Text = "Confirm: Are you sure you want to join the " .. v3[kind]
			togglePrompt(true) -- inferred equivalent call
			v = instance
		end)
	end)
	remoteEvent.OnClientEvent:Connect(function(instance)
		local cam = instance:WaitForChild("Cam")
		local cam2 = instance:WaitForChild("Cam2")
		local walkTo = instance:WaitForChild("WalkTo")

		if flag then
			return
		end

		flag = true
		local character = LocalPlayer.Character
		local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
		local humanoid = character:FindFirstChild("Humanoid")
		local PlayerModule = require(LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
		PlayerModule:GetControls():Disable()
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
		workspace.CurrentCamera.CameraSubject = cam
		TweenService:Create(workspace.CurrentCamera, tweenInfo, { CFrame = cam2.CFrame }):Play()
		humanoid.WalkSpeed = 18
		humanoidRootPart.Anchored = false
		local blurEffect = Instance.new("BlurEffect")
		blurEffect.Size = 0
		blurEffect.Parent = Lighting
		local cframe = cam2.CFrame
		local pointToWorldSpace = cframe:PointToWorldSpace(createVector(0, 0, 5))
		TweenService:Create(workspace.CurrentCamera, tweenInfo2, {
			CFrame = CFrame.new(pointToWorldSpace, pointToWorldSpace + cframe.LookVector),
			FieldOfView = 15
		}):Play()
		eventPortal2:Fire(true, true)
		humanoid:MoveTo(walkTo.Position)
	end)
	eventPortal:WaitForChild("No").Activated:Connect(function()
		WidgetHandler.closeUI(eventPortal)
		v2:DoCleaning()
	end)
	eventPortal:WaitForChild("Yes").Activated:Connect(function()
		LocalPlayer:SetAttribute("Teleporting", true)
		WidgetHandler.closeUI(eventPortal)
		remoteEvent:FireServer(v)
	end)
end

return PortalController