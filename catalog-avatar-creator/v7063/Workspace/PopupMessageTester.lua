local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

if not RunService:IsStudio() then
	return
end

local v = {
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Invalid colour code.",
		Duration = nil,
		Source = "ReplicatedFirst.UIComponents.GradientColourPickerWithLightnessSlider:172"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You did not enter a number.",
		Duration = nil,
		Source = "ReplicatedFirst.UIComponents.Sliders:162"
	},
	{
		Message = "&lt;VAR&gt;",
		Duration = nil,
		Source = "ReplicatedStorage.Assets.Tools.CameraTool.CameraToolClient:31"
	},
	{
		Message = "Public servers have a max accessory limit of &lt;VAR&gt;.",
		Duration = nil,
		Source = "ReplicatedStorage.CatalogModule:52"
	},
	{
		Message = "Item removed from recents.",
		Duration = 1.5,
		Source = "ReplicatedStorage.CatalogModule.AssetButtonFactory:400"
	},
	{
		Message = "Reporting asset...",
		Duration = nil,
		Source = "ReplicatedStorage.CatalogModule.AssetButtonFactory:515"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> An error occurred whilst trying to report this asset. Please try again.",
		Duration = nil,
		Source = "ReplicatedStorage.CatalogModule.AssetButtonFactory:524"
	},
	{
		Message = "Removed from favorites.",
		Duration = nil,
		Source = "ReplicatedStorage.CatalogModule.AssetButtonFactory:820"
	},
	{
		Message = "Added to favorites!",
		Duration = nil,
		Source = "ReplicatedStorage.CatalogModule.AssetButtonFactory:823"
	},
	{
		Message = "Item removed from recents",
		Duration = 1.5,
		Source = "ReplicatedStorage.CatalogModule.AssetButtonFactory:1726"
	},
	{
		Message = "No player named '&lt;VAR&gt;' was found.",
		Duration = nil,
		Source = "ReplicatedStorage.CatalogModule.EmoteHandler:303"
	},
	{
		Message = "&lt;VAR&gt; is not playing an emote.",
		Duration = nil,
		Source = "ReplicatedStorage.CatalogModule.EmoteHandler:305"
	},
	{
		Message = "Nobody near you is playing an emote.",
		Duration = nil,
		Source = "ReplicatedStorage.CatalogModule.EmoteHandler:314"
	},
	{
		Message = "You are now bypassing the outfits blacklist.",
		Duration = nil,
		Source = "ReplicatedStorage.CatalogModule.ItemBlacklistModule:61"
	},
	{
		Message = "Blacklist has been re-enabled.",
		Duration = nil,
		Source = "ReplicatedStorage.CatalogModule.ItemBlacklistModule:61"
	},
	{
		Message = "Successfully Hidden: &lt;VAR&gt;",
		Duration = nil,
		Source = "ReplicatedStorage.Modules.HiddenPlayersService:127"
	},
	{
		Message = "Sorry, nobody named \"&lt;VAR&gt;\" was found.",
		Duration = nil,
		Source = "ReplicatedStorage.Modules.HiddenPlayersService:129"
	},
	{
		Message = "All players are now visible.",
		Duration = 2,
		Source = "ReplicatedStorage.Modules.HiddenPlayersService:140"
	},
	{
		Message = "Successfully Unhidden: &lt;VAR&gt;",
		Duration = nil,
		Source = "ReplicatedStorage.Modules.HiddenPlayersService:153"
	},
	{
		Message = "Loaded page &lt;VAR&gt;/&lt;VAR&gt;",
		Duration = 2,
		Source = "ServerScriptService.Analytics.SearchTracking:175"
	},
	{
		Message = "<font color=\"#ff0000\">[Warning]:</font> This emote has been blacklisted.",
		Duration = nil,
		Source = "ServerScriptService.CatalogGuiScript:283"
	},
	{
		Message = "Sorry, that gear has been disabled in public servers.",
		Duration = nil,
		Source = "ServerScriptService.CatalogGuiScript:661"
	},
	{
		Message = "Gear removed from backpack",
		Duration = nil,
		Source = "ServerScriptService.CatalogGuiScript:675"
	},
	{
		Message = "Gear added to backpack",
		Duration = nil,
		Source = "ServerScriptService.CatalogGuiScript:768"
	},
	{
		Message = "Your favorite items have been removed.",
		Duration = 7,
		Source = "ServerScriptService.CatalogGuiScript:807"
	},
	{
		Message = "Importing your Roblox Favorites.. Please wait.",
		Duration = nil,
		Source = "ServerScriptService.CatalogGuiScript:814"
	},
	{
		Message = "Import in progress.. Please wait.",
		Duration = nil,
		Source = "ServerScriptService.CatalogGuiScript:816"
	},
	{
		Message = "Your Favorites have already been Imported! View the \"Favorites\" tab in the Catalog.",
		Duration = nil,
		Source = "ServerScriptService.CatalogGuiScript:819"
	},
	{
		Message = "Successfully imported favorite &lt;VAR&gt; (Page &lt;VAR&gt;)",
		Duration = nil,
		Source = "ServerScriptService.CatalogGuiScript:869"
	},
	{
		Message = "Successfully imported favorite &lt;VAR&gt;",
		Duration = nil,
		Source = "ServerScriptService.CatalogGuiScript:869"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Failed to import favorite &lt;VAR&gt; from page &lt;VAR&gt; onwards.",
		Duration = nil,
		Source = "ServerScriptService.CatalogGuiScript:872"
	},
	{
		Message = "Successfully Imported &lt;VAR&gt; Favorite Items!",
		Duration = 8,
		Source = "ServerScriptService.CatalogGuiScript:973"
	},
	{
		Message = "You need to do something in order to unlock this item.",
		Duration = nil,
		Source = "ServerScriptService.CatalogGuiScript:1001"
	},
	{
		Message = "Slow down! You are wearing outfits too fast.",
		Duration = nil,
		Source = "ServerScriptService.CommunityOutfitsV2:516"
	},
	{
		Message = "<font color=\"#ff0000\">[Cooldown]:</font> You are submitting reports too fast. Please wait &lt;VAR&gt; seconds before reporting another outfit.",
		Duration = nil,
		Source = "ServerScriptService.CommunityOutfitsV2:762"
	},
	{
		Message = "<font color=\"#ffaa00\">[Cooldown]</font> Please wait &lt;VAR&gt; seconds before generating another outfit code.",
		Duration = nil,
		Source = "ServerScriptService.CommunityOutfitsV2:829"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Please delete some outfits, or else your data will not be saved. (You are &lt;VAR&gt; outfit&lt;VAR&gt; over the data limit.)",
		Duration = 15,
		Source = "ServerScriptService.HumanoidDescriptionService:1475"
	},
	{
		Message = "<font color=\"#ff0000\">[WARNING]:</font> Your Saved Outfits datastore has exceeded maximum capacity. Your outfits have not been saved.",
		Duration = 15,
		Source = "ServerScriptService.HumanoidDescriptionService:1476"
	},
	{
		Message = "Waiting for your previous outfit save to finish..",
		Duration = nil,
		Source = "ServerScriptService.HumanoidDescriptionService:1568"
	},
	{
		Message = "Save success! Loading outfits..",
		Duration = nil,
		Source = "ServerScriptService.HumanoidDescriptionService:1573"
	},
	{
		Message = "Your account must be &lt;VAR&gt; days old!",
		Duration = nil,
		Source = "ServerScriptService.Integrations.OutfitTransferCollabs:66"
	},
	{
		Message = "You must join the <b>Quataun</b> and <b>Catalog Avatar Creator</b> groups to use this feature!",
		Duration = nil,
		Source = "ServerScriptService.Integrations.OutfitTransferCollabs:68"
	},
	{
		Message = "Too much accessories equipped.",
		Duration = nil,
		Source = "ServerScriptService.Integrations.OutfitTransferCollabs:77"
	},
	{
		Message = "Teleporting..",
		Duration = 5,
		Source = "ServerScriptService.Integrations.OutfitTransferCollabs:108"
	},
	{
		Message = "<font color=\"#ff0000\">[Warning]:</font> Inappropriate avatar detected.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.BlacklistedItemCombos.BlacklistedItemCombos:174"
	},
	{
		Message = "&lt;VAR&gt; &lt;VAR&gt;",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.BlacklistedItemCombos.BlacklistedItemCombosClient.BlacklistedItemCombosClientLocalScript:52"
	},
	{
		Message = "Joining &lt;VAR&gt;'s Server..",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:789"
	},
	{
		Message = "Unable to join &lt;VAR&gt;.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:812"
	},
	{
		Message = "<font color=\"#ff0000\">[Moderator Warning]:</font> &lt;VAR&gt;",
		Duration = 15,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:824"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> &lt;VAR&gt; has been warned successfully.",
		Duration = 2,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:829"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> &lt;VAR&gt; is not in the server.",
		Duration = 3,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:839"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> &lt;VAR&gt; has been kicked from the server.",
		Duration = 2,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:881"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> &lt;VAR&gt; has been banned successfully.",
		Duration = 2,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:921"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You do not have sufficient permissions to IP-ban players.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:953"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> &lt;VAR&gt; has been IP-banned successfully.",
		Duration = 3,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:983"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Failed to IP-ban &lt;VAR&gt; after &lt;VAR&gt; attempts.",
		Duration = 5,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:991"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> &lt;VAR&gt; has been unbanned successfully.",
		Duration = 3,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:1028"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Failed to remove IP-ban from &lt;VAR&gt;. If they were IP banned then their ban has not been removed.",
		Duration = 3,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:1042"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> &lt;VAR&gt;'s ban has been appealed ",
		Duration = 3,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:1080"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> @&lt;VAR&gt; does not have a ban that you can reduce. For IP Bans, please Unban instead.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:1128"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> &lt;VAR&gt;'s ban has been reduced.",
		Duration = 3,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:1135"
	},
	{
		Message = "<font color=\"#ff0000\">[WARNING]:</font> Your avatar has been reset. Reason: &lt;VAR&gt;",
		Duration = 10,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:1178"
	},
	{
		Message = "<font color=\"#ff0000\">[WARNING]:</font> Your avatar has been reset. Reason: N/A",
		Duration = 10,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:1178"
	},
	{
		Message = "&lt;VAR&gt;'s Avatar has been reset successfully.",
		Duration = 2,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:1184"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Selected player is no longer in this server.",
		Duration = 3,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:1212"
	},
	{
		Message = "<font color=\"#ff0000\">[Warning]:</font> Do not use inappropriate exploits.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel:1278"
	},
	{
		Message = "Reporting Asset..",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModClientScripts.ReportAssetChatCommandLocalScript:15"
	},
	{
		Message = "No shirt is currently equipped.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModClientScripts.ReportAssetChatCommandLocalScript:64"
	},
	{
		Message = "No pants are currently equipped.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModClientScripts.ReportAssetChatCommandLocalScript:77"
	},
	{
		Message = "No T-Shirt is currently equipped.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModClientScripts.ReportAssetChatCommandLocalScript:90"
	},
	{
		Message = "This outfit was last updated over 60 days ago, so you do not need to punish the uploader.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.CommunityOutfitsModerationReviewSystem.CommunityOutfitsModerationReviewLocalScript:128"
	},
	{
		Message = "This report has been claimed by another moderator.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.CommunityOutfitsModerationReviewSystem.CommunityOutfitsModerationReviewLocalScript:226"
	},
	{
		Message = "Banning outfit...",
		Duration = 1,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.CommunityOutfitsModerationReviewSystem.CommunityOutfitsModerationReviewLocalScript:273"
	},
	{
		Message = "<font color=\"#00ff00\">[Banned]:</font> Outfit has been banned successfully, and will no longer be discoverable.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.CommunityOutfitsModerationReviewSystem.CommunityOutfitsModerationReviewLocalScript:284"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> There was an error whilst banning this outfit. Please try again in 3 seconds.",
		Duration = 3,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.CommunityOutfitsModerationReviewSystem.CommunityOutfitsModerationReviewLocalScript:287"
	},
	{
		Message = "This outfit has already been approved by &lt;VAR&gt;",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.CommunityOutfitsModerationReviewSystem.CommunityOutfitsModerationReviewLocalScript:298"
	},
	{
		Message = "Approving outfit...",
		Duration = 1,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.CommunityOutfitsModerationReviewSystem.CommunityOutfitsModerationReviewLocalScript:318"
	},
	{
		Message = "<font color=\"#00ff00\">[Approved]:</font> Outfit has been approved successfully!",
		Duration = 2,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.CommunityOutfitsModerationReviewSystem.CommunityOutfitsModerationReviewLocalScript:328"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> There was an error whilst approving this outfit. Please try again in 3 seconds.",
		Duration = 3,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.CommunityOutfitsModerationReviewSystem.CommunityOutfitsModerationReviewLocalScript:331"
	},
	{
		Message = "Renaming outfit..",
		Duration = 1,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.CommunityOutfitsModerationReviewSystem.CommunityOutfitsModerationReviewLocalScript:365"
	},
	{
		Message = "<font color=\"#ffaa00\">[Success]:</font> Outfit has been renamed to \"&lt;VAR&gt;\" successfully. You may now approve it if it follows all other guidelines.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.CommunityOutfitsModerationReviewSystem.CommunityOutfitsModerationReviewLocalScript:375"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> There was an error renaming this outfit. Please try again in 3 seconds.",
		Duration = 3,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.CommunityOutfitsModerationReviewSystem.CommunityOutfitsModerationReviewLocalScript:378"
	},
	{
		Message = "Error loading more outfits, please try again. Status Code: &lt;VAR&gt;",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.CommunityOutfitsModerationReviewSystem.CommunityOutfitsModerationReviewLocalScript:469"
	},
	{
		Message = "No modlogs were found.",
		Duration = 4,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationLogs.Handler.ModLogs:53"
	},
	{
		Message = "&lt;VAR&gt; has a total play time of &lt;VAR&gt;",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.InfoActions:49"
	},
	{
		Message = "&lt;VAR&gt; has not played Catalog Avatar Creator yet.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.InfoActions:51"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> &lt;VAR&gt;",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.InfoActions:54"
	},
	{
		Message = "Error fetching UserId, please try again.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.InfoActions:57"
	},
	{
		Message = "Invalid username!",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.InfoActions:73"
	},
	{
		Message = "This user has no past moderation history.",
		Duration = 1,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.InfoActions.ModerationHistory:82"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Player is not in-game!",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.MiscActions:24"
	},
	{
		Message = "⚠ \"Unban\" is for removing false bans, and awards no mod stats. For ban appeals, use the \"Ban Appeal\" option instead.",
		Duration = 7.5,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.ModerationActions:66"
	},
	{
		Message = "Failed to fetch user. Please try again.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.ModerationActions:76"
	},
	{
		Message = "You must select a reason before proceeding.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.ModerationActions:105"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Invalid punishment duration!",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.ModerationActions:114"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Duration must be greater than 0 days for this action.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.ModerationActions:118"
	},
	{
		Message = "This panel was opened from a different player's report. Open the mod panel directly to moderate this player.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.ModerationActions:148"
	},
	{
		Message = "The moderation action was rejected.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.ModerationPanel.ModerationPanelLocalScript.ModerationActions:163"
	},
	{
		Message = "This player report is now being handled by another moderator.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:706"
	},
	{
		Message = "The report group could not be resolved.",
		Duration = 2,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:830"
	},
	{
		Message = "This report could not be claimed.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:873"
	},
	{
		Message = "✅ No action has been taken.",
		Duration = 2,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:930"
	},
	{
		Message = "This user has no Community Outfits to view.",
		Duration = 1,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:989"
	},
	{
		Message = "This player could not be claimed.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:1043"
	},
	{
		Message = "⚠ &lt;VAR&gt; succeeded, but the related reports could not be resolved: &lt;VAR&gt; Select Punish Player again to retry report resolution without repeating the punishment.",
		Duration = 5,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:1083"
	},
	{
		Message = "✅ &lt;VAR&gt; succeeded and the player's related reports were dismissed.",
		Duration = 2,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:1095"
	},
	{
		Message = "✅ Dismissed &lt;VAR&gt; selected report&lt;VAR&gt;.",
		Duration = 2,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:1654"
	},
	{
		Message = "⚠ This is suspected to be a false report.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:1765"
	},
	{
		Message = "⚠ This is suspected to be an exploiter report.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:1776"
	},
	{
		Message = "This report took place in a private server owned by &lt;VAR&gt;.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:1790"
	},
	{
		Message = "AI Moderation Result: &lt;VAR&gt; &lt;VAR&gt;",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:1811"
	},
	{
		Message = "This player report could not be checked.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:1882"
	},
	{
		Message = "This player report is currently being handled by another moderator.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:1893"
	},
	{
		Message = "This player is being handled by another moderator.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.PlayerReportSystemGUI.PlayerReportSystemGUILocalScript:2842"
	},
	{
		Message = "Loading &lt;VAR&gt;'s Outfits..",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.SavedOutfitsLoaderForMods.LocalScript:104"
	},
	{
		Message = "This user has no saved outfits.",
		Duration = 1,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.SavedOutfitsLoaderForMods.LocalScript:113"
	},
	{
		Message = "&lt;VAR&gt; has &lt;VAR&gt; outfits.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.SavedOutfitsLoaderForMods.LocalScript:122"
	},
	{
		Message = "All outfits have now been loaded!",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.ModeratorPanel.ModGUIs.SavedOutfitsLoaderForMods.LocalScript:144"
	},
	{
		Message = "<font color=\"#ff0000\">[Avatar Reset]:</font> Inappropriate avatar was detected.",
		Duration = nil,
		Source = "ServerScriptService.ModerationSystem.PlayerReportSystem.AIAvatarReview:153"
	},
	{
		Message = "<font color=\"#ff0000\">[Warning]:</font> Do not spam equip tools.",
		Duration = 5,
		Source = "ServerScriptService.Other.AntiToolSpam:19"
	},
	{
		Message = "Prop Generator removed from your backpack",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:140"
	},
	{
		Message = "Prop Generator added to your backpack!",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:145"
	},
	{
		Message = "Teleporting to private server..",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:152"
	},
	{
		Message = "Teleporting to public server..",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:160"
	},
	{
		Message = "Teleporting to test server..",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:169"
	},
	{
		Message = "Teleporting to main server..",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:180"
	},
	{
		Message = "Teleporting to a voice chat server..",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:192"
	},
	{
		Message = "You do not have Roblox Voice Chat enabled!",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:196"
	},
	{
		Message = "Invalid username provided.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:280"
	},
	{
		Message = "You did not provide a username!",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:283"
	},
	{
		Message = "Please wait before refreshing again.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:299"
	},
	{
		Message = "Successfully reloaded avatar.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:305"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Please wait 2s before checking sales again.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:314"
	},
	{
		Message = "&lt;VAR&gt; has &lt;VAR&gt; in-game sales.",
		Duration = 5,
		Source = "ServerScriptService.Other.ChatCommands:345"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You do not have permission to view the sales for this item.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:347"
	},
	{
		Message = "&lt;VAR&gt; &lt;VAR&gt; been kicked from the server.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:397"
	},
	{
		Message = "You can only use this chat command in your own Private Server!",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:399"
	},
	{
		Message = "<font color=\"#ff0000\">[🔒 Locked]:</font> This server has been locked. No new players can join.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:408"
	},
	{
		Message = "<font color=\"#00ff00\">[🔓 Unlocked]:</font> This server has been unlocked.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:410"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You can only use this chat command in your own Private Server!",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:419"
	},
	{
		Message = "Slow down! You are using this chat command too fast.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:442"
	},
	{
		Message = "You can use the BONK! hammer tool to eliminate people, and use the /lock command to lock the server.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:496"
	},
	{
		Message = "Outfit Contest mode has been enabled. Players are now forced to create their own avatars.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:497"
	},
	{
		Message = "Outfit Contest mode has been disabled.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:499"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You must be in your own Private Server to use this command!",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:502"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Ragdolling requires an R15 avatar.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:722"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Size must be a number greater than 0.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:769"
	},
	{
		Message = "Character size is capped in public servers. Join a Private Server (\"/vip server\") for uncapped sizes!",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:806"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Provide a size, e.g. \"/size 1.2\". Use \"/size 1\" to go back to normal.",
		Duration = nil,
		Source = "ServerScriptService.Other.ChatCommands:818"
	},
	{
		Message = "Updating Server...",
		Duration = nil,
		Source = "ServerScriptService.Other.MessagingService.MessagingServiceShutdownServer:6"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You are exporting too fast. Please wait &lt;VAR&gt; second&lt;VAR&gt; before exporting again.",
		Duration = nil,
		Source = "ServerScriptService.Other.OutfitExportingV2:21"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Outfit exporting failed due to Roblox Error (&lt;VAR&gt;)",
		Duration = nil,
		Source = "ServerScriptService.Other.OutfitExportingV2:77"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> Your outfit has been exported successfully!",
		Duration = nil,
		Source = "ServerScriptService.Other.OutfitExportingV2:101"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Outfit exporting failed (&lt;VAR&gt;)",
		Duration = nil,
		Source = "ServerScriptService.Other.OutfitExportingV2:103"
	},
	{
		Message = "You can only like one outfit every &lt;VAR&gt; seconds.",
		Duration = nil,
		Source = "ServerScriptService.Other.OutfitLiking:44"
	},
	{
		Message = "&lt;VAR&gt; has left the game.",
		Duration = nil,
		Source = "ServerScriptService.Other.OutfitLiking:52"
	},
	{
		Message = "Sorry, there was an error whilst liking this outfit.",
		Duration = nil,
		Source = "ServerScriptService.Other.OutfitLiking:63"
	},
	{
		Message = "You have already liked &lt;VAR&gt;'s Outfit recently!",
		Duration = nil,
		Source = "ServerScriptService.Other.OutfitLiking:65"
	},
	{
		Message = "<font color=\"#00ff00\">[Referral Reward 🎁]:</font> Thanks for inviting &lt;VAR&gt;! Enjoy this BONK! Hammer gift!",
		Duration = nil,
		Source = "ServerScriptService.Other.ReferralReward:22"
	},
	{
		Message = "Gears are <font color=\"#ffaa00\">&lt;VAR&gt;</font> in this private server. You can change this in Settings > General.",
		Duration = nil,
		Source = "ServerScriptService.Other.SettingsEventsAndSaving:54"
	},
	{
		Message = "The private server owner has <font color=\"#ffaa00\">&lt;VAR&gt;</font> gears.",
		Duration = nil,
		Source = "ServerScriptService.Other.SettingsEventsAndSaving:56"
	},
	{
		Message = "This setting will only work inside of your own private server.",
		Duration = nil,
		Source = "ServerScriptService.Other.SettingsEventsAndSaving:60"
	},
	{
		Message = "Join a private server to use this feature!",
		Duration = nil,
		Source = "ServerScriptService.Other.SettingsEventsAndSaving:65"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Nice try noob.",
		Duration = nil,
		Source = "ServerScriptService.Other.VIPServerCustomBuildsManager:48"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Illegal Object.",
		Duration = nil,
		Source = "ServerScriptService.Other.VIPServerCustomBuildsManager:51"
	},
	{
		Message = "Successfully renamed outfit to \"&lt;VAR&gt;\"",
		Duration = nil,
		Source = "ServerScriptService.SavedOutfits:276"
	},
	{
		Message = "Outfit has been favorited!",
		Duration = nil,
		Source = "ServerScriptService.SavedOutfits:293"
	},
	{
		Message = "Outfit removed from favorites.",
		Duration = nil,
		Source = "ServerScriptService.SavedOutfits:296"
	},
	{
		Message = "Legacy effects applied. These may break if you update your avatar.",
		Duration = nil,
		Source = "ServerScriptService.SavedOutfits.Load Legacy Effects [OnSavedOutfitWorn]:295"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You do not have Roblox Voice Chat enabled.",
		Duration = nil,
		Source = "ServerScriptService.VoiceChatOnlyServersModule:20"
	},
	{
		Message = "You cannot place your booth here!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.BoothPlacementHandler:145"
	},
	{
		Message = "This asset type cannot be transformed.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.AccessoryRefinement:168"
	},
	{
		Message = "Clone tool removed from inventory",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.AccessoryRefinement:309"
	},
	{
		Message = "Clone tool added to inventory!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.AccessoryRefinement:315"
	},
	{
		Message = "[Notice]: &lt;VAR&gt; adjustments cannot be saved to your Roblox avatar, but can be used in-game.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.AccessoryRefinement.ItemTransformation:295"
	},
	{
		Message = "Bounds can only be expanded in Private Servers.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.AccessoryRefinement.ItemTransformation:364"
	},
	{
		Message = "Bounds expanded",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.AccessoryRefinement.ItemTransformation:372"
	},
	{
		Message = "Bounds have been expanded, but are larger on private servers.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.AccessoryRefinement.ItemTransformation:374"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> Query has been sent to Discord!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Buttons.ModerationButton:54"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> An error occurred whilst sending your query. Please try again.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Buttons.ModerationButton:56"
	},
	{
		Message = "Join our communications server for updates on when this item will release!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CACLP.Main.ItemsHandler:57"
	},
	{
		Message = "We have submitted a bug report and are waiting for Roblox to fix this issue.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CACLP.Main.ItemsHandler:123"
	},
	{
		Message = "There is currently a Roblox error with in-game UGC Limited Purchases.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CACLP.Main.ItemsHandler:124"
	},
	{
		Message = "Earn points for each robux spent in the catalog, or get +1 free point every minute!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CACLP.Main.PointsHandler:49"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You are sending too many requests. Please slow down and wait before trying again.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI:402"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Roblox's Avatar Editor Service is currently down, and is actively being fixed by Roblox Engineers right now.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI:404"
	},
	{
		Message = "Error Code: &lt;VAR&gt;",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI:406"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> There was an error with your search request.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI:407"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Min Price cannot be higher than Max Price!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI:677"
	},
	{
		Message = "Loading inventory... Please wait.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI:1117"
	},
	{
		Message = "Sorry for the wait! We are still working on loading your inventory...",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI:1220"
	},
	{
		Message = "Your inventory has finished loading successfully!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI:1259"
	},
	{
		Message = "Failed to read inventory, please try again.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI:1262"
	},
	{
		Message = "You have not selected any body parts to recolor.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI.BodyColorOptionsLocalScript:29"
	},
	{
		Message = "Equip a face first before changing your head shape!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI.HeadShapeOptionsLocalScript:76"
	},
	{
		Message = "Your current face doesn't support head shapes. Try equipping a Roblox-created face!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI.HeadShapeOptionsLocalScript:86"
	},
	{
		Message = "⚠️ Unowned head shapes cannot be purchased or saved onto your Roblox avatar.",
		Duration = 5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI.HeadShapeOptionsLocalScript:249"
	},
	{
		Message = "&lt;VAR&gt; removed from your backpack",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI.InGameToolsLocalScript:72"
	},
	{
		Message = "&lt;VAR&gt; added to your backpack!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI.InGameToolsLocalScript:75"
	},
	{
		Message = "[No Ads Available 📺]: The &lt;VAR&gt; is free with an ad whenever one is available - check back later!",
		Duration = 5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI.InGameToolsLocalScript:153"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> &lt;VAR&gt; added to your backpack! You get to keep it for this play session.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CatalogGUI.InGameToolsLocalScript:167"
	},
	{
		Message = "Clone tool added to your inventory!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ChatCommands:50"
	},
	{
		Message = "Rotate your mobile device to enter portrait mode.",
		Duration = 3,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ChatCommands:79"
	},
	{
		Message = "Camera has been saved! Type \"/camera &lt;VAR&gt;\" to switch back to this camera position.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ChatCommands:112"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You have not created any camera positions. Type \"/new camera\" to create one.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ChatCommands:117"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> Switched to Camera #&lt;VAR&gt;. Type \"/reset camera\" to exit.",
		Duration = 3,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ChatCommands:127"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Camera #&lt;VAR&gt; does not exist.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ChatCommands:129"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> Your camera has been reset.",
		Duration = 2,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ChatCommands:134"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> Outfit has been <font color=\"#ff0000\">banned</font> successfully!",
		Duration = 2,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:341"
	},
	{
		Message = "An error occurred whilst banning this outfit. Please try again.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:343"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> Outfit has been <font color=\"#00ff00\">unbanned</font> successfully!",
		Duration = 3,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:365"
	},
	{
		Message = "An error occurred whilst unbanning this outfit. Please try again.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:367"
	},
	{
		Message = "Generating Outfit Code..",
		Duration = 2,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:580"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]</font> You can now share this outfit using the code: <font color=\"#ff00ff\">&lt;VAR&gt;</font>",
		Duration = 7,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:592"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]</font> Failed to generate new outfit code. Please retry again later.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:594"
	},
	{
		Message = "This comment contains too many characters!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:730"
	},
	{
		Message = "You did not type a comment.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:732"
	},
	{
		Message = "You do not own this outfit!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:923"
	},
	{
		Message = "Outfit deleted successfully!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:941"
	},
	{
		Message = "Slow down! You are deleting outfits too fast.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:944"
	},
	{
		Message = "Sorry! An error occurred whilst deleting your outfit. Please try again.",
		Duration = 5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:946"
	},
	{
		Message = "Share this outfit with Outfit Code: <font color=\"#00ffff\">&lt;VAR&gt;</font>",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1124"
	},
	{
		Message = "Generate an Outfit Code above to share this outfit!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1126"
	},
	{
		Message = "Loading Outfit..",
		Duration = 1.5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1154"
	},
	{
		Message = "<font color=\"#ffaa00\">[Cooldown]</font> Please wait before searching again.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1174"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]</font> This outfit has been deleted by its uploader (@&lt;VAR&gt;)",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1177"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]</font> This outfit has been banned.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1179"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]</font> Invalid Outfit Code!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1187"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]</font> Search failed. Please try again later.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1189"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]</font> Failed to read outfit code.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1193"
	},
	{
		Message = "<font color=\"#ff0000\">[Cooldown]:</font> Please wait &lt;VAR&gt; seconds before reporting another outfit.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1454"
	},
	{
		Message = "<font color=\"#00ff00\">[Submitted]:</font> Thank you for your report. We will look into it.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1477"
	},
	{
		Message = "<font color=\"#ff0000\">[Cancelled]:</font> Your outfit report has been cancelled.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1489"
	},
	{
		Message = "No valid player was supplied for Community Outfits.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1774"
	},
	{
		Message = "Publishing Outfit..",
		Duration = 2,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1834"
	},
	{
		Message = "An unknown error occurred whilst publishing your outfit. Please try again.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1843"
	},
	{
		Message = "Outfit Publishing will be unlocked for you after: &lt;VAR&gt;",
		Duration = 6,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1893"
	},
	{
		Message = "You do not have enough play-time to use this feature.",
		Duration = 6.5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:1894"
	},
	{
		Message = "Failed to fetch username. Please try again.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:2526"
	},
	{
		Message = "No creator filter is applied.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityOutfits:2530"
	},
	{
		Message = "This store has been banned. Reason: &lt;VAR&gt;",
		Duration = 7.5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main:113"
	},
	{
		Message = "An error occurred. Please try again.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.CreateStoreHandler:92"
	},
	{
		Message = "Join the <b>Catalog Avatar Creator</b> group to create a store!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.CreateStoreHandler:155"
	},
	{
		Message = "There are no more pages.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.SponsorStoreHandler:94"
	},
	{
		Message = "There are no more transactions to display.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.StoreAnalyticsHandler:192"
	},
	{
		Message = "<font color=\"#ff0000\">[Warning]:</font> &lt;VAR&gt;",
		Duration = 7.5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:319"
	},
	{
		Message = "Saving Store..",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:353"
	},
	{
		Message = "Click on the section that you would like to duplicate",
		Duration = 7,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:439"
	},
	{
		Message = "Section has been duplicated!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:471"
	},
	{
		Message = "Section duplication has been cancelled.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:473"
	},
	{
		Message = "Reviews are now <font color=\"#ff0000\">private</font>. Only you can see this store's reviews & comments.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:497"
	},
	{
		Message = "Reviews are now <font color=\"#00ff00\">public</font>. Everyone can see this store's reviews and comments.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:499"
	},
	{
		Message = "Publishing your store..",
		Duration = 1.5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:524"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Sorry, you do not meet the eligibility requirements to publish your store at this time. Reason: &lt;VAR&gt;",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:528"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> &lt;VAR&gt; Max Characters Allowed for Store Name!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:617"
	},
	{
		Message = "Store name has been filtered.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:632"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Could not find a user with that username.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:681"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You cannot transfer a store to yourself.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:685"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Invalid username provided.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler:780"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You have exceeded the character limit! (&lt;VAR&gt;)",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler.ReviewsHandler:201"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You did not write a comment!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler.ReviewsHandler:203"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You must wait &lt;VAR&gt; more second&lt;VAR&gt; before you can post this review.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler.ReviewsHandler:206"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Select a star rating! (1-5)",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler.ReviewsHandler:209"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> You have just posted a review!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler.ReviewsHandler:213"
	},
	{
		Message = "Your review has been filtered.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler.ReviewsHandler:230"
	},
	{
		Message = "You can find your uploaded images at: <b>Development Items > Images</b> on <font color=\"#96f6ff\"><b>create.roblox.com/creations</b></font>",
		Duration = 8,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler.Sections.ImageDisplay:268"
	},
	{
		Message = "An <font color=\"#00ff00\"><b>Image Id</b></font> is required, which is <font color=\"#ffbb00\"><b><u>NOT</u></b></font> the same as a <font color=\"#ff0000\">Decal Id</font>.",
		Duration = 6,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler.Sections.ImageDisplay:269"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> Successfully added &lt;VAR&gt; Outfits",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler.Sections.IngameOutfitsDisplay:271"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Invalid username!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CommunityStores.Main.ViewStoreHandler.Sections.WebsiteOutfitsDisplay:233"
	},
	{
		Message = "Body Scaling is incompatible with R6!",
		Duration = 5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CreateNewAvatar:443"
	},
	{
		Message = "Switch to R15 to use scaling options.",
		Duration = 5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CreateNewAvatar:445"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Minimum of 2 items need to be selected to create a combo.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.CreateNewCombo:145"
	},
	{
		Message = "You are &lt;VAR&gt; over the character limit.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ModifyBooth:35"
	},
	{
		Message = "Outfit equipped",
		Duration = 2,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.OutfitLoaderV2.OutfitLoaderHandler:68"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Invalid username",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.OutfitLoaderV2.OutfitLoaderHandler:177"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Inventory read permissions were denied.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.OutfitLoaderV2.OutfitLoaderHandler:203"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Failed to load outfits. Please try again.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.OutfitLoaderV2.OutfitLoaderHandler:217"
	},
	{
		Message = "Click anywhere to bring back the side bar",
		Duration = 1.25,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.PhotoshootStudio.PhotoshootStudioMain:730"
	},
	{
		Message = "Sorry, this menu is not available on VR.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.PhotoshootStudio.PhotoshootStudioMain:779"
	},
	{
		Message = "Select a minimum of &lt;VAR&gt; item&lt;VAR&gt;!",
		Duration = 2,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.PromptCatalogItemSelection:110"
	},
	{
		Message = "You have exceeded the maximum selection of &lt;VAR&gt; items",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.PromptCatalogItemSelection:112"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> No text was entered.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.PromptTextInput:126"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Keep it to &lt;VAR&gt; characters or fewer.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.PromptTextInput:131"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Enter at least &lt;VAR&gt; characters.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.PromptTextInput:136"
	},
	{
		Message = "Finding dynamic head bundle...",
		Duration = 2.5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:160"
	},
	{
		Message = "This head has been found in your inventory!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:228"
	},
	{
		Message = "Sorry, we could not find the new dynamic head.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:235"
	},
	{
		Message = "Sorry, we could not find which bundle this head belongs to.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:239"
	},
	{
		Message = "<font color=\"#00ff00\">[Outfit Saving]:</font> Success! You can now find your outfit on the Roblox Avatar Editor.",
		Duration = 10,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:473"
	},
	{
		Message = "<font color=\"#ffaa00\">[Outfit Saving]:</font> has been cancelled.",
		Duration = 5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:475"
	},
	{
		Message = "<font color=\"#ff0000\">[Error Saving]:</font> Your outfit name has been filtered. Please try saving again",
		Duration = 10,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:478"
	},
	{
		Message = "<font color=\"#ff0000\">[Error Saving]:</font> You have reached the Max Outfit Limit (50). Please delete an outfit and try again.",
		Duration = 10,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:480"
	},
	{
		Message = "<font color=\"#ff0000\">[Error Saving]:</font> There was an error saving your outfit to Roblox. (&lt;VAR&gt;)",
		Duration = 10,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:482"
	},
	{
		Message = "<font color=\"#00ff00\">[Outfit Saving]:</font> Your Roblox Avatar has been successfully updated!",
		Duration = 10,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:489"
	},
	{
		Message = "<font color=\"#ffaa00\">[Outfit Saving]:</font> There may have been an error whilst saving your outfit.",
		Duration = 10,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:493"
	},
	{
		Message = "<font color=\"#00ff00\">[Outfit Updating]:</font> Success! You can now find this outfit on the Roblox Avatar Editor.",
		Duration = 10,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:498"
	},
	{
		Message = "<font color=\"#ffaa00\">[Outfit Updating]:</font> has been cancelled.",
		Duration = 5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:500"
	},
	{
		Message = "<font color=\"#ffaa00\">[Outfit Updating]:</font> There may have been an error whilst updating your outfit.",
		Duration = 10,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:502"
	},
	{
		Message = "<font color=\"#00ff00\">[Outfit Renaming]:</font> Outfit has been renamed successfully!",
		Duration = 2.5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:508"
	},
	{
		Message = "<font color=\"#ffaa00\">[Outfit Renaming]:</font> has been cancelled.",
		Duration = 2.5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:510"
	},
	{
		Message = "<font color=\"#ffaa00\">[Outfit Renaming]:</font> An error occurred whilst renaming your outfit.",
		Duration = 4,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:512"
	},
	{
		Message = "<font color=\"#00ff00\">[Outfit Deletion]:</font> Outfit has been removed from your Roblox inventory!!",
		Duration = 2.5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:517"
	},
	{
		Message = "<font color=\"#ffaa00\">[Outfit Deletion]:</font> has been cancelled.",
		Duration = 2.5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:519"
	},
	{
		Message = "<font color=\"#ffaa00\">[Outfit Deletion]:</font> An error occurred whilst deleting your outfit.",
		Duration = 4,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SaveOutfitToRobloxV3:521"
	},
	{
		Message = "Searching for deleted outfits...",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsRecovery:83"
	},
	{
		Message = "&lt;VAR&gt; outfit&lt;VAR&gt; found!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsRecovery:90"
	},
	{
		Message = "Equip this outfit and then publish it to Community Outfits to share it!",
		Duration = 6,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsV3:280"
	},
	{
		Message = "Successfully updated outfit folders.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsV3:321"
	},
	{
		Message = "You Cannot Create a new Outfit whilst in Outfit Selection Mode.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsV3:863"
	},
	{
		Message = "Folder \"&lt;VAR&gt;\" has been deleted.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsV3:1173"
	},
	{
		Message = "This folder name is not allowed.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsV3:1191"
	},
	{
		Message = "Successfully renamed folder to \"&lt;VAR&gt;\"",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsV3:1195"
	},
	{
		Message = "You have not selected any outfits!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsV3:1409"
	},
	{
		Message = "Successfully deleted &lt;VAR&gt; outfits.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsV3:1422"
	},
	{
		Message = "Successfully removed &lt;VAR&gt; outfits from folder \"&lt;VAR&gt;\".",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsV3:1443"
	},
	{
		Message = "Successfully added &lt;VAR&gt; selected outfits to &lt;VAR&gt; folders!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsV3:1478"
	},
	{
		Message = "Successfully added &lt;VAR&gt; selected outfits to &lt;VAR&gt; folder!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsV3:1478"
	},
	{
		Message = "Successfully added &lt;VAR&gt; selected outfit to &lt;VAR&gt; folders!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsV3:1478"
	},
	{
		Message = "Successfully added &lt;VAR&gt; selected outfit to &lt;VAR&gt; folder!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.SavedOutfitsV3:1478"
	},
	{
		Message = "<font color=\"#00ff00\">[Success]:</font> Avatar Background Image has been set successfully!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.CatalogSettingsModuleScript:76"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> That is not an Image Id.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.CatalogSettingsModuleScript:85"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Failed to fetch image details.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.CatalogSettingsModuleScript:89"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> Background has been reset.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.CatalogSettingsModuleScript:93"
	},
	{
		Message = "<font color=\"#ff0000\">[Error]:</font> This terrain material cannot be recolored.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.EnvironmentSettingsModuleScript:103"
	},
	{
		Message = "&lt;VAR&gt; category is now enabled in Catalog",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.ExtraCategorySettingsModuleScript:38"
	},
	{
		Message = "&lt;VAR&gt; category is now disabled in Catalog",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.ExtraCategorySettingsModuleScript:38"
	},
	{
		Message = "Recovery only works in private servers.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.GeneralSettingsModuleScript:68"
	},
	{
		Message = "This chat tag is not allowed!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.PlayerSettingsModuleScript:155"
	},
	{
		Message = "This chat tag contains invalid characters/symbols.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.PlayerSettingsModuleScript:162"
	},
	{
		Message = "Chat tag removed.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.PlayerSettingsModuleScript:169"
	},
	{
		Message = "Chat tag updated.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.PlayerSettingsModuleScript:172"
	},
	{
		Message = "Join the <b>Catalog Avatar Creator</b> group to unlock chat customization!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.PlayerSettingsModuleScript:198"
	},
	{
		Message = "This Display Name is not allowed!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.PlayerSettingsModuleScript:259"
	},
	{
		Message = "Successfully set Display Name to &lt;VAR&gt;",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.PlayerSettingsModuleScript:270"
	},
	{
		Message = "Your RP/Display Name can only be changed in a Private Server.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.Frames.PlayerSettingsModuleScript:272"
	},
	{
		Message = "Glass Mode enabled in catalog",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.GlassModeToggle:105"
	},
	{
		Message = "Glass Mode disabled in catalog",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.GlassModeToggle:105"
	},
	{
		Message = "Light mode enabled.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.LightModeToggle:214"
	},
	{
		Message = "Light mode disabled.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.Settings.LightModeToggle:214"
	},
	{
		Message = "This product is no longer on sale.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ShopifyStore:73"
	},
	{
		Message = "This is a pre-order product, estimated to ship in February 2025.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ShopifyStore:203"
	},
	{
		Message = "You can only purchase a maximum of &lt;VAR&gt; items at a time",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ShoppingCartCheckout:289"
	},
	{
		Message = "Shirt template removed",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ViewItemDetails:255"
	},
	{
		Message = "Shirt template added onto character",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ViewItemDetails:259"
	},
	{
		Message = "Pants template removed",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ViewItemDetails:275"
	},
	{
		Message = "Pants template added onto character",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ViewItemDetails:279"
	},
	{
		Message = "Your report has been cancelled.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ViewPlayer:70"
	},
	{
		Message = "Please select a report category.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ViewPlayer:135"
	},
	{
		Message = "<font color=\"#ffaa00\">[Warning]:</font> &lt;VAR&gt; hasn't allowed outfit viewing, but as a moderator you can view it (not wear it).",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ViewPlayer:363"
	},
	{
		Message = "You do not have permission to view &lt;VAR&gt;'s outfit.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ViewPlayer:375"
	},
	{
		Message = "You do not have permission to wear &lt;VAR&gt;'s outfit.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ViewPlayer:395"
	},
	{
		Message = "&lt;VAR&gt; is no longer playing an emote.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ViewPlayer:442"
	},
	{
		Message = "Successfully hidden &lt;VAR&gt;'s Character!",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.ViewPlayer:465"
	},
	{
		Message = "Joining server...",
		Duration = 1.5,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.VoiceChatOnlyServersList:100"
	},
	{
		Message = "Creating New Voice Chat Server..",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.VoiceChatOnlyServersList:133"
	},
	{
		Message = "Joining a Voice Chat only server.. Please wait.",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers.VoiceChatOnlyServersList:169"
	},
	{
		Message = "Teleporting to Catalog Avatar Creator..",
		Duration = nil,
		Source = "StarterPlayer.StarterPlayerScripts.GuiControllers._TEST_SERVER_NOTICE:13"
	}
}
local clientPopupMessage = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("ClientPopupMessage")
local v2 = 0

local function Step(p: number)
	if v2 == 0 then
		v2 = p > 0 and 1 or #v
	else
		v2 = (v2 - 1 + p) % #v + 1
	end

	local v3 = v[v2]
	print(`Message {v2}/{#v}  ({v3.Source})`)
	clientPopupMessage:Fire(v3.Message, v3.Duration)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
	if gameProcessed then
		return
	end

	if input.KeyCode == Enum.KeyCode.E then
		if v2 == 0 then
			v2 = 1
		else
			v2 = (v2 - 1 + 1) % #v + 1
		end

		local v3 = v[v2]
		print(`Message {v2}/{#v}  ({v3.Source})`)
		clientPopupMessage:Fire(v3.Message, v3.Duration)
	elseif input.KeyCode == Enum.KeyCode.Q then
		if v2 == 0 then
			v2 = #v
		else
			v2 = (v2 - 1 + -1) % #v + 1
		end

		local v3 = v[v2]
		print(`Message {v2}/{#v}  ({v3.Source})`)
		clientPopupMessage:Fire(v3.Message, v3.Duration)
	end
end)