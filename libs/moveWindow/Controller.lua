local Fp = require('libs.util.Fp')

local function move(direction)
    local win = hs.window.focusedWindow()
    local screen = win and win:screen()
    if not screen then return end

    local current = screen:fullFrame()
    local function inDirection(other)
        local frame = other:fullFrame()
        if direction == 'up' then
            return frame.y + frame.h <= current.y
        elseif direction == 'down' then
            return frame.y >= current.y + current.h
        end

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
        win:moveToScreen(target, false, true, 0)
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

return { move = move, resizeTo = resizeTo }
