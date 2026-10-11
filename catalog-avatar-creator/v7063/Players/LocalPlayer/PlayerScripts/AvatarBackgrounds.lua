local LocalPlayer = game.Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
local images = {}
local scaleTypes = {}
local backgroundColor3s = {}
local backgroundTransparencies = {}
local v = {}

local function GetBackgroundInfo(avatarBackground)
	if v[avatarBackground] then
		return v[avatarBackground]
	end

	local child = game.ReplicatedStorage.InsertedBackgrounds:FindFirstChild((tostring(avatarBackground)))
	local imageId = child and child:GetAttribute("ImageId")
	local color = child and child:GetAttribute("Color")

	if not imageId then
		local success, result = pcall(function()
			return game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "InsertAvatarBackground",
				Id = avatarBackground
			})
		end)

		if success and result then
			imageId = result.ImageId
			color = result.Color
		end
	end

	local v2 = {
		Image = imageId and "rbxassetid://" .. imageId or `rbxthumb://type=Asset&id={avatarBackground}&w=420&h=420`,
		Color = color
	}
	v[avatarBackground] = v2
	return v2
end

local function UpdateBackground()
	for _, v2 in pairs(LocalPlayer.PlayerGui:QueryDescendants("ImageLabel")) do
		if
			not (string.find(v2.Image, "6998183803", 1, true) or string.find(v2.Image, "6998188538", 1, true))
			or v2:HasTag("AvatarBackground")
		then
			continue
		end

		images[v2] = v2.Image
		scaleTypes[v2] = v2.ScaleType
		backgroundColor3s[v2] = v2.BackgroundColor3
		backgroundTransparencies[v2] = v2.BackgroundTransparency
		v2:AddTag("AvatarBackground")
	end

	local avatarBackground = LocalPlayer:GetAttribute("AvatarBackground")
	local v2

	if avatarBackground then
		v2 = GetBackgroundInfo(avatarBackground) or nil
	end

	if LocalPlayer:GetAttribute("AvatarBackground") ~= avatarBackground then
		return
	end

	for _, v3 in pairs(CollectionService:GetTagged("AvatarBackground")) do
		if v2 then
			v3.Image = v2.Image
			v3.ScaleType = Enum.ScaleType.Crop
			v3.BackgroundColor3 = v2.Color or backgroundColor3s[v3] or v3.BackgroundColor3
			v3.BackgroundTransparency = v2.Color and 0 or backgroundTransparencies[v3] or v3.BackgroundTransparency
		else
			v3.Image = images[v3] or ""
			v3.ScaleType = scaleTypes[v3] or Enum.ScaleType.Stretch
			v3.BackgroundColor3 = backgroundColor3s[v3] or v3.BackgroundColor3
			v3.BackgroundTransparency = backgroundTransparencies[v3] or 1
		end
	end
end

LocalPlayer:GetAttributeChangedSignal("AvatarBackground"):Connect(UpdateBackground)
task.delay(5, UpdateBackground)