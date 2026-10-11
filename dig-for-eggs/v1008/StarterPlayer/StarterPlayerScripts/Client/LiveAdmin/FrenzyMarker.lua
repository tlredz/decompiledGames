local createVector = vector.create
local WorldLabel = require(script.Parent.Parent.UI.WorldLabel)
local FrenzyRim = require(script.Parent.FrenzyRim)
local FrenzyAura = require(script.Parent.FrenzyAura)
local View = require(script.Parent.Parent.EggEvents.View)
local FrenzyMarker = {}

function FrenzyMarker.create(parent, p)
	local part = Instance.new("Part")
	part.Name = "DigFrenzyMarkerAnchor"
	part.Size = createVector(1, 1, 1)
	part.Position = p + createVector(0, 5, 0)
	part.Anchored = true
	part.Transparency = 1
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = parent
	local gui = WorldLabel.create({
		Name = "DigFrenzyMarker",
		Adornee = part,
		Enabled = false,
		MaxDistance = 250,
		Lines = {
			{ Name = "Title", Text = "Dig Frenzy" },
			{ Name = "Timer", Text = "", Height = 0.8, Width = 0.6 }
		}
	})
	gui.Size = UDim2.fromScale(34, 4.3)
	gui.AlwaysOnTop = false
	gui.ResetOnSpawn = false
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Name = "GoldGradient"
	uiGradient.Rotation = 90
	uiGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 249, 199)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 218, 76)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(223, 146, 24))
	})
	uiGradient.Parent = gui.Title
	View.setGiantPresent(true)
	return {
		Anchor = part,
		Gui = gui,
		Rim = FrenzyRim.create(),
		Aura = FrenzyAura.create(parent, p)
	}
end

function FrenzyMarker.setActive(state, p, p2)
	if not state or state.Destroyed then
		return
	end

	local v = p == true

	if v and p2 then
		local seconds = math.max(0, (math.ceil(p2)))

		if seconds ~= state.Seconds then
			state.Seconds = seconds
			state.Gui.Timer.Text = string.format("%d:%02d", seconds // 60, seconds % 60)
		end
	end

	if state.Active == v then
		return
	end

	state.Active = v
	state.Gui.Enabled = v
	FrenzyRim.setActive(state.Rim, v)
	FrenzyAura.setActive(state.Aura, v)
	View.setFrenzyActive(v)
end

function FrenzyMarker.destroy(state)
	if not state or state.Destroyed then
		return
	end

	state.Destroyed = true
	FrenzyRim.destroy(state.Rim)
	FrenzyAura.destroy(state.Aura)
	View.setFrenzyActive(false)
	View.setGiantPresent(false)
	state.Gui:Destroy()
	state.Anchor:Destroy()
end

return FrenzyMarker