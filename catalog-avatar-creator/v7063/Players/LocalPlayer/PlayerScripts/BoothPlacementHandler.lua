local LocalPlayer = game.Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local v = {}
local connections = {}
local v2 = {}
local Booths = game.ReplicatedStorage.Configs.Booths
local MIN_DISTANCE_FROM_SPAWN = Booths:GetAttribute("MIN_DISTANCE_FROM_SPAWN")
local MAX_PLACEMENT_DIST_FROM_CHARACTER = Booths:GetAttribute("MAX_PLACEMENT_DIST_FROM_CHARACTER")
local Spring = require(game.ReplicatedStorage.Modules.Spring)
local v3 = Spring.new(180)
v3.Speed = 10
local clone = nil
local highlight = nil

function StopPlacing()
	for _, v4 in pairs(v2) do
		ContextActionService:UnbindAction(v4)
	end

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	for _, v4 in pairs(v) do
		v4:Destroy()
	end

	table.clear(v2)
	table.clear(connections)
	table.clear(v)
end

function BeginPlacing(instance)
	StopPlacing()
	clone = instance:Clone()

	for _, part in pairs(clone:GetDescendants()) do
		if not part:IsA("BasePart") then
			continue
		end

		part.CanCollide = false
		part.CanQuery = false
	end

	clone.Parent = workspace.CurrentCamera
	table.insert(v, clone)
	highlight = Instance.new("Highlight")
	highlight.Adornee = clone
	highlight.FillTransparency = 0.25
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.FillColor = Color3.fromRGB(255, 0, 0)
	highlight.OutlineTransparency = 0
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.Parent = clone
	table.insert(v, highlight)
	v3.Target = 180
	v3.Position = 180
	local v4 = Spring.new(mouse.Target and mouse.Hit.Position or LocalPlayer.Character.HumanoidRootPart.Position)
	v4.Speed = 20
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { workspace.Baseplate }
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Include
	overlapParams.FilterDescendantsInstances = { workspace.Booths }
	table.insert(connections, RunService.Heartbeat:Connect(function()
		local position = workspace.CurrentCamera.CFrame.Position
		local v5 = mouse.UnitRay.Direction * workspace.Baseplate.Size.X
		local raycastResult = workspace:Raycast(position, v5, raycastParams)

		if raycastResult then
			v4.Target = raycastResult.Position
			local _, v6, _ = workspace.CurrentCamera.CFrame:ToOrientation()
			local cframe = CFrame.fromOrientation(0, v6, 0)
			local v7 = CFrame.new(v4.Position + Vector3.new(0, clone.PrimaryPart.Size.Y / 2, 0)) * cframe * CFrame.Angles(0, math.rad(v3.Position), 0)
			local magnitude = (raycastResult.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
			local magnitude2 = (raycastResult.Position - workspace.Spawn.SpawnLocation.Position).Magnitude
			local v8 = magnitude > 0
				and magnitude < MAX_PLACEMENT_DIST_FROM_CHARACTER
				and MIN_DISTANCE_FROM_SPAWN < magnitude2
				and not (#workspace:GetPartsInPart(clone.PrimaryPart, overlapParams) > 0)
			highlight.FillTransparency = v8 and 1 or 0.25
			clone:PivotTo(v7)
		end
	end))
	ContextActionService:BindAction("RotateBooth", function(_, p, _)
		if p == Enum.UserInputState.Begin then
			v3.Target += 90
		end
	end, false, Enum.KeyCode.R)
	ContextActionService:BindAction("RotateBooth2", function(_, p, _)
		if p == Enum.UserInputState.Begin then
			v3.Target += 45
		end
	end, false, Enum.KeyCode.T)
	ContextActionService:BindAction("PlaceBooth", function(_, p, _)
		if p == Enum.UserInputState.Begin then
			PlaceBooth()
		end
	end, true, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonA)
	table.insert(v2, "RotateBooth")
	table.insert(v2, "RotateBooth2")
	table.insert(v2, "PlaceBooth")
end

function PlaceBooth()
	if highlight.FillTransparency ~= 1 then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("You cannot place your booth here!")
		return
	end

	local pivot = clone:GetPivot()
	StopPlacing()
	game.ReplicatedStorage.Events.BoothHandlerRemoteFunction:InvokeServer({
		Action = "PlaceBooth",
		TargetCFrame = pivot,
		BoothType = clone.Name
	})
end

game.TextChatService.ChatCommands.PlaceBooth.Triggered:Connect(function(_, _: string)
	StopPlacing()
	BeginPlacing(game.ReplicatedStorage.Assets.Models.Booths.BasicBooth)
end)