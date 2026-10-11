game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
game:GetService("TweenService")
local Spring = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("GetRemoteEvent"))
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local CurrentCamera = workspace.CurrentCamera
local loadingScreen = script:WaitForChild("LoadingScreen")
local background = loadingScreen:WaitForChild("Background")
local tip = loadingScreen:WaitForChild("Tip")
local loading = loadingScreen:WaitForChild("Loading")
local logo = loadingScreen:WaitForChild("Logo")
local dataLoaded = false
TweenInfo.new(30, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
local flag = false
loadingScreen.Parent = PlayerGui
ReplicatedFirst:RemoveDefaultLoadingScreen()

local function beginLogo()
	task.wait(0.3)
	Spring.target(logo, 0.75, 1, { Position = UDim2.fromScale(0.5, 0.49) })
	task.wait(0.125)
	Spring.target(logo, 0.4, 0.8, { Rotation = 0 })
	task.wait(1)
	flag = true
end

local function waitForData() -- 1 equivalent call inferred from this helper
	coroutine.wrap(function()
		while not dataLoaded do
			for i = 1, 5 do
				local child = loading:FindFirstChild((tostring(i)))
				local v = child:GetAttribute("originalSize").X.Scale * 1.2
				Spring.target(child, 0.6, 3, { Size = UDim2.fromScale(v, v) })
				task.wait(0.3)
				Spring.target(child, 0.6, 3, {
					Size = child:GetAttribute("originalSize")
				})
				task.wait(0.3)
			end
		end

		repeat
			task.wait()
		until flag

		Spring.target(tip, 1, 1.25, { TextTransparency = 1 })
		Spring.target(tip.UIStroke, 1, 1.25, { Transparency = 1 })

		for i = 1, 5 do
			local child = loading:FindFirstChild((tostring(i)))
			Spring.target(child, 0.75, 3, { Size = UDim2.fromScale(0, 0) })
			task.wait(0.075)
		end

		Spring.target(background, 1, 1, { ImageTransparency = 1 })
		task.wait(0.25)
		Spring.target(logo, 0.7, 1, { Position = UDim2.fromScale(0.5, 0.4) })
		task.wait(0.175)
		Spring.target(logo, 0.7, 0.5, { Position = UDim2.fromScale(0.5, 5) })
		task.wait(2)
		loadingScreen:Destroy()
	end)()
end

LocalPlayer:GetAttributeChangedSignal("DataLoaded"):Connect(function()
	repeat
		task.wait()
	until game:IsLoaded()

	dataLoaded = true
end)

local function reflectScreenSize() end

CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(reflectScreenSize)
waitForData() -- inferred equivalent call
task.wait(3)
beginLogo()
dataLoaded = LocalPlayer:GetAttribute("DataLoaded")