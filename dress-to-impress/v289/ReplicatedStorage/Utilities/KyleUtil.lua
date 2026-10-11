local KyleUtil = {}
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local currentCamera

if RunService:IsClient() then
	local _localPlayer = Players.LocalPlayer
	currentCamera = workspace.CurrentCamera
else
	currentCamera = nil
end

local v = {
	"k",
	"M",
	"B",
	"T",
	"qd",
	"Qn",
	"sx",
	"Sp",
	"O",
	"N",
	"de",
	"Ud",
	"DD",
	"tdD",
	"qdD",
	"QnD",
	"sxD",
	"SpD",
	"OcD",
	"NvD",
	"Vgn",
	"UVg",
	"DVg",
	"TVg",
	"qtV",
	"QnV",
	"SeV",
	"SPG",
	"OVG",
	"NVG",
	"TGN",
	"UTG",
	"DTG",
	"tsTG",
	"qtTG",
	"QnTG",
	"ssTG",
	"SpTG",
	"OcTG",
	"NoTG",
	"QdDR",
	"uQDR",
	"dQDR",
	"tQDR",
	"qdQDR",
	"QnQDR",
	"sxQDR",
	"SpQDR",
	"OQDDr",
	"NQDDr",
	"qQGNT",
	"uQGNT",
	"dQGNT",
	"tQGNT",
	"qdQGNT",
	"QnQGNT",
	"sxQGNT",
	"SpQGNT",
	"OQQGNT",
	"NQQGNT",
	"SXGNTL"
}

local function lol(p)
	local v2 = tonumber(p)

	repeat
		local v3
		v2, v3 = string.gsub(v2, "^(-?%d+)(%d%d%d)", "%1,%2")
	until v3 == 0

	return v2
end

function KyleUtil.shorten(p)
	local v2 = p < 0
	local selected = math.abs(p)
	local v3 = false

	for k, _ in pairs(v) do
		if 10 ^ (3 * k) <= selected then
			continue
		end

		local v4 = selected / 10 ^ (3 * (k - 1))
		local v5 = string.find(tostring(v4), ".") and string.sub(tostring(v4), 4, 4) ~= "."
		selected = string.sub(tostring(v4), 1, v5 and 4 or 3) .. (v[k - 1] or "")
		v3 = true
		break
	end

	if not v3 then
		selected = tostring((math.floor(selected)))
	end

	if v2 then
		return "-" .. selected
	end

	return selected
end

function KyleUtil.comma_value(p, p2)
	if p >= 1000 and not p2 then
		return KyleUtil.shorten(p)
	end

	return (lol(p))
end

function Format(p)
	return string.format("%02i", p)
end

function KyleUtil.convertToDHMS(p)
	local v2 = math.floor(p / 86400)
	local v3 = p % 86400
	local v4 = math.floor(v3 / 3600)
	local v5 = v3 % 3600
	local v6 = math.floor(v5 / 60)
	local v7 = math.floor(v5 % 60)
	return (string.format("%02d:%02d:%02d:%02d", v2, v4, v6, v7))
end

function KyleUtil.convertToHMS(p)
	local v2 = (p - p % 60) / 60
	local v3 = p - v2 * 60
	local v4 = (v2 - v2 % 60) / 60
	local v5 = v2 - v4 * 60
	return Format(v4) .. ":" .. Format(v5) .. ":" .. Format(v3)
end

function KyleUtil.convertToMS(p)
	local v2 = (p - p % 60) / 60
	local v3 = p - v2 * 60
	return Format(v2) .. ":" .. Format(v3)
end

function KyleUtil.roundDeci(p, p2)
	return math.round(p * 10 ^ p2) / 10 ^ p2
end

function KyleUtil.from_base64(value)
	return (string.gsub(value, "[^ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=]", ""):gsub(
		".",
		function(p)
			if p == "=" then
				return ""
			end

			local v2 = ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"):find(p) - 1
			local v3 = ""

			for i = 6, 1, -1 do
				v3 ..= v2 % 2 ^ i - v2 % 2 ^ (i - 1) > 0 and "1" or "0"
			end

			return v3
		end
	):gsub(
		"%d%d%d?%d?%d?%d?%d?%d?",
		function(value2)
			if #value2 ~= 8 then
				return ""
			end

			local total = 0

			for i = 1, 8 do
				total += value2:sub(i, i) ~= "1" and 0 or 2 ^ (8 - i) or 0
			end

			return (string.char(total))
		end
	))
end

function toInteger(data)
	return math.floor(data.r * 255) * 65536 + math.floor(data.g * 255) * 256 + math.floor(data.b * 255)
end

function KyleUtil.toHex(p)
	local v2 = toInteger(p)
	local v3 = { "A", "B", "C", "D", "E", "F" }
	local v4 = ""

	repeat
		local v5 = v2 % 16
		local v6 = tostring(v5)

		if v5 >= 10 then
			v6 = v3[1 + v5 - 10]
		end

		v2 = math.floor(v2 / 16)
		v4 ..= v6
	until v2 <= 0

	return "#" .. string.reverse(v4)
end

function KyleUtil.selectFromTable(items)
	local total = 0

	for _, item in pairs(items) do
		total += item.weight
	end

	local integer = Random.new():NextInteger(1, total)
	local total2 = 0

	for k, item in pairs(items) do
		total2 += item.weight

		if integer <= total2 then
			return k
		end
	end
end

local SoundService = game:GetService("SoundService")

function KyleUtil.playSound(instance, p)
	local clone = instance:Clone()
	clone.Name = "temp"
	clone.Parent = SoundService
	clone.PlaybackSpeed = p or clone.PlaybackSpeed
	clone:Play()
	clone.Ended:Wait()
	clone:Destroy()
end

local TweenService = game:GetService("TweenService")

function KyleUtil.handleButton(parent, callback, p)
	local uiScale

	if p then
		uiScale = parent:FindFirstChild("UIScale") or Instance.new("UIScale")
		uiScale.Parent = parent
	else
		uiScale = nil
	end

	parent.MouseEnter:Connect(function()
		TweenService:Create(parent, TweenInfo.new(0.1), {
			BackgroundColor3 = Color3.fromRGB(235, 235, 235)
		}):Play()

		if parent:FindFirstChild("UIGradient") then
			TweenService:Create(parent.UIGradient, TweenInfo.new(0.1), {
				Offset = Vector2.new(0, -0.5)
			}):Play()
		end

		if uiScale then
			TweenService:Create(uiScale, TweenInfo.new(0.1), { Scale = 1.1 }):Play()
		end
	end)

	local function leave()
		TweenService:Create(parent, TweenInfo.new(0.1), {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		}):Play()

		if parent:FindFirstChild("UIGradient") then
			TweenService:Create(parent.UIGradient, TweenInfo.new(0.1), {
				Offset = Vector2.new(0, 0)
			}):Play()
		end

		if uiScale then
			TweenService:Create(uiScale, TweenInfo.new(0.1), { Scale = 1 }):Play()
		end
	end

	parent.MouseLeave:Connect(leave)
	parent.Activated:Connect(function()
		leave()
		callback()
	end)
end

function KyleUtil.Shake(_, p, value)
	local preRenderConnection = nil
	local lastTime = tick()
	local now = 0
	local v2 = value or 0.2
	preRenderConnection = RunService.PreRender:Connect(function()
		if tick() - now <= 1 / 60 then
			return
		end

		now = tick()

		if p <= tick() - lastTime then
			preRenderConnection:Disconnect()
			preRenderConnection = nil
		else
			local v3 = (tick() - lastTime) / p
			local v4 = Random.new():NextUnitVector() * (1 - v3) * v2
			currentCamera.CFrame *= CFrame.new(v4)
		end
	end)
end

function KyleUtil.playVFX(folder)
	local v2 = 0

	for _, emitter in folder:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local emitDelay = emitter:GetAttribute("EmitDelay") or 0
		local v3 = emitDelay + emitter.Lifetime.Max / emitter.TimeScale

		if v2 < v3 then
			v2 = v3
		end

		local v4 = emitter
		task.delay(emitDelay, function()
			v4:Emit(v4:GetAttribute("EmitCount"))
		end)
	end

	return v2
end

function KyleUtil.SimilarColor(color: Color3, color2: Color3)
	local r = color.R
	local g = color.G
	local b = color.B
	local r2 = color2.R
	local g2 = color2.G
	local b2 = color2.B
	local v2 = r - r2
	local v3 = g - g2
	local v4 = b - b2
	return (math.sqrt(v2 ^ 2 + v3 ^ 2 + v4 ^ 2))
end

return KyleUtil