local function hasValidCharacter(player) -- 1 equivalent call inferred from this helper
	local character = player.Character
	return character ~= nil and character:FindFirstChild("HumanoidRootPart")
end

return function(p: number?)
	return function(object)
		local executor = object.Executor

		if p then
			local argument = object:GetArgument(p)

			if argument then
				executor = argument:GetValue()
			else
				executor = nil
			end
		end

		local v

		if typeof(executor) == "Instance" then
			v = executor:IsA("Player")
		else
			v = false
		end

		local v2

		if typeof(executor) == "table" and typeof(executor[1]) == "Instance" then
			v2 = executor[1]:IsA("Player")
		else
			v2 = false
		end

		if not (v or v2) then
			return nil
		end

		local v3 = v and { executor } or executor

		for _, v4 in ipairs(v3) do
			if hasValidCharacter(v4) then -- inferred equivalent call
				continue
			end

			if v then
				if p then
					return "Target player has no character."
				end

				return "You don't have a character."
			elseif #v3 == 1 then
				return "Target player has no character."
			else
				return "One or more target players don't have a character."
			end
		end

		return nil
	end
end