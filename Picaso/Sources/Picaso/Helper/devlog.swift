public func devlog(_ message: Any..., file: StaticString = #file, line: UInt = #line) {
  print("[devlog] \(file):\(line): \(message)")
}
