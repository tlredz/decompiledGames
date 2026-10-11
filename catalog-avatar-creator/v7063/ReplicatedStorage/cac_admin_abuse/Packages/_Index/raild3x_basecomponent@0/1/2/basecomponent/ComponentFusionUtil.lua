local parent = script.Parent.Parent
local RailUtil = require(parent.RailUtil)
local Symbol = require(parent.Symbol)
require(parent.Fusion)
local ComponentJanitorUtil = require(script.Parent.ComponentJanitorUtil)
local symbol = Symbol("Fusion Scope")
local ComponentFusionUtil = {}
ComponentFusionUtil.ClassName = "ComponentFusionUtil"
ComponentFusionUtil.Methods = {
	GetScope = function(p)
		return p[symbol]
	end
}
ComponentFusionUtil.Extensions = {}

function ComponentFusionUtil.Constructing(scopes)
	scopes[symbol] = RailUtil.Fusion.scoped()
	scopes.Scope = scopes[symbol]
end

function ComponentFusionUtil.Stopped(p)
	ComponentJanitorUtil.Stopped(p)
	p[symbol]:doCleanup()
	p[symbol] = nil
end

return ComponentFusionUtil