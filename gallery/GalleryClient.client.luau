-- Mounts the StudKit gallery into PlayerGui (Play mode).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local App = require(ReplicatedStorage:WaitForChild("Gallery"):WaitForChild("App"))
App.mount()
