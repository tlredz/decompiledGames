local parent = script.Parent
local v = nil
enabled = true

function onButton1Down(_)
	if not enabled then
		return
	end

	print("ending")
	enabled = false

	while parent.Enabled do
		wait(0.01)
	end

	print("Setting Mouse To Wait")

	if v ~= nil then
		v.Icon = "rbxasset://textures\\GunWaitCursor.png"
	end

	while not parent.Enabled do
		wait(0.01)
	end

	print("Setting Mouse to Go")

	if v ~= nil then
		v.Icon = "rbxasset://textures\\GunCursor.png"
	end

	enabled = true
end

function onEquippedLocal(p)
	if p == nil then
		print("Mouse not found")
		return
	end

	v = p

	if parent.Enabled then
		p.Icon = "rbxasset://textures\\GunCursor.png"
	else
		p.Icon = "rbxasset://textures\\GunWaitCursor.png"
	end

	p.Button1Down:connect(function()
		onButton1Down(p)
	end)
end

parent.Equipped:connect(onEquippedLocal)