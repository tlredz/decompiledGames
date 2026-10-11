local WindowStyle = require(script.Parent.Parent.UI.Menu.WindowStyle)
local Window = {
	Geometry = { Size = UDim2.fromScale(0.66, 0.56), AspectRatio = 1.73 }
}

function Window.apply(p)
	WindowStyle.apply(p, "Pet Index", "Blue")
	p.Body.Parent.ClipsDescendants = false
end

return Window