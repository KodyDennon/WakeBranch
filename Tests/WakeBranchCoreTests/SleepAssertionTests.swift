import XCTest

@testable import WakeBranchCore

final class SleepAssertionTests: XCTestCase {
  func testAssertionCanBeAcquiredAndReleased() {
    let assertion = SleepAssertion()

    XCTAssertTrue(assertion.acquire())
    XCTAssertTrue(assertion.isActive)

    assertion.release()
    XCTAssertFalse(assertion.isActive)
  }

  func testAcquireIsIdempotent() {
    let assertion = SleepAssertion()

    XCTAssertTrue(assertion.acquire())
    XCTAssertTrue(assertion.acquire())
    XCTAssertTrue(assertion.isActive)

    assertion.release()
  }
}
