local Obby = {}
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local CreateCollectable = require(ReplicatedStorage.Utilities.CreateCollectable)
local CinematicController = require(ReplicatedStorage.Client.Controllers.CinematicController)
local eventEffects = require(ReplicatedStorage.eventEffects)
local hud = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HUD")
local flag = nil
local clone = nil
local renderSteppedConnection = nil
local renderSteppedConnection2 = nil

function LoadArrowKeys()
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	local v = 0

	local function move(p, p2)
		if p2 == Enum.UserInputState.Begin then
			if p == "MoveLeft" then
				v = -1
			elseif p == "MoveRight" then
				v = 1
			end
		elseif p2 == Enum.UserInputState.End then
			if p == "MoveLeft" then
				v = 0
			elseif p == "MoveRight" then
				v = 0
			end
		end

		return Enum.ContextActionResult.Sink
	end

	ContextActionService:BindAction("MoveLeft", move, false, Enum.KeyCode.Left)
	ContextActionService:BindAction("MoveRight", move, false, Enum.KeyCode.Right)
	local humanoid = game.Players.LocalPlayer.Character:WaitForChild("Humanoid")
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if humanoid and v ~= 0 then
			humanoid:Move((Vector3.new(0, 0, v * 1, false)))
		end

		if not flag then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
	end)
end

function Obby:StartScroller()
	if flag then
		return
	end

	flag = true
	print("starting")
	local fakeWall = clone:WaitForChild("FakeWall")
	local character = game.Players.LocalPlayer.Character
	fakeWall.CanCollide = true
	local camera = workspace.Camera
	camera.CameraType = Enum.CameraType.Scriptable
	self.Active = true
	CinematicController:CinematicToggle(true)
	LoadArrowKeys()
	local _ = fakeWall.Position.X + -15
	renderSteppedConnection2 = RunService.RenderStepped:Connect(function()
		local position = character.PrimaryPart.Position
		local cframe = fakeWall.CFrame
		local v = position - cframe.LookVector * 35
		local v2 = CFrame.new(v) * cframe.Rotation
		camera.CFrame = camera.CFrame:Lerp(v2, 0.5)
	end)
	hud.Enabled = false
	CreateCollectable:SpawnCollectable(1, false, function()
		task.wait(1)
		Obby:_EndObby()
		hud.Enabled = true
	end)
	TweenService:Create(workspace.CurrentCamera, TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
		FieldOfView = 45
	}):Play()
end

function Obby:_EndObby()
	if flag then
		flag = false
		CinematicController:StartBlackout(2, true)
		local character = game.Players.LocalPlayer.Character

		if character then
			character:PivotTo(workspace.Locators.Spawns.Lobby.CFrame * CFrame.new(0, 2, 0))
		end

		CinematicController:CinematicToggle(false)
		local obby = workspace["! Maps"]:FindFirstChild("Obby")

		if obby then
			obby:Destroy()
		end

		renderSteppedConnection2:Disconnect()
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
		workspace.CurrentCamera.FieldOfView = 70
		CinematicController:EndBlackout(2, true)
	end
end

function Obby:_LoadObby()
	local obbyTP = clone:WaitForChild("ObbyTP")

	if not obbyTP then
		warn("NO OBBY TP!")
		return
	end

	local proximityPrompt = obbyTP:FindFirstChild("ProximityPrompt", true)
	proximityPrompt.Triggered:Connect(function(player)
		if player ~= game.Players.LocalPlayer then
			return
		end

		proximityPrompt.Enabled = false
		eventEffects:teleportIn(player, nil, function()
			local character = game.Players.LocalPlayer.Character

			if character then
				character:PivotTo(clone.Start.CFrame)
			end
		end, clone.TPStart.CFrame)()
		Obby:StartScroller()
		obbyTP:Destroy()
	end)
end

function Obby.Init(_)
	local folder = Instance.new("Folder")
	folder.Parent = workspace
	folder.Name = "ObbyFolder"
	local obby = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("CharmQuest"):WaitForChild("Obby")

	if not obby then
		warn("NO OBBY FOUND")
		return
	end

	clone = obby:Clone()
	clone.Parent = folder
	Obby:_LoadObby()
	warn(folder)
end

return Obby