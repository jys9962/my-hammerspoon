local watcher = require('libs.util.EventWatcher')
local Fp = require('libs.util.Fp')
local ListPanel = require('libs.util.ListPanel')

local data = {}
local hints = {
    { key = '같은 키', label = '다음' },
    { label = '키를 놓으면 지정' },
}

-- activeBundleID 는 현재 단축키에 지정된 앱으로, 목록에 '현재' 표시만 한다.
local function start(selectionName, bundleIDs, currentIndex, onSelect, activeBundleID)
    data.selectionName = selectionName
    data.bundleIDs = bundleIDs
    data.onSelect = onSelect
    data.options = {
        title = '앱 선택',
        subtitle = '이 단축키에 연결할 앱을 고르세요',
        items = Fp.pipe(bundleIDs, Fp.map(function(bundleID)
            local app = ListPanel.appInfo(bundleID)
            return {
                text = app.name,
                icon = app.icon,
                subtext = bundleID == activeBundleID and '현재' or nil,
            }
        end)),
        selectedIndex = currentIndex,
        hints = hints,
    }
    ListPanel.show(data.options)
end

local function nextSelection()
    ListPanel.select(data.options, data.options.selectedIndex % #data.bundleIDs + 1)
end

local function getSelectionName()
    return data.selectionName
end

watcher.listen(function()
    if not data.selectionName then return end

    local bundleID = data.bundleIDs[data.options.selectedIndex]
    local onSelect = data.onSelect
    data = {}
    ListPanel.hide()
    onSelect(bundleID)
end)

return {
    start = start,
    nextSelection = nextSelection,
    getSelectionName = getSelectionName,
}
