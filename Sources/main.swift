import ApplicationServices
import Cocoa

let files = FileManager.default
let folder = files.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
  .appendingPathComponent("DevWords", isDirectory: true)
let dictionary = folder.appendingPathComponent("terms.txt")
let bundled = Bundle.main.url(forResource: "terms", withExtension: "txt")!
if CommandLine.arguments.contains("--self-test") {
  let sample = DictionaryEngine(try String(contentsOf: bundled, encoding: .utf8))
  guard sample.match("피포는 ")?.1 == "fifo는 ", sample.match("랴래 ")?.1 == "fifo " else { exit(1) }
  print("DevWords 사전 확인 완료")
  exit(0)
}
let app = NSApplication.shared
if NSRunningApplication.runningApplications(withBundleIdentifier: "local.notion.devwords").contains(
  where: { $0.processIdentifier != ProcessInfo.processInfo.processIdentifier })
{
  exit(0)
}
app.setActivationPolicy(.accessory)
let bar = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
do {
  try files.createDirectory(at: folder, withIntermediateDirectories: true)
  if !files.fileExists(atPath: dictionary.path) {
    let legacy = files.homeDirectoryForCurrentUser.appendingPathComponent(
      "Applications/DevWords/terms.txt")
    try files.copyItem(at: files.fileExists(atPath: legacy.path) ? legacy : bundled, to: dictionary)
  }
} catch {
  NSAlert(error: error).runModal()
  exit(1)
}
var engine = DictionaryEngine("")
var enabled = true
var monitor: Any?
var pending: DispatchWorkItem?
let target = "notion.id"
func attr(_ e: AXUIElement, _ key: String) -> CFTypeRef? {
  var v: CFTypeRef?
  AXUIElementCopyAttributeValue(e, key as CFString, &v)
  return v
}
func selection(_ e: AXUIElement) -> CFRange? {
  guard let v = attr(e, "AXSelectedTextRange"), CFGetTypeID(v) == AXValueGetTypeID() else {
    return nil
  }
  var r = CFRange()
  guard AXValueGetValue(v as! AXValue, .cfRange, &r) else { return nil }
  return r
}
func read(_ e: AXUIElement, _ loc: Int, _ len: Int) -> String? {
  var r = CFRange(location: loc, length: len)
  var v: CFTypeRef?
  guard
    AXUIElementCopyParameterizedAttributeValue(
      e, "AXStringForRange" as CFString, AXValueCreate(.cfRange, &r)!, &v) == .success
  else { return nil }
  return v as? String
}
@discardableResult func selectRange(_ e: AXUIElement, _ loc: Int, _ len: Int) -> Bool {
  var r = CFRange(location: loc, length: len)
  return AXUIElementSetAttributeValue(
    e, "AXSelectedTextRange" as CFString, AXValueCreate(.cfRange, &r)!) == .success
}
func correct(_ pid: pid_t) {
  guard enabled, let active = NSWorkspace.shared.frontmostApplication,
    active.bundleIdentifier == target, active.processIdentifier == pid
  else { return }
  let a = AXUIElementCreateApplication(pid)
  AXUIElementSetMessagingTimeout(a, 0.12)
  guard let f = attr(a, "AXFocusedUIElement") else { return }
  let e = f as! AXUIElement
  guard attr(e, "AXRole") as? String == "AXTextArea", let r = selection(e), r.length == 0,
    r.location > 1
  else { return }
  let n = min(48, r.location)
  guard let prefix = read(e, r.location - n, n), let (before, after) = engine.match(prefix) else {
    return
  }
  let count = before.utf16.count
  let start = r.location - count
  guard start >= 0, let current = selection(e), current.length == 0, current.location == r.location,
    NSWorkspace.shared.frontmostApplication?.processIdentifier == pid,
    selectRange(e, start, count)
  else { return }
  // Electron의 선택 범위가 비동기로 반영되므로, 일치할 때만 입력합니다.
  for _ in 0..<10 {
    if let pos = selection(e), pos.location == start, pos.length == count,
      attr(e, "AXSelectedText") as? String == before
    {
      break
    }
    usleep(4000)
  }
  guard let pos = selection(e), pos.location == start, pos.length == count,
    attr(e, "AXSelectedText") as? String == before,
    NSWorkspace.shared.frontmostApplication?.processIdentifier == pid,
    let currentFocus = attr(a, "AXFocusedUIElement"), CFEqual(currentFocus, e)
  else {
    if let s = selection(e), s.location == start, s.length == count {
      selectRange(e, r.location, 0)
    }
    return
  }
  // AXSelectedText 쓰기는 Electron에서 성공을 반환해도 반영되지 않을 수 있습니다.
  let chars = Array(after.utf16)
  for down in [true, false] {
    guard let event = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: down) else {
      return
    }
    event.flags = []
    event.keyboardSetUnicodeString(stringLength: chars.count, unicodeString: chars)
    event.postToPid(pid)
    usleep(6000)
  }
}
var lastReady: Bool?
func refresh() {
  bar.button?.title = !AXIsProcessTrusted() ? "한→en!" : enabled ? "한→en" : "한→en ⏸"
  if AXIsProcessTrusted() && monitor == nil {
    monitor = NSEvent.addGlobalMonitorForEvents(matching: [
      .keyDown, .leftMouseDown, .rightMouseDown,
    ]) { event in
      pending?.cancel()
      guard enabled, event.type == .keyDown, let active = NSWorkspace.shared.frontmostApplication,
        active.bundleIdentifier == target,
        event.modifierFlags.intersection([.command, .option, .control]).isEmpty,
        [49, 43, 47, 44, 41, 18, 25, 29, 33, 30].contains(Int(event.keyCode))
      else { return }
      let pid = active.processIdentifier
      let task = DispatchWorkItem { correct(pid) }
      pending = task
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.035, execute: task)
    }
  }
  let ready = AXIsProcessTrusted() && monitor != nil
  if lastReady != ready {
    lastReady = ready
    try? (ready ? "ready" : "permission-needed").write(
      to: dictionary.deletingLastPathComponent().appendingPathComponent(".permission-status"),
      atomically: true, encoding: .utf8)
  }
}
class Actions: NSObject {
  @objc func pause(_ item: NSMenuItem) {
    enabled.toggle()
    item.title = enabled ? "일시 정지" : "변환 재개"
    refresh()
  }
  @objc func edit() { NSWorkspace.shared.open(dictionary) }
  @objc func reload() {
    guard let contents = try? String(contentsOf: dictionary, encoding: .utf8) else {
      info.title = "terms.txt 파일을 확인해 주세요"
      return
    }
    engine = DictionaryEngine(contents)
    info.title = "노션 전용 · 영어 \(engine.english.count)개 · 별칭 \(engine.aliases.count)개"
  }
  @objc func restore() {
    let prompt = NSAlert()
    prompt.messageText = "개인 사전을 백업하고 이 버전의 기본 사전으로 바꿀까요?"
    prompt.informativeText = folder.path
    prompt.addButton(withTitle: "복원")
    prompt.addButton(withTitle: "취소")
    guard prompt.runModal() == .alertFirstButtonReturn else { return }
    do {
      try files.copyItem(
        at: dictionary, to: folder.appendingPathComponent("terms-\(UUID().uuidString).bak"))
      try Data(contentsOf: bundled).write(to: dictionary, options: .atomic)
      reload()
    } catch { NSAlert(error: error).runModal() }
  }
  @objc func permission() {
    _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
    refresh()
  }
  @objc func quit() { app.terminate(nil) }
}
let actions = Actions()
let menu = NSMenu()
let info = NSMenuItem()
menu.addItem(info)
func add(_ name: String, _ fn: Selector) {
  let item = NSMenuItem(title: name, action: fn, keyEquivalent: "")
  item.target = actions
  menu.addItem(item)
}
add("일시 정지", #selector(Actions.pause(_:)))
add("용어 사전 편집", #selector(Actions.edit))
add("사전 다시 읽기", #selector(Actions.reload))
add("기본 사전 복원", #selector(Actions.restore))
add("손쉬운 사용 권한 확인", #selector(Actions.permission))
add("종료", #selector(Actions.quit))
bar.menu = menu
actions.reload()
actions.permission()
Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in refresh() }
app.run()
