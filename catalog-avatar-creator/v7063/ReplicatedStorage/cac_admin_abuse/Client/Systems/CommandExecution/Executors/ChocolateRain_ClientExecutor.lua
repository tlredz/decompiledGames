local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
local ChocolateRainClientExecutor = {}
ChocolateRainClientExecutor.PayloadType = module.strictInterface({ ExecutorId = module.number })

function ChocolateRainClientExecutor.Start(_) end

function ChocolateRainClientExecutor.Stop(_) end

return ChocolateRainClientExecutor