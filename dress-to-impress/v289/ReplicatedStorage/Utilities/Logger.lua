local RunService = game:GetService("RunService")
local Logger = {
	_logLevels = {
		trace = 5,
		debug = 10,
		info = 15,
		warn = 20,
		error = 25
	}
}
Logger.__index = Logger

function Logger.new(source, p: string?)
	local self = setmetatable({}, Logger)
	self.logLevel = p or RunService:IsStudio() and "trace" or "error"
	self.source = source
	return self
end

function Logger:Log(p: string, value: string, ...)
	assert(Logger._logLevels[p], "Invalid log level: " .. tostring(p))
	assert(type(value) == "string", "Message must be a string")
end

function Logger:SetLogLevel(logLevel: string)
	assert(Logger._logLevels[logLevel], "Invalid log level: " .. tostring(logLevel))
	self.logLevel = logLevel
end

function Logger:Trace(p: string, ...)
	self:Log("trace", p, ...)
end

function Logger:Debug(p: string, ...)
	self:Log("debug", p, ...)
end

function Logger:Info(p: string, ...)
	self:Log("info", p, ...)
end

function Logger:Warn(p: string, ...)
	self:Log("warn", p, ...)
end

function Logger:Error(p: string, ...)
	self:Log("error", p, ...)
end

return Logger