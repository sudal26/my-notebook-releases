# My Notebook 릴리스

My Notebook macOS 앱과 Android 오디오북 앱의 설치 파일, 자동 업데이트 정보만 보관하는
저장소입니다. 소스 코드는 이 저장소에 없습니다.

- 지원 환경: Apple Silicon(M 시리즈) Mac
- 최신 버전: [Releases](https://github.com/sudal26/my-notebook-releases/releases/latest)
- Android 폰: [오디오북 앱 설치](android/README.md)

## 설치

터미널에서 다음 명령을 실행합니다.

```sh
curl -fsSL https://raw.githubusercontent.com/sudal26/my-notebook-releases/main/install.sh | bash
```

스크립트는 최신 DMG를 내려받아 `.sha256`으로 확인한 뒤 `My Notebook`을
`Applications` 폴더에 복사합니다. 이미 설치된 앱이 있으면 바꾸기 전에 묻고, 앱을
열지는 않습니다. curl로 받은 파일에는 macOS 격리 속성이 붙지 않으므로 아래의 처음
열기 단계가 필요 없습니다. `Applications` 폴더에 쓸 권한이 없는 계정에서는 관리자
암호를 묻습니다.

### DMG로 직접 설치

1. 최신 릴리스에서 `My.Notebook_<버전>_aarch64.dmg`를 내려받습니다.
2. DMG를 열고 `My Notebook`을 `Applications` 폴더로 끌어 놓습니다.
3. 아래의 처음 열기 단계를 한 번 진행합니다.

## DMG로 설치했을 때 처음 열기

이 앱은 Apple 공증을 받지 않은 앱이라 브라우저로 내려받은 DMG에서 설치하면 처음 열
때 macOS가 실행을 막습니다. 다음 중 한 가지를 한 번만 하면 됩니다.

- macOS 14 이하: Finder의 `응용 프로그램`에서 `My Notebook`을 우클릭하고
  `열기`를 누른 뒤 확인 창에서 다시 `열기`를 누릅니다.
- macOS 15 이상: 앱을 한 번 열어 경고를 닫은 뒤 `시스템 설정 > 개인정보 보호 및
  보안`에서 `그래도 열기`를 누릅니다.
- 모든 버전: 터미널에서 다음 명령을 실행한 뒤 앱을 엽니다.

  ```sh
  xattr -dr com.apple.quarantine "/Applications/My Notebook.app"
  ```

## 업데이트

앱은 시작할 때 새 버전을 확인하고, 상단의 `업데이트` 메뉴에서도 직접 확인할 수
있습니다. 새 버전이 있으면 변경 내용을 보여 주고 `설치 후 다시 시작`으로 설치합니다.
업데이트 파일은 서명을 검증한 뒤에만 설치되며, 앱이 직접 설치한 버전은 처음 열기
단계를 다시 할 필요가 없습니다. 0.7.2부터 앱은 고정된 서명을 사용하므로, 이전 버전에서
0.7.2로 처음 업데이트한 뒤에만 macOS가 문서 폴더 접근 권한을 한 번 더 묻고 그 뒤의
업데이트에서는 다시 묻지 않습니다.

## 다운로드 확인

각 릴리스의 `.sha256` 파일로 DMG가 손상되지 않았는지 확인할 수 있습니다.

```sh
cd ~/Downloads
shasum -a 256 -c My.Notebook_<버전>_aarch64.dmg.sha256
```

## 데이터

계정 정보, 노트북 캐시와 내려받은 파일은 각 Mac에서 앱을 처음 실행할 때
`~/Documents/my-notebook`과 `~/.my-notebook` 아래에 새로 만들어집니다. 릴리스 파일에는
어떤 사용자 데이터도 포함되지 않습니다.
