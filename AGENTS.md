# DevWords 작업 안내

사용자가 이 저장소의 **설치·설정·적용**을 요청했다면 먼저 [INSTALL.md](INSTALL.md)를 읽고 현재 운영체제에 맞는 절차만 수행하세요. 설치를 요청하지 않은 문서 검토·코드 기여·질문에서는 앱을 설치하거나 권한을 바꾸지 마세요.

- 공식 릴리스의 사전 포함 설치 파일을 우선합니다. 이전 설치와 개인 사전을 먼저 확인합니다.
- 앱 설치, 권한 확인, 프로세스 실행, 실제 노션 변환을 각각 구분해 보고합니다. 파일만 검사한 상태에서 사용자의 입력까지 확인했다고 말하지 마세요.
- 사용자가 직접 승인해야 하는 시스템 인증과 실제 노션 내용은 사용자에게 맡깁니다. 다른 문서나 계정에 접근할 필요가 없습니다.
- 설치 지침의 원본은 https://github.com/ik-s/DevWords/blob/main/INSTALL.md 입니다.

## 개발 및 기여

- [CONTRIBUTING.md](CONTRIBUTING.md)를 읽고 사용자 사전 대신 `dictionary/*.txt`를 수정합니다.
- `python3 scripts/dictionary.py --readme`로 통계를 갱신합니다. 출력물과 사적인 노트는 커밋하지 않습니다.
- 변환 규칙은 `Sources/Terms.swift`와 `Windows/Engine.cs`에 같이 반영하고 `Tests/examples.json`에 기대 결과와 보존할 문구를 추가합니다.
- macOS에서 `./scripts/check.sh`와 `./scripts/dmg.sh`, Windows에서 `./scripts/windows-check.ps1`을 실행합니다. 해당 OS에서 실행하지 못한 검사는 GitHub Actions 결과와 구분합니다.
- 설치·교체·시작 프로그램 등록은 개발 테스트에 필요하지 않습니다. 사용자 요청 없이 기존 앱이나 라이브 설정을 바꾸지 마세요.
