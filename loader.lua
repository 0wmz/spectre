-- Download Suture and open its default Home window.
local MIRRORS = {
	"https://raw.githubusercontent.com/0wmz/suture/main/Suture.lua",
	"https://cdn.jsdelivr.net/gh/0wmz/suture@main/Suture.lua",
}

local source

for _, url in ipairs(MIRRORS) do
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and typeof(body) == "string" and #body > 1000 then
		source = body
		break
	end
end

if not source then
	error("[Suture] could not download the library")
end

local Suture = loadstring(source)()
if typeof(Suture) ~= "table" then
	error("[Suture] the library did not return a table")
end

Suture:CreateWindow()
return Suture
