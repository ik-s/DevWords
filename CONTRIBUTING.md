# DevWords에 단어를 보태는 법

처음 보내는 PR도 환영합니다. 자주 쓰는 함수 하나, 강의에서 들은 발음 하나, 그대로 남아야 할 한국어 예문 하나도 좋습니다.

## GitHub에서 바로 수정하기

1. [README 분야별 표](README.md#분야별-사전)에서 파일을 엽니다. 저장소에서 영어 철자와 한글 발음을 먼저 검색해 보세요.
2. 연필 아이콘을 눌러 파일을 편집합니다. GitHub에서 포크를 요청하면 본인 계정으로 포크합니다.
3. 영어 철자가 이미 있다면 그 줄 끝에 발음만 추가합니다. 새 표제어라면 알파벳순으로 한 줄 넣어 주세요.
4. **Commit changes**를 누르고 변경 이유를 적은 뒤 **Create pull request**로 `ik-s/DevWords`의 `main`에 PR을 보냅니다.
5. PR 본문에 분야, 바뀌어야 할 예문, 바뀌면 안 되는 예문을 적어 주세요. GitHub Actions가 사전과 앱을 검사합니다. 웹으로 기여할 때 README 통계는 관리자가 갱신할 수 있습니다.

직접 수정하기 어렵다면 [용어 제안 양식](https://github.com/ik-s/DevWords/issues/new?template=term.yml)을 사용하세요. 개인 노트나 회사 코드는 올리지 않아도 됩니다.

## 한 줄 형식

```text
fifo 피포 에프아이에프오 파이포
getElementById 겟엘리먼트바이아이디
getUserName 겟유저네임
```

- 첫 단어가 **출력 철자**입니다. 영문자나 밑줄로 시작하고 영문자, 숫자, 밑줄로 39자까지 씁니다. 대소문자만 다른 표제어는 중복입니다.
- 뒤에는 **한글 발음**을 공백으로 구분해 적습니다. 발음이 없으면 표제어만 적어도 됩니다. 한글 별칭은 완성형 2~39자로 쓰고, 사전 전체에서 한 번만 사용합니다. 기존 `deque 덱`은 한 음절 예외입니다.
- `랴래` 같은 두벌식 영타 실수는 자동으로 계산합니다. 별칭에는 발음을 적어 주세요. 괄호와 조사도 별도로 등록하지 않습니다.
- `큐`, `스택`, `정렬`처럼 한국어 설명에 자주 나오는 표현은 특히 신중하게 다뤄 주세요. 의미가 갈리는 별칭은 개인 사전에서 먼저 써 보거나 이슈에서 함께 논의해요.
- 짧은 표제어나 특수한 철자는 두벌식 복원이 어려울 수 있습니다. 실제 입력으로 시험해 보고 유용한 발음을 함께 제안해 주세요.
- 한 줄 주석은 `#`으로 시작합니다. 줄 끝 주석은 지원하지 않습니다. 배포용 `terms.txt`는 자동으로 생성되므로 [dictionary](dictionary) 안의 원본만 수정하세요.

## 로컬에서 검사하기

저장소 루트에서 실행합니다. macOS는 Swift와 Python 3, Windows는 .NET SDK 8과 Python 3가 필요합니다. 사전 형식 검사는 Python 표준 라이브러리만 사용합니다.

```sh
python3 scripts/dictionary.py --readme
./scripts/check.sh
./scripts/build.sh
```

Windows에서는 PowerShell로 `python scripts/dictionary.py --readme`와 `./scripts/windows-check.ps1`을 실행하세요. 후자는 C# 엔진과 설치 파일에 내장된 사전을 검사하며 앱을 설치하지 않습니다.

위 macOS 명령 중 첫 명령은 중복과 형식을 검사하고 README의 분야별 개수를 다시 계산합니다. 두 번째는 실제 변환 엔진으로 사전의 모든 별칭과 조사 결합, [공통 회귀 테스트 예문](Tests/examples.json)를 검사합니다. 마지막은 macOS에서 `.build/DevWords.app`과 `.build/terms.txt`를 만듭니다. 실행 중인 앱은 변경하지 않습니다.

새 분야를 만들 때는 `dictionary/분야명.txt`와 [TOPICS](scripts/dictionary.py)에 같은 파일 이름을 등록하세요. 변환 규칙을 바꿀 때는 [Swift](Sources/Terms.swift)와 [C#](Windows/Engine.cs)에 같은 규칙을 적용하세요. 오변환 수정 시에는 가능하면 문제가 된 예문을 테스트에 추가하세요. 앱 동작을 바꿨다면 노션과 일반 편집기에서 스페이스 두 번으로 변환하기, 변환 켜기·끄기, 빠른 연속 입력, 사전 미등록 단어 보존을 확인해 주세요. [두 번 공백 예문](Tests/DoubleSpace.json)도 두 엔진에서 검사합니다.

직접 작성했거나 MIT로 배포할 권리가 있는 자료만 제출해 주세요. 보내 주신 코드와 사전 항목에는 이 저장소의 [MIT 라이선스](LICENSE)가 적용됩니다.
