local tabAlert = require('libs.util.TabAlert')
local appAlert = require('libs.util.AppAlert')
local windows = require('libs.util.Window')

local settingKeyPrefix = 'optionKey.selectedApp.'

-- app 인자는 단일 bundleID(string) 이거나 bundleID 목록(table)이다.
local function isAppList(app)
    return type(app) == 'table'
end

local function getSelectedBundleID(key, app)
    if not isAppList(app) then
        return app
    end

    local selected = hs.settings.get(settingKeyPrefix .. key)
    for _, bundleID in ipairs(app) do
        if bundleID == selected then
            return bundleID
        end
    end

    return app[1]
end

local function initOrNext(key, app)
    local bundleID = getSelectedBundleID(key, app)
    if bundleID == tabAlert.getTabName() then
        tabAlert.nextTab()
        return ;
    end

    local windowList = windows.getList(bundleID)
    if windowList == nil or #windowList == 0 then
        hs.application.launchOrFocusByBundleID(bundleID)
        return ;
    end

    tabAlert.startTab(bundleID, windowList)
end

local function before(key, app)
    local bundleID = getSelectedBundleID(key, app)

    if bundleID ~= tabAlert.getTabName() then
        return ;
    end

    tabAlert.beforeTab()
end

local function chooseApp(key, app)
    if not isAppList(app) then
        return ;
    end

    local selectionName = 'optionKey-app-' .. key
    if appAlert.getSelectionName() == selectionName then
        appAlert.nextSelection()
        return ;
    end

    appAlert.start(selectionName, app, 1, function(bundleID)
        hs.settings.set(settingKeyPrefix .. key, bundleID)
    end, getSelectedBundleID(key, app))
end

return {
    initOrNext = initOrNext,
    before = before,
    chooseApp = chooseApp,
    isAppList = isAppList,
}
