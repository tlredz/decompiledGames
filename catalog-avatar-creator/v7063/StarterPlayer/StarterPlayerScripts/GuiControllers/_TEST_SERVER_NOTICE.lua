local TEST_SERVER_NOTICE = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("_TEST_SERVER_NOTICE")
local Main = TEST_SERVER_NOTICE:WaitForChild("Main")
local v

if game.PlaceId == 7061415250 then
	local RunService = game:GetService("RunService")
	v = not RunService:IsStudio()
else
	v = false
end

local function GoToMainServer()
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Teleporting to Catalog Avatar Creator..")
	local TeleportService = game:GetService("TeleportService")
	TeleportService:Teleport(7041939546, game.Players.LocalPlayer, { CameFromTestServer = true })
end

TEST_SERVER_NOTICE.Enabled = false
Main.Visible = false

if v then
	local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
	ModalPrompt.Prompt({
		Title = "Test Server",
		Text = "You are entering the <b>test server</b> of Catalog Avatar Creator, which may have bugs or errors.",
		Buttons = {
			{ Text = "Return to Main Game", Style = "Secondary", OnClick = GoToMainServer },
			{ Text = "Proceed", Style = "Primary" }
		}
	})
end