-- Reload config automatically if .lua updated in ~/.hammerspoon/
function reloadConfig(files)
    doReload = false

    for _, file in pairs(files) do
        if file:sub(-4) == ".lua" then
            doReload = true
        end
    end

    if doReload then
        hs.reload()
    end
end

configWatcher = hs.pathwatcher.new(os.getenv("HOME") .. "/.hammerspoon/", reloadConfig):start()
hs.alert.show("Hammerspoon Config Reloaded")

-- Helper function to check if screen is built-in
local function isBuiltInScreen(screen)
    local name = screen:name()

    if name:match("Built%-in") then
        return true
    end

    return false
end

-- Function to get top margin for specific screen
local function getTopMargin(screen)
    local isPrimary = (screen == hs.screen.primaryScreen())
    local isBuiltIn = isBuiltInScreen(screen)

    if isBuiltIn and isPrimary then
        return 12
    elseif not isBuiltIn and isPrimary then
        return 15
    else
        return 8
    end
end

-- Margin configuration (in pixels)
local MARGIN = 8
local GAP = 8

-- Half Screen Tiling
hs.hotkey.bind({"cmd"}, "I", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()
    local TOP_MARGIN = getTopMargin(screen)

    f.x = max.x + MARGIN
    f.y = max.y + TOP_MARGIN
    f.w = (max.w / 2) - MARGIN - (GAP / 2)
    f.h = max.h - (MARGIN + TOP_MARGIN)
    win:setFrame(f)
end)

hs.hotkey.bind({"cmd"}, "O", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()
    local TOP_MARGIN = getTopMargin(screen)

    f.x = max.x + (max.w / 2) + (GAP / 2)
    f.y = max.y + TOP_MARGIN
    f.w = (max.w / 2) - MARGIN - (GAP / 2)
    f.h = max.h - (MARGIN + TOP_MARGIN)
    win:setFrame(f)
end)

-- Third Screen Layouts
hs.hotkey.bind({"cmd"}, ",", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()
    local TOP_MARGIN = getTopMargin(screen)

    f.x = max.x + MARGIN
    f.y = max.y + TOP_MARGIN
    f.w = (max.w / 3) - MARGIN - (GAP / 2)
    f.h = max.h - (MARGIN + TOP_MARGIN)
    win:setFrame(f)
end)


hs.hotkey.bind({"cmd"}, ".", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()
    local TOP_MARGIN = getTopMargin(screen)

    f.x = max.x + (max.w / 3) + (GAP / 2)
    f.y = max.y + TOP_MARGIN
    f.w = (max.w * 2 / 3) - MARGIN - (GAP / 2)
    f.h = max.h - (MARGIN + TOP_MARGIN)
    win:setFrame(f)
end)

-- Minimize All Applications
hs.hotkey.bind({"cmd", "shift"}, "M", function()
    local allWindows = hs.window.allWindows()
    local count = 0

    for _, win in ipairs(allWindows) do
        if win:isStandard() and not win:isMinimized() then
            win:minimize()
            count = count + 1
        end
    end

    hs.alert.show("Minimized " .. count .. " windows")
end)

-- Minimize Window
hs.hotkey.bind({"cmd"}, "M", function()
    local win = hs.window.focusedWindow()
    if win then
        win:minimize()
    end
end)

-- Maximize Window
hs.hotkey.bind({"cmd"}, "N", function()
    local win = hs.window.focusedWindow()
    if win then
        local f = win:frame()
        local screen = win:screen()
        local max = screen:frame()
        local TOP_MARGIN = getTopMargin(screen)

        f.x = max.x + MARGIN
        f.y = max.y + TOP_MARGIN
        f.w = max.w - (MARGIN * 2)
        f.h = max.h - (MARGIN + TOP_MARGIN)
        win:setFrame(f)
    end
end)

-- Window Navigation (Vim-style hjkl)
-- h - focus window to the left
hs.hotkey.bind({"cmd"}, "H", function()
    local win = hs.window.focusedWindow()
    if win then
        win:focusWindowWest()
    end
end)

-- l - focus window to the right
hs.hotkey.bind({"cmd"}, "L", function()
    local win = hs.window.focusedWindow()
    if win then
        win:focusWindowEast()
    end
end)

-- k - focus window above
hs.hotkey.bind({"cmd"}, "K", function()
    local win = hs.window.focusedWindow()
    if win then
        win:focusWindowNorth()
    end
end)

-- j - focus window below
hs.hotkey.bind({"cmd"}, "J", function()
    local win = hs.window.focusedWindow()
    if win then
        win:focusWindowSouth()
    end
end)
