local createVector = vector.create
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local RenderStepped = RunService.RenderStepped
local LocalPlayer = game.Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local v = nil
local v2 = nil
local v3 = nil
local v4 = nil

local function onCharacterAdded(character) -- 1 equivalent call inferred from this helper
	if character then
		v = character
	end
end

local function tweenCameraBackToPlayer(p)
	local v5 = 0
	local v6 = time()
	local cframe = CurrentCamera.CFrame
	TweenService:Create(CurrentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Sine), {
		FieldOfView = 70
	}):Play()
	CurrentCamera.CameraSubject = v:FindFirstChild("HumanoidRootPart")

	if not p then
		p = 1
	end

	while v5 <= p do
		RenderStepped:Wait()
		v5 = time() - v6
		local lerped = cframe:Lerp(v3 + (v.PrimaryPart.Position - v2), (math.clamp(v5 / p, 0, 1)))
		workspace.CurrentCamera.CFrame = lerped
	end
end

local function tweenCameraToPart(part, value)
	v2 = v.HumanoidRootPart.Position - CurrentCamera.CFrame.Position
	v3 = CurrentCamera.CFrame - CurrentCamera.CFrame.Position
	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	v4 = TweenService:Create(CurrentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Sine), {
		CFrame = part.CFrame,
		FieldOfView = value or 70
	}):Play()
end

local function setCameraToPart(part) -- 1 equivalent call inferred from this helper
	v2 = v.HumanoidRootPart.Position - CurrentCamera.CFrame.Position
	v3 = CurrentCamera.CFrame - CurrentCamera.CFrame.Position
	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	CurrentCamera.CFrame = part.CFrame
end

local function CancelCurrentTween() -- 1 equivalent call inferred from this helper
	if v4 then
		v4:Pause()
		v4:Destroy()
		v4 = nil
	end
end

local CinematicCameraFocus = {
	GetCharacter = function(_)
		return v
	end,
	SetBehindPlayer = function(_, vector: Vector3?, vector2: Vector3?)
		if not v then
			return
		end

		local cframe = v.HumanoidRootPart.CFrame
		local pointToWorldSpace = cframe:PointToWorldSpace(vector or createVector(0, 5, 10))
		local pointToWorldSpace2 = cframe:PointToWorldSpace(vector2 or createVector(0, 2, 0))
		CurrentCamera.CFrame = CFrame.new(pointToWorldSpace, pointToWorldSpace2)
	end,
	GetCameraInfo = function(_)
		if v2 and v3 then
			return v2, v3
		end

		return nil, nil
	end,
	SaveCameraInfo = function(_)
		v2 = v.HumanoidRootPart.Position - CurrentCamera.CFrame.Position
		v3 = CurrentCamera.CFrame - CurrentCamera.CFrame.Position
	end,
	ReturnToPlayer = function(_, p: number)
		local _ = CurrentCamera.CameraType == Enum.CameraType.Custom
		CurrentCamera.CameraType = Enum.CameraType.Scriptable

		if v and v2 and v3 then
			CancelCurrentTween() -- inferred equivalent call
			tweenCameraBackToPlayer(p)
		else
			warn("error")
		end

		v2 = nil
		v3 = nil
		CurrentCamera.CameraType = Enum.CameraType.Custom
	end,
	TweenToPart = function(_, part, p: number, flag: boolean?)
		if CurrentCamera.CameraType ~= Enum.CameraType.Custom and not flag or not part:IsA("BasePart") then
			return
		end

		if v then
			tweenCameraToPart(part, p)
		end
	end,
	SetToPart = function(_, part)
		if not (CurrentCamera.CameraType == Enum.CameraType.Custom and part:IsA("BasePart")) then
			return
		end

		if v then
			setCameraToPart(part) -- inferred equivalent call
		end
	end,
	TweenToCFrame = function(_, cframe: CFrame, value: number, p)
		assert(typeof(cframe) == "CFrame", "GoalCFrame must be a CFrame!")

		if CurrentCamera.CFrame == cframe then
			return
		end

		if not (v2 and v3) then
			v2 = v.HumanoidRootPart.Position - CurrentCamera.CFrame.Position
			v3 = CurrentCamera.CFrame - CurrentCamera.CFrame.Position
		end

		CurrentCamera.CameraType = Enum.CameraType.Scriptable
		v4 = TweenService:Create(
			CurrentCamera,
			TweenInfo.new(value or 0.5, p or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{ CFrame = cframe }
		)
		v4:Play()
	end
}
onCharacterAdded(LocalPlayer.Character and LocalPlayer.Character) -- inferred equivalent call
LocalPlayer.CharacterAdded:Connect(onCharacterAdded)
return CinematicCameraFocus