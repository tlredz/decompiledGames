local RunService = game:GetService("RunService")

if RunService:IsStudio() and game.ReplicatedStorage.Configs.StudioConfigs:GetAttribute("AssetButtonV2Enabled") then
	script.Parent.Value = true
elseif game.ReplicatedStorage.Events.GetIsVIPServer:InvokeServer() == 61648063 then
	script.Parent.Value = true
else
	local v = game.ReplicatedStorage.Events.GetConfig:InvokeServer("catalog_asset_button_v2_enabled")
	warn("ConfigEnabled:", v)
	script.Parent.Value = v
end

if script.Parent.Value then
	task.wait(1)
	workspace.NewColours.Enabled = true
end