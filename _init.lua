function initForHammerspoonConsole()
    hs.alert.show('init')
    hs.console.clearConsole()
    hs.hotkey.bind({ 'option', 'cmd' }, 'r', function()
        hs.reload()
    end)
    hs.hotkey.bind({ 'option', 'cmd' }, 'c', function()
        hs.console
          .hswindow()
          :focus()
    end)
    hs.hotkey.bind({ 'option', 'cmd' }, 'i', function()
        local app = hs.window.focusedWindow():application()
        print('currentAppName: ' .. app:name())
        print('currentBundleID: ' .. (app:bundleID() or 'nil'))
        print('currentWindowName: ' .. hs.window.focusedWindow():title())
    end)
end

function initOptionKey()
    local OptionKey = require('libs.optionKey.index')
    OptionKey.register('1', 'com.jetbrains.WebStorm')
    OptionKey.register('2', 'com.naver.Whale')
    OptionKey.register('3', 'com.jetbrains.datagrip')
    OptionKey.register('4', 'com.googlecode.iterm2')
    OptionKey.register('5', 'com.anthropic.claudefordesktop')
    OptionKey.register('6', 'notion.id')
    OptionKey.register('k', 'com.kakao.KakaoTalkMac')
    OptionKey.register('m', 'com.apple.Notes')
    OptionKey.register('g', 'com.openai.codex')
    OptionKey.register('v', 'com.microsoft.VSCode')

    -- 설치된 앱의 bundleID를 설정 로드 시 한 번만 조회한다.
    local function registerInstalled(key, filename)
        local info = hs.application.infoForBundlePath('/Applications/' .. filename)
        if info and info.CFBundleIdentifier then
            OptionKey.register(key, info.CFBundleIdentifier)
        end
    end
    registerInstalled('y', 'YES24_eBook.app')
    registerInstalled('o', '교보eBook.app')
    registerInstalled('r', 'Cursor.app')
end

function initLangToggle()
    local inputEnglish = "com.apple.keylayout.ABC"
    local inputKorean = "com.apple.inputmethod.Korean.2SetKorean"

    local toggleLanguage = require('libs.toggleLanguage.index')
    toggleLanguage.init('f18', inputEnglish, inputKorean)
end

function initCloseWindow()
    hs.hotkey.bind('option', 'q', function()
        local currentWindow = hs.window.focusedWindow()
        if currentWindow == nil then
            return ;
        end

        currentWindow:close()
    end)
end


initForHammerspoonConsole()
initOptionKey()
initLangToggle()
initCloseWindow()
require('libs.commandBacktick.index').init()
require('libs.moveWindow.index').init()
