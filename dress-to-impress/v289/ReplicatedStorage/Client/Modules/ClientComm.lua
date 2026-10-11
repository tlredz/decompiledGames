local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Comm = require(Packages.Comm)
return Comm.ClientComm.new(ReplicatedStorage, false)