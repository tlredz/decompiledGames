local StarterGui = game:GetService("StarterGui")
local Frame = script.Parent:WaitForChild("Frame")

local function setVersion() -- 1 equivalent call inferred from this helper
	local version = workspace:GetAttribute("Version") or "  "
	Frame.Version.Text = "v" .. version
end

workspace:GetAttributeChangedSignal("Version"):Connect(setVersion)
setVersion() -- inferred equivalent call

function format(p)
	return string.format("%02i", p)
end

repeat
	task.wait(1)
until workspace:GetAttribute("ServerUptime")

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Captures, false)
end)

while task.wait(1) do
	local v = math.floor(workspace:GetServerTimeNow() - workspace:GetAttribute("ServerUptime"))
	local v2 = math.floor(v / 86400)
	local v3 = v % 86400
	local v4 = math.floor(v3 / 3600)
	local v5 = v3 % 3600
	local v6 = math.floor(v5 / 60)
	local v7 = math.floor(v5 % 60)
	Frame.Uptime.Text = "Uptime: " .. format(v2) .. "d, " .. format(v4) .. "h, " .. format(v6) .. "m, " .. format(v7) .. "s"

	if not (v2 < 1) then
		continue
	end

	Frame.Uptime.Text = "Uptime: " .. format(v4) .. "h, " .. format(v6) .. "m, " .. format(v7) .. "s"

	if not (v4 < 1) then
		continue
	end

	Frame.Uptime.Text = "Uptime: " .. format(v6) .. "m, " .. format(v7) .. "s"

	if v6 < 1 then
		Frame.Uptime.Text = "Uptime: " .. format(v7) .. "s"
	end
end