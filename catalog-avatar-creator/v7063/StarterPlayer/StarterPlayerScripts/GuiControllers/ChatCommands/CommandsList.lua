local LocalPlayer = game.Players.LocalPlayer
return {
	{ SectionName = "✨ Avatar" },
	{
		Command = { "character <username>", "char <username>" },
		Description = "Changes your character into the specified user"
	},
	{
		Command = { "reset avatar", "reset" },
		Description = "Resets you back to your Roblox profile avatar"
	},
	{
		Command = { "reference", "ref" },
		Description = "Displays your avatar reference"
	},
	{ Command = "headless", Description = "Toggles Headless Head" },
	{ Command = "bodyless", Description = "Toggles Body Visibility (visible to you only)" },
	{ Command = "sshf", Description = "Toggles Super Super Happy Face" },
	{ Command = "korblox", Description = "Toggle Korblox Right Leg" },
	{ Command = "korblox2", Description = "Toggles Korblox Left Leg" },
	{ Command = "r6", Description = "Turns your character into R6" },
	{ Command = "r15", Description = "Turns your character into R15" },
	{
		Command = { "refresh", "refresh avatar" },
		Description = "Reloads your character. Use when glitched."
	},
	{ Command = "outfit <outfit_code>", Description = "Loads the specified Community Outfit Code" },
	{ SectionName = "✨ Tools" },
	{
		Command = { "clone" },
		Description = "Gives you the clone tool! "
	},
	{
		Command = { "prop" },
		Description = "Gives you the prop creation tool!"
	},
	{ SectionName = "✨ Player" },
	{ Command = "speed <number>", Description = "Changes your character's walk speed" },
	{
		Command = { "size <number>", "scale <number>" },
		Description = "Changes your character's size. Use a Private Server for uncapped sizes!"
	},
	{ Command = "sit", Description = "Makes your character sit down" },
	{
		Command = "sync [player_name]",
		Description = "Sync emotes with the specified player, or the nearest person to you"
	},
	{ Command = "hide <player_name>", Description = "Hides the specified player" },
	{ Command = "unhide all", Description = "Unhides all players" },
	{ Command = "pose", Description = "Opens the pose editor" },
	{ Command = "self", Description = "View yourself" },
	{ SectionName = "✨ Subscription" },
	{
		Command = { "fire [color]" },
		Description = "Toggles fire on your character. Colour can be \"red\", \"blue\", \"green\", etc, or be a hex code."
	},
	{
		Command = { "sparkles [color]" },
		Description = "Toggles sparkles on your character. Colour can be \"red\", \"blue\", \"green\", etc, or be a hex code."
	},
	{
		Command = { "smoke [color]" },
		Description = "Toggles smoke on your character. Colour can be \"red\", \"blue\", \"green\", etc, or be a hex code."
	},
	{
		Command = { "bonk hammer", "bonk" },
		Description = "Gives you a BONK! Hammer tool"
	},
	{
		Command = { "rainbow theme" },
		Description = "Toggles Rainbow Star Mode for the UI"
	},
	{ SectionName = "✨ Menus" },
	{
		Command = { "save" },
		Description = "Saves your Outfit to Roblox"
	},
	{
		Command = { "purchase", "buy" },
		Description = "Purchase your Outfit"
	},
	{
		Command = { "glass theme", "glassify" },
		Description = "Toggles Glass Mode in Catalog"
	},
	{
		Command = { "friends" },
		Description = "Browse through your friend's avatars!"
	},
	{
		Command = { "leaderboard" },
		Description = "Toggles the player list/leaderboard"
	},
	{ SectionName = "✨ Camera" },
	{
		Command = { "new camera", "new cam" },
		Description = "Saves your current camera position"
	},
	{
		Command = { "camera <number>", "cam <number>" },
		Description = "Takes you to your specified camera position"
	},
	{
		Command = { "reset camera", "exit camera" },
		Description = "Resets your camera (back to your character)"
	},
	{ SectionName = "✨ Server" },
	{
		Command = { "private server", "vip server" },
		Description = "Teleports you to a private server, which NOBODY else can join!"
	},
	{ Command = "public server", Description = "Teleports you back into a normal public server" },
	{ Command = "main", Description = "Teleports you to the main game" },
	{ Command = "test", Description = "Teleports you to the test server (not recommended)." },
	{ Command = "voice", Description = "Teleports you to a Voice Chat server (requires Roblox VC)" },
	{
		Command = { "lock server", "lock" },
		Description = "Locks your Private Server, so that no new players can join."
	},
	{
		Command = { "unlock server", "unlock" },
		Description = "Unlocks your Private Server"
	},
	{
		Command = "kick <player_name>",
		Description = "Kicks the specified player out of your Private Server. You can also click on them and then click Kick Player."
	},
	{ SectionName = "✨ Fashion Shows [Private Servers]" },
	{
		Command = "contest",
		Description = "Forces people to make their own avatars in your Private Server. Use this for fashion shows!"
	},
	{
		Command = { "reset all", "reset others" },
		Description = "Resets everyone to the default avatar"
	},
	{
		Command = { "lock server", "lock" },
		Description = "Locks your Private Server, so that no new players can join."
	},
	{
		Command = { "unlock server", "unlock" },
		Description = "Unlocks your Private Server"
	},
	{
		Command = "kick <player_name>",
		Description = "Kicks the specified player out of your Private Server. You can also click on them and then click Kick Player."
	},
	{ SectionName = "✨ Misc" },
	{
		Command = { "props" },
		Description = "Gives you the prop creation tool!"
	},
	{
		Command = "recover",
		Description = "Attempts to recover your recently deleted saved outfits. (must be in your Private server)"
	},
	{ Command = "fps", Description = "Toggles FPS Label" },
	{ Command = "version", Description = "Toggles Place Version Label" },
	{ Command = "clear", Description = "Clears the Roblox chat" },
	{
		Command = "portrait",
		Description = "Enables portrait mode for mobile users (not recommended)"
	},
	{
		Command = "glitch [intensity]",
		Description = "Glitches your avatar. Intensity can be any number between 50,000 and 10,000,000."
	},
	{ Command = "unglitch", Description = "Unglitches your avatar" },
	{
		Command = { "whitelisted gears", "all gear" },
		Description = "Equips all gears that are whitelisted for use in public servers"
	},
	{
		Command = "merch store",
		Description = "Opens the CAC Merch store. Purchasing may be restricted to 13+, US only."
	},
	{ SectionName = "🔨 Developer" },
	{
		Command = "shirt <decal id>",
		Description = "Lets you test out a Shirt Template decal on your avatar"
	},
	{
		Command = "pants <decal id>",
		Description = "Lets you test out a Pants Template decal on your avatar"
	},
	{
		Command = { "export" },
		Description = "Exports your current outfit into your Roblox Inventory as a Package [Roblox unfortunately broke this]"
	},
	{
		Command = { "sales", "ugc tracker" },
		Description = "Check the sales count for ALL of your UGC Items & Bundles!"
	},
	{
		Command = "playtime <username>",
		Description = "Gets the total play time for the specified user"
	},
	{
		SectionName = "🔨 Staff",
		AccessFilter = function()
			return LocalPlayer:GetAttribute("Moderator")
		end
	},
	{
		Command = "toggle mod uis",
		Description = "Hide moderator button",
		AccessFilter = function()
			return LocalPlayer:GetAttribute("Moderator")
		end
	},
	{
		Command = "banland",
		Description = "Teleports you to banland",
		AccessFilter = function()
			return LocalPlayer:GetAttribute("Moderator")
		end
	},
	{
		Command = "purchases <username>",
		Description = "Loads the specified userId's purchase log",
		AccessFilter = function()
			return LocalPlayer:GetAttribute("Moderator")
		end
	},
	{
		Command = "report <assetId>",
		Description = "Reports an asset id to Roblox. Preview and confirm the asset to report on the bottom right pop-up.",
		AccessFilter = function()
			return LocalPlayer:GetAttribute("Moderator")
		end
	},
	{
		Command = "report shirt",
		Description = "Reports your currently equipped shirt to Roblox. Preview and confirm the asset on the bottom right pop-up.",
		AccessFilter = function()
			return LocalPlayer:GetAttribute("Moderator")
		end
	},
	{
		Command = "report pants",
		Description = "Reports your currently equipped pants to Roblox. Preview and confirm the asset on the bottom right pop-up.",
		AccessFilter = function()
			return LocalPlayer:GetAttribute("Moderator")
		end
	},
	{
		Command = "report tshirt",
		Description = "Reports your currently equipped T-Shirt to Roblox. Preview and confirm the asset on the bottom right pop-up.",
		AccessFilter = function()
			return LocalPlayer:GetAttribute("Moderator")
		end
	},
	{
		Command = "print clicked",
		Description = "Prints clicked Community Outfit & Asset Ids.",
		AccessFilter = function()
			return LocalPlayer:GetAttribute("Moderator")
		end
	},
	{
		Command = "css",
		Description = "Catalog Screenshot Generator for Game Icons",
		AccessFilter = function()
			return LocalPlayer:GetAttribute("Moderator")
		end
	},
	{
		Command = "css clear",
		Description = "Clears Clicked Items History",
		AccessFilter = function()
			return LocalPlayer:GetAttribute("Moderator")
		end
	},
	{
		Command = "delete items",
		Description = "Enabkes item deletion mode. Middle click on an asset button to hide it from your screen.",
		AccessFilter = function()
			return LocalPlayer:GetAttribute("Moderator")
		end
	},
	{
		Command = { "live transactions", "live" },
		Description = "View Live Transactions Feed",
		AccessFilter = function()
			return LocalPlayer:GetAttribute("Moderator")
		end
	}
}