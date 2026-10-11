local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
local Utilities = ReplicatedStorage.Utilities
require(Content.Types)
local t = require(Packages.t)
local Poses = {
	Type = { Solo = "Solo", Duo = "Duo" },
	DuoPose = {
		MaleMale = "MaleMale",
		FemaleFemale = "FemaleFemale",
		MaleFemale = "MaleFemale",
		FemaleMale = "FemaleMale"
	}
}

function Poses.new(p)
	local v, v2 = t.strictInterface({
		Index = t.optional(t.number),
		Name = t.string,
		Icon = t.optional(t.string),
		Type = t.valueOf(Poses.Type),
		DuoPose = t.optional(t.valueOf(Poses.DuoPose)),
		SyncPose = t.optional(t.string),
		Animations = t.optional(t.map(t.string, t.any)),
		Animation = t.optional(t.string),
		Metadata = t.optional(t.map(t.string, t.any))
	})(p)

	if not v then
		error(`{p.Name or p} pose was not created properly: {v2}`)
	end

	return p
end

return Poses