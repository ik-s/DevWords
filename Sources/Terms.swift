import Foundation

let initials = Array("rRseEfaqQtTdwWczxvg")
let vowels = "k o i O j p u P h hk ho hl y n nj np nl b m ml l".components(separatedBy: " ")
let ends = " r R rt s sw sg e f fr fa fq ft fx fv fg a q qt t T d w c z x v g".components(
  separatedBy: " ")
let consonants = "r R rt s sw sg e E f fr fa fq ft fx fv fg a q Q qt t T d w W c z x v g"
  .components(separatedBy: " ")
func keys(_ word: String) -> String {
  var s = ""
  for u in word.unicodeScalars {
    let n = Int(u.value)
    switch n {
    case 44032...55203:
      let a = n - 44032
      s.append(initials[a / 588])
      s += vowels[a / 28 % 21] + ends[a % 28]
    case 12593...12622: s += consonants[n - 12593]
    case 12623...12643: s += vowels[n - 12623]
    case 48...57, 95: s.unicodeScalars.append(u)
    default: return ""
    }
  }
  return s
}
struct DictionaryEngine {
  var aliases = [String: String](), english = [String: String]()
  let tails =
    "으로는 에서는 으로부터 에게서 이라는 이라고 이다 입니다 이면 이란 이며 인데 이고 에서 으로 로는 라는 라고 라면 란 보다 까지 부터 처럼 에게 에는 에도 에만 이나 과는 와는 이 가 은 는 을 를 의 로 에 도 만 와 과 인 다"
    .split(separator: " ").map(String.init)
  init(_ data: String) {
    for line in data.components(separatedBy: .newlines) {
      let w = line.split(whereSeparator: { $0.isWhitespace }).map(String.init)
      guard let name = w.first, !name.hasPrefix("#"),
        name.range(of: "^[a-zA-Z_][a-zA-Z_0-9]{0,38}$", options: .regularExpression) != nil
      else { continue }
      english[name.lowercased()] = name
      for a in w.dropFirst() { aliases[a] = name }
    }
  }
  func lookup(_ word: String) -> String? {
    if let v = aliases[word] { return v }
    // 한 음절만으로는 일반 한국어와 영타 실수를 구별하기 어렵습니다.
    guard word.count >= 2,
      word.unicodeScalars.contains(where: {
        (12593...12643).contains($0.value) || (44032...55203).contains($0.value)
      })
    else { return nil }
    return english[keys(word).lowercased()]
  }
  func convert(_ w: String) -> String? {
    if let a = lookup(w) { return a }
    for t in tails where w.hasSuffix(t) {
      if let a = lookup(String(w.dropLast(t.count))) { return a + t }
    }
    return nil
  }
  // Called only after two separate Space presses. macOS can substitute ". " for them.
  func doubleSpace(_ prefix: String) -> (String, String)? {
    let suffix = prefix.suffix(2)
    guard suffix.count == 2, let first = suffix.first, let last = suffix.last,
      " .\u{a0}".contains(first), " \u{a0}".contains(last),
      let (before, after) = match(String(prefix.dropLast(2)) + " ")
    else { return nil }
    return (String(before.dropLast()) + suffix, after)
  }

  func match(_ prefix: String) -> (String, String)? {
    guard let boundary = prefix.last, " \u{a0}.,!?()[]{}:;/".contains(boundary) else { return nil }
    let w = String(
      prefix.dropLast().reversed().prefix(while: { $0.isLetter || $0.isNumber || $0 == "_" })
        .reversed())
    guard !w.isEmpty, w.utf16.count < 40, let out = convert(w) else { return nil }
    return (w + String(boundary), out + String(boundary))
  }
}
