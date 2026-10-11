local SignalProxy = require(script.SignalProxy)
return {
	combine = function(p)
		return SignalProxy.new(p)
	end
}