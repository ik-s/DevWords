"""Validate community dictionaries, assemble a runtime file, or refresh README counts."""
import argparse
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
TOPICS = {
    "structures": "자료구조 · 컨테이너 API",
    "algorithms": "알고리즘 · 이산수학",
    "languages": "프로그래밍 언어 · 컴파일러 · 객체지향",
    "c_cpp": "C · C++ · STL",
    "python": "Python · 표준 라이브러리 · Django · FastAPI",
    "jvm": "Java · Kotlin · Spring",
    "rust": "Rust · Cargo · 표준 라이브러리 · Tokio",
    "native": "Go · C# / .NET",
    "web": "HTML · CSS · JavaScript · TypeScript · React · Vue",
    "mobile": "Swift · iOS · Android · Flutter",
    "systems": "운영체제 · 컴퓨터 구조 · 동시성",
    "network": "네트워크 · HTTP · 분산 시스템",
    "database": "SQL · 데이터베이스 · 데이터 엔지니어링",
    "security": "정보보안 · 인증 · 암호학",
    "ml": "머신러닝 · 딥러닝 · NLP · 데이터 분석",
    "graphics": "그래픽스 · 게임 개발 · Unity",
    "docker": "Docker · Compose · 컨테이너",
    "aws": "AWS · 클라우드 서비스 · 인프라 리소스",
    "devops": "DevOps · Kubernetes · Terraform · CI/CD · 관측성",
    "tools": "Git · 셸 · 개발 도구 · 테스트",
}


def collect(folder):
    paths = {p.stem: p for p in folder.glob("*.txt")}
    if paths.keys() != TOPICS.keys():
        raise ValueError(f"분야 목록을 확인하세요: {sorted(paths.keys() ^ TOPICS.keys())}")
    seen, counts, output = {}, {}, []
    for topic, title in TOPICS.items():
        output.append(f"# {title}")
        terms = aliases = 0
        for index, line in enumerate(paths[topic].read_text(encoding="utf-8").splitlines(), 1):
            if not line.strip() or line.lstrip().startswith("#"):
                continue
            word, *names = line.split()
            where = f"dictionary/{topic}.txt:{index}"
            if not re.fullmatch(r"[a-zA-Z_][a-zA-Z_0-9]{0,38}", word):
                raise ValueError(f"{where} 잘못된 표제어 {word}")
            for name in names:
                if (word, name) != ("deque", "덱") and not re.fullmatch(r"[가-힣]{2,39}", name):
                    raise ValueError(f"{where} 잘못된 별칭 {name}")
            for token in [word.lower(), *names]:
                if token in seen:
                    raise ValueError(f"{where} 중복 {token} (기존 위치 {seen[token]})")
                seen[token] = where
            output.append(" ".join([word, *names]))
            terms += 1
            aliases += len(names)
        if not terms:
            raise ValueError(f"{topic} 사전이 비어 있습니다")
        counts[topic] = (terms, aliases)
    return "\n".join(output) + "\n", counts


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--readme", action="store_true")
    args = parser.parse_args()
    body, counts = collect(ROOT / "dictionary")
    total, aliases = map(sum, zip(*counts.values()))
    print(f"{len(counts)}개 분야 · 표제어 {total:,}개 · 별칭 {aliases:,}개")
    if args.output:
        args.output.write_text(body, encoding="utf-8")
    if args.readme:
        readme = ROOT / "README.md"
        lines = ["| 분야 | 영어 표제어 | 한글 별칭 |", "|---|---:|---:|"]
        for key, (n, m) in counts.items():
            lines.append(f"| [{TOPICS[key]}](dictionary/{key}.txt) | {n} | {m} |")
        lines.append(f"| **총 {len(counts)}개 분야** | **{total:,}** | **{aliases:,}** |")
        content, replaced = re.subn(
            r"<!-- stats -->.*?<!-- /stats -->",
            "<!-- stats -->\n" + "\n".join(lines) + "\n<!-- /stats -->",
            readme.read_text(encoding="utf-8"), flags=re.S)
        if replaced != 1:
            raise ValueError("README 통계 영역을 찾지 못했습니다")
        readme.write_text(content, encoding="utf-8")


if __name__ == "__main__":
    try:
        main()
    except ValueError as error:
        sys.exit(str(error))
