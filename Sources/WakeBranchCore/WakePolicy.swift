public enum WakeMode: String, Equatable, Sendable {
  case paused
  case waitingForEditor
  case active
}

public enum WakePolicy {
  public static func mode(isEnabled: Bool, editorIsRunning: Bool) -> WakeMode {
    guard isEnabled else { return .paused }
    return editorIsRunning ? .active : .waitingForEditor
  }
}
