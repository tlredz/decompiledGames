local LocalPlayer = game.Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
game:GetService("HttpService")
local ContentProvider = game:GetService("ContentProvider")
local AvatarEditorService = game:GetService("AvatarEditorService")
require(game.ReplicatedStorage.CatalogModule)
local AssetButtonFactory = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory)
local randomItemsPicker = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("RandomItemsPicker")
local main = randomItemsPicker:WaitForChild("Main")
local flag = true
local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Circular, Enum.EasingDirection.Out)
local v = {
	"black",
	"white",
	"pink",
	"red",
	"blue",
	"headless",
	"brown",
	"korblox",
	"blonde",
	"green",
	"purple",
	"emo",
	"yellow",
	"cat",
	"rainbow",
	"mask",
	"preppy",
	"orange",
	"free",
	"y2k",
	"glasses",
	"cute",
	"happy",
	"anime",
	"bear",
	"christmas",
	"face",
	"hair",
	"halloween",
	"filter",
	"head",
	"boy",
	"bunny",
	"hat",
	"girl",
	"horns",
	"noob",
	"crown",
	"sad",
	"black hair",
	"blush",
	"eyes",
	"headphones",
	"dress",
	"sword",
	"short",
	"flower",
	"knife",
	"duck",
	"smile",
	"slender",
	"heart",
	"skirt",
	"jeans",
	"wings",
	"gold",
	"bow",
	"eye",
	"ears",
	"bangs",
	"cap",
	"baby",
	"brown hair",
	"pants",
	"grey",
	"shorts",
	"cow",
	"zombie",
	"tail",
	"dog",
	"ninja",
	"face",
	"fire",
	"kitty",
	"kawaii",
	"dominus",
	"roblox",
	"school"
}

function GetRandomItems()
	local catalogSearchParams = CatalogSearchParams.new()
	catalogSearchParams.SearchKeyword = v[math.random(1, #v)]
	pcall(function()
		catalogSearchParams.Limit = 120
	end)
	local currentPage = AvatarEditorService:SearchCatalog(catalogSearchParams):GetCurrentPage()
	local result = {}

	for _ = 1, 20 do
		local v2 = math.random(1, #currentPage)
		table.insert(result, currentPage[v2])
		table.remove(currentPage, v2)
	end

	return result
end

function ShowRandomItems()
	for _, v2 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v2:Destroy()
	end

	for _, child in pairs(main.Frames:GetChildren()) do
		if tonumber(child.Name) == nil then
			continue
		end

		local v2 = child
		task.defer(function()
			local v3 = GetRandomItems()
			local v4 = nil

			for k, v5 in pairs(v3) do
				v4 = AssetButtonFactory:CreateAsset(v5)
				v4.SizeConstraint = Enum.SizeConstraint.RelativeXX
				v4.Size = UDim2.new(1, 0, 1, 0)
				CollectionService:AddTag(v4, script:GetFullName())
				v4.Parent = v2.Items

				if k ~= #v3 then
					v4 = false
				end
			end

			task.defer(function()
				ContentProvider:PreloadAsync(v2.Items:GetChildren())
			end)
			v2.Items.Position = UDim2.new(0, 0, 0, 0)
			local v5 = v4.AbsolutePosition - v2.Items.AbsolutePosition
			TweenService:Create(v2.Items, tweenInfo, {
				Position = UDim2.new(0, 0, 0, -v5.Y)
			}):Play()
		end)
	end
end

main:WaitForChild("Spin").Activated:Connect(function()
	if flag then
		flag = false
		main.Spin.Visible = false
		ShowRandomItems()
		task.wait(tweenInfo.Time)
		flag = true
		main.Spin.Visible = true
	end
end)

function OnOpened()
	LocalPlayer.CameraMinZoomDistance = 5
end

function OnClosed()
	LocalPlayer.CameraMinZoomDistance = 0.5
end

local visible = false

function ToggleOpen(p)
	if p == nil then
		visible = not visible
	else
		visible = p
	end

	main.Visible = visible

	if visible then
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false, {}, true)
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(randomItemsPicker)
		OnOpened()
	else
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
		OnClosed()
	end
end

task.defer(function()
	local randomItems = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBar"):WaitForChild("DropdownMenu"):WaitForChild("List"):WaitForChild(
		"RandomItems",
		5
	)

	if not randomItems then
		return
	end

	randomItems.Activated:Connect(function()
		ToggleOpen()
	end)
end)
main.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)
game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if p ~= randomItemsPicker and visible then
		ToggleOpen(false)
	end
end)