local createVector = vector.create
local PlayerLocationObject = {}
local Players = game:GetService("Players")
local Signal = require(game.ReplicatedStorage.Packages.Signal)
local Maid = require(script.Parent.Parent.Maid)
local v = { Block = true, Cylinder = true, Sphere = true }

function PlayerLocationObject:SetOrigin(origin: CFrame)
	self.Origin = origin
end

function PlayerLocationObject:SetSize(size: Vector3)
	self.Size = size
end

function PlayerLocationObject:SetPart(part)
	self.Part = part
end

function PlayerLocationObject:SetPlayers(players)
	assert(self.Config.TrackAllPlayers == false, "Cannot set players when tracking all players.")
	self.Players = players
end

function PlayerLocationObject.GetPlayersInLocation(p)
	local result = {}

	for k, _ in pairs(p.PlayersInProximity) do
		table.insert(result, k)
	end

	return result
end

function PlayerLocationObject:TrackAllPlayers(trackAllPlayers: boolean)
	self.Config.TrackAllPlayers = trackAllPlayers
	self.Players = Players:GetPlayers()
end

function PlayerLocationObject:Destroy()
	self._maid:DoCleaning()
end

function PlayerLocationObject.EnablePlane(p, isPlane: boolean)
	p.Config.IsPlane = isPlane
end

function PlayerLocationObject:SetShape(shape: string)
	assert(v[shape], "Shape is not supported.")
	self.Shape = shape
end

PlayerLocationObject.__index = PlayerLocationObject

function PlayerLocationObject.new()
	local self = setmetatable({}, PlayerLocationObject)
	self._maid = Maid.new()
	self.PlayersInProximity = {}
	self.Part = nil
	self.Players = {}
	self.Origin = CFrame.new()
	self.Size = createVector(0, 0, 0)
	self.Shape = "Block"
	self.Config = { TrackAllPlayers = false, IsPlane = false }
	self.Entered = Signal.new()
	self.Left = Signal.new()
	return self
end

return PlayerLocationObject