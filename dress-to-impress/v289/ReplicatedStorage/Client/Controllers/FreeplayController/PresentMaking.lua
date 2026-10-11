local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
local Utilities = ReplicatedStorage.Utilities
local Controllers = ReplicatedStorage.Client.Controllers
require(ReplicatedStorage.Packages.Janitor)
local QuickAnimator = require(ReplicatedStorage.Utilities.QuickAnimator)
require(ReplicatedStorage.LocalModules.ConfettiEffect)
local NotificationController = require(Controllers.NotificationController)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local GetRemoteFunction = require(Utilities.GetRemoteFunction)
local Assets = ReplicatedStorage:WaitForChild("Assets")
local presentMaking = Assets:WaitForChild("SFX"):WaitForChild("PresentMaking")
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local CurrentCamera = workspace.CurrentCamera
local PresentTextures = require(Content.PresentTextures)
local remoteEvent = GetRemoteEvent("MakePresent")
local remoteFunction = GetRemoteFunction("CanMakePresent")
local TextChatService = game:GetService("TextChatService")
local v = { Woman = 96651808899731, Man = 80046900679992 }
local v2 = nil
local PresentMaking = {
	Name = "PresentEventController",
	_togglePrompts = nil,
	_inCustomise = false,
	_isChoosingItem = false,
	_isDelivering = false,
	_didPrep = false,
	itemSize = UDim2.new(0.35, 0, 0.35, 0),
	dragSize = UDim2.new(0.429, 0, 0.248, 0)
}

local function typeWrite(p, value)
	for i = 1, #value do
		p.Text = string.sub(value, 1, i)
		task.wait(0.01)
	end
end

local function bounceUI(instance, size, p)
	if instance:GetAttribute("Animating") then
		return
	end

	instance:SetAttribute("Animating", true)
	local udim = UDim2.new(size.X.Scale * p, size.X.Offset * p, size.Y.Scale * p, size.Y.Offset * p)
	instance.Size = size
	local tween = TweenService:Create(instance, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = udim
	})
	local tween2 = TweenService:Create(instance, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Size = size
	})
	tween.Completed:Once(function()
		tween2:Play()
	end)
	tween2.Completed:Once(function()
		instance:SetAttribute("Animating", false)
	end)
	tween:Play()
end

local function emit(folder)
	for _, emitter in pairs(folder:GetDescendants()) do
		if emitter:IsA("ParticleEmitter") then
			emitter:Emit(emitter:GetAttribute("EmitCount"))
		end
	end
end

local function toggleNPC(instance, isHidden)
	if not instance then
		return
	end

	instance:SetAttribute("isHidden", isHidden)

	if not instance:GetAttribute("hiddenCF") then
		instance:SetAttribute("hiddenCF", instance:GetPivot())
	end

	if isHidden then
		instance:PivotTo(instance:GetAttribute("hiddenCF") * CFrame.new(0, 10, 0))
	else
		instance:PivotTo(instance:GetAttribute("hiddenCF"))
	end
end

function PresentMaking:ListenForRange(p, p2, p3, callback)
	local renderSteppedConnection = nil
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local magnitude = (p.AbsolutePosition - p2.AbsolutePosition).Magnitude

		if magnitude <= p3 then
			renderSteppedConnection:Disconnect()
			callback(true)
		else
			callback(false, magnitude)
		end
	end)
end

function PresentMaking:slider(p, position, callback, callback2)
	local christmasEvent = PlayerGui:WaitForChild("ChristmasEvent")
	christmasEvent[p].Drag.Position = position
	local magnitude = (christmasEvent[p].DragGoal.AbsolutePosition - christmasEvent[p].Drag.AbsolutePosition).Magnitude
	christmasEvent[p].Visible = true
	local clone = christmasEvent[p].Drag.UIDragDetector:Clone()
	clone.Parent = christmasEvent[p].Drag
	clone.Enabled = true
	local dragStartConnection = clone.DragStart:Connect(function()
		presentMaking.SelectSlider:Play()
		bounceUI(christmasEvent[p].Drag, PresentMaking.dragSize, 1.3)
	end)
	PresentMaking:ListenForRange(christmasEvent[p].DragGoal, christmasEvent[p].Drag, magnitude / 30, function(p2, p3)
		if p2 then
			callback2()
			clone:Destroy()
			dragStartConnection:Disconnect()
			christmasEvent[p].Visible = false
		else
			callback(100 / magnitude * p3)
		end
	end)
end

function PresentMaking:AssignHeader(p, p2, p3)
	local christmasEvent = PlayerGui:WaitForChild("ChristmasEvent")

	if p3 then
		christmasEvent.Header.Visible = false
		return
	end

	task.spawn(typeWrite, christmasEvent.Header.Header.Title, p)

	if not christmasEvent.Header:GetAttribute("Animating") then
		christmasEvent.Header:SetAttribute("Animating", true)
		christmasEvent.Header.Header.Highlight.UIGradient.Offset = Vector2.new(-0.25, 0)
		TweenService:Create(
			christmasEvent.Header.Header.Highlight.UIGradient,
			TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ Offset = Vector2.new(0.65, 0) }
		):Play()

		if christmasEvent.Header.Visible then
			bounceUI(christmasEvent.Header.Header, UDim2.new(0.5, 0, 0.208, 0), 1.3)
		else
			christmasEvent.Header.Visible = true
			christmasEvent.Header.Header.Size = UDim2.new(0, 0, 0, 0)
			TweenService:Create(
				christmasEvent.Header.Header,
				TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ Size = UDim2.new(0.5, 0, 0.208, 0) }
			):Play()
		end

		if p2 then
			TweenService:Create(
				christmasEvent.Header.Header,
				TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Position = UDim2.new(0.5, 0, 0.16, 0) }
			):Play()
		else
			TweenService:Create(
				christmasEvent.Header.Header,
				TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Position = UDim2.new(0.5, 0, 0.127, 0) }
			):Play()
		end

		christmasEvent.Header.Glow.ImageTransparency = 1
		TweenService:Create(
			christmasEvent.Header.Glow,
			TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true),
			{ ImageTransparency = 0.5 }
		):Play()
		task.delay(0.75, function()
			christmasEvent.Header:SetAttribute("Animating", false)
		end)
	end
end

function PresentMaking:CreatePresent(p)
	local clone = Assets.PresentsEvent.PresentBox:Clone()
	clone.Parent = workspace
	clone:PivotTo(p.CFrame)
	clone.Box:ScaleTo(0.001)
	local tracksByName = {}
	task.spawn(function()
		PresentMaking:TweenModelScale(
			clone.Box,
			TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			1,
			function(p2)
				clone.Box:ScaleTo(p2)
			end
		)
	end)

	function tracksByName:Wait()
		for _, animation in pairs(ReplicatedStorage.Assets.PresentsEvent.BoxAnimations:GetChildren()) do
			tracksByName[animation.Name] = clone.Box.AnimationController.Animator:LoadAnimation(animation)

			repeat
				RunService.RenderStepped:Wait()
			until tracksByName[animation.Name].Looped or tracksByName[animation.Name].Length > 0
		end
	end

	function tracksByName:Transparency(transparency)
		for _, part in pairs(clone:GetDescendants()) do
			if part:IsA("BasePart") and part:GetAttribute("RealPart") then
				part.Transparency = transparency
			end
		end
	end

	return clone, tracksByName
end

function PresentMaking:TweenCamera(p, cframe)
	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	local tween = TweenService:Create(CurrentCamera, p, { CFrame = cframe })
	tween:Play()
	return tween
end

function PresentMaking:TweenModelCF(instance, p, p2)
	local cframeValue = Instance.new("CFrameValue")
	cframeValue.Value = instance:GetPivot()
	local tween = TweenService:Create(cframeValue, p, { Value = p2 })
	local valueChangedConnection = cframeValue:GetPropertyChangedSignal("Value"):Connect(function()
		instance:PivotTo(cframeValue.Value)
	end)
	tween:Play()
	tween.Completed:Once(function()
		valueChangedConnection:Disconnect()
		cframeValue:Destroy()
		tween:Destroy()
	end)
	task.wait(p.Time)
end

function PresentMaking:PingItem(parent, p, value)
	local highlight = Instance.new("Highlight")
	highlight.FillColor = Color3.fromRGB(255, 255, 255)
	highlight.FillTransparency = 1
	highlight.OutlineTransparency = 1
	highlight.Parent = parent
	local tween = TweenService:Create(
		highlight,
		TweenInfo.new(0.5 * p, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true),
		{
			FillTransparency = value or 0.5
		}
	)
	tween:Play()
	local completedConnection = tween.Completed:Once(function()
		highlight:Destroy()
		tween:Destroy()
	end)
	return function()
		if tween.PlaybackState == Enum.PlaybackState.Playing then
			tween:Pause()

			if completedConnection.Connected then
				completedConnection:Disconnect()
			end

			local tween2 = TweenService:Create(
				highlight,
				TweenInfo.new(0.2 * p, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ FillTransparency = 1 }
			)
			tween2:Play()
			tween2.Completed:Once(function()
				highlight:Destroy()
				tween2:Destroy()
				tween:Destroy()
			end)
		end
	end
end

function PresentMaking:TweenModelScale(object, p, p2, callback)
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = object:GetScale()
	local tween = TweenService:Create(numberValue, p, { Value = p2 })
	local valueChangedConnection = numberValue:GetPropertyChangedSignal("Value"):Connect(function()
		callback(numberValue.Value)
	end)
	tween:Play()
	tween.Completed:Once(function()
		valueChangedConnection:Disconnect()
		numberValue:Destroy()
		tween:Destroy()
	end)
	task.wait(p.Time)
end

function PresentMaking:SelectItem(items, p)
	if PresentMaking._isChoosingItem then
		return
	end

	local christmasEvent = PlayerGui:WaitForChild("ChristmasEvent")
	christmasEvent.PaperSelect.Visible = true
	christmasEvent.PaperSelect.BackgroundTransparency = 1
	christmasEvent.PaperSelect.Bar.GroupTransparency = 1
	TweenService:Create(
		christmasEvent.PaperSelect,
		TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ BackgroundTransparency = 0 }
	):Play()
	TweenService:Create(
		christmasEvent.PaperSelect.Bar,
		TweenInfo.new(1.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ GroupTransparency = 0 }
	):Play()
	local clones = {}
	local connections = {}

	for k, item in pairs(items) do
		local clone = nil

		if p == "wrapping" then
			clone = Assets.UI.Templates.PresentEvent.SelectWrap:Clone()
		elseif p == "bow" then
			clone = Assets.UI.Templates.PresentEvent.SelectBow:Clone()
		end

		clone.Size = UDim2.new(0, 0, 0, 0)
		clone.Parent = christmasEvent.PaperSelect.Bar.Bar
		clone.View.ImageColor3 = Color3.fromRGB(203, 203, 203)
		local camera = Instance.new("Camera")
		camera.Parent = clone.View
		camera.CFrame = CFrame.new(1.8, 0, 0) * CFrame.Angles(0, 1.5707963267948966, -0.6108652381980153)
		clone.View.CurrentCamera = camera
		clone.LayoutOrder = k

		if p == "wrapping" then
			for _, child in pairs(clone.View.Wrap.Wrap1:GetChildren()) do
				child.Texture = item
			end

			clone:SetAttribute("Wrap", item)
		elseif p == "bow" then
			for _, texture in pairs(clone.View.Ribbon.Ribbon1:GetChildren()) do
				if texture:IsA("Texture") then
					texture.Texture = item[1]
				end
			end

			for _, texture in pairs(clone.View.Ribbon.Ribbon2:GetChildren()) do
				if texture:IsA("Texture") then
					texture.Texture = item[2]
				end
			end

			clone:SetAttribute("Bow", k)
		end

		clone:TweenSize(PresentMaking.itemSize, Enum.EasingDirection.Out, Enum.EasingStyle.Back, 0.7)
		table.insert(clones, clone)
		task.wait(0.125)
	end

	local wrap = false

	for _, v3 in pairs(clones) do
		local v4 = v3
		table.insert(connections, v3.MouseButton1Click:Connect(function()
			if wrap then
				return
			end

			wrap = v4:GetAttribute("Wrap") or v4:GetAttribute("Bow")
			TweenService:Create(
				christmasEvent.PaperSelect,
				TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ BackgroundTransparency = 1 }
			):Play()
			TweenService:Create(
				christmasEvent.PaperSelect.Bar,
				TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ GroupTransparency = 1 }
			):Play()
			task.wait(0.5)
			christmasEvent.PaperSelect.Visible = false

			for _, v5 in pairs(clones) do
				v5:Destroy()
			end

			for _, connection in pairs(connections) do
				connection:Disconnect()
			end

			PresentMaking._isChoosingItem = false
		end))
		local v5 = v3
		table.insert(connections, v3.MouseEnter:Connect(function()
			if wrap then
				return
			end

			v5:SetAttribute("Hovering", true)
			presentMaking.Hover:Play()
		end))
		local v6 = v3
		table.insert(connections, v3.MouseLeave:Connect(function()
			if wrap then
				return
			end

			v6:SetAttribute("Hovering", false)
		end))
		local v7 = v3
		table.insert(connections, v3:GetAttributeChangedSignal("Hovering"):Connect(function()
			if v7:GetAttribute("Hovering") then
				for _, child in pairs(v7.Select:GetChildren()) do
					local isGlow = child:GetAttribute("isGlow")

					if isGlow then
						TweenService:Create(
							child,
							TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
							{ ImageTransparency = isGlow }
						):Play()
					end
				end

				if not v7.Select.Star1:GetAttribute("isAnimating") then
					v7.Select.Star1:SetAttribute("isAnimating", true)
					v7.Select.Star1.Size = UDim2.new(0, 0, 0, 0)
					v7.Select.Star1.Rotation = 0
					local tween = TweenService:Create(
						v7.Select.Star1,
						TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true),
						{ Size = UDim2.new(1.9, 0, 1.9, 0) }
					)
					local renderSteppedConnection = RunService.RenderStepped:Connect(function()
						v7.Select.Star1.Rotation += 2
					end)
					tween:Play()
					tween.Completed:Once(function()
						renderSteppedConnection:Disconnect()
						v7.Select.Star1:SetAttribute("isAnimating", false)
					end)
				end

				TweenService:Create(v7, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Size = UDim2.new(PresentMaking.itemSize.X.Scale * 1.25, 0, PresentMaking.itemSize.Y.Scale * 1.25, 0)
				}):Play()

				if p == "wrapping" then
					TweenService:Create(
						v7.View.Camera,
						TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{
							CFrame = CFrame.new(2, 0, 0.5) * CFrame.Angles(0, 1.4835298641951802, -0.3490658503988659)
						}
					):Play()
				elseif p == "bow" then
					TweenService:Create(
						v7.View.Camera,
						TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{
							CFrame = CFrame.new(1.6, -0.3, 0.3) * CFrame.Angles(0, 1.3962634015954636, -0.3490658503988659)
						}
					):Play()
				end

				TweenService:Create(
					v7.View,
					TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ ImageColor3 = Color3.fromRGB(255, 255, 255) }
				):Play()
			else
				for _, child in pairs(v7.Select:GetChildren()) do
					if child:GetAttribute("isGlow") then
						TweenService:Create(
							child,
							TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
							{ ImageTransparency = 1 }
						):Play()
					end
				end

				TweenService:Create(v7, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Size = PresentMaking.itemSize
				}):Play()
				TweenService:Create(
					v7.View.Camera,
					TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{
						CFrame = CFrame.new(1.8, 0, 0) * CFrame.Angles(0, 1.5707963267948966, -0.6108652381980153)
					}
				):Play()
				TweenService:Create(
					v7.View,
					TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ ImageColor3 = Color3.fromRGB(203, 203, 203) }
				):Play()
			end
		end))
	end

	PresentMaking._isChoosingItem = true

	repeat
		task.wait(0.1)
	until wrap

	presentMaking.SelectedPaper:Play()
	return wrap
end

local function PlayMessage() end

function PresentMaking:Deliver()
	PresentMaking._isDelivering = true
	local character = LocalPlayer.Character
	local children = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("PresentRigs"):GetChildren()
	local clone = children[math.random(1, #children)]:Clone()
	local clone2 = Assets.VFX.PresentArrow:Clone()
	clone2.Parent = workspace
	clone2.Attachment1 = character:WaitForChild("HumanoidRootPart").RootRigAttachment
	clone2.Attachment0 = clone:WaitForChild("HumanoidRootPart").RootRigAttachment
	clone2.Enabled = true
	local clone3 = Assets.PresentsEvent.Deliver:Clone()
	clone3.Parent = clone:WaitForChild("HumanoidRootPart")
	clone.Parent = workspace
	local v3 = { 78610587759609, 92715061600274, 86325198711977 }
	local v4 = QuickAnimator.new(clone, {
		Idle = v3[math.random(1, #v3)],
		Happy = 119749421552171
	})
	v4:Play("Idle")
	local highlight = Instance.new("Highlight", clone)
	highlight.FillTransparency = 1
	highlight.OutlineColor = Color3.new(1, 1, 1)
	highlight.OutlineTransparency = 0.2
	highlight.Enabled = true
	local flag = false
	clone3.Triggered:Once(function()
		flag = true
		clone3:Destroy()
		highlight:Destroy()
		remoteEvent:FireServer("deliveredPresent")
		clone2:Destroy()
		PresentMaking:PingItem(clone, 1, 0.3)
		presentMaking.Delivered:Play()

		if v2 then
			v2:StopAll()
			v2:Destroy()
			v2 = nil
		end

		TextChatService:DisplayBubble(clone.Head, "Thank you!")
		v4:PlayAndHold("Happy")
		task.wait(2.55)
		clone:Destroy()
		v4:StopAll()
		v4:Destroy()
		v4 = nil
	end)

	repeat
		task.wait(1)
	until flag

	PresentMaking._isDelivering = false
end

function PresentMaking:BeginTask(p)
	PresentMaking._inCustomise = true

	if v2 then
		v2:StopAll()
		v2:Destroy()
		v2 = nil
	end

	local present, v3 = PresentMaking:CreatePresent(p)
	v3:Transparency(1)
	PresentMaking:TweenCamera(
		TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		present.Locations.Camera.FoldPaper_Camera.CFrame
	)
	v3:Wait()
	v3:Transparency(0)
	task.spawn(function()
		v3.OpenBox:Play()
		v3.OpenBox:AdjustSpeed(0.6)
		v3.OpenBox.Stopped:Wait()
		v3.OpenIdle:Play()
	end)

	local function lowerItem(fn, fn2)
		local flag = false
		PresentMaking:slider("TopToBottom", UDim2.new(0.5, 0, 0.1, 0), function(p2)
			fn(p2)
		end, function()
			flag = true
			fn2()
		end)

		repeat
			task.wait()
		until flag
	end

	local function wrapSide(_, p2, fn, instance)
		local size = instance.Size
		local cframe = instance.CFrame
		local flag = false
		PresentMaking:slider(p2, UDim2.new(0.5, 0, 0.126, 0), function(p3)
			fn(p3)
		end, function()
			flag = true
		end)

		repeat
			task.wait()
		until flag

		instance.Size = size
		instance.CFrame = cframe
		presentMaking.PaperComplete:Play()
	end

	local function lerpPart(p2, startSize, endSize, p3, cframe, value) -- 1 equivalent call inferred from this helper
		local v4 = math.clamp(value, 0, 1)
		p2.Size = startSize:Lerp(endSize, v4)
		p2.CFrame = p3:Lerp(cframe, v4)
	end

	local function completeSide(p2, p3, texture)
		local v4 = present.Box.WrappingPaper[p2]

		for _, texture2 in pairs(v4:GetChildren()) do
			if not texture2:IsA("Texture") then
				continue
			end

			texture2.Transparency = 0
			texture2.Texture = texture
		end

		local cframe = v4.CFrame
		v4.Transparency = 0
		v4:GetAttribute("RealPart", true)
		PresentMaking:PingItem(v4, 0.7, 0)
		wrapSide(p2, p3, function(p4)
			lerpPart( -- inferred equivalent call
				v4,
				v4:GetAttribute("startSize"),
				v4:GetAttribute("endSize"),
				cframe * v4:GetAttribute("startCF"),
				cframe,
				1 - p4 / 100
			)
		end, v4)
	end

	task.wait(0.3)
	local clone = Assets.PresentsEvent.Toys:GetChildren()[math.random(1, #Assets.PresentsEvent.Toys:GetChildren())]:Clone()
	clone.Parent = present
	clone:PivotTo(present.Locations.ToyCF_Start.CFrame)
	local scale = clone:GetScale()
	clone:ScaleTo(0.1)
	task.spawn(function()
		PresentMaking:TweenModelScale(
			clone,
			TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			scale,
			function(p2)
				clone:ScaleTo(p2)
			end
		)
	end)
	PresentMaking:PingItem(clone, 1)
	PresentMaking:TweenCamera(
		TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		present.Locations.Camera.LowerToy_Camera.CFrame
	)
	PresentMaking:AssignHeader("Lower the toy into the box!", false)
	task.wait(0.3)
	lowerItem(function(p2)
		clone:PivotTo((present.Locations.ToyCF.CFrame:Lerp(present.Locations.ToyCF_Start.CFrame, p2 / 100)))
		CurrentCamera.CFrame = present.Locations.Camera.FoldBox_Camera.CFrame:Lerp(
			present.Locations.Camera.LowerToy_Camera.CFrame,
			p2 / 100
		)
	end, function()
		clone:Destroy()
	end)
	presentMaking.ToyLowered:Play()
	PresentMaking:AssignHeader("Nice Job!", false)
	PresentMaking:TweenCamera(
		TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		present.Locations.Camera.FoldPaper_Camera.CFrame
	)
	task.spawn(function()
		v3.OpenIdle:Stop()
		v3.Close:Play()
		v3.Close:AdjustSpeed(0.9)
		v3.Close.Stopped:Wait()
		v3.Closed:Play()
	end)
	task.wait(1.5)
	PresentMaking:AssignHeader("Choose a wrapping paper!", true)
	local item = PresentMaking:SelectItem(PresentTextures.wraps, "wrapping")
	local pivot = present.Box:GetPivot()
	PresentMaking:AssignHeader("Wrap the box in paper!", false)
	PresentMaking:TweenModelCF(
		present.Box,
		TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		pivot * CFrame.new(0, 1, -0.9) * CFrame.Angles(1.5707963267948966, 0, 0)
	)
	completeSide("Bottom", "BottomToTop", item)
	PresentMaking:PingItem(present.Box, 0.2)
	PresentMaking:AssignHeader("Wrap the box in paper! (1/6)", false)
	PresentMaking:TweenModelCF(present.Box, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), pivot)
	completeSide("Front", "BottomToTop", item)
	PresentMaking:PingItem(present.Box, 0.2)
	PresentMaking:AssignHeader("Wrap the box in paper! (2/6)", false)
	PresentMaking:TweenModelCF(
		present.Box,
		TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		pivot * CFrame.Angles(0, -1.5707963267948966, 0)
	)
	completeSide("Left", "LeftToRight", item)
	PresentMaking:PingItem(present.Box, 0.2)
	PresentMaking:AssignHeader("Wrap the box in paper! (3/6)", false)
	PresentMaking:TweenModelCF(
		present.Box,
		TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		pivot * CFrame.Angles(0, 1.5707963267948966, 0)
	)
	completeSide("Right", "RightToLeft", item)
	PresentMaking:PingItem(present.Box, 0.2)
	PresentMaking:AssignHeader("Wrap the box in paper! (4/6)", false)
	PresentMaking:TweenModelCF(
		present.Box,
		TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		pivot * CFrame.Angles(0, 3.141592653589793, 0)
	)
	PresentMaking:TweenModelCF(
		present.Box,
		TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		pivot * CFrame.new(0, 1, 1.6) * CFrame.Angles(-1.5707963267948966, 3.141592653589793, 0)
	)
	completeSide("Top", "TopToBottom", item)
	PresentMaking:PingItem(present.Box, 0.2)
	PresentMaking:AssignHeader("Wrap the box in paper! (5/6)", false)
	PresentMaking:TweenModelCF(
		present.Box,
		TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		pivot * CFrame.Angles(0, 3.141592653589793, 0)
	)
	completeSide("Back", "TopToBottom", item)
	task.spawn(function()
		PresentMaking:TweenModelCF(
			present.Box,
			TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			pivot
		)
	end)
	task.spawn(function()
		PresentMaking:TweenModelScale(
			present.Box,
			TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true),
			0.7,
			function(p2)
				present.Box:ScaleTo(p2)
			end
		)
	end)
	PresentMaking:PingItem(present.Box, 0.5, 0.2)
	PresentMaking:TweenCamera(
		TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		present.Locations.Camera.Bow_Camera.CFrame
	)
	PresentMaking:AssignHeader("Choose a bow!", true)
	local item2 = PresentMaking:SelectItem(PresentTextures.bow, "bow")
	local clone2 = Assets.PresentsEvent.Ribbon:Clone()
	clone2.Parent = present.Box
	clone2:PivotTo(present.Locations.BowCF_Start.CFrame)

	for _, texture in pairs(clone2.Ribbon1:GetChildren()) do
		if texture:IsA("Texture") then
			texture.Texture = PresentTextures.bow[item2][1]
		end
	end

	for _, texture in pairs(clone2.Ribbon2:GetChildren()) do
		if texture:IsA("Texture") then
			texture.Texture = PresentTextures.bow[item2][2]
		end
	end

	local scale2 = clone2:GetScale()
	clone2:ScaleTo(0.1)
	task.spawn(function()
		PresentMaking:TweenModelScale(
			clone2,
			TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			scale2,
			function(p2)
				clone2:ScaleTo(p2)
			end
		)
	end)
	PresentMaking:PingItem(clone2, 1)
	PresentMaking:AssignHeader("Stick the bow to the present!", false)
	lowerItem(function(p2)
		clone2:PivotTo((present.Locations.BowCF.CFrame:Lerp(present.Locations.BowCF_Start.CFrame, p2 / 100)))
	end, function()
		emit(present.Box.RootPart.Completed)
		presentMaking.Complete:Play()
		PresentMaking:TweenCamera(
			TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			present.Locations.Camera.Final_Camera.CFrame
		)
		PresentMaking:PingItem(present.Box, 0.75)
		PresentMaking:TweenModelScale(
			present.Box,
			TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			0.8,
			function(p2)
				present.Box:ScaleTo(p2)
			end
		)
		PresentMaking:TweenModelScale(
			present.Box,
			TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			1,
			function(p2)
				present.Box:ScaleTo(p2)
			end
		)
		PresentMaking:AssignHeader("Nice Job!", false)
		task.wait(0.5)
		PresentMaking:AssignHeader(false, false, true)
		PresentMaking._inCustomise = false
		CurrentCamera.CameraType = Enum.CameraType.Custom
		remoteEvent:FireServer("madePresent", { wrap = item, bow = item2 })
		local character = LocalPlayer.Character
		local hold = v[character.Gender.Value]
		warn(hold)
		v2 = QuickAnimator.new(character, { Hold = hold })
		v2:Play("Hold")
		present:Destroy()
	end)
end

local StringFormat = require(ReplicatedStorage:WaitForChild("Utilities"):WaitForChild("StringFormat"))

function PresentMaking.Init(_)
	local function prep()
		if PresentMaking._didPrep or PresentMaking._isDelivering then
			return
		end

		PresentMaking._didPrep = true
		local workshop = workspace:WaitForChild("Freeplay"):WaitForChild("XmasMap"):WaitForChild("Workshop")
		PresentMaking._togglePrompts = {}

		repeat
			task.wait()
		until #workshop:WaitForChild("Prompts"):GetChildren() >= 6

		local flag = false

		for _, child in pairs(workshop:WaitForChild("Prompts"):GetChildren()) do
			local v3 = child
			table.insert(
				PresentMaking._togglePrompts,
				child:WaitForChild("Prompt"):WaitForChild("Trigger").Triggered:Connect(function()
					if PresentMaking._inCustomise or flag then
						return
					end

					flag = true
					task.delay(2, function()
						flag = false
					end)
					local v4, v5 = remoteFunction:InvokeServer()

					if v4 then
						local trigger = v3:WaitForChild("Prompt"):WaitForChild("Trigger")
						trigger.Enabled = false
						LocalPlayer.Character.HumanoidRootPart.CFrame = v3.CFrame * CFrame.new(0, 0, -10)
						PresentMaking:BeginTask(v3)
						PresentMaking:Deliver()
						local trigger_2 = v3:WaitForChild("Prompt"):WaitForChild("Trigger")
						trigger_2.Enabled = true
					elseif v5 then
						NotificationController:Notify(
							"Next round of deliveries in: " .. StringFormat:SecondsToTime(v5, true),
							4
						)
					end
				end)
			)
		end
	end

	if workspace:GetAttribute("ServerType") and workspace:GetAttribute("ServerType") == "Freeplay" then
		task.spawn(prep)
	end

	workspace:GetAttributeChangedSignal("ServerType"):Connect(function()
		if workspace:GetAttribute("ServerType") == "Freeplay" then
			task.spawn(prep)
		end
	end)
end

return PresentMaking