local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local Packages = ReplicatedStorage.Packages
local Fusion = require(Packages.Fusion)
local LocalPlayer = Players.LocalPlayer
local DataController = { Name = "DataController", _myReplica = nil }

function DataController.Start(_)
	local ReplicaService = require(ReplicatedStorage.Packages.ReplicaService)
	ReplicaService.ReplicaOfClassCreated("PlayerProfile", function(myReplica)
		if myReplica.Tags.Player == LocalPlayer then
			DataController._myReplica = myReplica
		end
	end)
	TextChatService.MessageReceived:Connect(function(p)
		if p.TextSource and p.TextSource.UserId == LocalPlayer.UserId and p.Text == "printdata" then
			local myReplica = DataController:GetMyReplica()
			print(myReplica and myReplica.Data)
		end
	end)
	ReplicaService.RequestData()
end

function DataController:WaitForMyReplica()
	while not DataController._myReplica do
		task.wait()
	end

	return DataController._myReplica
end

function DataController:OnReplicaCreated(callback)
	local myReplica = DataController:GetMyReplica()

	if myReplica then
		callback(myReplica)
	else
		task.spawn(function()
			myReplica = DataController:WaitForMyReplica()
			callback(myReplica)
		end)
	end
end

function DataController:GetFromPath(list)
	local myReplica = DataController:GetMyReplica()

	if not myReplica then
		return nil
	end

	local data = myReplica.Data

	for k, v in list do
		data = data[v]

		if not data or type(data) ~= "table" and k ~= #list then
			return nil
		end
	end

	return data
end

function DataController.BindToReplicaField(_, items, p)
	local value = Fusion.Value(p)
	DataController:OnReplicaCreated(function(object)
		value:set(DataController:GetFromPath(items) or p)
		object:ListenToRaw(function(_, p2)
			local flag = true

			for k, _ in items do
				if items[k] == p2[k] then
					continue
				end

				flag = false
				break
			end

			if flag then
				value:set(DataController:GetFromPath(items) or p)
			end
		end)
	end)
	return value
end

function DataController:GetMyReplica()
	return DataController._myReplica
end

function DataController.Get(_, p: string)
	local myReplica = DataController:GetMyReplica()

	if myReplica and myReplica.Data then
		return myReplica.Data[p]
	end

	return nil
end

return DataController