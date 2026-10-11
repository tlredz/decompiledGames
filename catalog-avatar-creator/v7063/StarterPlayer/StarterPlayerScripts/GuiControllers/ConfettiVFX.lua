local v = {
	Color3.fromRGB(42, 182, 255),
	Color3.fromRGB(196, 0, 255),
	Color3.fromRGB(35, 242, 85),
	Color3.fromRGB(255, 109, 54),
	Color3.fromRGB(255, 202, 39),
	Color3.fromRGB(255, 60, 157)
}
local RunService = game:GetService("RunService")
local ConfettiParticles = require(script.ConfettiParticles)
ConfettiParticles.setGravity(Vector2.new(0, 1))
local confettiFrame = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ConfettiVFX"):WaitForChild("ConfettiFrame")
local v2 = {}

for _ = 1, 30 do
	table.insert(
		v2,
		(ConfettiParticles.createParticle(
			Vector2.new(0.5, 1),
			Vector2.new(math.random(90) - 45, math.random(70, 100)),
			confettiFrame,
			v
		))
	)
end

local v3 = v
local enabled = false
RunServiceConnection = RunService.RenderStepped:Connect(function(_)
	if confettiFrame.Visible then
		for _, v4 in pairs(v2) do
			if v3 then
				v4:SetColors(v3)
			end

			v4.Enabled = enabled
			v4:Update()
		end
	end
end)
local count = 0

local function fn(p)
	v3 = p
	confettiFrame.Visible = true
	local v4 = count
	count += 1
	task.delay(5, function()
		if count == v4 then
			confettiFrame.Visible = false
		end
	end)
	task.wait()
	task.spawn(function()
		enabled = true
		wait(tick)
		enabled = false
	end)
end

game.ReplicatedStorage.Events.ClientConfettiParticles.Event:Connect(function()
	fn(v)
end)
game.TextChatService.ChatCommands.Confetti.Triggered:Connect(function(_, _: string)
	game.ReplicatedStorage.Events.ClientConfettiParticles:Fire()
end)