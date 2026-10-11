local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Player = require(ReplicatedStorage.Utilities.Player)
local Spring = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Legacy = ReplicatedStorage.Assets.UI.Legacy
local transition = Player.GetPlayerGui():WaitForChild("Transition")
local background = transition:WaitForChild("Background")
local fadeIn = background:WaitForChild("FadeIn")
local fadeOut = background:WaitForChild("FadeOut")
local logo = transition:WaitForChild("Logo")
local shine = logo:WaitForChild("Shine")
local RegTransitionSparkle = Legacy:WaitForChild("RegTransitionSparkle")
local sparkle = transition:WaitForChild("Sparkle")
local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
local tweenInfo2 = TweenInfo.new(1.25, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
local tweenInfo3 = TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
local tweenInfo4 = TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false)
local tweenInfo5 = TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false)
local tween = TweenService:Create(background, tweenInfo5, { ImageRectOffset = Vector2.new(215, 0) })
GetRemoteEvent("TransitionScreen")
local fade = ReplicatedStorage:WaitForChild("InterfaceEvents"):WaitForChild("Fade")
local lastTime = nil
transition.Enabled = true
local showdown = transition:WaitForChild("Showdown")
local background2 = showdown:WaitForChild("Background")
local logo2 = showdown:WaitForChild("Logo")
local corals = logo2:WaitForChild("Corals")
local leaves = logo2:WaitForChild("Leaves")
local fadeIn2 = background2:WaitForChild("FadeIn")
local fadeOut2 = background2:WaitForChild("FadeOut")
local tween2 = TweenService:Create(background2, tweenInfo5, {
	ImageRectOffset = Vector2.new(215, 0)
})
local remoteEvent = GetRemoteEvent("TransitionScreen")
local flag = false

local function sparkleEffect(logo3, p, duration, p2)
	if p2 > 0 then
		for _ = 1, p2 do
			local clone = RegTransitionSparkle:Clone()
			clone.Position = UDim2.fromScale(math.random(5, 1000) / 1000, math.random(5, 1000) / 1000)
			clone.Rotation = math.random(-180, 180)
			clone.Size = UDim2.fromScale(0, 0)
			clone.Parent = logo3
			task.defer(function()
				Spring.target(clone, 0.4, 3, { Size = UDim2.fromScale(p, p) })
				task.wait(1)
				Spring.target(clone, 0.4, 3, { Size = UDim2.fromScale(0, 0) })
				task.wait(0.15)
				clone:Destroy()
			end)
			task.wait(duration)
		end
	elseif flag then
		while flag do
			local clone = RegTransitionSparkle:Clone()
			clone.Position = UDim2.fromScale(math.random(5, 1000) / 1000, math.random(5, 1000) / 1000)
			clone.Rotation = math.random(-180, 180)
			clone.Size = UDim2.fromScale(0, 0)
			clone.Parent = logo3
			task.defer(function()
				Spring.target(clone, 0.4, 3, { Size = UDim2.fromScale(p, p) })
				task.wait(1)
				Spring.target(clone, 0.4, 3, { Size = UDim2.fromScale(0, 0) })
				task.wait(0.15)
				clone:Destroy()
			end)
			task.wait(duration)
		end
	end
end

local function fadeOut3(flag2: boolean?)
	flag = false

	if not flag2 then
		fadeIn.Enabled = false
		fadeOut.Enabled = true
		fadeOut.Offset = Vector2.new(-2, 0)
	end

	logo:SetAttribute("Closing", true)
	task.delay(3.75, function()
		logo:SetAttribute("Closing", nil)
	end)
	Spring.target(logo, 1, 1, { Size = UDim2.fromScale(0, 0), ImageTransparency = 1 })
	task.delay(0.25, function()
		local clone = sparkle:Clone()
		clone.Parent = transition
		local tween3 = TweenService:Create(clone, tweenInfo2, { Size = UDim2.fromScale(0.4, 0.4) })
		local tween4 = TweenService:Create(clone, tweenInfo3, { ImageTransparency = 1 })
		local tween5 = TweenService:Create(clone, tweenInfo4, { Rotation = 180 })
		tween3.Completed:Connect(function()
			tween3:Destroy()
			tween3 = nil
		end)
		tween4.Completed:Connect(function()
			tween5:Cancel()
			tween5:Destroy()
			tween5 = nil
			tween4:Destroy()
			tween4 = nil
			tween:Cancel()
			clone:Destroy()
		end)
		tween5:Play()
		tween3:Play()
		tween4:Play()
	end)

	if not flag2 then
		task.wait(0.125)
		local tween3 = TweenService:Create(fadeOut, tweenInfo, { Offset = Vector2.new(2, 0) })
		tween3.Completed:Connect(function()
			tween3:Destroy()
			tween3 = nil
		end)
		tween3:Play()
	end
end

local function fadeIn3(p)
	fadeOut.Enabled = false
	fadeIn.Enabled = true
	fadeIn.Offset = Vector2.new(-2, 0)
	shine.UIGradient.Offset = Vector2.new(-1, 0)
	logo.Size = UDim2.fromScale(0, 0)
	background.ImageRectOffset = Vector2.new(0, 0)
	task.wait(0.01)
	tween:Play()
	local tween3 = TweenService:Create(fadeIn, tweenInfo, { Offset = Vector2.new(2, 0) })
	tween3.Completed:Connect(function()
		tween3:Destroy()
		tween3 = nil
		Spring.target(logo, 0.4, 1.5, { Size = UDim2.fromScale(0.7, 0.7), ImageTransparency = 0 })
		task.wait(0.5)
		Spring.target(shine.UIGradient, 0.5, 0.35, { Offset = Vector2.new(1, 0) })
		sparkleEffect(logo, 0.15, 0.0625, 40)

		if p then
			flag = true
			sparkleEffect(logo, 0.15, 0.0625, 0)
		else
			task.wait(1)
			fadeOut3()
		end
	end)
	tween3:Play()
end

local function transitionLogo(flag2: boolean)
	task.delay(flag2 and 0 or 0.125, function()
		if not flag2 then
			Spring.target(logo2.UIScale, 0.4, 2, { Scale = 1.25 })
			task.wait(0.125)
		end

		Spring.target(logo2.UIScale, flag2 and 0.4 or 0.85, 1.5, {
			Scale = flag2 and 1 or 0
		})
		task.wait(0.15)
		task.spawn(function()
			for _, child in leaves:GetChildren() do
				if flag2 then
					Spring.target(child, 0.55, 1, { Rotation = 0 })
					Spring.target(child, 0.75, 1.25, { Position = UDim2.fromScale(0.5, 0.5) })
					task.wait(0.075)
				else
					child.Rotation = child:GetAttribute("OriginalRot")
					child.Position = child:GetAttribute("OriginalPos")
				end
			end
		end)
		task.spawn(function()
			for _, child in corals:GetChildren() do
				if flag2 then
					Spring.target(child, 0.55, 1, { Rotation = 0 })
					Spring.target(child, 0.75, 1.25, { Position = UDim2.fromScale(0.5, 0.5) })
					task.wait(0.075)
				else
					child.Rotation = child:GetAttribute("OriginalRot")
					child.Position = child:GetAttribute("OriginalPos")
				end
			end
		end)
	end)
end

local function showdownFadeOut(flag2: boolean?)
	if not flag2 then
		fadeIn2.Enabled = false
		fadeOut2.Enabled = true
		fadeOut2.Offset = Vector2.new(-2, 0)
	end

	local flag3
	flag3 = false
	task.delay(0.125, function()
		if not flag3 then
			Spring.target(logo2.UIScale, 0.4, 2, { Scale = 1.25 })
			task.wait(0.125)
		end

		Spring.target(logo2.UIScale, flag3 and 0.4 or 0.85, 1.5, {
			Scale = flag3 and 1 or 0
		})
		task.wait(0.15)
		task.spawn(function()
			for _, child in leaves:GetChildren() do
				if flag3 then
					Spring.target(child, 0.55, 1, { Rotation = 0 })
					Spring.target(child, 0.75, 1.25, { Position = UDim2.fromScale(0.5, 0.5) })
					task.wait(0.075)
				else
					child.Rotation = child:GetAttribute("OriginalRot")
					child.Position = child:GetAttribute("OriginalPos")
				end
			end
		end)
		task.spawn(function()
			for _, child in corals:GetChildren() do
				if flag3 then
					Spring.target(child, 0.55, 1, { Rotation = 0 })
					Spring.target(child, 0.75, 1.25, { Position = UDim2.fromScale(0.5, 0.5) })
					task.wait(0.075)
				else
					child.Rotation = child:GetAttribute("OriginalRot")
					child.Position = child:GetAttribute("OriginalPos")
				end
			end
		end)
	end)

	if not flag2 then
		task.wait(0.125)
		local tween3 = TweenService:Create(fadeOut2, tweenInfo, { Offset = Vector2.new(2, 0) })
		tween3.Completed:Connect(function()
			tween3:Destroy()
			tween3 = nil
			tween2:Cancel()
		end)
		tween3:Play()
	end
end

local function showdownFadeIn(p)
	fadeOut2.Enabled = false
	fadeIn2.Enabled = true
	fadeIn2.Offset = Vector2.new(-2, 0)
	background.ImageRectOffset = Vector2.new(0, 0)
	task.wait(0.01)
	tween2:Play()
	local tween3 = TweenService:Create(fadeIn2, tweenInfo, { Offset = Vector2.new(2, 0) })
	tween3.Completed:Connect(function()
		tween3:Destroy()
		tween3 = nil
		local flag2
		flag2 = true
		task.delay(0, function()
			if not flag2 then
				Spring.target(logo2.UIScale, 0.4, 2, { Scale = 1.25 })
				task.wait(0.125)
			end

			Spring.target(logo2.UIScale, flag2 and 0.4 or 0.85, 1.5, {
				Scale = flag2 and 1 or 0
			})
			task.wait(0.15)
			task.spawn(function()
				for _, child in leaves:GetChildren() do
					if flag2 then
						Spring.target(child, 0.55, 1, { Rotation = 0 })
						Spring.target(child, 0.75, 1.25, { Position = UDim2.fromScale(0.5, 0.5) })
						task.wait(0.075)
					else
						child.Rotation = child:GetAttribute("OriginalRot")
						child.Position = child:GetAttribute("OriginalPos")
					end
				end
			end)
			task.spawn(function()
				for _, child in corals:GetChildren() do
					if flag2 then
						Spring.target(child, 0.55, 1, { Rotation = 0 })
						Spring.target(child, 0.75, 1.25, { Position = UDim2.fromScale(0.5, 0.5) })
						task.wait(0.075)
					else
						child.Rotation = child:GetAttribute("OriginalRot")
						child.Position = child:GetAttribute("OriginalPos")
					end
				end
			end)
		end)
		task.wait(0.5)

		if not p then
			task.wait(3)
			showdownFadeOut()
		end
	end)
	tween3:Play()
end

fade.Event:Connect(function(p, p2)
	if workspace:GetAttribute("ServerType") == "Showdown" then
		if p then
			showdownFadeIn(p2 or false)
		else
			showdownFadeOut()
		end
	elseif p then
		fadeIn3(p2 or false)
	else
		fadeOut3()
	end
end)
remoteEvent.OnClientEvent:Connect(function(value)
	if workspace:GetAttribute("ServerType") == "Showdown" then
		showdownFadeIn(true)
		task.wait(value or 2.5)
		showdownFadeOut()
	else
		fadeIn3(true)
		task.wait(value or 2.5)
		fadeOut3()
	end
end)
task.defer(function()
	while true do
		if lastTime == nil then
			if logo.Size ~= UDim2.fromScale(0, 0) and not logo:GetAttribute("Closing") then
				lastTime = os.clock()
			end
		elseif os.clock() - lastTime > 4 then
			if not logo:GetAttribute("Closing") then
				fadeOut3(true)
			end

			lastTime = nil
		end

		task.wait(1)
	end
end)