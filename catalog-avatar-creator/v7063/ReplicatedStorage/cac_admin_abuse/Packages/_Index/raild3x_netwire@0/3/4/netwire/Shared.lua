local parent = script.Parent.Parent
local Symbol = require(parent.Symbol)
return {
	NAME_KEY = Symbol("NAME"),
	COMM_KEY = Symbol("COMM"),
	JANI_KEY = Symbol("JANITOR"),
	SIG_KEY = Symbol("NEW_IDX_SIG"),
	validateContext = function(flag: boolean, p: string)
		local RunService = game:GetService("RunService")

		if flag and not RunService:IsServer() then
			error(`{p} can only be called on the server`)
		elseif not (flag or RunService:IsClient()) then
			error(`{p} can only be called on the client`)
		end
	end
}