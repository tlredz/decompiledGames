local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local Packages = ReplicatedStorage.Packages
local Reward = require(Content.Reward)
require(Content.Types)
local t = require(Packages.t)
local strictInterface = t.strictInterface({
	Name = t.string,
	Deprecated = t.optional(t.boolean),
	ActivationTimestamp = t.optional(t.integer),
	ExpirationTimestamp = t.optional(t.integer),
	Rewards = t.array(Reward.strictInterfaceCheck)
})
return {
	new = function(p)
		local v, v2 = strictInterface(p)

		if not v then
			error(`{p.Name or p} was not created properly: {v2}`)
		end

		return p
	end
}