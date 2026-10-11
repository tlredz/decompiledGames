local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GearConfig = require(ReplicatedStorage.Shared.GearConfig)
local GearModel = require(ReplicatedStorage.Shared.GearModel)
local Audio = require(script.Parent.Parent.Audio)
local WorldLabel = require(script.Parent.Parent.UI.WorldLabel)
local TNTParticles = require(script.Parent.TNTParticles)
local TNTFuse = require(script.Parent.TNTFuse)
local TNTBlast = require(script.Parent.TNTBlast)
local Effects = {}
local v = {}
local folder = Instance.new("Folder")
local workspace2 = workspace
folder.Name = "LocalGearEffects"
folder.Parent = workspace2

local function near(p) -- 2 equivalent calls inferred from this helper
	local currentCamera = workspace.CurrentCamera
	return currentCamera and (currentCamera.CFrame.Position - p).Magnitude < 110
end

function Effects.pulse(p, p2, p3)
	if not near(p) then -- inferred equivalent call
		return
	end

	local part = TNTParticles.part(folder, p, createVector(0.5, 0.5, 0.5), p3)
	part.Transparency = 0.88
	TNTParticles.fade(part, 0.85, {
		Size = createVector(1, 1, 1) * p2 * 2,
		Transparency = 1
	})
end

function Effects.remove(p)
	local v2 = v[p]

	if not v2 then
		return
	end

	v[p] = nil
	v2.Connection:Disconnect()

	if v2.Fuse then
		v2.Fuse.destroy()
	end

	v2.Model:Destroy()
end

function Effects.clear()
	for k in v do
		Effects.remove(k)
	end

	TNTBlast.clear()
	folder:ClearAllChildren()
end

function Effects.hasPendingTNT()
	for _, v2 in v do
		if v2.Fuse then
			return true
		end
	end

	return false
end

function Effects.scanCount(p, eggCount)
	if v[p] then
		v[p].EggCount = eggCount
	end
end

function Effects.place(p, p2, position, p3)
	if GearConfig.Types[p2].Kind ~= "TNT" and not near(position) then -- inferred equivalent call
		return
	end

	Effects.remove(p)
	local kind = GearConfig.Types[p2]
	local color = Color3.fromRGB(table.unpack(kind.Color))
	local placed = GearModel.placed(p2)
	local boundingBox, v2 = placed:GetBoundingBox()
	placed:PivotTo(CFrame.new(position + Vector3.new(0, v2.Y / 2 - boundingBox.Position.Y + 0.03, 0)))
	placed.Parent = folder
	local v3 = nil
	local fuse = nil

	if kind.Kind == "TNT" then
		fuse = TNTFuse.new(placed)
	else
		v3 = WorldLabel.create({
			Name = "GearCountdown",
			Parent = placed,
			Adornee = placed.PrimaryPart,
			Enabled = true,
			Offset = WorldLabel.topOffset(placed, placed.PrimaryPart, 0.9),
			MaxDistance = 65,
			Lines = {
				{ Name = "Title", Text = kind.Name },
				{ Name = "Timer", Text = "", Color = color, Height = 0.7 }
			}
		})
		v3.AlwaysOnTop = false
	end

	local v4 = { Model = placed, Fuse = fuse, LastPulse = -10 }
	v[p] = v4
	v4.Connection = RunService.Heartbeat:Connect(function()
		local v5 = p3 - workspace:GetServerTimeNow()

		if v5 < -0.5 then
			Effects.remove(p)
			return
		end

		local now = os.clock()

		if fuse then
			fuse.update(v5, now)
			return
		end

		local v6 = v4.EggCount == nil and "SCANNING" or v4.EggCount == 0 and "NO EGGS" or `{v4.EggCount} EGGS`
		v3.Timer.Text = `{v6} · {math.max(0, (math.ceil(v5)))}s`

		if now - v4.LastPulse >= 3 then
			v4.LastPulse = now
			Effects.pulse(position, kind.Radius, color)
			Audio.play("RadarPing", { Position = position })
		end
	end)
end

function Effects.blast(p, p2, p3, p4, p5)
	Effects.remove(p)
	TNTBlast.play(folder, GearConfig.Types[p2], p3, p4, p5)
end

return Effects