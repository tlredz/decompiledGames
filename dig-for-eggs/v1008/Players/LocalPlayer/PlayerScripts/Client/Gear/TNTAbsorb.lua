local createVector = vector.create
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Audio = require(script.Parent.Parent.Audio)
local TNTParticles = require(script.Parent.TNTParticles)
local v = {}
local random = Random.new()

local function stop(p) -- 3 equivalent calls inferred from this helper
	if p.Connection then
		p.Connection:Disconnect()
	end

	for _, item in p.Items do
		item.Part:Destroy()
	end

	v[p] = nil
end

local TNTAbsorb = {}

function TNTAbsorb.clear()
	for k in v do
		stop(k) -- inferred equivalent call
	end
end

function TNTAbsorb.play(p, list, p2)
	local character = Players.LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if not humanoidRootPart or not list or #list == 0 then
		return
	end

	local v2 = { Items = {}, Elapsed = 0 }
	v[v2] = true

	for i = 1, math.min(#list, 32) do
		local v3 = list[i]
		local part = TNTParticles.part(p, v3.Frame.Position, v3.Size * 0.98, v3.Color, Enum.PartType.Block)
		local material = v3.Material
		local frame = v3.Frame
		part.Name = "TNTCollectedBlock"
		part.Material = material
		part.CFrame = frame
		local studs = Enum.SurfaceType.Studs
		local studs2 = Enum.SurfaceType.Studs
		part.FrontSurface = studs
		part.BackSurface = studs2
		local studs3 = Enum.SurfaceType.Studs
		local studs4 = Enum.SurfaceType.Studs
		part.LeftSurface = studs3
		part.RightSurface = studs4
		local v4 = v3.Frame.Position - p2
		local v5 = not (v4.Magnitude > 0.01) and createVector(0, 1, 0) or v4.Unit
		local scatter = v3.Frame.Position + v5 * random:NextNumber(1, 3) + Vector3.new(0, random:NextNumber(2, 4), 0)
		table.insert(v2.Items, {
			Part = part,
			Frame = v3.Frame,
			Size = v3.Size,
			Scatter = scatter,
			Delay = (i - 1) * 0.014,
			Duration = random:NextNumber(0.48, 0.67)
		})
	end

	v2.Connection = RunService.Heartbeat:Connect(function(dt)
		v2.Elapsed += dt

		if
			Players.LocalPlayer.Character == character
			and humanoidRootPart.Parent
			and p.Parent
			and not ((humanoidRootPart.Position - p2).Magnitude > 150 or v2.Elapsed > 2.5)
		then
			local count = 0

			for _, item in v2.Items do
				if item.Done then
					continue
				end

				local v3 = v2.Elapsed - item.Delay

				if v3 < 0 then
					count += 1
				else
					local part = item.Part

					if v3 < 0.24 then
						local v4 = 1 - (1 - v3 / 0.24) ^ 3
						part.CFrame = item.Frame:Lerp(CFrame.new(item.Scatter) * CFrame.Angles(0.5, 0.8, 0.3), v4)
						part.Size = item.Size * (0.98 - 0.73 * v4)
					else
						local v4 = math.clamp((v3 - 0.24) / item.Duration, 0, 1)
						local v5 = humanoidRootPart.Position + createVector(0, 0.3, 0)
						local v6 = (item.Scatter + v5) / 2 + createVector(0, 3, 0)
						local v7 = v4 * v4
						local v8 = item.Scatter * (1 - v7) ^ 2 + v6 * ((1 - v7) * 2 * v7) + v5 * v7 * v7
						part.CFrame = CFrame.new(v8) * CFrame.Angles(v3 * 5, v3 * 7, v3 * 3)
						part.Size = item.Size * math.max(0.015, (1 - v4 * 0.9) * 0.25)

						if v4 >= 1 then
							part:Destroy()
							item.Done = true
							Audio.play("TNTAbsorb")

							if not v2.LastPulse or v2.Elapsed - v2.LastPulse > 0.11 then
								v2.LastPulse = v2.Elapsed
								TNTParticles.flash(p, v5, 1.4, Color3.fromRGB(255, 221, 145), 0.16)
							end
						end
					end

					if not item.Done then
						count += 1
					end
				end
			end

			if count == 0 then
				stop(v2) -- inferred equivalent call
			end
		else
			stop(v2) -- inferred equivalent call
		end
	end)
end

return TNTAbsorb