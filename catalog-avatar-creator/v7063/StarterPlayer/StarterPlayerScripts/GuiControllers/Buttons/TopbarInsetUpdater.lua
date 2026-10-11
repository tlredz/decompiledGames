local GuiService = game:GetService("GuiService")
local buttons = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons")
local v = { buttons:WaitForChild("TopBar"), buttons:WaitForChild("TopBarAlignedRight") }

local function UpdateInsets()
	local topbarInset = GuiService.TopbarInset
	local min = topbarInset.Min
	local _max = topbarInset.Max
	local width = topbarInset.Width
	local height = topbarInset.Height
	local v2 = topbarInset.Height == 36 and 4 or 18

	for _, v3 in pairs(v) do
		v3.Size = UDim2.fromOffset(width, height)
		v3.Position = UDim2.fromOffset(min.X, min.Y)
		v3:SetAttribute("BasePosition", v3.Position)
		v3.UIPadding.PaddingTop = UDim.new(0, v2)
	end
end

GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(UpdateInsets)
UpdateInsets()