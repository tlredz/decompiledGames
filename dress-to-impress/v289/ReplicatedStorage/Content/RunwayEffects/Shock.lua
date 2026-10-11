local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local ActiveClones = workspace.ActiveClones
local Lightning = ReplicatedStorage.Assets.RunwayEffects.Lightning
local RunwayEffectUtils = require(ReplicatedStorage.Utilities.RunwayEffectUtils)
return function()
	local folder = Instance.new("Folder")
	folder.Name = "DebrisCatcher"
	folder.Parent = workspace.Debris

	for _, child in ActiveClones:GetChildren() do
		local parent = child
		task.spawn(function()
			local function playStrike()
				local clone = Lightning:Clone()
				clone:PivotTo(parent:GetPivot() * CFrame.new(0, 1.35, 0))
				RunwayEffectUtils:modelVisible(clone, 1)
				clone.Parent = folder
				local highlight = Instance.new("Highlight")
				highlight.FillColor = Color3.fromRGB(0, 0, 0)
				highlight.FillTransparency = 0
				highlight.OutlineTransparency = 0
				highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
				highlight.Enabled = false
				highlight.Parent = parent
				RunwayEffectUtils:modelVisible(clone, 0)
				highlight.Enabled = true
				clone.Highlight.Enabled = true
				RunwayEffectUtils:emitParticle("Strike", parent:GetPivot(), 1, folder)
				task.wait(0.05)
				highlight.Enabled = false
				clone.Highlight.Enabled = false
				RunwayEffectUtils:modelVisible(clone, 1)
				task.wait(0.05)
				RunwayEffectUtils:modelVisible(clone, 0)
				highlight.FillColor = Color3.fromRGB(255, 255, 255)
				highlight.OutlineColor = Color3.fromRGB(0, 0, 0)
				clone.Highlight.FillColor = Color3.fromRGB(0, 0, 0)
				clone.Highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
				highlight.Enabled = true
				clone.Highlight.Enabled = true
				task.wait(0.05)
				clone:Destroy()
				highlight:Destroy()
			end

			playStrike()
			playStrike()
		end)
	end

	task.delay(2, function()
		folder:Destroy()
	end)
end