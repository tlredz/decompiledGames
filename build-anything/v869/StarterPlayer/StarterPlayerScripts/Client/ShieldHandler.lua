local Shield = workspace.Shield
local LocalPlayer = game.Players.LocalPlayer

local function formatTime(value) -- 1 equivalent call inferred from this helper
	local v = math.floor(value / 60)
	local v2 = value % 60
	return string.format("%02d:%02d", v, v2)
end

local function updateScreens(p)
	for _, child in pairs(Shield:GetChildren()) do
		local timerPoster = child:FindFirstChild("TimerPoster")

		if not timerPoster then
			continue
		end

		local surfaceGui = timerPoster:FindFirstChildWhichIsA("SurfaceGui")

		if not surfaceGui then
			continue
		end

		local textLabel = surfaceGui:FindFirstChildWhichIsA("TextLabel")

		if not textLabel then
			continue
		end

		if p == 0 then
			textLabel.Text = "00:00"
		else
			textLabel.Text = formatTime(p.Value) -- inferred equivalent call
		end
	end
end

return {
	Init = function(_)
		local playerValues = LocalPlayer:WaitForChild("PlayerValues", 20)
		task.spawn(function()
			while true do
				local shieldTimer = playerValues:FindFirstChild("ShieldTimer")

				if shieldTimer then
					updateScreens(shieldTimer)
				else
					updateScreens(0)
				end

				task.wait(1)
			end
		end)
	end
}