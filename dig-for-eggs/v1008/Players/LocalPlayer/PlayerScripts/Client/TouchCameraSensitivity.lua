local TouchCameraSensitivity = { Multiplier = 1.5 }
local flag = false

function TouchCameraSensitivity.start(options)
	if flag then
		return
	end

	local v = options or {}
	local input = v.input or game:GetService("UserInputService")

	if not input.TouchEnabled then
		return
	end

	flag = true
	local player = v.player

	if not player then
		local Players = game:GetService("Players")
		player = Players.LocalPlayer
	end

	local starter = v.starter or game:GetService("StarterPlayer")
	local spawn = v.spawn or task.spawn
	local load = v.load or require
	local object = setmetatable({}, { __mode = "k" })

	local function inspect(descendant)
		local parent = descendant.Parent

		if not parent then
			return
		end

		local parent2 = parent.Parent

		if
			descendant:IsA("InputBinding")
			and descendant.KeyCode == Enum.KeyCode.TouchDelta
			and parent.Name == "CameraRotationAction"
			and parent2
			and parent2.Name == "CameraContext"
		then
			local digForEggsTouchLookMultiplier = descendant:GetAttribute("DigForEggsTouchLookMultiplier") or 1

			if digForEggsTouchLookMultiplier ~= TouchCameraSensitivity.Multiplier then
				descendant.Scale *= TouchCameraSensitivity.Multiplier / digForEggsTouchLookMultiplier
				descendant:SetAttribute("DigForEggsTouchLookMultiplier", TouchCameraSensitivity.Multiplier)
			end
		elseif
			descendant:IsA("ModuleScript")
			and descendant.Name == "CameraInput"
			and parent.Name == "CameraModule"
			and parent2
			and parent2.Name == "PlayerModule"
			and parent2.Parent
			and parent2.Parent:IsA("PlayerScripts")
			and not parent2:FindFirstChild("InputContexts")
		then
			spawn(function()
				local v2 = load(descendant)

				if object[v2] then
					return
				end

				object[v2] = true
				local getRotation = v2.getRotation

				function v2.getRotation(...)
					local rotation = getRotation(...)

					if input.PreferredInput == Enum.PreferredInput.Touch then
						return rotation * TouchCameraSensitivity.Multiplier
					end

					return rotation
				end
			end)
		end
	end

	for _, folder in { starter, player } do
		folder.DescendantAdded:Connect(inspect)

		for _, descendant in folder:GetDescendants() do
			inspect(descendant)
		end
	end
end

return TouchCameraSensitivity