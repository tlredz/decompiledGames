local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Place = require(ReplicatedStorage.Content.Place)

if Place.ExperienceType ~= "Staging" then
	script.Parent:Destroy()
	return
end

local UserId = game.Players.LocalPlayer.UserId
game:GetService("GroupService")
local rankInGroup = game.Players.LocalPlayer:GetRankInGroup(17264167)

if table.find({
	84197679,
	4437124319,
	1509431367,
	542392270,
	972936143,
	893610805,
	103880779,
	172697172,
	451148296,
	707412972,
	139116106,
	225451353,
	1391703438,
	919166504,
	1750401418,
	428437834,
	586299670,
	199592047,
	197807548,
	39193858,
	7313388421,
	2475164598,
	411706819,
	499087387,
	58931180,
	6095914916,
	157185256
}, UserId) then
	return
end

if rankInGroup < 253 then
	for _ = 1, 200 do
		local clone = script.TextLabel:Clone()
		clone.Parent = script.Parent.Frame
		clone.Text = UserId
	end
end