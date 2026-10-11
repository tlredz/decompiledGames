local parent = script.Parent.Parent
local Symbol = require(parent.Symbol)
local Janitor = require(parent.Janitor)
local symbol = Symbol("Janitor")

local function RemoveTaskNoClean(p, p2) -- 1 equivalent call inferred from this helper
	p[symbol]:RemoveNoClean(p2)
end

local ComponentJanitorUtil = {}
ComponentJanitorUtil.ClassName = "ComponentJanitorUtil"
ComponentJanitorUtil.Methods = {
	AddPromise = function(self, p)
		return self[symbol]:AddPromise(p)
	end,
	AddTask = function(p, p2, p3, p4)
		return p[symbol]:Add(p2, p3, p4)
	end,
	RemoveTask = function(p, p2, flag: boolean)
		if flag then
			RemoveTaskNoClean(p, p2) -- inferred equivalent call
		end

		p[symbol]:Remove(p2)
	end,
	RemoveTaskNoClean = RemoveTaskNoClean,
	GetTask = function(p, p2)
		return p[symbol]:Get(p2)
	end
}

function ComponentJanitorUtil.Constructing(p)
	p[symbol] = Janitor.new()
end

function ComponentJanitorUtil.Stopped(p)
	if p[symbol] then
		task.spawn(function()
			p[symbol]:Destroy()
		end)
		p[symbol] = nil
	end
end

return ComponentJanitorUtil