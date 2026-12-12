import Foundation

@main struct DictionaryTests {
  static func main() throws {
    let data = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
    let engine = DictionaryEngine(data)
    let examples = try JSONDecoder().decode(
      [[String?]].self, from: Data(contentsOf: URL(fileURLWithPath: "Tests/examples.json")))
    for row in examples {
      let typed = row[0]!
      let expected = row[1]
      let result = engine.match(typed)
      precondition(result?.1 == expected, "입력 \(typed) 결과 \(String(describing:result))")
      if let (before, _) = result { precondition(typed.hasSuffix(before)) }
    }
    let doubles = try JSONDecoder().decode(
      [[String?]].self, from: Data(contentsOf: URL(fileURLWithPath: "Tests/DoubleSpace.json")))
    for row in doubles {
      let typed = row[0]!
      let result = engine.doubleSpace(typed)
      precondition(result?.1 == row[1], "double space: \(typed)")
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
        let double = engine.doubleSpace(alias + "  ")
        precondition(double?.0 == alias + "  " && double?.1 == name + " ", alias)
        aliases += 1
      }
    }
    precondition(engine.english.count == words && engine.aliases.count == aliases)
    print("통과 · 예문 \(examples.count + doubles.count)개 · 표제어 \(words)개 · 별칭 \(aliases)개와 조사 결합")
  }
}
