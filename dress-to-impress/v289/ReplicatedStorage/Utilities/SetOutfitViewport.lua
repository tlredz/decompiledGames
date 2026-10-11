local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
require(ReplicatedStorage.Utilities.Player)
local AccessoryAnimations = require(ReplicatedStorage.Content.AccessoryAnimations)
local cframe = CFrame.new()
local v = 10
local v2 = nil
local v3 = nil
local cframe2 = nil
local flag = false

local function setCamera(instance, flag2: boolean)
	local camera = instance:WaitForChild("WorldModel"):FindFirstChild("Camera")

	if not camera then
		return
	end

	local v4 = CFrame.Angles(0, v3, 0) * CFrame.Angles(0, 0, 0) * Vector3.new(0, 0, v)
	camera.CFrame = CFrame.new(cframe.Position + v4, cframe.Position) * cframe2

	if flag2 then
		camera.CFrame *= CFrame.new(0, 1.5, -2.35)
	end
end

local function bindDrag(parent)
	if flag then
		return
	end

	flag = true
	local mouse = LocalPlayer:GetMouse()
	local v4 = false
	local vector = nil

	local function _cancel() end

	mouse.Move:Connect(function()
		if not v4 then
			return
		end

		if not vector then
			vector = Vector2.new(mouse.X, mouse.Y)
		end

		local flag2 = false

		if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
			v2 = math.clamp(v2 + (vector.Y - mouse.Y) / 45, -3.141592653589793, 3.141592653589793)
			v3 += (vector.X - mouse.X) / 45
			flag2 = true
		elseif UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			cframe2 *= CFrame.new((vector.X - mouse.X) / 35, -(vector.Y - mouse.Y) / 35, 0)
			cframe2 = CFrame.new(
				math.clamp(cframe2.X, -v / 1.7, v / 1.7),
				math.clamp(cframe2.Y, -v * 1.6, v * 1.6),
				cframe2.Z
			)
			flag2 = true
		end

		if flag2 then
			vector = Vector2.new(mouse.X, mouse.Y)
			setCamera()
		end
	end)
	mouse.Button1Up:Connect(_cancel)
	mouse.Button2Up:Connect(_cancel)
	local textButton = Instance.new("TextButton")
	textButton.Text = ""
	textButton.BackgroundTransparency = 1
	textButton.Size = UDim2.fromScale(1, 1)
	textButton.ZIndex = 5
	textButton.Parent = parent
	textButton.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			v = math.clamp(v + input.Position.Z * -1 * 0.5, 0.5, 1e999)
			setCamera()
		elseif
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.MouseButton2
		then
			v4 = true
			vector = Vector2.new(input.Position.X, input.Position.Y)
		end
	end)
	textButton.MouseButton1Down:Connect(function()
		v4 = true
	end)
	textButton.MouseButton2Down:Connect(function()
		v4 = true
	end)
	textButton.MouseButton1Up:Connect(_cancel)
	textButton.MouseButton2Up:Connect(_cancel)
end

return function(folder, p, flag2: boolean)
	p.WorldModel:ClearAllChildren()
	v2 = -0.23
	v3 = -3.141592653589793
	cframe2 = CFrame.new(-0.0857143104, 0.457142889, 0)
	local camera = Instance.new("Camera")
	camera.CameraType = Enum.CameraType.Scriptable
	camera.Parent = p.WorldModel
	p.CurrentCamera = camera
	local _, _ = folder:GetBoundingBox()

	repeat
		task.wait()
	until folder.PrimaryPart ~= nil

	cframe = folder.PrimaryPart.CFrame * CFrame.new(0, -0.4, 0)
	v = 4
	folder.Parent = p.WorldModel
	setCamera(p, flag2)

	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("AnimationController") then
			if descendant:FindFirstChildOfClass("Animation") then
				local track = descendant:LoadAnimation(descendant:FindFirstChildOfClass("Animation"))
				track:Play()
				track:AdjustSpeed(0.7)
			end
		elseif
			descendant:IsA("StringValue")
			and descendant.Name == "PlayAnimation"
			and AccessoryAnimations[descendant.Value]
		then
			local animation = Instance.new("Animation")
			animation.AnimationId = AccessoryAnimations[descendant.Value]
			local track = folder.Humanoid.Animator:LoadAnimation(animation)
			track.Priority = Enum.AnimationPriority.Action2
			track:Play()
			animation:Destroy()
		end
	end
end