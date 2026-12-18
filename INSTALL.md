# DevWords 설치 및 작동 확인

이 문서는 사용자의 맥 또는 Windows PC에서 명령을 실행할 수 있는 AI 에이전트와 직접 설치하는 개발자를 위한 안내서입니다. 마우스로 설치하려면 [README의 설치하기](README.md#설치하기)를 참고하세요.

> **복사해서 요청하기**
> https://github.com/ik-s/DevWords 의 INSTALL.md를 읽고 내 컴퓨터에 DevWords를 설치하고 실행해 줘. 기존 개인 사전은 보존하고, 권한과 편집기에서의 변환을 확인해 줘.

## 먼저 확인할 사항

1. **실제 대상 컴퓨터**에서 작업하는지 확인합니다. 원격 Linux 샌드박스, WSL, 브라우저만 제공되는 환경에서는 호스트 PC에 설치할 수 없습니다. 이 경우 [공식 릴리스](https://github.com/ik-s/DevWords/releases/latest)와 해당 플랫폼의 수동 설치 단계만 안내하세요.
2. macOS 13 이상 또는 Windows 10/11 데스크톱을 대상으로 합니다. Windows에는 .NET Framework 4.8 이상이 필요합니다. 설치본은 Git, Python, Swift, .NET SDK 없이 실행합니다. 노션은 필수 설치 항목이 아닙니다. 변환을 켜면 접근성을 지원하는 여러 앱에 적용된다는 점을 먼저 설명하세요.
3. 실행 중인 DevWords와 이전 설치 경로를 확인합니다. 이미 작동 중이면 먼저 아래의 작동 확인을 진행하세요. 새 버전 설치가 필요할 때만 기존 앱을 메뉴에서 종료하고 앱과 개인 사전을 별도 위치에 백업합니다. 기존 `terms.txt`를 덮어쓰거나 로그인 항목을 임의로 추가하지 마세요.
4. 배포 파일은 [ik-s/DevWords v0.3.0](https://github.com/ik-s/DevWords/releases/tag/v0.3.0)의 고정 URL만 사용합니다. 아래 명령은 다운로드 후 SHA-256을 대조합니다. 불일치하면 실행하지 마세요. 같은 릴리스에 게시한 해시로 다운로드 손상을 검사할 수 있지만 개발자 신원을 증명하지는 않습니다.
5. macOS 배포본은 임시 서명이며 Apple 공증이 없고 Windows 배포본은 서명되지 않았습니다. 보안 경고, 차단, 권한 승인을 자동으로 우회하지 않습니다. 비밀번호나 인증 코드를 채팅으로 받지 마세요. 차단된 경우 사용자에게 화면에 표시된 문제와 [소스 빌드](#소스-빌드)를 안내하세요.

## macOS

### 설치 전

```sh
sw_vers -productVersion
uname -m
pgrep -x DevWords || true
ls -d /Applications/DevWords.app "$HOME/Applications/DevWords.app" "$HOME/Applications/DevWords/DevWords.app" 2>/dev/null || true
```

개인 사전은 `~/Library/Application Support/DevWords/terms.txt`입니다. 이전 버전의 `~/Applications/DevWords/terms.txt`가 있다면 첫 실행 때 새 위치에 복사합니다. 이미 새 위치에 사전이 있으면 그 파일이 우선입니다.

### 첫 설치

아래는 관리자 권한이 필요 없는 사용자별 설치 예시입니다. 기존 설치가 있으면 동일한 경로를 사용하고 백업한 후 진행합니다. 실행 중인 앱에 덮어쓰지 않습니다.

```sh
(
  set -eu
  base=https://github.com/ik-s/DevWords/releases/download/v0.3.0
  file=DevWords-macOS.dmg
  tmp=$(mktemp -d)
  dest="$HOME/Applications/DevWords.app"
  test ! -e "$dest" || { echo "기존 앱 확인 필요"; exit 1; }
  mkdir -p "$HOME/Applications" "$tmp/mount"
  cd "$tmp"
  curl -fLsS "$base/$file" -o "$file"
  curl -fLsS "$base/SHA256SUMS.txt" -o SHA256SUMS.txt
  awk -v file="$file" '$2==file {print}' SHA256SUMS.txt > selected.sha256
  test "$(wc -l < selected.sha256)" -eq 1
  shasum -a 256 -c selected.sha256
  hdiutil attach -readonly -nobrowse -mountpoint "$tmp/mount" "$file"
  trap 'hdiutil detach "$tmp/mount"' EXIT
  codesign --verify --strict --all-architectures "$tmp/mount/DevWords.app"
  ditto "$tmp/mount/DevWords.app" "$dest"
  "$dest/Contents/MacOS/DevWords" --self-test
  open "$dest"
)
```

사용자가 **시스템 설정 → 개인정보 보호 및 보안 → 손쉬운 사용 → DevWords**를 직접 허용하도록 안내합니다. 시스템 전체에 적용되는 권한이므로 특정 앱만 승인하도록 명확히 설명합니다. 재빌드로 인해 기존 등록이 남았다면 새 앱 경로를 확인한 뒤 해당 항목만 다시 허용합니다.

```sh
pgrep -x DevWords
cat "$HOME/Library/Application Support/DevWords/.permission-status"
```

실행 중인 프로세스와 이번 실행에서 갱신된 `ready`를 함께 확인합니다. `permission-needed`는 승인이 필요한 상태입니다. 메뉴 막대에서 `한→en ②`가 보이면 스페이스 두 번으로 변환할 수 있습니다. `paused`이면 사용자가 꺼 둔 상태이므로 요청 없이 켜지 마세요. 과거 버전은 상태 파일 위치가 다를 수 있습니다.

## Windows

Windows PowerShell 또는 PowerShell에서 사용자 계정으로 실행하세요. 시작 전 아래 결과로 기존 앱을 확인합니다.

```powershell
Get-Process DevWords -ErrorAction SilentlyContinue | Select-Object Id,Path
Test-Path "$env:LOCALAPPDATA\DevWords\DevWords.exe"
(Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full').Release -ge 528040
```

마지막 값이 False면 .NET Framework 4.8 이상을 먼저 준비합니다. 이전 앱이 실행 중이면 종료한 후 설치합니다. 아래 `--install`은 사용자가 설치를 요청했을 때만 사용합니다.

```powershell
$ErrorActionPreference = 'Stop'
$base = 'https://github.com/ik-s/DevWords/releases/download/v0.3.0'
$tmp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $tmp | Out-Null
$file = 'DevWords-Setup.exe'
$exe = Join-Path $tmp $file
$hashes = Join-Path $tmp 'SHA256SUMS.txt'
Invoke-WebRequest -UseBasicParsing "$base/$file" -OutFile $exe
Invoke-WebRequest -UseBasicParsing "$base/SHA256SUMS.txt" -OutFile $hashes
$rows = @(Get-Content $hashes | Where-Object { $_ -match '^[a-fA-F0-9]{64}\s+DevWords-Setup\.exe$' })
if ($rows.Count -ne 1 -or (Get-FileHash $exe -Algorithm SHA256).Hash -ne ($rows[0] -split '\s+')[0]) { throw 'SHA256 mismatch' }
$check = Start-Process $exe -ArgumentList '--self-test' -Wait -PassThru
if ($check.ExitCode -ne 0) { throw 'Self-test failed' }
$setup = Start-Process $exe -ArgumentList '--install' -PassThru
if (!$setup.WaitForExit(30000) -or $setup.ExitCode -ne 0) { throw 'Check the installer window' }
Start-Sleep -Seconds 3
$dest = Join-Path $env:LOCALAPPDATA 'DevWords'
Get-Process DevWords | Where-Object Path -eq (Join-Path $dest 'DevWords.exe')
Test-Path (Join-Path $dest 'terms.txt')
Test-Path (Join-Path ([Environment]::GetFolderPath('Programs')) 'DevWords.lnk')
```

설치 프로그램이 트레이 앱을 자식 프로세스로 실행하므로 설치 단계에서는 부모 프로세스만 기다립니다. 트레이에 DevWords가 보이고 설치 경로에 해당하는 실행 프로세스와 사전, 바로가기가 모두 있어야 합니다. 관리자 권한으로 실행하거나 보안 설정을 변경하지 마세요.

## 작동 확인

사용자가 평소 쓰는 편집기의 **빈 일반 본문 줄**에서 한글 두벌식으로 직접 확인하도록 안내하세요. 기존 강의 노트나 공유 문서에 테스트 문구를 임의로 입력하지 않습니다.

변환을 켠 상태에서 스페이스를 한 번만 누르면 변환되지 않아야 합니다. 0.8초 안에 연속 두 번 누르면 일치하는 단어만 교체합니다. main에서 빌드한 앱은 변환한 단어 바로 뒤에 커서가 옵니다. v0.3.0 설치본은 사전을 갱신해도 공백 한 칸을 남깁니다. **변환 끄기**도 확인하세요. main 빌드에서는 이전의 노션 전용 설정을 무시합니다. 노션과 일반 편집기 모두 스페이스 두 번으로 확인하세요. v0.3.0에서는 **여러 앱**을 선택하세요.

| 입력 후 스페이스 두 번 | 기대 결과 |
|---|---|
| 피포는 | fifo는 |
| 랴래 | fifo |
| 노ㅡㅎㄷㅅ | shmget |
| 스택 | 스택 |

글자가 선택되기만 하거나 변환이 안 되면 변환을 일시 정지하고 앱 버전, 변환 켜짐 여부, 편집기 이름, 권한과 사전 상태, 일반 본문인지 확인합니다. Windows에서는 일반 권한으로 편집기와 DevWords를 실행하고 구분 키를 조금 천천히 눌러 봅니다. 편집기에 접근할 수 없거나 사용자가 직접 검증하지 않았다면 **설치·실행 확인, 실제 입력 미확인**으로 구별해 보고하세요.

## 소스 빌드

릴리스 사용이 어렵고 사용자가 소스 빌드를 원하면 신뢰한 저장소를 새 폴더에 복제합니다. `git clone --branch v0.3.0 --depth 1 https://github.com/ik-s/DevWords.git` 후 `DevWords` 폴더에서 진행합니다.

- macOS에서 Xcode 또는 Command Line Tools, Python 3가 필요합니다. `./scripts/install.sh`는 검사·빌드 후 사용자 폴더에 설치합니다. 실행 중인 앱이 있으면 중단하며 기존 설치를 백업합니다.
- Windows에서 Python 3와 .NET SDK 8이 필요합니다. `./scripts/windows-check.ps1` 실행 후 `.build\DevWords-Setup.exe`를 실행합니다. 로컬 정책상 스크립트가 차단되면 정책을 약화하지 말고 스크립트의 개별 빌드 명령을 검토 후 사용하세요.

## 최신 사전만 요청받은 경우

v0.3.0 설치본과 main의 사전은 다릅니다. 최신 Rust·인프라 용어나 한글 발음이 필요하면 main에서 `python3 scripts/dictionary.py --output terms-latest.txt`(Windows는 `python`)로 새 사전을 만듭니다. [사전만 적용하기](README.md#최신-사전만-적용하기)를 따라 기존 사전을 백업하고 개인 항목을 보존하세요. 표제어나 별칭 충돌은 사용자 편집을 우선하고 변경 사항을 알립니다. 앱을 재설치할 필요 없이 메뉴에서 사전을 다시 읽습니다. `리드` → `read`, `라이트` → `write`, `언랩` → `unwrap`으로 확인합니다.

## 업데이트와 제거

[README의 사전 관리 및 삭제 안내](README.md#업데이트와-삭제)를 따릅니다. 삭제 또는 복구를 요청받지 않았다면 실행 파일, 백업, 개인 사전을 삭제하지 않습니다.
