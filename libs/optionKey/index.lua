local controller = require('libs.optionKey.Controller')

local routes = {}
local syncTask

-- 앱 전환은 기존 Hyper를 재사용하고, 일반 동작은 별도 Ctrl+Option으로 전달한다.
local function bind(key, ...)
    local original = hs.hotkey.bind({ 'option' }, key, ...)
    local mods = { 'ctrl', 'option' }
    if hs.hotkey.assignable(mods, key) and hs.hotkey.bind(mods, key, ...) then
        routes[key:lower()] = 'control'
    else
        hs.alert.show('Ctrl+Option 단축키 충돌: ' .. key)
    end
    return original
end

local function sync()
    if not hs.fs.attributes(os.getenv('HOME') .. '/.config/karabiner/karabiner.json') then
        return
    end
    syncTask = hs.task.new('/usr/bin/python3', function(status, _, err)
        if status ~= 0 then
            print(err)
            hs.alert.show('Karabiner 동기화 실패')
        end
    end, { hs.configdir .. '/libs/optionKey/sync.py', hs.json.encode(routes) })
    if not syncTask or not syncTask:start() then
        hs.alert.show('Karabiner 동기화 실행 실패')
    end
end

local function registerHyper(key, app)
    local function initOrNext()
        controller.initOrNext(key, app)
    end

    local hotkey = hs.hotkey.bind({ 'option', 'cmd', 'ctrl' }, key, initOrNext, nil, initOrNext)

    if controller.isAppList(app) then
        local function chooseApp()
            controller.chooseApp(key, app)
        end

        hs.hotkey.bind({ 'option', 'cmd', 'ctrl', 'shift' }, key, chooseApp, nil, chooseApp)
    end
    return hotkey
end

local function register(key, app)
    local function initOrNext()
        controller.initOrNext(key, app)
    end

    local function before()
        controller.before(key, app)
    end

    hs.hotkey.bind({ 'option' }, key, initOrNext, nil, initOrNext)
    hs.hotkey.bind({ 'option', 'shift' }, key, before, nil, before)
    if registerHyper(key, app) then
        routes[key:lower()] = 'hyper'
    end
end

return {
    bind = bind,
    sync = sync,
    register = register,
    registerHyper = registerHyper
}
