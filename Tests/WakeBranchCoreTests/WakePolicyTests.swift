import XCTest

@testable import WakeBranchCore

final class WakePolicyTests: XCTestCase {
  func testPausedAlwaysWins() {
    XCTAssertEqual(
      WakePolicy.mode(isEnabled: false, editorIsRunning: true),
      .paused
    )
  }

  func testWaitsWithoutEditor() {
    XCTAssertEqual(
      WakePolicy.mode(isEnabled: true, editorIsRunning: false),
      .waitingForEditor
    )
  }

  func testActivatesForRunningEditor() {
    XCTAssertEqual(
      WakePolicy.mode(isEnabled: true, editorIsRunning: true),
      .active
    )
  }
}
