local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local err = luaupolyfill.Error
local inspect = luaupolyfill.util.inspect
local getComponentName = require(script.Parent:WaitForChild("getComponentName"))

local function isValidFiber(data) -- 4 equivalent calls inferred from this helper
	return data.tag ~= nil and data.subtreeFlags ~= nil and data.lanes ~= nil and data.childLanes ~= nil
end

local ReactInstanceMap = {}

function ReactInstanceMap:remove()
	self._reactInternals = nil
end

function ReactInstanceMap:get()
	local reactInternals = self._reactInternals

	if not isValidFiber(reactInternals) then -- inferred equivalent call
		error(err.new("invalid fiber in " .. (getComponentName(self) or "UNNAMED Component") .. " during get from ReactInstanceMap! " .. inspect(reactInternals)))
		return reactInternals
	end

	if reactInternals.alternate ~= nil and not isValidFiber(reactInternals.alternate) then -- inferred equivalent call
		error(err.new("invalid alternate fiber (" .. (getComponentName(self) or "UNNAMED alternate") .. ") in " .. (getComponentName(self) or "UNNAMED Component") .. " during get from ReactInstanceMap! " .. inspect(reactInternals.alternate)))
	end

	return reactInternals
end

function ReactInstanceMap:has()
	return self._reactInternals ~= nil
end

function ReactInstanceMap:set(reactInternals)
	local return_ = reactInternals

	while return_ ~= nil do
		if isValidFiber(return_) then -- inferred equivalent call
			if return_.alternate ~= nil and not isValidFiber(return_.alternate) then -- inferred equivalent call
				local v = "invalid alternate fiber (" .. (getComponentName(self) or "UNNAMED alternate") .. ") in " .. (getComponentName(self) or "UNNAMED Component") .. " being set in ReactInstanceMap! " .. inspect(return_.alternate) .. "\n"

				if reactInternals ~= return_ then
					v ..= " (from original fiber " .. (getComponentName(self) or "UNNAMED Component") .. ")"
				end

				error(err.new(v))
			end
		else
			local v = "invalid fiber in " .. (getComponentName(self) or "UNNAMED Component") .. " being set in ReactInstanceMap! " .. inspect(return_) .. "\n"

			if reactInternals ~= return_ then
				v ..= " (from original fiber " .. (getComponentName(self) or "UNNAMED Component") .. ")"
			end

			error(err.new(v))
		end

		return_ = return_.return_
	end

	self._reactInternals = reactInternals
end

return ReactInstanceMap