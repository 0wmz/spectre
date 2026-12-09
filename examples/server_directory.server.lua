-- Install in ServerScriptService on each public server of the experience.
if game.JobId == "" or game.PrivateServerId ~= "" or game:GetService("RunService"):IsStudio() then return end
local players = game:GetService("Players")
local map = game:GetService("MemoryStoreService"):GetSortedMap("SpectrePublicServers_"..game.PlaceId)
local directory = Instance.new("RemoteFunction")
directory.Name = "SpectreServerDirectory"
local snapshot = {}
directory.OnServerInvoke = function() return snapshot end
directory.Parent = game:GetService("ReplicatedStorage")
local closing = false
game:BindToClose(function()
    closing = true
    pcall(map.RemoveAsync,map,game.JobId)
end)
while not closing do
    local count = #players:GetPlayers()
    pcall(map.SetAsync,map,game.JobId,{id=game.JobId,playing=count,maxPlayers=players.MaxPlayers},85,count)
    local ok,rows = pcall(map.GetRangeAsync,map,Enum.SortDirection.Ascending,100)
    if ok then
        local updated = {}
        for _,row in ipairs(rows) do table.insert(updated,row.value) end
        snapshot = updated
    end
    task.wait(25)
end
