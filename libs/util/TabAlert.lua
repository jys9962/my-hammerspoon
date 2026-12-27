local watcher = require('libs.util.EventWatcher')
local Fp = require('libs.util.Fp')
local ListPanel = require('libs.util.ListPanel')

local focusedWindow = hs.window.focusedWindow
local data = {}
local hints = {
    { key = '↑↓', label = '이동' },
    { key = '⇧↑↓', label = '순서 변경' },
    { label = '키를 놓으면 전환' },
}

local function focusCurrentIndex()
    data.windowList[data.options.selectedIndex]:focus()
end

local function getTabName()
    return data.tabName
end

local function getSubtext(window, focusedID)
    if window:isMinimized() then
        return '최소화됨'
    end
    if focusedID and window:id() == focusedID then
        return '현재'
    end
end

local function nextTab()
    ListPanel.select(data.options, data.options.selectedIndex % #data.windowList + 1)
end

local function beforeTab()
    ListPanel.select(data.options, (data.options.selectedIndex - 2) % #data.windowList + 1)
end

-- Window.getList의 캐시와 표시 항목을 함께 바꿔 다음 전환에도 순서를 유지한다.
local function reorderCurrent(delta)
    local index = data.options.selectedIndex
    local target = index + delta
    local windows, items = data.windowList, data.options.items
    if target < 1 or target > #windows then
        return
    end

    windows[index], windows[target] = windows[target], windows[index]
    items[index], items[target] = items[target], items[index]
    data.options.selectedIndex = target
    ListPanel.show(data.options)
end

-- 팝업이 떠 있는 동안만 방향키를 가로챈다. 기존 Hyper 창 이동 단축키는 그대로 둔다.
local up, down = hs.keycodes.map.up, hs.keycodes.map.down
local arrows = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, function(event)
    local key = event:getKeyCode()
    if key ~= up and key ~= down then return false end

    local flags = event:getFlags()
    if not flags.alt or flags.cmd ~= flags.ctrl then return false end

    if flags.shift then
        reorderCurrent(key == up and -1 or 1)
    elseif key == up then
        beforeTab()
    else
        nextTab()
    end
    return true
end)

local function startTab(bundleID, windowList, title, focused)
    if #windowList == 0 then return end

    -- 제목·최소화 상태 등 접근성 API 조회는 전환을 시작할 때 한 번만 한다.
    focused = focused or focusedWindow()
    local focusedID = focused and focused:id()
    local app = ListPanel.appInfo(bundleID)
    data.tabName = bundleID
    data.windowList = windowList
    data.options = {
        title = title or app.name,
        subtitle = '창 ' .. #windowList .. '개',
        icon = app.icon,
        items = Fp.pipe(windowList, Fp.map(function(window)
            local text = window:title()
            return {
                text = text ~= '' and text or '(제목 없음)',
                subtext = getSubtext(window, focusedID),
            }
        end)),
        selectedIndex = 1,
        hints = hints,
        width = 520,
    }
    arrows:start()
    ListPanel.show(data.options)
end

watcher.listen(function()
    if not data.tabName then return end

    focusCurrentIndex()
    arrows:stop()
    data = {}
    ListPanel.hide()
end)

return {
    startTab = startTab,
    getTabName = getTabName,
    nextTab = nextTab,
    beforeTab = beforeTab,
    focusCurrentIndex = focusCurrentIndex,
}
