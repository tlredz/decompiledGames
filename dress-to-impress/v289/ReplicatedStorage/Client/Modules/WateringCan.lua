local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ToolbarController = require(ReplicatedStorage.Client.Controllers.ToolbarController)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
require(ReplicatedStorage.Content.Tool)
local Spring = require(ReplicatedStorage.LocalModules.Spring)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local remoteEvent = GetRemoteEvent("UpdateWateringCanPercentage")
local WateringCan = { _list = {} }
WateringCan.__index = WateringCan

function WateringCan.getAll()
	local result = {}

	for _, v in pairs(WateringCan._list) do
		table.insert(result, v)
	end

	return result
end

function WateringCan.getOwnedComponent(p)
	for _, v in WateringCan.getAll() do
		if v.Owner == p then
			return v
		end
	end

	return nil
end

function WateringCan.init()
	WateringCan.new(Players.LocalPlayer)
	ToolbarController.ToolEquipped:Connect(function(p, p2)
		local v = p.Name == "Watering Can" and WateringCan.getOwnedComponent(Players.LocalPlayer)

		if v then
			v:InitializeInterface(p2)
			v:ShowInterface()
		end
	end)
	ToolbarController.ToolUnequipped:Connect(function(p)
		local v = p.Name == "Watering Can" and WateringCan.getOwnedComponent(Players.LocalPlayer)

		if v then
			v:HideInterface()
		end
	end)
	ToolbarController.ToolRemoved:Connect(function(p)
		local v = p.Name == "Watering Can" and WateringCan.getOwnedComponent(Players.LocalPlayer)

		if v then
			v:ResetInterface()
		end
	end)
	Players.LocalPlayer.CharacterRemoving:Connect(function()
		local ownedComponent = WateringCan.getOwnedComponent(Players.LocalPlayer)

		if ownedComponent then
			ownedComponent:ResetInterface()
		end
	end)
end

function WateringCan.new(owner)
	local object = setmetatable({}, WateringCan)
	object.Owner = owner
	object.Janitor = Janitor.new()
	object.rotationRender = nil
	object._list[tostring(owner.UserId)] = object
end

function WateringCan:InitializeInterface(adornee)
	if self._initialized then
		return
	end

	self._initialized = true
	self.progressUi = ReplicatedStorage.Assets.UI.WateringCan:Clone()
	self.progressUi.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	self.progressUi.Enabled = false
	self.progressUi.Adornee = adornee
	self.rotationRender = RunService.RenderStepped:Connect(function()
		if not self.progressUi:IsDescendantOf(workspace) then
			return
		end

		self.progressUi.Bar.Fill1.UIGradient.Rotation = (math.sin((tick() + 0.4) * 1.5) * 7 + 90) * -1
		self.progressUi.Bar.Fill2.UIGradient.Rotation = (math.sin(tick() * 1.5) * 7 + 90) * -1
	end)
	self:UpdatePercentageFull(100)
end

function WateringCan:ShowInterface()
	if not self.progressUi then
		return
	end

	self.progressUi.Enabled = true
	self:UpdateWater("rise")
end

function WateringCan:HideInterface()
	if not self.progressUi then
		return
	end

	self.progressUi.Enabled = false
	self:UpdateWater("close")
end

function WateringCan:UpdatePercentageFull(percentageFull: number)
	if percentageFull < 0 or percentageFull > 100 then
		return
	end

	self.PercentageFull = percentageFull

	if not self.progressUi then
		return
	end

	self:UpdateWater("rise")
	self.progressUi.Percent.Text = math.ceil(percentageFull) .. "%"
end

function WateringCan:UpdateWater(p: string)
	local percentageFull = self.PercentageFull
	Spring.target(self.progressUi.Bar.Fill1.UIGradient, 1, 0.75, {
		Offset = Vector2.new(0, p == "close" and 0.98 or 1 - percentageFull / 100 + 0.02)
	})
	Spring.target(self.progressUi.Bar.Fill2.UIGradient, 1, 0.75, {
		Offset = Vector2.new(0, p == "close" and 1 or 1 - percentageFull / 100)
	})
end

function WateringCan:ResetInterface()
	if self.rotationRender then
		self.rotationRender:Disconnect()
		self.rotationRender = nil
	end

	if self.progressUi then
		self.progressUi:Destroy()
		self.progressUi = nil
	end

	self._initialized = false
end

function WateringCan:Destroy()
	self:ResetInterface()
	self.Janitor:Destroy()

	if self._list[tostring(self.Owner.UserId)] then
		self._list[tostring(self.Owner.UserId)] = nil
	end
end

remoteEvent.OnClientEvent:Connect(function(p: number)
	local ownedComponent = WateringCan.getOwnedComponent(Players.LocalPlayer)

	if ownedComponent then
		ownedComponent:UpdatePercentageFull(p)
	else
		warn("WateringCan instance not found for UpdatePercentageEvent.")
	end
end)
WateringCan.init()
return WateringCan