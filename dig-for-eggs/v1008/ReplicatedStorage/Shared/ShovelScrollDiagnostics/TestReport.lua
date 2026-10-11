local Detector

if script then
	Detector = require(script.Parent.Detector)
else
	Detector = require("./Detector")
end

local Config

if script then
	Config = require(script.Parent.Config)
else
	Config = require("./Config")
end

return function()
	local v = Detector.new()
	local v2 = nil

	for i = 0, 40 do
		local v3 = table.create(#Config.Columns, 0)

		for k, v4 in {
			t = i * 0.05,
			generation = 1,
			open = 1,
			x = i >= 24 and 0 or math.min(i * 80, 1500),
			canvasX = 2200,
			windowX = 600,
			layoutX = 2200,
			windowY = 320,
			screenX = 1000,
			screenY = 600,
			input = 2,
			touches = 1,
			forward = i * 80,
			touchAge = 0,
			frameDt = 0.05,
			cards = 11,
			firstCardWidth = 189,
			scrollEnabled = 1,
			backwardAge = 999
		} do
			v3[Config.I[k]] = v4
		end

		v2 = v:add(v3) or v2
	end

	assert(v2 and v2.Reason == "SnapBack", "Synthetic scroll detector test failed")
	return v2
end