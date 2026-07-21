import AppKit
import ServiceManagement
import WakeBranchCore

private enum AppState: String {
  case paused
  case waiting
  case active
  case error
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
  private let enabledKey = "WakeBranchEnabled"
  private let sleepAssertion = SleepAssertion()
  private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
  private let menu = NSMenu()

  private var statusMenuItem = NSMenuItem()
  private var detailMenuItem = NSMenuItem()
  private var enabledMenuItem = NSMenuItem()
  private var launchAtLoginMenuItem = NSMenuItem()
  private var runningApplicationsObservation: NSKeyValueObservation?
  private var lastLoggedState: AppState?

  private var isEnabled: Bool {
    get { UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true }
    set { UserDefaults.standard.set(newValue, forKey: enabledKey) }
  }

  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApp.setActivationPolicy(.accessory)
    configureMenu()
    observeRunningApplications()
  }

  func applicationWillTerminate(_ notification: Notification) {
    runningApplicationsObservation?.invalidate()
    sleepAssertion.release()
  }

  func menuWillOpen(_ menu: NSMenu) {
    refreshState()
    refreshLoginItemState()
  }

  private func configureMenu() {
    menu.delegate = self
    menu.autoenablesItems = false

    statusMenuItem = NSMenuItem(title: "WakeBranch", action: nil, keyEquivalent: "")
    statusMenuItem.isEnabled = false
    statusMenuItem.image = symbol("point.3.connected.trianglepath.dotted", pointSize: 17)
    menu.addItem(statusMenuItem)

    detailMenuItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    detailMenuItem.isEnabled = false
    menu.addItem(detailMenuItem)
    menu.addItem(.separator())

    enabledMenuItem = NSMenuItem(
      title: "Watch Visual Studio Code",
      action: #selector(toggleEnabled),
      keyEquivalent: "e"
    )
    enabledMenuItem.target = self
    menu.addItem(enabledMenuItem)

    launchAtLoginMenuItem = NSMenuItem(
      title: "Launch at Login",
      action: #selector(toggleLaunchAtLogin),
      keyEquivalent: ""
    )
    launchAtLoginMenuItem.target = self
    menu.addItem(launchAtLoginMenuItem)

    menu.addItem(.separator())

    let sleepModeItem = NSMenuItem(
      title: "Display sleep remains unchanged",
      action: nil,
      keyEquivalent: ""
    )
    sleepModeItem.isEnabled = false
    sleepModeItem.image = symbol("display", pointSize: 13)
    menu.addItem(sleepModeItem)

    menu.addItem(.separator())

    let aboutItem = NSMenuItem(
      title: "About WakeBranch",
      action: #selector(showAbout),
      keyEquivalent: ""
    )
    aboutItem.target = self
    menu.addItem(aboutItem)

    let quitItem = NSMenuItem(
      title: "Quit WakeBranch",
      action: #selector(NSApplication.terminate(_:)),
      keyEquivalent: "q"
    )
    menu.addItem(quitItem)

    statusItem.menu = menu
    statusItem.button?.image = symbol("moon.zzz.fill", pointSize: 15)
    statusItem.button?.imagePosition = .imageOnly
    statusItem.button?.toolTip = "WakeBranch — waiting for Visual Studio Code"
    statusItem.button?.setAccessibilityLabel("WakeBranch status")

    refreshLoginItemState()
  }

  private func observeRunningApplications() {
    runningApplicationsObservation = NSWorkspace.shared.observe(
      \.runningApplications,
      options: [.initial, .new]
    ) { [weak self] _, _ in
      DispatchQueue.main.async {
        self?.refreshState()
      }
    }
  }

  @objc private func toggleEnabled() {
    isEnabled.toggle()
    refreshState()
  }

  @objc private func toggleLaunchAtLogin() {
    do {
      switch SMAppService.mainApp.status {
      case .enabled, .requiresApproval:
        try SMAppService.mainApp.unregister()
      case .notRegistered, .notFound:
        try SMAppService.mainApp.register()
      @unknown default:
        try SMAppService.mainApp.register()
      }
      refreshLoginItemState()
    } catch {
      showLoginItemError(error)
    }
  }

  @objc private func showAbout() {
    NSApp.activate(ignoringOtherApps: true)
    NSApp.orderFrontStandardAboutPanel(options: [
      .credits: NSAttributedString(
        string:
          "Keeps macOS awake only while Visual Studio Code is open.\n\nNo tracking. No network access. No account."
      )
    ])
  }

  private func refreshState() {
    let editorIsRunning = NSWorkspace.shared.runningApplications.contains { application in
      VSCodeDetector.isVSCode(
        bundleIdentifier: application.bundleIdentifier,
        localizedName: application.localizedName
      )
    }

    let mode = WakePolicy.mode(isEnabled: isEnabled, editorIsRunning: editorIsRunning)
    let state: AppState

    switch mode {
    case .paused:
      sleepAssertion.release()
      state = .paused
    case .waitingForEditor:
      sleepAssertion.release()
      state = .waiting
    case .active:
      state = sleepAssertion.acquire() ? .active : .error
    }

    if state != lastLoggedState {
      NSLog(
        "WakeBranch state: %@; Visual Studio Code running: %@",
        state.rawValue,
        editorIsRunning ? "yes" : "no"
      )
      lastLoggedState = state
    }

    render(state: state)
  }

  private func render(state: AppState) {
    enabledMenuItem.state = isEnabled ? .on : .off

    switch state {
    case .active:
      statusMenuItem.title = "Keeping your Mac awake"
      detailMenuItem.title = "Visual Studio Code is open"
      statusMenuItem.image = tintedSymbol(
        "point.3.connected.trianglepath.dotted",
        color: .systemMint,
        pointSize: 17
      )
      statusItem.button?.image = symbol("bolt.fill", pointSize: 15)
      statusItem.button?.contentTintColor = .systemMint
      statusItem.button?.toolTip = "WakeBranch — keeping your Mac awake"
      statusItem.button?.setAccessibilityValue("Active")
    case .waiting:
      statusMenuItem.title = "Ready when Visual Studio Code opens"
      detailMenuItem.title = "Visual Studio Code is not running"
      statusMenuItem.image = symbol("moon.zzz.fill", pointSize: 17)
      statusItem.button?.image = symbol("moon.zzz.fill", pointSize: 15)
      statusItem.button?.contentTintColor = .secondaryLabelColor
      statusItem.button?.toolTip = "WakeBranch — waiting for Visual Studio Code"
      statusItem.button?.setAccessibilityValue("Waiting")
    case .error:
      statusMenuItem.title = "Could not prevent sleep"
      detailMenuItem.title = "Pause and resume WakeBranch to retry"
      statusMenuItem.image = symbol("exclamationmark.circle.fill", pointSize: 17)
      statusItem.button?.image = symbol("exclamationmark.triangle.fill", pointSize: 15)
      statusItem.button?.contentTintColor = .systemOrange
      statusItem.button?.toolTip = "WakeBranch — could not prevent sleep"
      statusItem.button?.setAccessibilityValue("Error")
    case .paused:
      statusMenuItem.title = "WakeBranch is paused"
      detailMenuItem.title = "Automatic sleep is unchanged"
      statusMenuItem.image = symbol("pause.circle.fill", pointSize: 17)
      statusItem.button?.image = symbol("pause.fill", pointSize: 15)
      statusItem.button?.contentTintColor = .tertiaryLabelColor
      statusItem.button?.toolTip = "WakeBranch — paused"
      statusItem.button?.setAccessibilityValue("Paused")
    }
  }

  private func refreshLoginItemState() {
    switch SMAppService.mainApp.status {
    case .enabled:
      launchAtLoginMenuItem.state = .on
      launchAtLoginMenuItem.title = "Launch at Login"
    case .requiresApproval:
      launchAtLoginMenuItem.state = .mixed
      launchAtLoginMenuItem.title = "Allow Launch at Login in Settings"
    case .notRegistered, .notFound:
      launchAtLoginMenuItem.state = .off
      launchAtLoginMenuItem.title = "Launch at Login"
    @unknown default:
      launchAtLoginMenuItem.state = .off
    }
  }

  private func showLoginItemError(_ error: Error) {
    NSApp.activate(ignoringOtherApps: true)
    let alert = NSAlert()
    alert.alertStyle = .warning
    alert.messageText = "Couldn’t change Launch at Login"
    alert.informativeText = error.localizedDescription
    alert.addButton(withTitle: "OK")
    alert.runModal()
  }

  private func symbol(_ name: String, pointSize: CGFloat) -> NSImage? {
    let image = NSImage(systemSymbolName: name, accessibilityDescription: nil)
    let configuration = NSImage.SymbolConfiguration(pointSize: pointSize, weight: .medium)
    return image?.withSymbolConfiguration(configuration)
  }

  private func tintedSymbol(_ name: String, color: NSColor, pointSize: CGFloat) -> NSImage? {
    symbol(name, pointSize: pointSize)?.withSymbolConfiguration(
      NSImage.SymbolConfiguration(paletteColors: [color])
    )
  }
}

@main
enum WakeBranchMain {
  static func main() {
    let application = NSApplication.shared
    let appDelegate = AppDelegate()
    application.delegate = appDelegate
    application.run()
  }
}
