윈도우os의 win+숫자키 기능 대체입니다.

첫 번째 파라미터는 바인딩할 키 이며
두 번째 파라미터는 실행할 앱의 **bundleID** 입니다.
bundleID는 대상 앱을 포커스한 상태에서 `option+cmd+i`를 눌러 콘솔에서 확인할 수 있습니다.

```
local OptionKey = require('libs.optionKey.index')
OptionKey.register('1', 'com.jetbrains.rustrover')
OptionKey.register('2', 'com.naver.Whale')
```

두 번째 파라미터에 bundleID 배열을 넣으면 `Hyper+key`는 선택된 앱을 실행하고,
`Hyper+shift+key`는 실행할 앱을 고르는 alert를 띄웁니다. 키를 누른 채 같은 키를 반복하면
다음 앱으로 이동하고, 모든 modifier를 놓는 순간 선택이 저장됩니다. alert의 선택은 항상 목록의 첫 번째 앱에서 시작합니다.

```
OptionKey.register('1', {
    'com.jetbrains.pycharm',
    'com.jetbrains.PhpStorm',
})
```

## Karabiner 연동

`init.lua`에서 앱은 `OptionKey.register`, 일반 동작은 `OptionKey.bind`로 등록합니다.
일반 동작의 콜백 인자는 `hs.hotkey.bind`에서 modifier와 키를 제외한 부분과 같습니다.

```lua
OptionKey.register('2', 'com.naver.Whale')
OptionKey.bind('b', function() hs.alert.show('Option+B') end)
```

모든 등록이 끝나면 `OptionKey.sync()`를 한 번 호출합니다. 키를 추가하거나 삭제한 뒤
⌥⌘R로 리로드하면 시스템 Python 3가 Karabiner의 선택된 프로필에서
`Hammerspoon: Option shortcuts` 규칙만 갱신합니다. 설정 파일이 없으면 건너뜁니다.

- 앱 전환은 기존 Hyper 조합으로, 일반 동작은 Ctrl+Option 조합으로 전달됩니다.
  해당 조합을 직접 눌러도 같은 동작이 실행됩니다.
- 좌우 Option 단독 조합만 변환합니다. Shift가 포함된 조합, 직접 등록한
  `hs.hotkey.bind`, 팝업에서만 사용하는 단축키는 동기화하지 않습니다.
- 영문자, 숫자, ANSI 기호, F1~F20과 주요 이동 키를 지원합니다.
  특수 키 이름은 `sync.py`의 `NAMES`를 참고하세요.
- Karabiner 규칙은 Hammerspoon을 종료해도 유지됩니다. 연동을 중단하려면
  Karabiner의 Complex Modifications에서 해당 규칙을 비활성화하세요.
