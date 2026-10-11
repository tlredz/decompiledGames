local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
local Utilities = ReplicatedStorage.Utilities
require(Content.Types)
local t = require(Packages.t)
local Gamepass = {
	Type = { Feature = "Feature", Item = "Item", Set = "Set" }
}

function Gamepass.new(p)
	local v, v2 = t.strictInterface({
		Name = t.string,
		GamepassId = t.numberPositive,
		Type = t.valueOf(Gamepass.Type),
		Icon = t.optional(t.string),
		Description = t.optional(t.string)
	})(p)

	if not v then
		error(`{p.Name or p} gamepass was not created properly: {v2}`)
	end

	return p
end

return Gamepass