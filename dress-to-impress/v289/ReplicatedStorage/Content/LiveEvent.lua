local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
require(Content.Types)
require(ReplicatedStorage.Packages.Janitor)
return {
	new = function(p)
		assert(p.Name, "The name of the event must be specified!")
		assert(p.StartingTimestamps, `Live event is missing starting timestamps: {p.Name}`)
		assert(#p.StartingTimestamps > 0, `Live event '{p.Name}' must have a starting timestamp!`)
		return p
	end
}