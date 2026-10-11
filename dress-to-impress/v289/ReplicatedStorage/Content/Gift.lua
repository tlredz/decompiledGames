local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local Packages = ReplicatedStorage.Packages
require(Content.Types)
local Reward = require(Content.Reward)
local t = require(Packages.t)
local Gift = {
	PurchaseType = { Prop = "Prop" }
}
local strictInterface = t.strictInterface({
	Name = t.string,
	PurchaseType = t.valueOf(Gift.PurchaseType),
	Metadata = t.optional(t.map(t.string, t.any)),
	DisplayName = t.optional(t.string),
	Rewards = t.array(Reward.strictInterfaceCheck),
	Icon = t.string
})

function Gift.new(p)
	local v, v2 = strictInterface(p)

	if not v then
		error(`{p.Name or p} was not created properly: {v2}`)
	end

	return p
end

return Gift