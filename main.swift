// Copy on select: after a mouse drag or a double/triple click, copy the selection.
import ApplicationServices
import Cocoa
import ServiceManagement

// Apps where dragging moves things instead of selecting text.
let excludedApps: Set<String> = ["com.apple.finder"]

let dragThreshold: CGFloat = 5
let copyDelay = 0.15
let keyC: CGKeyCode = 8

var downPoint = CGPoint.zero
var eventTap: CFMachPort?

func selectedText() -> String? {
    var focused: CFTypeRef?
    let system = AXUIElementCreateSystemWide()
    guard AXUIElementCopyAttributeValue(system, kAXFocusedUIElementAttribute as CFString, &focused) == .success,
          let element = focused, CFGetTypeID(element) == AXUIElementGetTypeID()
    else { return nil }
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element as! AXUIElement, kAXSelectedTextAttribute as CFString, &value) == .success
    else { return nil }
    return value as? String
}

func pressCopy() {
    let source = CGEventSource(stateID: .combinedSessionState)
    for isDown in [true, false] {
        let event = CGEvent(keyboardEventSource: source, virtualKey: keyC, keyDown: isDown)
        event?.flags = .maskCommand
        event?.post(tap: .cghidEventTap)
    }
}

func copySelection() {
    guard let app = NSWorkspace.shared.frontmostApplication,
          !excludedApps.contains(app.bundleIdentifier ?? "")
    else { return }
    // Ask the app for its selection first: no keystroke, no beep.
    if let text = selectedText(), !text.isEmpty {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        return
    }
    // Apps that do not report their selection (some browsers, Electron apps).
    pressCopy()
}

let onMouse: CGEventTapCallBack = { _, type, event, _ in
    switch type {
    case .tapDisabledByTimeout, .tapDisabledByUserInput:
        if let tap = eventTap { CGEvent.tapEnable(tap: tap, enable: true) }
    case .leftMouseDown:
        downPoint = event.location
    case .leftMouseUp:
        let up = event.location
        let clicks = event.getIntegerValueField(.mouseEventClickState)
        let dragged = abs(up.x - downPoint.x) > dragThreshold || abs(up.y - downPoint.y) > dragThreshold
        if dragged || clicks >= 2 {
            DispatchQueue.main.asyncAfter(deadline: .now() + copyDelay) { copySelection() }
        }
    default:
        break
    }
    return Unmanaged.passUnretained(event)
}

func startTap() -> Bool {
    let mask = CGEventMask(1 << CGEventType.leftMouseDown.rawValue | 1 << CGEventType.leftMouseUp.rawValue)
    guard let tap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .listenOnly,
                                      eventsOfInterest: mask, callback: onMouse, userInfo: nil)
    else { return false }
    eventTap = tap
    let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
    CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
    CGEvent.tapEnable(tap: tap, enable: true)
    return true
}

// Start at login. Registering twice is harmless.
do { try SMAppService.mainApp.register() } catch { NSLog("CopyOnSelect: login item not registered: \(error)") }

// Ask for Accessibility once, then wait until it is granted.
let prompt = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
_ = AXIsProcessTrustedWithOptions(prompt)
Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { timer in
    guard AXIsProcessTrusted(), startTap() else { return }
    NSLog("CopyOnSelect: running")
    timer.invalidate()
}.fire()

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
app.run()
