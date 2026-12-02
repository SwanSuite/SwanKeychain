import Security

extension Keychain {
    /// Controls when newly created Keychain items can be accessed.
    public enum Accessibility: RawRepresentable, Sendable {
        /// Requires the device to be unlocked.
        case whenUnlocked

        /// Allows access after the first unlock following a restart, including while locked.
        case afterFirstUnlock

        /// Requires the device to be unlocked and keeps the item on this device.
        case whenUnlockedThisDeviceOnly

        /// Allows access after the first unlock and keeps the item on this device.
        case afterFirstUnlockThisDeviceOnly

        /// Requires a device passcode and an unlocked device. Removing the passcode deletes the item.
        case whenPasscodeSetThisDeviceOnly

        /// Creates a policy from a supported Security framework accessibility value.
        public init?(rawValue: CFString) {
            switch rawValue {
            case kSecAttrAccessibleWhenUnlocked: self = .whenUnlocked
            case kSecAttrAccessibleAfterFirstUnlock: self = .afterFirstUnlock
            case kSecAttrAccessibleWhenUnlockedThisDeviceOnly: self = .whenUnlockedThisDeviceOnly
            case kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly: self = .afterFirstUnlockThisDeviceOnly
            case kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly: self = .whenPasscodeSetThisDeviceOnly
            default: return nil
            }
        }

        /// The corresponding `kSecAttrAccessible` value.
        public var rawValue: CFString {
            switch self {
            case .whenUnlocked: kSecAttrAccessibleWhenUnlocked
            case .afterFirstUnlock: kSecAttrAccessibleAfterFirstUnlock
            case .whenUnlockedThisDeviceOnly: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            case .afterFirstUnlockThisDeviceOnly: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            case .whenPasscodeSetThisDeviceOnly: kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly
            }
        }

        var allowsSynchronization: Bool {
            switch self {
            case .whenUnlocked, .afterFirstUnlock: true
            default: false
            }
        }
    }
}
