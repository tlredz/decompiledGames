local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local shovelScrollDiagnostics = ReplicatedStorage.Shared.ShovelScrollDiagnostics
local Config = require(shovelScrollDiagnostics.Config)
local Recorder = require(script.Recorder)
local TestReport = require(shovelScrollDiagnostics.TestReport)
local v = nil
local v2 = false
local ShovelScrollDiagnostics = {}

function ShovelScrollDiagnostics:mark()
	if v then
		v:mark(self)
	end
end

function ShovelScrollDiagnostics.start()
	if v2 or not Config.Enabled then
		return
	end

	v2 = true
	local child = ReplicatedStorage:WaitForChild(Config.RemoteName, 30)

	if not child then
		warn("TEMP_SHOVEL_SCROLL_DIAGNOSTICS receiver unavailable")
		return
	end

	local function submit(p, testToken) -- 1 equivalent call inferred from this helper
		local touchEnabled = UserInputService.TouchEnabled
		local gamepadEnabled = UserInputService.GamepadEnabled
		local keyboardEnabled = UserInputService.KeyboardEnabled
		p.Touch = touchEnabled
		p.Gamepad = gamepadEnabled
		p.Keyboard = keyboardEnabled
		p.TestToken = testToken
		child:FireServer(p)
	end

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local function watch(screenGui)
		if screenGui.Name ~= "MarketMenu" or not screenGui:IsA("ScreenGui") then
			return
		end

		if v then
			v:Stop()
		end

		v = Recorder.new(screenGui, submit)
	end

	playerGui.ChildAdded:Connect(watch)

	for _, screenGui in playerGui:GetChildren() do
		if not (screenGui.Name == "MarketMenu" and screenGui:IsA("ScreenGui")) then
			continue
		end

		if v then
			v:Stop()
		end

		v = Recorder.new(screenGui, submit)
	end

	child.OnClientEvent:Connect(function(p, testToken)
		if p == "Test" then
			submit(TestReport(), testToken) -- inferred equivalent call
		elseif p == "TestSaved" then
			print(`TEMP_SHOVEL_SCROLL_DIAGNOSTICS test saved: {testToken}`)
		elseif p == "TestFailed" then
			warn(`TEMP_SHOVEL_SCROLL_DIAGNOSTICS test failed: {testToken}`)
		end
	end)
end

return ShovelScrollDiagnostics