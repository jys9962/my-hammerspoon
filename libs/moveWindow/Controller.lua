local Fp = require('libs.util.Fp')

-- 0 단계는 1pt를 요청해 앱이 허용하는 최소 크기까지 줄인다.
local sizeSteps = { 0, 0.5, 0.75, 1 }

local function move(direction)
    local win = hs.window.focusedWindow()
    local screen = win and win:screen()
    if not screen then return end

    local current = screen:fullFrame()
    local function inDirection(other)
        local frame = other:fullFrame()
        -- 세로 영역이 겹치는 화면끼리만 좌우로 이동한다.
        local sameRow = frame.y < current.y + current.h and current.y < frame.y + frame.h
        if direction == 'left' then
            return sameRow and frame.x < current.x
        end
        return sameRow and frame.x > current.x
    end

    local function distanceSquared(other)
        local center = other:fullFrame().center
        return (center.x - current.center.x) ^ 2 + (center.y - current.center.y) ^ 2
    end

    local target = Fp.pipe(hs.screen.allScreens(), Fp.filter(inDirection), Fp.reduce(function(a, b)
        if distanceSquared(b) < distanceSquared(a) then return b end
        return a
    end))
    if target then
        win:moveToScreen(target, false, true, 0.2)
    end
end

-- 단계 사이에 있는 창은 입력 방향에서 가장 가까운 크기로 조절한다.
local function nextSize(size, limit, delta)
    local first = delta > 0 and 1 or #sizeSteps
    local last = delta > 0 and #sizeSteps or 1
    for i = first, last, delta do
        local target = math.max(1, math.floor(limit * sizeSteps[i] + 0.5))
        if (target - size) * delta > 1 then return target end
    end
    return size
end

local function resizeStep(delta)
    local win = hs.window.focusedWindow()
    local screen = win and win:screen()
    if not screen or win:isFullScreen() then return end

    local bounds = screen:frame()
    local frame = win:frame()
    local width = nextSize(frame.w, bounds.w, delta)
    local height = nextSize(frame.h, bounds.h, delta)
    if width == frame.w and height == frame.h then return end

    local function centered(w, h)
        local x = frame.x + math.floor(frame.w / 2) - math.floor(w / 2)
        local y = frame.y + math.floor(frame.h / 2) - math.floor(h / 2)
        return {
            x = math.max(bounds.x, math.min(x, bounds.x + bounds.w - w)),
            y = math.max(bounds.y, math.min(y, bounds.y + bounds.h - h)),
        }
    end

    -- 확대 시 기존 위치에서 화면 경계에 걸리지 않도록 위치와 크기를 함께 바꾼다.
    if delta > 0 then
        local target = centered(width, height)
        target.w, target.h = width, height
        win:setFrame(target, 0)
    else
        -- 앱마다 최소 크기가 다르므로 실제 적용된 크기로 중심을 맞춘다.
        win:setSize({ w = width, h = height })
        local size = win:size()
        win:setTopLeft(centered(size.w, size.h))
    end
end

local function resizeTo(x, y, width, height)
    return function()
        local win = hs.window.focusedWindow()
        local screen = win and win:screen()
        if not screen then return end
        local frame = screen:frame()
        win:setFrame({
            x = frame.x + frame.w * x,
            y = frame.y + frame.h * y,
            w = frame.w * width,
            h = frame.h * height,
        }, 0)
    end
end

return { move = move, resizeStep = resizeStep, resizeTo = resizeTo }
