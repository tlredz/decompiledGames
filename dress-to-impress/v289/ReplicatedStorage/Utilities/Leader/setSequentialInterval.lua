local function setSequentialInterval(callback, duration: number, ...)
	local flag = false
	local function call(p: number, ...)
		if flag then
			return
		end

		callback(os.clock() - p, ...)
		task.delay(duration, call, os.clock(), ...)
	end

	local function clear()
		flag = true
	end

	task.delay(duration, call, os.clock(), ...)
	return clear
end

return setSequentialInterval