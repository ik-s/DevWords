# DevWords

**한글로 필기하다가 개발 용어만 영어로 바꾸고 싶을 때, 스페이스를 두 번 누르세요.**

> 입력　여기서 사용하는 함수가 피포이다 + 스페이스 두 번<br>
> 결과　여기서 사용하는 함수가 fifo이다

[**macOS 다운로드 · DMG**](https://github.com/ik-s/DevWords/releases/download/v0.3.0/DevWords-macOS.dmg)　[**Windows 다운로드 · EXE (베타)**](https://github.com/ik-s/DevWords/releases/download/v0.3.0/DevWords-Setup.exe)

[설치하기](#설치하기) · [AI에게 설치 맡기기](#ai에게-설치-맡기기) · [분야별 사전](#분야별-사전) · [용어 제안](https://github.com/ik-s/DevWords/issues/new?template=term.yml) · [PR 보내기](CONTRIBUTING.md)

## 왜 만들었나요?

자료구조 강의를 들으면서 선입선출을 설명할 때는 한글을 쓰고, 바로 다음 순간에는 `fifo`, `enqueue()`, `dequeue()`를 써야 했습니다. 강의 속도를 따라가다 보면 한영 키를 놓쳐서 `fifo`가 `랴래`로 찍히곤 했습니다. 키를 더 가까운 곳에 옮겨 봐도 문장마다 몇 번씩 전환해야 하는 건 그대로였습니다.

그래서 한글로 **피포**라고 적어도, 한글 자판에서 **fifo** 자리를 그대로 눌러도 같은 결과가 나오도록 만들었습니다. DevWords는 macOS 메뉴 막대 또는 Windows 알림 영역에서 실행되며 운영체제가 커서와 텍스트 선택을 지원하는 여러 편집기에서 사용할 수 있습니다.

## 이렇게 써 보세요

맥 메뉴 막대 또는 Windows 트레이에서 **변환 끄기 / 변환 켜기**로 언제든 전환하세요. 모드와 켜짐 상태는 재시작 후에도 유지됩니다.

| 모드 | 사용 방법 |
|---|---|
| **여러 앱 · 스페이스 두 번** (기본) | 한 번은 평소 띄어쓰기입니다. 0.8초 안에 두 번 누르면 일치하는 단어를 바꾸고 뒤에 공백을 남기지 않습니다. |
| **노션 전용 · 공백 한 번 또는 문장부호** | 기존 방식입니다. 노션 데스크톱에서만 공백 한 번이나 여는 괄호 등으로 바꿉니다. |
| **변환 끄기** | 두 모드 모두 변환하지 않습니다. 다시 켜면 선택한 모드로 돌아옵니다. |

| 한글 두벌식으로 입력 | 스페이스 두 번 후 결과 |
|---|---|
| `피포는` | `fifo는` |
| `리드` · `라이트` | `read` · `write` |
| `리드는` · `라이트를` | `read는` · `write를` |
| `랴래` | `fifo` |
| `노ㅡㅎㄷㅅ` | `shmget` |
| `디에프에스로` | `dfs로` |
| `유즈스테이트` | `useState` |
| `에이피아이를` | `api를` |

main에서 빌드한 앱에서는 `피포`를 변환한 뒤 바로 `는`을 입력하면 `fifo는`이 됩니다. 띄어쓰려면 변환 후 스페이스를 한 번 더 누르세요. v0.3.0 설치본은 변환 후 공백 한 칸을 남깁니다.

한글 입력 상태는 유지됩니다. 사전에 없는 `스택` 같은 단어에는 편집기의 원래 공백 동작이 적용됩니다. 두 번 띄어쓰기가 마침표로 바뀌는 맥 설정도 그대로 둘 수 있습니다. 노션 전용 모드에서는 `인큐(`를 입력하면 `enqueue(`가 됩니다. Karabiner나 추가 입력기는 필요하지 않습니다.

### 함수명과 약어도 한글로

직접 등록한 발음은 축약어와 여러 단어로 된 함수명에도 적용됩니다. **붙여서** 입력하고 스페이스를 두 번 누르세요. 결과에는 표제어에 등록한 대소문자와 밑줄을 그대로 씁니다.

| 공부 중인 내용 | 입력 → 결과 |
|---|---|
| 파일 입출력 | `오픈` → `open` · `클로즈` → `close` · `에프라이트` → `fwrite` |
| [Rust](dictionary/rust.txt) | `보로우체커` → `borrow_checker` · `언랩오어엘스` → `unwrap_or_else` · `라이트올` → `write_all` |
| [Docker](dictionary/docker.txt) | `도커파일` → `dockerfile` · `컴포즈` → `compose` · `엔트리포인트` → `ENTRYPOINT` |
| [AWS](dictionary/aws.txt) | `이씨투` → `ec2` · `에스쓰리` → `s3` · `클라우드워치` → `CloudWatch` |
| [DevOps](dictionary/devops.txt) | `쿠버네티스` → `kubernetes` · `테라폼` → `terraform` · `씨아이씨디` → `cicd` |

한 발음에는 한 결과만 연결합니다. `라이트`는 쓰기 함수 `write`로 정했습니다. `right`가 필요하면 한글 상태에서 영문 키 위치대로 치세요. `리드라인`은 기존 `readline`으로, `리드언더바라인`은 Rust의 `read_line`으로 구분합니다. 사전에 없는 발음을 추측하지 않으므로 원하는 발음이 빠졌다면 별칭을 추가해 주세요.

### 어디에서 사용할 수 있나요?

일반 메모장이나 문서 편집기에서 먼저 시도해 보세요. Notion, Obsidian, Apple 메모, Word, 브라우저 등은 앱과 입력란마다 접근성 지원이 달라 실제 동작이 다를 수 있습니다. 커서 앞 글자와 선택 범위를 확인할 수 없는 편집기, 일부 웹 문서·캔버스, 읽기 전용 영역, 보안 입력란에서는 동작을 보장하지 않습니다. 앱별 호환성 제보는 [이슈](https://github.com/ik-s/DevWords/issues/new)에 운영체제, 앱 이름과 버전, 짧은 예문을 남겨 주세요.

## 설치하기

별도 개발 도구 없이 [v0.3.0 설치 파일](https://github.com/ik-s/DevWords/releases/tag/v0.3.0)을 사용할 수 있습니다. 사전도 들어 있습니다. 맥은 Apple 공증을 받지 않은 임시 서명 앱이며 Windows 설치 파일은 서명되지 않았습니다. 운영체제에서 실행을 차단할 수 있습니다. 공식 저장소와 [SHA-256 체크섬](https://github.com/ik-s/DevWords/releases/download/v0.3.0/SHA256SUMS.txt)을 확인하고, 필요한 경우 [소스에서 직접 빌드](INSTALL.md#소스-빌드)하세요.

### macOS 13 이상 · Apple Silicon 및 Intel

1. [DevWords-macOS.dmg](https://github.com/ik-s/DevWords/releases/download/v0.3.0/DevWords-macOS.dmg)를 열고 **DevWords**를 **Applications** 폴더로 드래그합니다.
2. 응용 프로그램에서 DevWords를 실행하고 **시스템 설정 → 개인정보 보호 및 보안 → 손쉬운 사용**에서 DevWords를 허용합니다.
3. 화면 위 메뉴 막대에서 **한→en ②**을 확인합니다. 느낌표가 사라져야 합니다.

### Windows 10·11 · 베타

1. [DevWords-Setup.exe](https://github.com/ik-s/DevWords/releases/download/v0.3.0/DevWords-Setup.exe)를 실행하고 설치 확인 창에서 **예**를 누릅니다. .NET Framework 4.8 이상이 필요합니다.
2. 현재 사용자 폴더에 앱이 설치되고 시작 메뉴 바로가기가 만들어집니다. 관리자 권한은 필요하지 않습니다.
3. 작업 표시줄의 **숨겨진 아이콘 표시(∧)**에서 DevWords를 찾고 우클릭하면 변환 켜기·끄기와 사전 편집 메뉴가 나옵니다.

Windows에서는 자동 검사로 EXE 빌드·설치·트레이 실행을 검증했습니다. 실제 Windows 문서 편집기에서의 입력은 아직 검증 중입니다. 작동하지 않으면 [이슈](https://github.com/ik-s/DevWords/issues/new)에 Windows와 편집기 버전, 짧은 예문을 남겨 주세요.

**첫 변환 확인**　편집기의 새 줄에서 한글로 `피포는`을 적고 스페이스를 두 번 눌러 보세요. `fifo는`으로 바뀌면 됩니다. 재부팅 후에는 응용 프로그램이나 시작 메뉴에서 DevWords를 다시 실행하세요. 자동 시작은 설정하지 않습니다.

## AI에게 설치 맡기기

내 컴퓨터에서 파일과 프로그램을 다룰 수 있는 AI 에이전트에 아래 문장을 복사해 보내세요.

> https://github.com/ik-s/DevWords 저장소의 INSTALL.md를 읽고 내 컴퓨터에 DevWords를 설치해서 여러 앱에서 스페이스 두 번으로 바뀌도록 설정해 줘. 기존 사전은 보존하고 실행과 변환을 확인해 줘.

[에이전트 안내](AGENTS.md) · [운영체제별 설치 및 확인 절차](INSTALL.md)

채팅만 가능한 LLM은 설치 방법을 설명할 수 있습니다. 시스템 인증과 손쉬운 사용 승인은 사용자가 직접 진행합니다.

## 분야별 사전

이 표와 예시는 `main`의 최신 사전을 기준으로 합니다. **v0.3.0 설치 파일**에는 이전 사전이 들어 있습니다. 다음 릴리스 전에 새 단어를 쓰려면 [최신 사전만 적용하기](#최신-사전만-적용하기)를 참고하세요.

표제어는 실제로 출력할 영어 철자이고 별칭은 등록한 한글 발음입니다. 예를 들어 `fifo 피포 에프아이에프오 파이포`는 표제어 1개와 별칭 3개입니다. 두벌식으로 잘못 친 `랴래`는 계산으로 복원하므로 별칭 수에 포함하지 않습니다. 여러 분야에서 겹치는 용어는 한 곳에만 둡니다.

<!-- stats -->
| 분야 | 영어 표제어 | 한글 별칭 |
|---|---:|---:|
| [자료구조 · 컨테이너 API](dictionary/structures.txt) | 166 | 93 |
| [알고리즘 · 이산수학](dictionary/algorithms.txt) | 120 | 53 |
| [프로그래밍 언어 · 컴파일러 · 객체지향](dictionary/languages.txt) | 238 | 133 |
| [C · C++ · STL](dictionary/c_cpp.txt) | 125 | 84 |
| [Python · 표준 라이브러리 · Django · FastAPI](dictionary/python.txt) | 215 | 108 |
| [Java · Kotlin · Spring](dictionary/jvm.txt) | 134 | 49 |
| [Rust · Cargo · 표준 라이브러리 · Tokio](dictionary/rust.txt) | 325 | 346 |
| [Go · C# / .NET](dictionary/native.txt) | 23 | 7 |
| [HTML · CSS · JavaScript · TypeScript · React · Vue](dictionary/web.txt) | 219 | 110 |
| [Swift · iOS · Android · Flutter](dictionary/mobile.txt) | 105 | 38 |
| [운영체제 · 컴퓨터 구조 · 동시성](dictionary/systems.txt) | 691 | 198 |
| [네트워크 · HTTP · 분산 시스템](dictionary/network.txt) | 146 | 91 |
| [SQL · 데이터베이스 · 데이터 엔지니어링](dictionary/database.txt) | 136 | 62 |
| [정보보안 · 인증 · 암호학](dictionary/security.txt) | 60 | 28 |
| [머신러닝 · 딥러닝 · NLP · 데이터 분석](dictionary/ml.txt) | 176 | 88 |
| [그래픽스 · 게임 개발 · Unity](dictionary/graphics.txt) | 59 | 29 |
| [Docker · Compose · 컨테이너](dictionary/docker.txt) | 109 | 104 |
| [AWS · 클라우드 서비스 · 인프라 리소스](dictionary/aws.txt) | 228 | 196 |
| [DevOps · Kubernetes · Terraform · CI/CD · 관측성](dictionary/devops.txt) | 193 | 211 |
| [Git · 셸 · 개발 도구 · 테스트](dictionary/tools.txt) | 134 | 83 |
| **총 20개 분야** | **3,602** | **2,111** |
<!-- /stats -->

시스템 소프트웨어 강의를 듣고 있다면 [운영체제·Linux 사전](dictionary/systems.txt)에서 System V IPC(`shmget`, `shmat`, `semop`, `msgsnd`), POSIX 스레드와 동기화, 프로세스·시그널, 파일·소켓, 메모리 매핑, 셸 도구를 찾아보세요. Linux는 수록된 학습 분야입니다. 앱은 macOS와 Windows에서 실행됩니다.

각 분야 이름을 누르면 실제 단어 목록을 볼 수 있습니다. 분야는 **사전 수록 범위**입니다. DevWords가 소스 코드의 언어나 문맥을 분석해 함수를 구별하지는 않습니다.

## 사전을 함께 키워요

강의에서 자주 나오는 단어인데 “어, 이건 안 바뀌네?” 싶었다면 그 단어가 다음 기여의 좋은 출발점입니다. 특히 자신의 전공이나 주로 쓰는 언어에서 부족한 표현이 보이면 **단어 하나만 담은 PR도 정말 감사합니다.** 여러분이 추가한 한 줄이 같은 수업을 듣는 누군가의 한영 전환을 줄여 줍니다.

- **모두와 나누려면** 위 표에서 분야를 고르고 해당 파일을 편집해 [PR을 보내 주세요](CONTRIBUTING.md). GitHub 웹에서도 가능합니다.
- **바로 제안하려면** [용어 제안 또는 오변환 신고](https://github.com/ik-s/DevWords/issues/new?template=term.yml)에 입력과 원하는 결과를 남겨 주세요.
- **내 컴퓨터에서만 쓰려면** 메뉴 막대나 트레이의 **용어 사전 편집**에서 `terms.txt`를 고치고 저장한 뒤 **사전 다시 읽기**를 선택하세요. 예를 들어 `getUserName 겟유저네임`을 한 줄 추가하면 됩니다. 특정 발음만 빼려면 해당 별칭만 지우세요.

사전은 검토를 거친 PR로 갱신됩니다. 개인 사전이나 입력 내용은 자동으로 공유되지 않습니다.

### 최신 사전만 적용하기

1. 메뉴의 **용어 사전 편집**으로 현재 `terms.txt`를 열고 별도 복사본을 보관하세요.
2. 한두 단어만 필요하면 위 표의 분야 링크에서 원하는 줄을 복사하세요. 같은 영어 표제어가 이미 있다면 그 줄에 새 발음만 추가하세요.
3. 전체 사전이 필요하면 [main 소스 ZIP](https://github.com/ik-s/DevWords/archive/refs/heads/main.zip)을 풀고 저장소 루트에서 Python 3로 아래 명령을 실행하세요. 생성한 `terms-latest.txt`의 내용을 현재 사전에 복사하고, 개인적으로 추가한 발음은 백업에서 옮겨 주세요.
4. UTF-8 일반 텍스트로 저장하고 **사전 다시 읽기**를 누르세요. 메뉴에서 표제어와 별칭 수를 확인할 수 있습니다.

```sh
# macOS
python3 scripts/dictionary.py --output terms-latest.txt
# Windows
python scripts/dictionary.py --output terms-latest.txt
```

## 업데이트와 삭제

업데이트할 때는 앱을 종료하고 개인 사전을 백업한 뒤 새 버전을 설치합니다. 기존 사전은 유지됩니다. **기본 사전 복원**을 선택하면 기존 내용을 백업하고 현재 버전의 사전으로 교체합니다. 개인 항목은 백업에서 원하는 줄만 옮겨 주세요.

| 운영체제 | 개인 사전 위치 | 제거 방법 |
|---|---|---|
| macOS | `~/Library/Application Support/DevWords/terms.txt` | 앱 종료 → 손쉬운 사용 권한 해제 → 응용 프로그램에서 DevWords 삭제 |
| Windows | `%LOCALAPPDATA%\DevWords\terms.txt` | 트레이에서 종료 → 설치 폴더와 시작 메뉴의 DevWords 바로가기 삭제 |

macOS 이전 버전은 첫 실행 때 `~/Applications/DevWords/terms.txt`를 새 위치로 복사합니다. 기존 버전과 새 버전을 동시에 실행하지 마세요. 개인 사전까지 지우려면 백업한 뒤 해당 데이터 폴더를 삭제하세요.

## 잘 안 될 때

- **한→en!**이 보이면 손쉬운 사용 권한을 확인하세요. 재빌드 후에는 기존 DevWords 항목을 제거하고 새 앱을 다시 허용해야 할 수 있습니다.
- **Windows에서 반응이 없다면** 편집기와 DevWords를 모두 일반 권한으로 실행하고 공백 키를 잠시 눌렀다가 떼어 보세요. 편집기가 텍스트 선택 정보를 제공하지 않으면 변환을 건너뜁니다.
- **변환되지 않으면** 일반 본문에서 스페이스를 두 번 누르고 잠깐 기다려 보세요. 빠르게 다음 키를 누르거나 커서를 옮기면 잘못된 편집을 막기 위해 변환을 건너뛸 수 있습니다. 마침표나 공백을 직접 처리하는 편집기는 다른 입력란에서도 시험해 보세요.
- **엉뚱한 단어로 바뀌면** 메뉴에서 변환을 끄고 사전을 수정하세요. 한 음절짜리 영타 오입력은 일반 한국어와 구별하기 어려워 복원하지 않습니다. 예를 들어 `for` 자리를 누른 `랙`은 그대로 둡니다. 조사와 어미는 등록된 일부 형태만 처리합니다.

## 권한과 개인정보

- **macOS**는 시스템 전체에 적용되는 손쉬운 사용 권한이 필요합니다. 전역 키 입력 및 클릭 알림을 받고, 선택한 모드에 맞는 구분 키 입력 후 커서 앞 최대 48 UTF-16 단위를 확인합니다. [macOS 코드](Sources/main.swift)
- **Windows**는 활성 창에서 구분 키 상태를 확인하고 Windows UI Automation으로 커서 앞 최대 48문자 단위를 조회합니다. 선택한 문자열과 입력 포커스를 다시 확인한 뒤 키보드 입력으로 교체합니다. [Windows 코드](Windows/Editor.cs)

보안 필드로 식별된 입력란과 일부 터미널·암호 관리 앱은 제외합니다. 편집기가 민감한 내용을 일반 텍스트로 노출할 수도 있으니 민감한 작업 중에는 변환을 꺼 두세요. 두 버전 모두 입력 내용을 파일에 기록하거나 외부로 전송하지 않습니다. macOS의 `.permission-status`에는 권한 준비 여부만 기록합니다. [공통 테스트 예문](Tests/examples.json)에서 변환되는 경우와 보존되는 경우를 확인할 수 있습니다.

## 라이선스

코드와 용어 사전 모두 [MIT 라이선스](LICENSE)를 따릅니다.
