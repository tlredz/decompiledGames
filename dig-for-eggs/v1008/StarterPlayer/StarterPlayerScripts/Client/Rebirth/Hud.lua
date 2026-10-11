local UI = require(script.Parent.Parent.UI)
local Dock = require(script.Parent.Parent.UI.SidePanels.Dock)
local Hud = {}

function Hud.create(_, p)
	local button = Dock.add("Rebirth", p, false)
	return {
		Button = button,
		Badge = Dock.badge(button, "RebirthReady", 0.96, nil, 0.01)
	}
end

function Hud.refresh(p, p2, p3)
	local v = p.Button.Root.Visible ~= p2
	p.Button:SetVisible(p2)
	p.Badge(p2 and p3)

	if v then
		UI.ControllerMenu.refresh()
	end
end

return Hud