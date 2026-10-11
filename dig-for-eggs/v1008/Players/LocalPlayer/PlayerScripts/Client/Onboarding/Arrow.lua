local createVector = vector.create
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local OnboardingConfig = require(ReplicatedStorage.Shared.OnboardingConfig)
return {
	new = function()
		local folder = Instance.new("Folder")
		folder.Name = "TutorialArrow"
		folder.Parent = workspace
		local part = Instance.new("Part")
		part.Name = "Target"
		part.Anchored = true
		part.Transparency = 1
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Size = createVector(1, 1, 1)
		part.Parent = folder
		local attachment = Instance.new("Attachment")
		attachment.Parent = part
		local beam = Instance.new("Beam")
		beam.Attachment1 = attachment
		beam.FaceCamera = true
		beam.Segments = 16
		beam.Color = ColorSequence.new(Color3.fromRGB(255, 35, 220), Color3.fromRGB(255, 210, 255))
		beam.Texture = OnboardingConfig.ArrowTexture
		beam.TextureLength = 5.5
		beam.TextureSpeed = 1.6
		local wrap = Enum.TextureMode.Wrap
		local numberSequence = NumberSequence.new(0.18)
		beam.TextureMode = wrap
		beam.Transparency = numberSequence
		beam.Width0 = 2.4
		beam.Width1 = 2.4
		beam.Enabled = false
		beam.Parent = folder
		local attachment2 = nil
		local position = nil
		local renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local character = Players.LocalPlayer.Character
			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

			if attachment2 and attachment2.Parent ~= humanoidRootPart then
				attachment2:Destroy()
				attachment2 = nil
			end

			if not (humanoidRootPart and position) then
				beam.Enabled = false
				return
			end

			if not attachment2 then
				attachment2 = Instance.new("Attachment")
				attachment2.Name = "TutorialGuideStart"
				attachment2.Parent = humanoidRootPart
				beam.Attachment0 = attachment2
			end

			local v = beam
			part.Position = position
			v.Enabled = true
		end)
		return {
			set = function(p)
				position = p
			end,
			destroy = function()
				renderSteppedConnection:Disconnect()

				if attachment2 then
					attachment2:Destroy()
				end

				folder:Destroy()
			end
		}
	end
}