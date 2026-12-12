-- Run as a LocalScript in StarterPlayerScripts.
local Suture = require(game:GetService("ReplicatedStorage"):WaitForChild("Suture"))
local win = Suture:CreateWindow({GuiName="SutureSmokeTest", Size=UDim2.fromOffset(480,360)})
local ok, message = pcall(function()
    assert(win.ActiveTab == win.Home and #win.Tabs == 1, "Missing default Home")
    assert(win:Tab("Home") == win.Home and #win.Tabs == 1, "Duplicate Home")
    assert(win.Home.Page:FindFirstChild("Dashboard"), "Missing dashboard")
    win:Tab("Controls","list")
    win:Tab("Notifications","bell")
    local settings = win:Tab("Window","settings")
    settings:Toggle({Name="Player card",Default=true})
    task.wait(0.4)
    assert(win.SearchInput.PlaceholderText == "Search", "Compact placeholder did not fit")
    for _,tab in ipairs(win.Tabs) do
        assert(tab.Label.TextFits, "Clipped tab label: "..tab.Name)
    end
    for i=1,5 do win:Tab("Extra "..i,"list") end
    task.wait(0.1)
    local last = win.Tabs[#win.Tabs]
    win:SelectTab(last)
    task.wait(0.45)
    local x = last.Button.AbsolutePosition.X - win.TabList.AbsolutePosition.X
    assert(x >= -1 and x + last.Button.AbsoluteSize.X <= win.TabList.AbsoluteSize.X+1, "Selected tab outside viewport")
    win:Hide()
    task.wait(0.4)
    assert(win.OpenButton.Visible and not win.Root.Visible, "Missing restore pill")
    win:Show()
    task.wait(0.45)
    assert(win.Root.Visible and not win.OpenButton.Visible, "Restore failed")
end)
win:Destroy()
assert(not win.Gui.Parent, "Window was not removed")
assert(ok, tostring(message))
print("Suture smoke test passed", Suture.Version)
