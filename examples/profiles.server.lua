-- Place in ServerScriptService in a published experience for account-backed profiles.
local Players = game:GetService("Players")
local storage = game:GetService("DataStoreService"):GetDataStore("SpectreProfilesV1")
local http = game:GetService("HttpService")
local remote = Instance.new("RemoteFunction")
remote.Name = "SpectreProfiles"
local sessions = {}
local function flush(player, state)
	if state.writing or not next(state.pending) then return end
	state.writing = true
	local changes = state.pending
	state.pending = {}
	local ok = pcall(function()
		storage:UpdateAsync(tostring(player.UserId), function(current)
			current = type(current) == "table" and current or {}
			for name, blob in pairs(changes) do current[name] = blob end
			return current
		end)
	end)
	if not ok then
		for name, blob in pairs(changes) do
			if not state.pending[name] then state.pending[name] = blob end
		end
		warn("Spectre could not persist queued profiles")
	end
	state.writing = false
end
remote.OnServerInvoke = function(player, action, name, blob)
	local state = sessions[player]
	if not state then
		state = {pending={}, loading=true}
		sessions[player] = state
		local ok, data = pcall(storage.GetAsync,storage,tostring(player.UserId))
		state.data = ok and (data or {})
		state.loading = false
	end
	if state.loading or type(state.data) ~= "table" then return false end
	if action == "list" then return state.data end
	if action ~= "save" or type(name) ~= "string" or #name>40 or not name:match("^[%w _%-]+$") or type(blob) ~= "string" or #blob>8192 then return false end
	local ok, value = pcall(http.JSONDecode,http,blob)
	if not ok or type(value) ~= "table" then return false end
	local count=0
	for _ in pairs(state.data) do count+=1 end
	if count>=24 and not state.data[name] then return false end
	state.data[name],state.pending[name]=blob,blob
	return true
end
remote.Parent = game:GetService("ReplicatedStorage")
task.spawn(function()
	while task.wait(10) do
		for player,state in pairs(sessions) do task.spawn(flush,player,state) end
	end
end)
local function finish(player)
	local state=sessions[player]
	if not state then return end
	while state.writing do task.wait(.1) end
	flush(player,state)
	if not next(state.pending) then sessions[player]=nil end
end
Players.PlayerRemoving:Connect(finish)
game:BindToClose(function()
	for player in pairs(sessions) do finish(player) end
end)
