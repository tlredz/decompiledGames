local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LiveAdminConfig = require(ReplicatedStorage.Shared.LiveAdminConfig)
local View = require(script.Parent.View)
local Audio = require(script.Parent.Parent.Audio)
local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local tweenInfo2 = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local v = { Enum.ThumbnailSize.Size420x420, Enum.ThumbnailSize.Size352x352, Enum.ThumbnailSize.Size150x150 }
local v2 = nil
local v3 = {}
local v4 = {}

local function fetchHeadshot(adminUserId)
	if type(adminUserId) ~= "number" or adminUserId <= 0 then
		return ""
	end

	if v4[adminUserId] then
		return v4[adminUserId]
	end

	for _, v5 in v do
		local v6 = v5
		local success, result, v7 = pcall(function()
			return Players:GetUserThumbnailAsync(adminUserId, Enum.ThumbnailType.HeadShot, v6)
		end)

		if not (success and v7 and type(result) == "string" and result ~= "") then
			continue
		end

		v4[adminUserId] = result
		return result
	end

	return ""
end

local function remove(p, data)
	if v3[p] ~= data then
		return
	end

	v3[p] = nil

	if data.fade then
		data.fade:Cancel()
	end

	if data.enter then
		data.enter:Cancel()
	end

	data.root:Destroy()

	if not next(v3) then
		v2.gui.Enabled = false
	end
end

local Card = {}

function Card.clear()
	for k, v5 in v3 do
		remove(k, v5)
	end
end

function Card.hide(p)
	local v5 = v3[p]

	if v5 then
		remove(p, v5)
	end
end

function Card.update(data)
	local v5 = v3[data.id]

	if not v5 then
		return false
	end

	v5.setText(data.text, data.plainText, data.localization)
	return true
end

function Card.show(p, p2)
	if v3[p.id] then
		return
	end

	v2 = v2 or View()
	local row = v2.createRow(p)
	v3[p.id] = row
	v2.gui.Enabled = true
	row.scale.Scale = 1.12
	row.enter = TweenService:Create(row.scale, tweenInfo2, { Scale = 1 })
	row.enter:Play()
	Audio.play("Announcement")

	if not p2 then
		task.delay(LiveAdminConfig.MessageHoldSeconds - 0.2, function()
			if v3[p.id] ~= row then
				return
			end

			row.fade = TweenService:Create(row.group, tweenInfo, { GroupTransparency = 1 })
			row.fade:Play()
		end)
		task.delay(LiveAdminConfig.MessageHoldSeconds, function()
			remove(p.id, row)
		end)
	end

	task.spawn(function()
		local image = fetchHeadshot(p.adminUserId)

		if v3[p.id] == row then
			row.headshot.Image = image
		end
	end)
end

return Card