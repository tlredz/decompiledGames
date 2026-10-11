local colorsByColor = {
	[Color3.fromRGB(35, 37, 39)] = Color3.fromRGB(13, 14, 15),
	[Color3.fromRGB(52, 54, 56)] = Color3.fromRGB(24, 26, 28),
	[Color3.fromRGB(90, 93, 97)] = Color3.fromRGB(55, 56, 63)
}
local LocalPlayer = game.Players.LocalPlayer

for _, guiObject in pairs(LocalPlayer.PlayerGui:WaitForChild("CatalogGUI"):GetDescendants()) do
	if not guiObject:IsA("GuiObject") then
		continue
	end

	for k, backgroundColor in pairs(colorsByColor) do
		if guiObject.BackgroundColor3 == k then
			guiObject.BackgroundColor3 = backgroundColor
		end
	end
end