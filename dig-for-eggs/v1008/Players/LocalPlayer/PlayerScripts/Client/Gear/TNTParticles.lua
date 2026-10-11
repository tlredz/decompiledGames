local createVector = vector.create
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local TNTParticles = {
	part = function(parent, position, size, color, p)
		local part = Instance.new("Part")
		local cframe = CFrame.new(position)
		part.Name = "TNTParticle"
		part.Size = size
		part.CFrame = cframe
		part.Color = color
		local shape = p or Enum.PartType.Ball
		local neon = Enum.Material.Neon
		part.Shape = shape
		part.Material = neon
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Parent = parent
		return part
	end,
	fade = function(p, duration, p2)
		TweenService:Create(p, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p2):Play()
		Debris:AddItem(p, duration + 0.1)
	end
}

function TNTParticles.flash(p, p2, p3, p4, p5)
	local part = TNTParticles.part(p, p2, createVector(0.3, 0.3, 0.3), p4)
	part.Transparency = 0.55
	TNTParticles.fade(part, p5, {
		Size = createVector(1, 1, 1) * p3,
		Transparency = 1
	})
end

return TNTParticles