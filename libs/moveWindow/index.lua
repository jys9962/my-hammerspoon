local controller = require('libs.moveWindow.Controller')

local function init()
    local hyper = { 'option', 'cmd', 'ctrl' }
    for _, direction in ipairs({ 'left', 'right' }) do
        hs.hotkey.bind(hyper, direction, function()
            controller.move(direction)
        end)
    end

    hs.hotkey.bind(hyper, 'up', function() controller.resizeStep(1) end)
    hs.hotkey.bind(hyper, 'down', function() controller.resizeStep(-1) end)

    hs.hotkey.bind({ 'option', 'cmd', 'ctrl', 'shift' }, 'left', controller.resizeTo(0, 0, 1 / 2, 1))
    hs.hotkey.bind({ 'option', 'cmd', 'ctrl', 'shift' }, 'right', controller.resizeTo(1 / 2, 0, 1 / 2, 1))
    hs.hotkey.bind({ 'option', 'cmd', 'ctrl', 'shift' }, 'up', controller.resizeTo(0, 0, 1, 1 / 2))
    hs.hotkey.bind({ 'option', 'cmd', 'ctrl', 'shift' }, 'down', controller.resizeTo(0, 1 / 2, 1, 1 / 2))
    hs.hotkey.bind(hyper, 'return', controller.resizeTo(0, 0, 1, 1))
end

return { init = init }
