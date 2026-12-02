//
//  Keychain.Error.swift
//  SwanKit
//
//  Created by Stanislav Pletnev on 2026-07-16.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import Foundation
import Security

extension Keychain {

    /// An error raised while accessing Keychain items or converting their values.
    public enum Error: LocalizedError, Equatable {

        /// A Security framework operation failed with the given status code.
        case security(OSStatus)

        /// The stored value or attributes could not be decoded.
        case genericPasswordParsingError

        /// The password could not be encoded as UTF-8.
        case passwordEncodingError

        /// A device-only accessibility policy was combined with iCloud synchronization.
        case incompatibleAccessibilityWithSynchronization

        public var errorDescription: String? {
            switch self {
            case .security(let status):
                let message = SecCopyErrorMessageString(status, nil) as String?
                return "Keychain error \(status)\(message.map { ": \($0)" } ?? "")"
            case .genericPasswordParsingError:
                return "The Keychain item could not be decoded."
            case .passwordEncodingError:
                return "The password could not be encoded as UTF-8."
            case .incompatibleAccessibilityWithSynchronization:
                return "Device-only Keychain items cannot synchronize through iCloud."
            }
        }
    }
}
