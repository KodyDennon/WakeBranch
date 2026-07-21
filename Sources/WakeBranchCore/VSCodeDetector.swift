public enum VSCodeDetector {
  public static let bundleIdentifiers: Set<String> = [
    "com.microsoft.VSCode",
    "com.microsoft.VSCodeInsiders",
    "com.visualstudio.code.oss",
  ]

  public static let applicationNames: Set<String> = [
    "Visual Studio Code",
    "Visual Studio Code - Insiders",
    "Code",
    "Code - Insiders",
    "Code - OSS",
  ]

  public static func isVSCode(bundleIdentifier: String?, localizedName: String?) -> Bool {
    if let bundleIdentifier, bundleIdentifiers.contains(bundleIdentifier) {
      return true
    }

    if let localizedName, applicationNames.contains(localizedName) {
      return true
    }

    return false
  }
}
