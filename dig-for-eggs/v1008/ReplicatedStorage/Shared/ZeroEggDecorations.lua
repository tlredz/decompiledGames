local createVector = vector.create
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
return {
	add = function(callback, data)
		local function block(p, p2, cframe, p3) -- 8 equivalent calls inferred from this helper
			local v = callback(p, p2, cframe.Position, p3 or data.Trim)
			v.CFrame = cframe
			v.Material = Enum.Material.Slate
			v.Reflectance = 0
			return v
		end

		local function ring(p, p2, p3, p4, p5, p6)
			for i = 0, p5 - 1 do
				if not p6 or i % 6 ~= 0 then
					block( -- inferred equivalent call
						p,
						new(2 * p3 * math.tan(3.141592653589793 / p5) * 0.93, p4, p4),
						p2 * Angles(0, i * 3.141592653589793 * 2 / p5, 0) * new2(0, 0, p3),
						data.Accent
					)
				end
			end
		end

		for i = 0, 5 do
			local cframe = Angles(0, i * 3.141592653589793 / 3, 0)
			local v = cframe * new2(0, -0.05, 1.13) * Angles(0, 0, 0.08)
			block("BlackArmor", createVector(0.55, 1.62, 0.17), v) -- inferred equivalent call
			local cframe2 = cframe * new2(0, -0.05, 1.235)
			local accent = data.Accent
			block("InlaidSeam", createVector(0.065, 1.28, 0.04), cframe2, accent) -- inferred equivalent call
		end

		if data.Zero == "Null" then
			ring("EventHorizon", Angles(0.2, 0, 0.16), 1.91, 0.16, 24, true)
			ring("EclipseArch", new2(0, 0.1, 0) * Angles(1.5707963267948966, 0, 0.22), 1.83, 0.14, 24, true)

			for i = 0, 3 do
				local v = Angles(0, i * 3.141592653589793 / 2 + 0.7853981633974483, 0) * new2(0, 0.6, 1.67) * Angles(0, 0, 0.13)
				block("SuspendedObelisk", createVector(0.23, 1.05, 0.28), v) -- inferred equivalent call
			end

			local cframe = new2(0, 1.91, 0) * Angles(0, 0.7853981633974483, 0.7853981633974483)
			local shell = data.Shell
			block("NullCrown", createVector(0.36, 0.62, 0.36), cframe, shell) -- inferred equivalent call
		else
			for i = 0, 5 do
				local cframe = Angles(0, i * 3.141592653589793 / 3, 0)

				for j = 1, 3 do
					block( -- inferred equivalent call
						"OblivionSpine",
						new(0.43 - j * 0.08, 0.66, 0.31 - j * 0.045),
						cframe * new2(0, j * 0.42 + 0.46, 1.38 - j * 0.14) * Angles(j * 0.14 + 0.3, 0, 0)
					)
				end

				local cframe2 = cframe * new2(0, -0.5, 1.89) * Angles(0.25, 0, 0.4)
				local shell = data.Shell
				block("OrbitingShard", createVector(0.25, 0.65, 0.3), cframe2, shell) -- inferred equivalent call
			end

			ring("BrokenDiadem", new2(0, 2.04, 0), 0.76, 0.16, 18, true)
			ring("VoidSeal", new2(0, -0.6, 0) * Angles(0.1, 0, 0), 1.62, 0.12, 18, true)
			local cframe = new2(0, 2.04, 0) * Angles(0.4, 0.4, 0.4)
			local shell = data.Shell
			block("OblivionCore", createVector(0.35, 0.35, 0.35), cframe, shell) -- inferred equivalent call
		end
	end
}