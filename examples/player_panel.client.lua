-- LocalScript in StarterPlayerScripts
local Suture = require(game:GetService("ReplicatedStorage"):WaitForChild("Suture"))
local win = Suture:CreateWindow()
local tab = win:Tab("Settings", "settings")

tab:Toggle({
    Name = "Player card",
    Default = true,
    Callback = function(enabled) win:SetPlayerCard(enabled) end,
})

tab:Button({
    Name = "Minimize",
    Callback = function() win:Hide() end,
})
