local LocalPlayer = game.Players.LocalPlayer
local PosesRemoteFunction = game.ReplicatedStorage.Events:WaitForChild("PosesRemoteFunction")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local JointAdapter = require(game.ReplicatedStorage.Modules.Pose.JointAdapter)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local poseTool = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PoseTool")
local scriptTemplates = poseTool:WaitForChild("ScriptTemplates")
local holder = poseTool:WaitForChild("Holder")
local savedPoses = holder:WaitForChild("SavedPoses")
local openSavedPoses = holder:WaitForChild("OpenSavedPoses")
local list = savedPoses:WaitForChild("List")
local searchBox = savedPoses:WaitForChild("SearchBox")
local connections = {}

local function GetJoint(k, humanoidModelFromDescription) -- 1 equivalent call inferred from this helper
	local v = humanoidModelFromDescription or LocalPlayer.Character
	return JointAdapter.FindJoint(k, v)
end

local function Clear()
	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v:Destroy()
	end

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	table.clear(connections)
end

function NormalizeMotorC1Orientation(object)
	local c1 = object:GetC1()

	if c1.Rotation ~= CFrame.new().Rotation then
		object:SetC0(object:GetC0() * c1.Rotation:Inverse())
		object:SetC1(c1 * c1.Rotation:Inverse())
	end
end

function CreatePoseButton(poseInfo)
	local clone = scriptTemplates.PoseButton:Clone()
	clone.PoseName.Text = poseInfo.Name or "N/A"
	local worldModel = Instance.new("WorldModel", clone.ViewportFrame)
	local humanoidModelFromDescription = game.Players:CreateHumanoidModelFromDescription(
		LocalPlayer.Character.Humanoid:GetAppliedDescription(),
		Enum.HumanoidRigType[poseInfo.RigType or LocalPlayer.Character.Humanoid.RigType],
		Enum.AssetTypeVerification.Always
	)
	local animate = humanoidModelFromDescription:WaitForChild("Animate")
	animate.Disabled = true
	humanoidModelFromDescription.Parent = worldModel

	for k, motor6DProperty in pairs(poseInfo.Motor6DProperties) do
		local joint = GetJoint(k, humanoidModelFromDescription) -- inferred equivalent call

		if not joint then
			continue
		end

		NormalizeMotorC1Orientation(joint)
		joint:EnsureKinematic()

		for k2, v in pairs(motor6DProperty) do
			local cframe = CFrame.new(unpack(string.split(tostring(v), ",")))

			if k2 == "C0" then
				joint:SetC0(cframe)
			elseif k2 == "C1" then
				joint:SetC1(cframe)
			end
		end
	end

	local camera = Instance.new("Camera")
	camera.CFrame = CFrame.lookAt(
		humanoidModelFromDescription.HumanoidRootPart.Position + humanoidModelFromDescription.HumanoidRootPart.CFrame.LookVector * 4.5,
		humanoidModelFromDescription.HumanoidRootPart.Position
	)
	camera.Parent = clone.ViewportFrame
	clone.ViewportFrame.CurrentCamera = camera
	task.delay(1, function()
		humanoidModelFromDescription.Parent = clone.ViewportFrame
		worldModel:Destroy()
	end)
	clone.Activated:Connect(function()
		if LocalPlayer.Character.Humanoid.RigType.Name ~= poseInfo.RigType then
			if ModalPrompt.Prompt({
				Title = "Switch to " .. poseInfo.RigType .. "?",
				Text = "This pose was made on an " .. poseInfo.RigType .. " avatar. Update your body type to " .. poseInfo.RigType .. " to equip it.",
				Buttons = {
					{ Text = "Cancel" },
					{ Text = "Switch", Id = "Confirm" }
				}
			}) ~= "Confirm" then
				return
			end

			game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "ChangeRig",
				RigType = poseInfo.RigType
			})
			task.wait(0.25)
		end

		for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
			if v == clone then
				v.Delete.Position = UDim2.fromScale(0.94, -0.03)
				v.Delete.AnchorPoint = Vector2.new(1, 1)
				v.Delete.Visible = true
				TweenService:Create(v.Delete, TweenInfo.new(0.35, Enum.EasingStyle.Quint), {
					Position = UDim2.fromScale(0.94, 0.03),
					AnchorPoint = Vector2.new(1, 0)
				}):Play()
			else
				v.Delete.Visible = false
			end
		end

		poseTool.EquipSavedPose:Fire(poseInfo)
	end)
	clone.Delete.Activated:Connect(function()
		ModalPrompt.Prompt({
			Title = "Delete pose?",
			Text = poseInfo.Name == "Unnamed Pose" and "Are you sure you would like to delete this pose?" or `Are you sure you would like to delete pose "{poseInfo.Name}"?`,
			Buttons = {
				{ Text = "Cancel" },
				{
					Text = "Delete",
					OnClick = function()
						clone:Destroy()
						PosesRemoteFunction:InvokeServer({
							Action = "DeletePose",
							PoseInfo = poseInfo
						})
					end
				}
			}
		})
	end)
	CollectionService:AddTag(clone, script:GetFullName())
	clone.Parent = list
	return clone
end

function DisplayPoses()
	Clear()
	local v = PosesRemoteFunction:InvokeServer({ Action = "GetPoses", SearchTerm = searchBox.Text })
	local RunService = game:GetService("RunService")

	if RunService:IsStudio() then
		local _ = LocalPlayer.UserId == 61648063
	end

	table.sort(v, function(a, b)
		return (a.Created or 0) > (b.Created or 0)
	end)
	local count = 0
	local now = 0

	local function DisplayNextBatch()
		if tick() - now < 1 then
			return
		end

		now = tick()
		count += 1

		for i = (count - 1) * 10 + 1, count * 10 do
			if v[i] == nil then
				break
			else
				local createPoseButton = CreatePoseButton(v[i])
				createPoseButton.LayoutOrder = (count - 1) * 10 + i
			end
		end
	end

	DisplayNextBatch()
	table.insert(connections, list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if math.round(list.CanvasPosition.Y + list.AbsoluteSize.Y) >= math.round(list.AbsoluteCanvasSize.Y) then
			DisplayNextBatch()
		end
	end))
end

list.CreateNew.Activated:Connect(function()
	local poseName = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
		PromptText = "What would you like to name this pose?",
		PlaceholderText = "Unnamed Pose",
		MaxCharacters = 70
	})

	if poseName then
		local v = PosesRemoteFunction:InvokeServer({
			Action = "CreatePose",
			PoseName = poseName,
			Motor6DProperties = poseTool.GetModifiedMotor6DProperties:Invoke()
		})

		if v and v.Success then
			CreatePoseButton(v.NewPoseInfo)
		end
	end
end)
savedPoses:GetPropertyChangedSignal("Visible"):Once(function()
	DisplayPoses()
end)
searchBox.FocusLost:Connect(function()
	DisplayPoses()
end)
savedPoses.Exit.Activated:Connect(function()
	savedPoses.Visible = false
	openSavedPoses.Visible = true
end)
openSavedPoses.Activated:Connect(function()
	openSavedPoses.Visible = false
	savedPoses.Visible = true
end)

local function UpdateOutfitViewportFrameVisibilities()
	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		if v.Visible then
			local y = v.AbsolutePosition.Y
			local v2 = v.AbsolutePosition.Y + v.AbsoluteSize.Y < list.AbsolutePosition.Y
			local v3 = list.AbsolutePosition.Y + list.AbsoluteSize.Y < y

			if v2 or v3 then
				v.ViewportFrame.Visible = false
			else
				v.ViewportFrame.Visible = true
			end
		else
			v.ViewportFrame.Visible = false
		end
	end
end

list:GetPropertyChangedSignal("CanvasPosition"):Connect(UpdateOutfitViewportFrameVisibilities)
local thread = nil
list.ChildAdded:Connect(function()
	if not thread then
		thread = task.delay(0.2, function()
			UpdateOutfitViewportFrameVisibilities()
			thread = nil
		end)
	end
end)
list.ChildRemoved:Connect(function()
	if not thread then
		thread = task.delay(0.2, function()
			UpdateOutfitViewportFrameVisibilities()
			thread = nil
		end)
	end
end)