local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Maid = require(ReplicatedStorage.Utilities.Maid)
local viewportTemplate = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("Photobooth"):WaitForChild("ViewportTemplate")
local ViewportHandler = {}
ViewportHandler.__index = ViewportHandler
local DefaultViewportConfig = require(ReplicatedStorage.Content:WaitForChild("DefaultViewportConfig"))

function ViewportHandler.new(boothModel, _)
	local object = setmetatable({}, ViewportHandler)
	object.viewport = viewportTemplate:Clone()
	object.viewportframe = object.viewport:WaitForChild("ViewportFrame")
	object.boothModel = boothModel
	object.tracked = {}
	object.camera = nil
	object.cameraSpawn = boothModel:WaitForChild("Cam")
	object.cameraTarget = boothModel:WaitForChild("PlayerSpawn")
	object.boothProps = boothModel:WaitForChild("CamFeedHide")
	object.boothLights = {}
	object.backgroundModel = boothModel:WaitForChild("CamFeedProps"):WaitForChild("GreenScreen")
	object.targetPart = nil
	object.occupants = boothModel:WaitForChild("Occupants")
	object.maid = Maid.new()
	object.GUI = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PhotoStuff")
	object.viewport.Parent = object.GUI.Viewports
	object.viewport.Adornee = object.boothModel:WaitForChild("Tripod"):WaitForChild("CamScreen")
	object.viewport.Name = "Viewport " .. object.boothModel.Name
	object.viewport.Enabled = true

	local function upd() -- 1 equivalent call inferred from this helper
		if object.boothModel:GetAttribute("Occupied") then
			object:setup()
		else
			object:clearAll()
		end
	end

	upd() -- inferred equivalent call
	object.boothModel:GetAttributeChangedSignal("Occupied"):Connect(upd)
	return object
end

function ViewportHandler:setup()
	self:clearAll()

	for _, child in ipairs(self.viewportframe:GetChildren()) do
		child:Destroy()
	end

	self.viewportframe.Ambient = DefaultViewportConfig.ambientLight
	self.viewportframe.LightColor = DefaultViewportConfig.lightColor
	self:setupCamera()
	self:setupBackground()
	self:setupProps()
	self:setupPlayers()
	self:startSyncLoop()
end

function ViewportHandler:setupCamera()
	self.camera = Instance.new("Camera")
	self.camera.FieldOfView = DefaultViewportConfig.fieldOfView
	self.camera.Parent = self.viewportframe
	self.camera.CFrame = CFrame.new(self.cameraSpawn.Position)
	self.viewportframe.CurrentCamera = self.camera
end

function ViewportHandler:setupBackground()
	if self.backgroundModel then
		local clone = self.backgroundModel:Clone()
		clone.Parent = self.viewportframe
	end
end

function ViewportHandler:setupProps()
	if self.boothProps then
		local clone = self.boothProps:Clone()

		for _, child in pairs(clone:GetChildren()) do
			child.Transparency = 0
			child.Parent = self.viewportframe
		end

		clone.Parent = self.viewportframe
	end
end

function ViewportHandler:setupPlayers()
	if self.boothModel then
		self:setupOccupantsMonitoring()
	end
end

function ViewportHandler:setupOccupantsMonitoring()
	if not self.occupants then
		return
	end

	for _, objectValue in ipairs(self.occupants:GetChildren()) do
		if objectValue:IsA("ObjectValue") and objectValue.Value then
			self:addOccupant(objectValue.Value)
		end
	end

	self.maid:GiveTask(self.occupants.ChildAdded:Connect(function(objectValue)
		if objectValue:IsA("ObjectValue") and objectValue.Value then
			self:addOccupant(objectValue.Value)
		end
	end))
	self.maid:GiveTask(self.occupants.ChildRemoved:Connect(function(objectValue)
		if objectValue:IsA("ObjectValue") and objectValue.Value then
			self:removeOccupant(objectValue.Value)
		end
	end))
end

function ViewportHandler:makeStatic(folder)
	for _, part in ipairs(folder:GetDescendants()) do
		if not part:IsA("BasePart") then
			continue
		end

		part.Anchored = true
		part.CanCollide = false
		part.Massless = true
	end
end

function ViewportHandler:cloneIntoView(instance)
	if not (instance and instance.Parent) then
		return nil
	end

	if self.tracked[instance] and self.tracked[instance].Parent then
		return self.tracked[instance]
	end

	local clone = instance:Clone()
	local folder = Instance.new("Folder")

	for _, part in ipairs(clone:GetDescendants()) do
		if not part:IsA("BasePart") then
			continue
		end

		part.Anchored = true
		part.CanCollide = false
		part.Massless = false
		part.Parent = folder
	end

	for _, descendant in ipairs(clone:GetDescendants()) do
		descendant:Destroy()
	end

	for _, child in pairs(folder:GetChildren()) do
		child.Parent = clone
	end

	folder:Destroy()
	clone.Parent = self.viewportframe
	self:makeStatic(clone)
	self.tracked[instance] = clone
	return clone
end

function ViewportHandler:removeTracked(p)
	local v = self.tracked[p]

	if v then
		v:Destroy()
	end

	self.tracked[p] = nil
end

function ViewportHandler:addOccupant(player)
	if not player then
		return
	end

	local function handleCharacter(character) -- 1 equivalent call inferred from this helper
		if not character then
			return nil
		end

		character.Archivable = true
		return self:cloneIntoView(character)
	end

	handleCharacter(player.Character and player.Character) -- inferred equivalent call
	self.maid:GiveTask(player.CharacterAdded:Connect(handleCharacter))
	self.maid:GiveTask(player.CharacterRemoving:Connect(function()
		if self.tracked[player.Character] then
			self:removeTracked(player.Character)
		end
	end))
end

function ViewportHandler:removeOccupant(player)
	if player.Character and self.tracked[player.Character] then
		self:removeTracked(player.Character)
	end
end

function ViewportHandler:ensurePlayerCloned(player)
	local character = player.Character

	if not character then
		return nil
	end

	character.Archivable = true
	return self:cloneIntoView(character)
end

function ViewportHandler:startSyncLoop()
	self.maid:GiveTask(RunService.Heartbeat:Connect(function()
		local character = Players.LocalPlayer.Character

		if
			not (character and self.viewport)
			or character.PrimaryPart
			and (character.PrimaryPart.Position - self.viewport.Adornee.Position).Magnitude > 25
		then
			return
		end

		for k, v in pairs(self.tracked) do
			if k.Parent and v.Parent then
				self:syncInstance(k, v)
			else
				self:removeTracked(k)
			end
		end
	end))
end

function ViewportHandler:syncInstance(folder, instance)
	for _, part in ipairs(folder:GetDescendants()) do
		if not part:IsA("BasePart") then
			continue
		end

		local part2 = instance:FindFirstChild(part.Name, true)

		if part2 and part2:IsA("BasePart") then
			part2.CFrame = part.CFrame
		end
	end
end

function ViewportHandler:addProp(p)
	self:cloneIntoView(p)
end

function ViewportHandler:removeProp(p)
	self:removeTracked(p)
end

function ViewportHandler:clearAll()
	for _, child in pairs(self.viewportframe:GetChildren()) do
		child:Destroy()
	end

	if self.maid then
		self.maid:DoCleaning()
	end
end

return ViewportHandler