local LocalPlayer = game.Players.LocalPlayer
local JointAdapter = require(game.ReplicatedStorage.Modules.Pose.JointAdapter)
local poseTool = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PoseTool")
local holder = poseTool:WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local jointSelectorR15 = main:WaitForChild("JointSelectorR15")
local jointSelectorR6 = main:WaitForChild("JointSelectorR6")
local v = game.ReplicatedStorage.Events.GetIsVIPServer:InvokeServer()

if not v then
	local RunService = game:GetService("RunService")
	v = RunService:IsStudio()
end

local v2 = {}
local v3 = {}
local v4 = "Rotation"
local arcHandles = nil
local handles = nil
local increment = holder:WaitForChild("Increment")
local v5 = { Movement = 0.001, Rotation = 0.001 }
local clone = table.clone(v5)

local function round_to_nearest(p, p2) -- 2 equivalent calls inferred from this helper
	return math.floor(p / p2 + 0.5) * p2
end

function ToggleCharacterAnimations(enabled)
	LocalPlayer.Character.Animate.Enabled = enabled
	LocalPlayer.Character:SetAttribute("PoseApplied", not enabled)

	if not enabled then
		for _, v6 in pairs(LocalPlayer.Character.Humanoid.Animator:GetPlayingAnimationTracks()) do
			v6:Stop(0)
		end
	end
end

function UpdatePoseOnServer(p)
	if not v then
		return
	end

	local v6 = false

	for _, _ in pairs(v3) do
		v6 = true
		break
	end

	local motor6DProperties = {}

	for k, v7 in pairs(v6 and v3 or v2) do
		motor6DProperties[k.Name] = v7
	end

	if p then
		game.ReplicatedStorage.Events.PosesRemoteFunction:InvokeServer({
			Action = "ApplyPose",
			Motor6DProperties = motor6DProperties
		})
	else
		game.ReplicatedStorage.Events.ApplyPose:FireServer(motor6DProperties)
	end
end

function StopEditing()
	if arcHandles then
		arcHandles:Destroy()
	end

	if handles then
		handles:Destroy()
	end
end

local function GetJoint(p, p2) -- 3 equivalent calls inferred from this helper
	local v6 = p2 or LocalPlayer.Character
	return JointAdapter.FindJoint(p, v6)
end

function NormalizeMotorC1Orientation(object)
	local instance = object.Instance

	if not v2[instance] then
		v2[instance] = { C0 = object:GetC0(), C1 = object:GetC1() }
	end

	local c1 = object:GetC1()

	if c1.Rotation ~= CFrame.new().Rotation then
		object:SetC0(object:GetC0() * c1.Rotation:Inverse())
		object:SetC1(c1 * c1.Rotation:Inverse())
		v3[instance] = v3[instance] or {}
		v3[instance].C0 = object:GetC0()
		v3[instance].C1 = object:GetC1()
	end
end

function SerializeModifiedMotorProperties()
	local result = {}

	for k, v6 in pairs(v3) do
		for k2, v7 in pairs(v6) do
			v6[k2] = tostring(v7)
		end

		result[k.Name] = v6
	end

	return result
end

function DeserializeModifiedMotorProperties(items)
	local result = {}

	for k, cframes in pairs(items) do
		local joint = GetJoint(k, nil) -- inferred equivalent call

		if joint then
			for k2, v6 in pairs(cframes) do
				cframes[k2] = CFrame.new(unpack(string.split(tostring(v6), ",")))
			end

			result[joint] = cframes
		else
			warn("No Pose Motor Found:", k)
		end
	end

	return result
end

poseTool.GetModifiedMotor6DProperties.OnInvoke = SerializeModifiedMotorProperties
poseTool.EquipSavedPose.Event:Connect(function(p)
	v3 = {}
	UpdatePoseOnServer("Yield")
	local v6 = DeserializeModifiedMotorProperties(p.Motor6DProperties)
	ToggleCharacterAnimations(false)

	for k, _ in pairs(v6) do
		NormalizeMotorC1Orientation(k)
	end

	for k, v7 in pairs(v6) do
		local v8 = k
		local v9 = v7
		local success, result = pcall(function()
			local instance = v8.Instance
			v8:EnsureKinematic()
			v3[instance] = v3[instance] or {}

			for k2, v10 in pairs(v9) do
				if k2 == "C0" then
					v8:SetC0(v10)
				elseif k2 == "C1" then
					v8:SetC1(v10)
				end

				v3[instance][k2] = v10
			end
		end)

		if not success then
			warn("Error Applying Pose:", result)
		end
	end

	UpdatePoseOnServer()
end)

function EditJoint(object, p)
	StopEditing()
	ToggleCharacterAnimations(false)
	NormalizeMotorC1Orientation(object)
	object:EnsureKinematic()
	local instance = object.Instance
	arcHandles = Instance.new("ArcHandles", LocalPlayer.PlayerGui)
	arcHandles.Adornee = p or instance.Parent
	arcHandles.Visible = v4 == "Rotation"
	local c0 = nil
	arcHandles.MouseButton1Down:Connect(function()
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
		LocalPlayer.Character.HumanoidRootPart.Anchored = true
		c0 = object:GetC0()
	end)
	arcHandles.MouseDrag:Connect(function(p2, p3: number, _: number)
		local v6 = round_to_nearest(math.deg(p3), clone.Rotation) -- inferred equivalent call
		object:SetC0((c0 or object:GetC0()) * CFrame.fromAxisAngle(Vector3.FromAxis(p2), (math.rad(v6))))
	end)
	arcHandles.MouseButton1Up:Connect(function()
		local cframe = workspace.CurrentCamera.CFrame
		workspace.CurrentCamera:GetPropertyChangedSignal("CFrame"):Once(function()
			workspace.CurrentCamera.CFrame = cframe
		end)
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
		local RunService = game:GetService("RunService")
		RunService.PreRender:Once(function()
			workspace.CurrentCamera.CFrame = cframe
			task.wait(0.05)
			workspace.CurrentCamera.CFrame = cframe
		end)
		LocalPlayer.Character.HumanoidRootPart.Anchored = false
		v3[instance] = v3[instance] or {}
		v3[instance].C0 = object:GetC0()
		UpdatePoseOnServer()
	end)
	handles = Instance.new("Handles", LocalPlayer.PlayerGui)
	handles.Adornee = p or instance.Parent
	handles.Visible = v4 == "Movement"
	handles.Style = Enum.HandlesStyle.Movement
	local c0_2 = nil
	handles.MouseButton1Down:Connect(function()
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
		LocalPlayer.Character.HumanoidRootPart.Anchored = true
		c0_2 = object:GetC0()
	end)
	handles.MouseDrag:Connect(function(p2, p3: number)
		local v6 = round_to_nearest(p3, clone.Movement) -- inferred equivalent call
		object:SetC0((c0_2 or object:GetC0()) * CFrame.new(Vector3.FromNormalId(p2) * v6))
	end)
	handles.MouseButton1Up:Connect(function()
		local cframe = workspace.CurrentCamera.CFrame
		workspace.CurrentCamera:GetPropertyChangedSignal("CFrame"):Once(function()
			workspace.CurrentCamera.CFrame = cframe
		end)
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
		local RunService = game:GetService("RunService")
		RunService.PreRender:Once(function()
			workspace.CurrentCamera.CFrame = cframe
			task.wait(0.05)
			workspace.CurrentCamera.CFrame = cframe
		end)
		LocalPlayer.Character.HumanoidRootPart.Anchored = false
		v3[instance] = v3[instance] or {}
		v3[instance].C0 = object:GetC0()
		UpdatePoseOnServer()
	end)
end

for _, button in pairs(jointSelectorR15:GetChildren()) do
	if not button:IsA("GuiButton") then
		continue
	end

	local v6 = button
	button.Activated:Connect(function()
		local child = LocalPlayer.Character:FindFirstChild(v6.Name)
		local v7 = child:FindFirstChild(v6:GetAttribute("JointName"))
			or child:FindFirstChildWhichIsA("Motor6D")
			or child:FindFirstChildWhichIsA("AnimationConstraint")
		local wrapped = v7 and JointAdapter.wrap(v7)

		if not wrapped then
			local jointName, v8 = v6:GetAttribute("JointName")
			wrapped = GetJoint(jointName, v8) -- inferred equivalent call
		end

		EditJoint(wrapped)
	end)
end

for _, button in pairs(jointSelectorR6:GetChildren()) do
	if not button:IsA("GuiButton") then
		continue
	end

	local v6 = button
	button.Activated:Connect(function()
		local v7 = LocalPlayer.Character.Torso:FindFirstChild(v6:GetAttribute("JointName"))
			or LocalPlayer.Character.HumanoidRootPart:FindFirstChild(v6:GetAttribute("JointName"))
		local wrapped = v7 and JointAdapter.wrap(v7)

		if not wrapped then
			local jointName, v8 = v6:GetAttribute("JointName")
			wrapped = GetJoint(jointName, v8) -- inferred equivalent call
		end

		EditJoint(wrapped, LocalPlayer.Character:FindFirstChild(v6.Name))
	end)
end

main.ModeSelection.Move.Activated:Connect(function()
	v4 = "Movement"

	if handles and handles.Parent then
		handles.Visible = true
	end

	if arcHandles and arcHandles.Parent then
		arcHandles.Visible = false
	end

	increment.Text = clone.Movement .. " studs"
end)
main.ModeSelection.Rotate.Activated:Connect(function()
	v4 = "Rotation"

	if arcHandles and arcHandles.Parent then
		arcHandles.Visible = true
	end

	if handles and handles.Parent then
		handles.Visible = false
	end

	increment.Text = clone.Rotation .. " degrees"
end)
increment.FocusLost:Connect(function()
	local v6 = string.match(increment.Text, "%d+%.?%d*")

	if v6 and tonumber(v6) then
		clone[v4] = math.max(0.001, (tonumber(v6)))
	else
		clone[v4] = v5[v4]
	end

	increment.Text = clone[v4] .. " " .. (v4 == "Rotation" and "degrees" or "studs")
end)
increment.Text = clone[v4] .. " " .. (v4 == "Rotation" and "degrees" or "studs")
holder.Options.Apply.Activated:Connect(function()
	ToggleOpen(false)
	UpdatePoseOnServer()
end)
LocalPlayer.Character:WaitForChild("Humanoid").ApplyDescriptionFinished:Connect(function(_)
	for k, v6 in pairs(v3) do
		local wrapped = JointAdapter.wrap(k)

		if not wrapped then
			continue
		end

		wrapped:EnsureKinematic()

		for k2, v7 in pairs(v6) do
			if k2 == "C0" then
				wrapped:SetC0(v7)
			elseif k2 == "C1" then
				wrapped:SetC1(v7)
			end
		end
	end

	UpdatePoseOnServer()
end)
holder.Options.Reset.Activated:Connect(function()
	ToggleOpen(false)

	for k, v6 in pairs(v2) do
		local wrapped = JointAdapter.wrap(k)

		if not wrapped then
			continue
		end

		for k2, v7 in pairs(v6) do
			if k2 == "C0" then
				wrapped:SetC0(v7)
			elseif k2 == "C1" then
				wrapped:SetC1(v7)
			end
		end
	end

	v3 = {}
	UpdatePoseOnServer()
	ToggleCharacterAnimations(true)
end)

function ToggleOpen(visible)
	if visible then
		jointSelectorR6.Visible = LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.R6
		jointSelectorR15.Visible = LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.R15
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(poseTool)
		LocalPlayer.Character.Humanoid.JumpPower = 0
	else
		StopEditing()
		LocalPlayer.Character.Humanoid.JumpPower = 50
	end

	holder.Visible = visible
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(not visible)
end

game.TextChatService.ChatCommands.Pose.Triggered:Connect(function(_, _: string)
	ToggleOpen(true)
end)
game.ReplicatedStorage.Events.ClientToggleOpenPoseMenu.Event:Connect(ToggleOpen)