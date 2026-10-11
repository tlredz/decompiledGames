local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Packages/Janitor")
require("@Packages/Promise")
return {
	IServerCommandExecutor = module.interface({
		Start = module.optional(module.callback),
		Stop = module.optional(module.callback),
		ActiveCommand = module.optional(module.any),
		PayloadType = module.callback,
		Client = module.optional(module.table),
		Persistent = module.optional(module.boolean)
	}),
	IClientCommandExecutor = module.interface({
		Start = module.optional(module.callback),
		Stop = module.optional(module.callback),
		ActiveCommand = module.optional(module.any),
		PayloadType = module.optional(module.callback)
	})
}