local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Spring = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
local Sound = require(ReplicatedStorage.Utilities.Sound)
local tweenInfo = TweenInfo.new(0.4)
return function(instance, callback, flag: boolean?, flag2: boolean?)
	local v = flag2 == nil or flag2
	local parentHover = instance:GetAttribute("parentHover")
	local v2

	if instance:FindFirstChild("UIScale") then
		v2 = parentHover and instance.Parent:FindFirstChild("UIScale") or instance:FindFirstChild("UIScale")
	else
		v2 = Instance.new("UIScale")
		local parent

		if parentHover then
			parent = instance.Parent or instance
		else
			parent = instance
		end

		v2.Parent = parent
	end

	local flag3 = false
	local tween = TweenService:Create(v2, tweenInfo, { Scale = 1.1 })
	local tween2 = TweenService:Create(v2, tweenInfo, { Scale = 1 })
	local tween3 = TweenService:Create(v2, tweenInfo, { Scale = 0.95 })

	local function buttonEnter(_)
		if flag then
			Spring.target(v2, 0.4, 3.5, { Scale = 1.1 })
			return
		end

		tween3:Pause()
		tween2:Pause()
		tween:Play()
	end

	local function buttonLeave(_)
		if flag then
			Spring.target(v2, 0.4, 3.5, { Scale = 1 })
			return
		end

		tween3:Pause()
		tween:Pause()
		tween2:Play()
	end

	instance.MouseEnter:Connect(function()
		flag3 = true
		buttonEnter(instance)

		if instance:FindFirstChild("InteractiveIcon") then
			Spring.target(instance.InteractiveIcon, 0.5, 3, {
				Rotation = instance.Parent.Parent.Name == "Right" and 15 or -15
			})
		end

		local notice = instance:FindFirstChild("Notice")

		if notice and notice.Visible == true then
			TweenService:Create(notice, TweenInfo.new(0.2), {
				TextTransparency = 1,
				TextStrokeTransparency = 1
			}):Play()
		end

		local describe = instance:FindFirstChild("Describe")

		if describe then
			describe.Visible = true
			describe.TextTransparency = 1
			describe.TextStrokeTransparency = 1
			describe.Position = UDim2.new(0.5, 0, 0.5, 0)
			TweenService:Create(describe, TweenInfo.new(0.2), {
				Position = UDim2.new(1.1, 0, 0.5, 0),
				TextTransparency = 0,
				TextStrokeTransparency = 0
			}):Play()
		end
	end)
	instance.MouseLeave:Connect(function()
		flag3 = false
		buttonLeave(instance)

		if instance:FindFirstChild("InteractiveIcon") then
			Spring.target(instance.InteractiveIcon, 0.5, 3, { Rotation = 0 })
		end

		local describe = instance:FindFirstChild("Describe")

		if describe then
			TweenService:Create(describe, TweenInfo.new(0.2), {
				TextTransparency = 1,
				TextStrokeTransparency = 1
			}):Play()
		end
	end)
	instance.MouseButton1Down:Connect(function()
		Sound.byName("Click")({ Parent = workspace })

		if flag then
			Spring.target(v2, 0.4, 3.5, { Scale = 0.9 })
		else
			tween:Pause()
			tween2:Pause()
			tween3:Play()
		end

		local notice = instance:FindFirstChild("Notice")

		if notice and notice.Visible == true then
			TweenService:Create(notice, TweenInfo.new(0.2), {
				TextTransparency = 1,
				TextStrokeTransparency = 1
			}):Play()
		end

		if v and callback ~= nil then
			callback()
		end
	end)
	instance.MouseButton1Up:Connect(function()
		if flag3 then
			buttonEnter(instance)
		end

		if not v and callback ~= nil then
			callback()
		end
	end)
end