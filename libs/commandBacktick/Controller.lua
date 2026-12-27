local tabAlert = require('libs.util.TabAlert')
local windows = require('libs.util.Window')

local function switchWindow(advance)
    local current = hs.window.focusedWindow()
    local app = current and current:application()
    local bundleID = app and app:bundleID()
    if not bundleID then return end

    if bundleID == tabAlert.getTabName() then
        advance()
        return
    end

    tabAlert.startTab(bundleID, windows.getList(bundleID), app:name(), current)
end

return {
    initOrNext = function() switchWindow(tabAlert.nextTab) end,
    initOrBefore = function() switchWindow(tabAlert.beforeTab) end,
}
