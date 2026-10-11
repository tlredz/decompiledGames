local LocalPlayer = game.Players.LocalPlayer
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local bottomRight = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons"):WaitForChild("BottomRight")
local fps = bottomRight:WaitForChild("FPS")
local placeVersion = bottomRight:WaitForChild("PlaceVersion")
fps.Visible = false
local time = RunService:IsRunning() and time or os.clock
local v = {}
local v2 = nil

local function HeartbeatUpdate()
	local v3 = time()

	for i = #v, 1, -1 do
		local v4 = v
		local v5 = i + 1
		local v6 = v[i]
		local v7

		if v3 - 1 <= v6 then
			v7 = v[i] or nil
		end

		v4[v5] = v7
	end

	v[1] = v3
	local v4 = math.floor(time() - v2 >= 1 and #v or #v / (time() - v2))
	fps.Text = string.format("%.14g", v4) .. " FPS"
end

local heartbeatConnection = nil
fps:GetPropertyChangedSignal("Visible"):Connect(function()
	if fps.Visible then
		v2 = time()
		heartbeatConnection = RunService.Heartbeat:Connect(HeartbeatUpdate)
	elseif heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
end)
TextChatService.ChatCommands.ShowFPS.Triggered:Connect(function()
	fps.Visible = not fps.Visible
end)
placeVersion.Text = "v" .. game.PlaceVersion
placeVersion.Visible = game.PlaceId == 7061415250 or LocalPlayer.UserId == 61648063
print("v." .. game.PlaceVersion)
TextChatService.ChatCommands.ShowPlaceVersion.Triggered:Connect(function()
	placeVersion.Visible = not placeVersion.Visible
	TextChatService:WaitForChild("TextChannels"):WaitForChild("RBXSystem"):DisplaySystemMessage(`<font face="Montserrat" weight="Bold" color="#{Color3.fromRGB(255, 0, 255):ToHex()}">This server is on Place Version {game.PlaceVersion}</font>`)
end)