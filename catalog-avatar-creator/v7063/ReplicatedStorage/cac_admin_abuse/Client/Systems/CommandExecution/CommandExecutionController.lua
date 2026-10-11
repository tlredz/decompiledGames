local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/NetWire")
local client = module.Client
local module2 = require("@Packages/Janitor")
local module3 = require("@Packages/Promise")
local module4 = require("@Packages/Signal")
require("@CommandTypeDefs")
local module5 = require("@CommandNetworking")
local CommandExecutionController = {
	CommandExecutors = {},
	CommandStarted = module4.new(),
	CommandStopped = module4.new()
}

function CommandExecutionController:GetCommandExecutor(p: string)
	return CommandExecutionController.CommandExecutors[p]
end

function CommandExecutionController.IsCommandActive(_, p: string)
	local commandExecutor = CommandExecutionController:GetCommandExecutor(p)

	if commandExecutor then
		return commandExecutor.ActiveCommand ~= nil
	end

	return false
end

function CommandExecutionController:_startCommand(p: string, payload, instanceId: string, flag: boolean?)
	local commandExecutor = CommandExecutionController:GetCommandExecutor(p)

	if not commandExecutor then
		return
	end

	if commandExecutor.ActiveCommand then
		warn(`Client command is already active: {p}`)
		return
	end

	if commandExecutor.PayloadType then
		local payloadType, v = commandExecutor.PayloadType(payload)

		if not payloadType then
			warn(`Invalid payload for client command {p}: {v or "unknown error"}`)
			return
		end
	end

	local object = setmetatable({
		Payload = payload,
		Janitor = module2.new(),
		Timestamp = os.time(),
		InstanceId = instanceId,
		STOPPING = nil,
		START_THREAD = nil
	}, { __index = commandExecutor })

	function object.Stop()
		error(`Client command {p} cannot be stopped manually. It will be stopped by the server when appropriate.`)
	end

	commandExecutor.ActiveCommand = object
	object.START_THREAD = task.spawn(function()
		local server = flag and module5._initializeClientServerTable(p, instanceId)

		if server then
			object.Server = server
			object.Janitor:Add(function()
				module5._cleanupClient(object)
			end)
			local v = {}

			for _, v2 in server do
				if not (typeof(v2) == "table" and typeof(v2.OnReady) == "function") then
					continue
				end

				table.insert(v, v2:OnReady())
			end

			if #v > 0 then
				local v2, v3 = module3.all(v):await()

				if not v2 then
					warn(`[CommandExecutionController] Error awaiting property readiness for {p}: {v3}`)
				end
			end
		end

		if object.STOPPING then
			return
		end

		if commandExecutor.Start then
			commandExecutor.Start(object)
		end
	end)
	CommandExecutionController.CommandStarted:Fire(p, payload)
end

function CommandExecutionController:_stopCommand(p: string, p2: string)
	local commandExecutor = CommandExecutionController:GetCommandExecutor(p)

	if not commandExecutor then
		return
	end

	local activeCommand = commandExecutor.ActiveCommand

	if not activeCommand then
		warn(`No active client command to stop for command: {p}`)
		return
	end

	if activeCommand.InstanceId ~= p2 then
		warn(`Instance ID mismatch for command {p}: expected {activeCommand.InstanceId}, got {p2}. Ignoring stop event.`)
		return
	end

	task.spawn(function()
		activeCommand.STOPPING = true

		if activeCommand.START_THREAD then
			task.cancel(activeCommand.START_THREAD)
		end

		if commandExecutor.Stop then
			local success, result = pcall(commandExecutor.Stop, activeCommand)

			if not success then
				warn(`Error stopping client command {p}:`, result)
			end
		end

		activeCommand.Janitor:Destroy()
	end)
	commandExecutor.ActiveCommand = nil
	CommandExecutionController.CommandStopped:Fire(p)
end

function CommandExecutionController.Init(_)
	for _, moduleScript in script.Parent.Executors:GetChildren() do
		local v = moduleScript.Name:gsub("_ClientExecutor", "")
		local module6 = require(moduleScript)
		CommandExecutionController.CommandExecutors[v] = module6
	end
end

function CommandExecutionController.Start(_)
	local v = client("CommandExecution")
	v.ClientCommandStartedEvent:Connect(function(data)
		CommandExecutionController:_startCommand(data.Command, data.Payload, data.InstanceId, data.HasNetworking)
	end)
	v.ClientCommandStoppedEvent:Connect(function(p)
		CommandExecutionController:_stopCommand(p.Command, p.InstanceId)
	end)
	v.SyncActiveCommands:Connect(function(p)
		for _, command in p.Commands do
			CommandExecutionController:_startCommand(
				command.Command,
				command.Payload,
				command.InstanceId,
				command.HasNetworking
			)
		end
	end)
	v.RequestActiveCommands:Fire()
end

return CommandExecutionController