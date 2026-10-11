local Loop = require(script.Loop)
local Leader = { _loops = {} }

function Leader.startLoop(p: string, p2: number, callback)
	assert(not Leader._loops[p], string.format("Loop already registered with id: %s", p))
	local v = Loop.new(p, p2, callback)
	Leader._loops[p] = v
	v:start()
end

return Leader