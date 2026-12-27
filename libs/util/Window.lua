local Fp = require('libs.util.Fp')

local _window_map = {}

-- 이전 순서만 보존하고 창 객체는 매번 새로 조회한다.
-- ID가 없는 창은 객체 자체를 키로 써서 서로 다른 창이 합쳐지지 않게 한다.
local function getList(bundleID)
    local current, ids = {}, {}
    for _, app in ipairs(hs.application.applicationsForBundleID(bundleID) or {}) do
        for _, window in ipairs(app:allWindows()) do
            if window:isMaximizable() then
                local id = window:id() or window
                ids[#ids + 1] = id
                current[id] = window
            end
        end
    end

    -- 기존 창을 먼저 꺼낸 뒤 남은 새 창을 API 순서대로 붙인다.
    local function append(list, id)
        if current[id] then
            list[#list + 1] = current[id]
            current[id] = nil
        end
        return list
    end

    local kept = Fp.pipe(_window_map[bundleID] or {}, Fp.reduce(function(list, window)
        return append(list, window:id() or window)
    end, {}))
    _window_map[bundleID] = Fp.pipe(ids, Fp.reduce(append, kept))
    return _window_map[bundleID]
end

-- 캐시된 윈도우 목록에서 fromIndex 창을 toIndex 위치로 옮긴다.
-- getList가 반환하는 배열과 동일 객체를 in-place 수정하므로 순서가 그대로 유지된다.
local function reorder(bundleID, fromIndex, toIndex)
    local list = _window_map[bundleID]
    if list == nil then
        return ;
    end

    local n = #list
    if fromIndex < 1 or fromIndex > n or toIndex < 1 or toIndex > n then
        return ;
    end

    local w = table.remove(list, fromIndex)
    table.insert(list, toIndex, w)
end

return {
    getList = getList,
    reorder = reorder,
}
