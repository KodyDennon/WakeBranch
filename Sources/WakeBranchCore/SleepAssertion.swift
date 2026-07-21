import Foundation
import IOKit.pwr_mgt

public final class SleepAssertion {
  private var assertionID = IOPMAssertionID(0)

  public var isActive: Bool { assertionID != 0 }

  public init() {}

  @discardableResult
  public func acquire() -> Bool {
    guard !isActive else { return true }

    let reason = "Visual Studio Code is open" as CFString
    let result = IOPMAssertionCreateWithName(
      kIOPMAssertionTypePreventUserIdleSystemSleep as CFString,
      IOPMAssertionLevel(kIOPMAssertionLevelOn),
      reason,
      &assertionID
    )

    if result != kIOReturnSuccess {
      assertionID = 0
      return false
    }

    return true
  }

  public func release() {
    guard isActive else { return }
    IOPMAssertionRelease(assertionID)
    assertionID = 0
  }

  deinit {
    release()
  }
}
