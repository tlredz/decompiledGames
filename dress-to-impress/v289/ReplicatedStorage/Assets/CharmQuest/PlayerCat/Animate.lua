local Humanoid = script.Parent:WaitForChild("Humanoid")
local Animator = Humanoid:WaitForChild("Animator")
local track = Animator:LoadAnimation(script.Idle)
local track2 = Animator:LoadAnimation(script.Walk)

while task.wait() do
	if Humanoid.MoveDirection.Magnitude > 0 then
		track:Stop()

		if not track2.IsPlaying then
			track2:Play()
		end
	else
		if not track.IsPlaying then
			track:Play()
		end

		track2:Stop()
	end
end