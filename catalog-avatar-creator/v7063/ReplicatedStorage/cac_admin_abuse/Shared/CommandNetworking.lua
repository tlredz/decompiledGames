local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local NetworkingSymbol = require(script.NetworkingSymbol)
require("@CommandTypeDefs")
local v = newproxy()

local function getNetworkingFolder() -- 1 equivalent call inferred from this helper
	local v2 = ReplicatedStorage:FindFirstChild("CommandNetworking")

	if not v2 then
		v2 = Instance.new("Folder")
		v2.Name = "CommandNetworking"
		v2.Parent = ReplicatedStorage
	end

	return v2
end

local CommandNetworking = {
	createEvent = function()
		return NetworkingSymbol.event()
	end,
	createProperty = function(p)
		return NetworkingSymbol.property(p)
	end,
	_initializeServerClientTable = function(p, items, p2: string, p3: string)
		assert(RunService:IsServer(), "_initializeServerClientTable should only be called on the server.")
		local module = require("@Packages/Comm")
		local networkingFolder = getNetworkingFolder() -- inferred equivalent call
		local v2 = p2 .. "_" .. p3
		local serverComm = module.ServerComm.new(networkingFolder, v2)
		local client = {}

		for k, item in items do
			if NetworkingSymbol.isSymbol(item) then
				if item.Type == "Event" then
					client[k] = serverComm:CreateSignal(k)
				elseif item.Type == "Property" then
					client[k] = serverComm:CreateProperty(k, item.InitialValue)
				end
			elseif typeof(item) == "function" then
				local v3 = item
				serverComm:BindFunction(k, function(p4, ...)
					return v3(p, p4, ...)
				end)
			end
		end

		client[v] = function()
			serverComm:Destroy()
		end

		p.Client = client
	end,
	_initializeClientServerTable = function(p: string, p2: string)
		if RunService:IsServer() then
			error("_initializeClientServerTable should only be called on the client.")
		end

		local module = require("@Packages/Comm")
		local commandNetworking = ReplicatedStorage:WaitForChild("CommandNetworking", 10)

		if not commandNetworking then
			return nil
		end

		local v2 = p .. "_" .. p2
		local clientComm = module.ClientComm.new(commandNetworking, true, v2)
		local object = clientComm:BuildObject()

		object[v] = function()
			clientComm:Destroy()
		end

		return object
	end,
	_cleanup = function(p)
		if typeof(p) ~= "table" then
			return
		end

		local v2 = p[v]

		if v2 and typeof(v2) == "function" then
			v2()
		end
	end
}

function CommandNetworking._cleanupServer(p)
	if p.Client then
		CommandNetworking._cleanup(p.Client)
	end
end

function CommandNetworking._cleanupClient(p)
	if p.Server then
		CommandNetworking._cleanup(p.Server)
	end
end

return CommandNetworking