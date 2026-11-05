import Carbon.HIToolbox
import Foundation

/// The one global shortcut, Control Option T. Registered through the Carbon hot key API,
/// which needs no permission, and swallowed so the app in front never sees it.
@MainActor
enum HotKey {
    static let label = "⌃⌥T"

    private static var action: (() -> Void)?
    private static var ref: EventHotKeyRef?

    /// True when the system refused the shortcut, most often because another app holds it.
    private(set) static var failed = false

    @discardableResult
    static func register(_ action: @escaping () -> Void) -> Bool {
        self.action = action
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let installed = InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            // Carbon delivers hot keys on the main thread.
            MainActor.assumeIsolated { HotKey.action?() }
            return noErr
        }, 1, &spec, nil, nil)
        let id = EventHotKeyID(signature: OSType(0x5354_4D52), id: 1)  // "STMR"
        let registered = RegisterEventHotKey(UInt32(kVK_ANSI_T), UInt32(controlKey | optionKey), id,
                                             GetApplicationEventTarget(), 0, &ref)
        failed = installed != noErr || registered != noErr
        if failed {
            NSLog("Sigma Timer: shortcut %@ not registered (handler %d, hot key %d)", label, installed, registered)
        }
        return !failed
    }
}
