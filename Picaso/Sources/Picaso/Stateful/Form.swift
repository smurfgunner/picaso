public struct Form: Decodable, Sendable {
  let idle: String
  let loading: String
  let complete: String
  
  public enum State: String, Decodable, Sendable, CaseIterable {
    case idle
    case loading
    case complete
  }
  
  func value(for state: State) -> String {
    switch state {
    case .idle:
      return idle
    case .loading:
      return loading
    case .complete:
      return complete
    }
  }
}
