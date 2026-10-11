local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Promise = require(Packages.Promise)
return {
	PostAsyncPromise = function(p: string, p2, options, p3)
		local v = options or {}
		return Promise.try(function()
			return HttpService:PostAsync(
				p,
				HttpService:JSONEncode(p2),
				p3 or Enum.HttpContentType.ApplicationJson,
				false,
				v
			)
		end)
	end
}