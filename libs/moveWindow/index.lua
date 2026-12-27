local controller = require('libs.moveWindow.Controller')

local function init()
    for _, direction in ipairs({ 'left', 'right', 'up', 'down' }) do
        hs.hotkey.bind({ 'option', 'cmd', 'ctrl' }, direction, function()
            controller.move(direction)
        end)
    end

    hs.hotkey.bind({ 'option', 'cmd', 'ctrl', 'shift' }, 'left', controller.resizeTo(0, 0, 1 / 2, 1))
    hs.hotkey.bind({ 'option', 'cmd', 'ctrl', 'shift' }, 'right', controller.resizeTo(1 / 2, 0, 1 / 2, 1))
    hs.hotkey.bind({ 'option', 'cmd', 'ctrl', 'shift' }, 'up', controller.resizeTo(0, 0, 1, 1 / 2))
    hs.hotkey.bind({ 'option', 'cmd', 'ctrl', 'shift' }, 'down', controller.resizeTo(0, 1 / 2, 1, 1 / 2))
    hs.hotkey.bind({ 'option', 'cmd', 'ctrl' }, 'return', controller.resizeTo(0, 0, 1, 1))
end

return { init = init }
