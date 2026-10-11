local RunService = game:GetService("RunService")
local isServer = RunService:IsServer()
local parent = script.Parent
local Comm = require(parent.Comm)
local Symbol = require(parent.Symbol)
local Promise = require(parent.Promise)
local NetWire = require(parent.NetWire)
local RailUtil = require(parent.RailUtil)
local Table = RailUtil.Table
local symbol = Symbol("InternalPromise")
local Remotecomponent = {}
Remotecomponent.createEvent = NetWire.createEvent
Remotecomponent.createUnreliableEvent = NetWire.createUnreliableEvent
Remotecomponent.createProperty = NetWire.createProperty

function Remotecomponent.Starting(server)
	local instance = server.Instance
	local remoteNamespace = server.RemoteNamespace or server.Tag .. "_RemoteComponent"

	if isServer then
		local serverComm = Comm.ServerComm

		if not server.Client then
			warn(remoteNamespace .. " extends RemoteComponent but is missing a Client table!")
			return
		end

		server.Client = Table.Copy(server.Client, true)

		if instance:FindFirstChild(remoteNamespace) then
			warn("RemoteComponent: Namespace " .. remoteNamespace .. " already exists, overwriting")
			instance[remoteNamespace]:Destroy()
		end

		server._serverComm = serverComm.new(instance, remoteNamespace)
		local count = 0

		for k, v in pairs(server.Client) do
			count += 1

			if type(v) == "function" then
				server._serverComm:WrapMethod(server.Client, k, nil, { NetWire.PromiseConversionMiddleware })
			elseif type(v) == "table" then
				local v2 = tostring(v[1])

				if v2:find("UNRELIABLE_SIGNAL_MARKER") then
					server.Client[k] = server._serverComm:CreateSignal(k, true, table.unpack(v, 2))
				elseif v2:find("SIGNAL_MARKER") then
					server.Client[k] = server._serverComm:CreateSignal(k, false, table.unpack(v, 2))
				elseif v2:find("PROPERTY_MARKER") then
					server.Client[k] = server._serverComm:CreateProperty(k, table.unpack(v, 2))
				end
			end
		end

		server.Client.Server = server
		instance[remoteNamespace]:SetAttribute("SRC", count)
	else
		local clientComm = Comm.ClientComm
		server[symbol] = Promise.new(function(callback, _, _)
			local child = instance:WaitForChild(remoteNamespace)

			if not child:GetAttribute("SRC") then
				child:GetAttributeChangedSignal("SRC"):Wait()
			end

			local function GetRemotes()
				local rf = child:FindFirstChild("RF")
				local re = child:FindFirstChild("RE")
				local rp = child:FindFirstChild("RP")
				local total = 0

				if rf then
					total += #rf:GetChildren()
				end

				if re then
					total += #re:GetChildren()
				end

				if rp then
					total += #rp:GetChildren()
				end

				return total
			end

			while GetRemotes() < child:GetAttribute("SRC") do
				task.wait()
			end

			callback()
		end):andThen(function()
			local v = server.UsePromisesForMethods == nil or server.UsePromisesForMethods
			local clientComm2 = clientComm.new(instance, v, remoteNamespace)
			server._clientComm = clientComm2
			server.Server = clientComm2:BuildObject({ NetWire.PromiseConversionMiddleware })
		end):timeout(30, "[TimeOut] Failed to initialize RemoteComponent " .. remoteNamespace)
		local v, v2 = server[symbol]:awaitStatus()

		if v == Promise.Status.Rejected then
			error(v2)
		elseif v == Promise.Status.Cancelled then
			error("RemoteComponent " .. remoteNamespace .. " was cancelled before it could initialize.")
		end
	end
end

function Remotecomponent.Stopping(data)
	local serverComm

	if isServer then
		serverComm = data._serverComm
	else
		serverComm = data._clientComm
	end

	if serverComm then
		serverComm:Destroy()
	end

	local client

	if isServer then
		client = data.Client
	else
		client = data.Server
	end

	if client then
		for _, v in client do
			if typeof(v) == "table" and v.Destroy and v ~= data then
				v:Destroy()
			end
		end
	end

	if data[symbol] then
		data[symbol]:cancel()
	end
end

return Remotecomponent