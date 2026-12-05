# SwanKeychain iCloud Keychain Demo

[![Русский](https://img.shields.io/badge/Language-%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9-52B1F4.svg)](README.ru.md)

Open [SwanKeychainDemo.xcodeproj](SwanKeychainDemo.xcodeproj). Select the same Apple Developer team under **Signing & Capabilities** for all targets you plan to use. The project uses the local SwanKeychain package and requests the same Keychain Access Group on each platform.

The group's full name comes from the `SWAN_KEYCHAIN_GROUP` build setting and is used in both the signed entitlement and the app's configuration. If your provisioning profiles use a different App ID prefix, set this build setting to the full group authorized by all profiles.

## Verify synchronization

1. On the physical devices, sign in with the same Apple Account and enable iCloud Passwords & Keychain. For Apple Watch, use a watch paired with that iPhone.
2. Run `SwanKeychainDemo-iOS`, `SwanKeychainDemo-macOS`, or `SwanKeychainDemo-watchOS` on the respective device. On each, enter the same unused account name and keep **Sync with iCloud** enabled.
3. On the receiver, tap **Read**, then **Wait for Change**. On the other device, tap **Save New Value**. Compare the displayed UUIDs when the receiver detects the change.
4. Reverse the device roles and save a new value. Compare the UUIDs again.
5. On the receiver, read the current value and start waiting. On the other device, tap **Delete**. Expect **Value deleted** on the receiver.
6. Repeat with a different account and **Sync with iCloud** off on both devices. A value saved on one device should remain absent on the other.

**Wait for Change** polls for up to 90 seconds. iCloud may take longer, so read again if a synchronized change is still pending. The demo writes generated UUIDs. Use an account name reserved for this demo.

tvOS is outside this test matrix because iCloud Keychain does not synchronize app Keychain items on tvOS. Simulator builds can verify the UI and package integration. Use signed apps on physical devices to verify cross-device synchronization.
