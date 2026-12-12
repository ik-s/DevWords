import Foundation

@main struct DictionaryTests {
  static func main() throws {
    let data = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
    let engine = DictionaryEngine(data)
    let examples: [(String, String?)] = [
      ("피포 ", "fifo "), ("랴래 ", "fifo "), ("피포이다.", "fifo이다."), ("여기서 랴래는 ", "fifo는 "),
      ("함수 인큐(", "enqueue("), ("ㅔㅕ노(", "push("), ("에이피아이를 ", "api를 "),
      ("스택 ", nil), ("피포트 ", nil), ("피포", nil), ("fifo ", nil), ("정렬 ", nil),
      ("한글 ", nil), ("👩‍💻 함수 디큐(", "dequeue("), ("디에프에스로 ", "dfs로 "),
      ("자료구조 ", nil), ("큐 ", nil), ("함수 ", nil), ("랙 ", nil), ("잠금 ", nil),
      ("유즈스테이트(", "useState("), ("랴래\u{a0}", "fifo\u{a0}"), ("my피포 ", nil),
      ("랴래!", "fifo!"), ("파이썬으로는 ", "python으로는 "), ("코틀린에서 ", "kotlin에서 "),
      ("데이터베이스 ", nil), ("getElementById(", nil), ("트랜잭션은 ", "transaction은 "),
      ("a_fifo ", nil), ("세마포어 ", "semaphore "), ("ㅕ8 ", "u8 "),
    ]
    for (typed, expected) in examples {
      let result = engine.match(typed)
      precondition(result?.1 == expected, "입력 \(typed) 결과 \(String(describing:result))")
      if let (before, _) = result { precondition(typed.hasSuffix(before)) }
    }
    var words = 0
    var aliases = 0
    for line in data.split(separator: "\n") where !line.hasPrefix("#") {
      let fields = line.split(separator: " ").map(String.init)
      let name = fields[0]
      precondition(engine.english[name.lowercased()] == name, name)
      words += 1
      for alias in fields.dropFirst() {
        precondition(engine.match(alias + " ")?.1 == name + " ", alias)
        precondition(engine.match(alias + "는 ")?.1 == name + "는 ", alias)
        aliases += 1
      }
    }
    precondition(engine.english.count == words && engine.aliases.count == aliases)
    print("통과 · 예문 \(examples.count)개 · 표제어 \(words)개 · 별칭 \(aliases)개와 조사 결합")
  }
}
