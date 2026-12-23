local controller = require('libs.moveWindow.Controller')

local function init()
    for _, direction in ipairs({ 'left', 'right', 'up', 'down' }) do
        hs.hotkey.bind({ 'option', 'cmd', 'ctrl' }, direction, function()
            controller.move(direction)
        end)
    end
end

return { init = init }
