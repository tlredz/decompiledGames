local PlayerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local searchTrackingRemoteEvent = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("SearchTrackingRemoteEvent")

local function TrackSearchBox(searchBox, p: string, callback)
	local text = searchBox.Text
	searchBox.Focused:Connect(function()
		text = searchBox.Text
	end)
	searchBox.FocusLost:Connect(function()
		local text2 = searchBox.Text

		if text ~= text2 and string.gsub(text2, " ", "") ~= "" then
			if callback then
				searchTrackingRemoteEvent:FireServer(text2, p, callback())
			else
				searchTrackingRemoteEvent:FireServer(text2, p)
			end
		end
	end)
end

local catalog = PlayerGui:WaitForChild("CatalogGUI"):WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Catalog")
local categories = catalog:WaitForChild("Categories")

local function GetSelectedButtonName(instance)
	for _, button in pairs(instance:GetChildren()) do
		if button:IsA("GuiButton") and button:FindFirstChild("SelectedLine") and button.SelectedLine.Visible then
			return button.Name
		end
	end

	return nil
end

TrackSearchBox(catalog:WaitForChild("TopLeft"):WaitForChild("SearchBox"), "Catalog", function()
	return GetSelectedButtonName(categories.Main), (GetSelectedButtonName(categories.Sub))
end)
TrackSearchBox(
	PlayerGui:WaitForChild("CommunityOutfits"):WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("TopLeft"):WaitForChild("SearchBox"),
	"CommunityOutfits"
)