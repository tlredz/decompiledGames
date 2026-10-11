local parent = script.Parent
local Guard = require(parent.Guard)
local Signal = require(parent.Signal)
local Network = require(parent.Network)
local Promise = require(parent.Promise)
local PlayerData = require(parent.PlayerData)
local RunContext = require(parent.RunContext)
local Players = game:GetService("Players")

local function validateWheelSlot(data)
	if data == nil then
		return nil
	end

	if type(data) ~= "table" then
		error("Expected wheel slot to be a table")
	end

	local str = Guard.String(data.Type)
	local str2 = Guard.String(data.Id)

	if str ~= "AURA" and str ~= "EMOTE" and str ~= "SKIN" then
		error("Invalid wheel item type")
	end

	return { Type = str, Id = str2 }
end

local function validateSetSlotPayload(p)
	if type(p) ~= "table" then
		error("Expected payload to be a table")
	end

	return { Slot = Guard.Number(p.Slot), Data = validateWheelSlot(p.Data) }
end

local event = Network.Event("RELICSxyz_EquipWheelSetSlot", validateSetSlotPayload)
local wheelChanged = Signal.new()
local v = {
	WheelChanged = wheelChanged,
	NUM_SLOTS = 8,
	SHOP_SLOT = 5,
	GetWheelData = function(p: number?)
		local v = p or Players.LocalPlayer and Players.LocalPlayer.UserId

		if not v then
			return {}
		end

		local v2 = PlayerData.Read(v)

		if v2 and v2.EquipWheel then
			return v2.EquipWheel
		end

		return {}
	end
}

function v.GetSlot(p: number, p2: number?)
	if p < 1 or p > 8 then
		return nil
	end

	return v.GetWheelData(p2)[p]
end

function v.SetSlot(slot: number, p)
	if slot < 1 or slot > 8 then
		return Promise.reject("Invalid slot number")
	end

	if RunContext.IsClient or RunContext.IsEdit then
		event:Client():Fire({ Slot = slot, Data = p })
		wheelChanged:Fire(slot, p)
		return Promise.resolve()
	else
		return Promise.reject("SetSlot must be called from client")
	end
end

function v.ClearSlot(p: number)
	return v.SetSlot(p, nil)
end

function v.ClearAll()
	local v2 = {}

	for i = 1, 8 do
		table.insert(v2, v.ClearSlot(i))
	end

	return Promise.all(v2)
end

if RunContext.IsServer then
	event:Server():On(function(p, p2)
		local userId = p.UserId
		local v2 = PlayerData.Get(userId)

		if not (v2 and v2.IsLoaded) then
			return
		end

		local slot = p2.Slot
		local data = p2.Data

		if slot < 1 or slot > 8 then
			return
		end

		v2:Patch(function(p3)
			if not p3.EquipWheel then
				p3.EquipWheel = {}
			end

			p3.EquipWheel[slot] = data
		end):andThen(function()
			wheelChanged:Fire(slot, data)
		end)
	end)
end

return table.freeze(v)