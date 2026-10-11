local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local value = script:WaitForChild("Module", 3.5) and script.Module.Value
	or ReplicatedStorage:WaitForChild("EasyClientTween")
require(value:WaitForChild("TickSyncer"))
local value2 = script:WaitForChild("Event", 3) and script.Event.Value or value:WaitForChild("Communicate")

if not value2 then
	return warn("No event found")
end

value2.OnClientEvent:Connect(function(p, list, p2, p3, _, p4)
	local v = nil
	local tweenInfo = TweenInfo.new(unpack(list))
	local success, _ = pcall(function()
		v = TweenService:Create(p, tweenInfo, p2)
	end)

	if not (success and v) and p3.PrintErrors then
		return warn("Check passed properties for tween: [" .. p2 .. "]")
	end

	v:Play()
	local onClientEventConnection = nil

	local function cancelTween(p5)
		if p == p5 then
			if onClientEventConnection then
				onClientEventConnection:Disconnect()
				onClientEventConnection = nil
			end

			v:Cancel()
			v = nil
		end
	end

	if p4 then
		onClientEventConnection = p4.OnClientEvent:Connect(cancelTween)

		if tweenInfo.RepeatCount >= 0 then
			for _ = 1, 1 + tweenInfo.RepeatCount do
				wait(tweenInfo.Part)
			end

			if onClientEventConnection then
				onClientEventConnection:Disconnect()
				onClientEventConnection = nil
			end
		end
	end
end)