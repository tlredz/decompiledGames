local createVector = vector.create
local Audio = require(script.Parent.Parent.Audio)
local TNTParticles = require(script.Parent.TNTParticles)
local TNTAbsorb = require(script.Parent.TNTAbsorb)
local random = Random.new()
local TNTBlast = {}

function TNTBlast.clear()
	TNTAbsorb.clear()
end

function TNTBlast.play(source, data, p, _, p2)
	Audio.play("GearBlast", {
		Pitch = -(data.Tier - 1),
		Source = source
	})
	local color = Color3.fromRGB(table.unpack(data.Color))
	TNTParticles.flash(source, p + createVector(0, 1, 0), data.Radius, Color3.fromRGB(255, 222, 136), 0.24)
	TNTParticles.flash(source, p, data.Radius * 2, color, 0.48)

	for _ = 1, 8 + data.Tier * 2 do
		local number = random:NextNumber(0, 6.283185307179586)
		local number2 = random:NextNumber(2, data.Radius * 0.65)
		local position = p + Vector3.new(
			math.sin(number) * number2,
			random:NextNumber(1, 5),
			math.cos(number) * number2
		)
		local part = TNTParticles.part(
			source,
			p,
			createVector(1, 1, 1) * random:NextNumber(0.7, 1.5),
			Color3.fromRGB(126, 103, 83)
		)
		part.Material = Enum.Material.SmoothPlastic
		part.Transparency = 0.55
		TNTParticles.fade(part, 0.65, {
			Position = position,
			Size = part.Size * 2.4,
			Transparency = 1
		})
	end

	TNTAbsorb.play(source, p2, p)
end

return TNTBlast