local parent = script.Parent.Parent
require(parent.PubTypes)
local applyInstanceProps = require(parent.Instances.applyInstanceProps)

local function Hydrate(p)
	return function(p2)
		applyInstanceProps(p2, p)
		return p
	end
end

return Hydrate