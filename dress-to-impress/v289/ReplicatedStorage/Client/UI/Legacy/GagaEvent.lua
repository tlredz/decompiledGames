local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
game:GetService("TweenService")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local gagaEvent = PlayerGui:WaitForChild("HUD"):WaitForChild("GagaEvent")
local serverHolder = PlayerGui:WaitForChild("ServerTypes"):WaitForChild("ServerHolder")
local join = gagaEvent:WaitForChild("Banner"):WaitForChild("Join")
local NumberController = require(ReplicatedStorage.Utilities.NumberController)
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
require(ReplicatedStorage.Utilities.Sound)

if not workspace:GetAttribute("GagaStartTime") then
	workspace:GetAttributeChangedSignal("GagaStartTime"):Wait()
end

local now = 0
RunService.Heartbeat:Connect(function(_)
	local serverTimeNow = math.round((workspace:GetServerTimeNow()))
	local v = workspace:GetAttribute("GagaStartTime") - serverTimeNow

	if v <= 0 then
		if v < -3600 then
			gagaEvent.Visible = false
			return
		end

		if join.Image ~= "rbxassetid://95154281025813" then
			join.Image = "rbxassetid://95154281025813"
		end

		gagaEvent.Visible = true
		gagaEvent.Button.Timer.Text = "JOIN NOW"
	elseif tick() - now > 0.2 then
		gagaEvent.Visible = true
		gagaEvent.Button.Timer.Text = NumberController.ToHMS(v)
		now = tick()
	end
end)
gagaEvent:WaitForChild("Button").Activated:Connect(function()
	gagaEvent.Banner.Visible = gagaEvent.Banner.Visible == false
end)
join.Activated:Connect(function()
	gagaEvent.Banner.Visible = false
	serverHolder:SetAttribute("Active", true)
	WidgetHandler.openUI(serverHolder)
end)