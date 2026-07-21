import XCTest

@testable import WakeBranchCore

final class VSCodeDetectorTests: XCTestCase {
  func testRecognizesStableByBundleIdentifier() {
    XCTAssertTrue(
      VSCodeDetector.isVSCode(
        bundleIdentifier: "com.microsoft.VSCode",
        localizedName: nil
      )
    )
  }

  func testRecognizesInsidersByBundleIdentifier() {
    XCTAssertTrue(
      VSCodeDetector.isVSCode(
        bundleIdentifier: "com.microsoft.VSCodeInsiders",
        localizedName: nil
      )
    )
  }

  func testRecognizesOfficialCodeOSSBundleIdentifier() {
    XCTAssertTrue(
      VSCodeDetector.isVSCode(
        bundleIdentifier: "com.visualstudio.code.oss",
        localizedName: nil
      )
    )
  }

  func testFallsBackToApplicationName() {
    XCTAssertTrue(
      VSCodeDetector.isVSCode(
        bundleIdentifier: nil,
        localizedName: "Visual Studio Code"
      )
    )
  }

  func testRejectsHelperProcess() {
    XCTAssertFalse(
      VSCodeDetector.isVSCode(
        bundleIdentifier: "com.microsoft.VSCode.helper",
        localizedName: "Code Helper"
      )
    )
  }

  func testRejectsUnrelatedEditor() {
    XCTAssertFalse(
      VSCodeDetector.isVSCode(
        bundleIdentifier: "com.todesktop.230313mzl4w4u92",
        localizedName: "Cursor"
      )
    )
  }
}
