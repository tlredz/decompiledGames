local Players = game:GetService("Players")
local Fusion = require(script:WaitForChild("Fusion"))
local Effect = require(script:WaitForChild("Effect"))
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local v = Fusion.New("BindableEvent")({})

local function setupEffect()
	if not PlayerGui:FindFirstChild("Confetti") then
		Fusion.New("ScreenGui")({
			Name = "Confetti",
			DisplayOrder = 99999,
			Parent = PlayerGui,
			IgnoreGuiInset = true,
			[Fusion.Children] = { Effect({ Event = v.Event }) }
		})
	end
end

setupEffect()
return function()
	v:Fire()
end