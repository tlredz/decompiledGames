local Players = game:GetService("Players")
local JointAdapter = require(game.ReplicatedStorage.Modules.Pose.JointAdapter)
local v = {}
local v2 = {}

local function captureNeutral(folder)
	if v2[folder] then
		return
	end

	local v3 = {}

	for _, descendant in ipairs(folder:GetDescendants()) do
		if not JointAdapter.IsPoseJoint(descendant) then
			continue
		end

		local wrapped = JointAdapter.wrap(descendant)

		if wrapped then
			v3[descendant.Name] = { C0 = wrapped:GetC0(), C1 = wrapped:GetC1() }
		end
	end

	v2[folder] = v3
end

local function disconnect(p)
	local v3 = v[p]

	if not v3 then
		return
	end

	v[p] = nil

	for _, connection in ipairs(v3.connections) do
		if connection.Connected then
			connection:Disconnect()
		end
	end

	table.clear(v3.connections)

	if v3.destroying and v3.destroying.Connected then
		v3.destroying:Disconnect()
	end
end

local function restoreNeutral(folder)
	local v3 = v2[folder]

	if not v3 then
		return
	end

	for _, descendant in ipairs(folder:GetDescendants()) do
		if not JointAdapter.IsPoseJoint(descendant) then
			continue
		end

		local v4 = v3[descendant.Name]

		if not v4 then
			continue
		end

		local wrapped = JointAdapter.wrap(descendant)

		if not wrapped then
			continue
		end

		wrapped:EnsureKinematic()
		wrapped:SetC0(v4.C0)
		wrapped:SetC1(v4.C1)
	end
end

local SyncPose = {}

function SyncPose.Start(folder, character, flag: boolean?)
	local v3 = flag ~= false
	disconnect(folder)
	local connections = {}

	if not character then
		local localPlayer = Players.LocalPlayer
		character = localPlayer and localPlayer.Character
	end

	if not (character and character:GetAttribute("PoseApplied")) then
		return
	end

	captureNeutral(folder)
	local v4 = { connections = connections, destroying = nil }

	for _, descendant in ipairs(folder:GetDescendants()) do
		if not JointAdapter.IsPoseJoint(descendant) then
			continue
		end

		local wrapped = JointAdapter.wrap(descendant)
		local joint = JointAdapter.FindJoint(descendant.Name, character)

		if not (wrapped and joint) then
			continue
		end

		wrapped:EnsureKinematic()
		wrapped:SetC0(joint:GetC0())
		wrapped:SetC1(joint:GetC1())

		if not v3 then
			continue
		end

		table.insert(connections, joint:OnC0Changed(function()
			wrapped:SetC0(joint:GetC0())
		end))
		table.insert(connections, joint:OnC1Changed(function()
			wrapped:SetC1(joint:GetC1())
		end))
	end

	v4.destroying = folder.Destroying:Connect(function()
		disconnect(folder)
		v2[folder] = nil
	end)
	v[folder] = v4
	folder:SetAttribute("PoseApplied", true)
end

function SyncPose.Stop(instance)
	disconnect(instance)
	restoreNeutral(instance)
	v2[instance] = nil
	instance:SetAttribute("PoseApplied", nil)
end

return SyncPose