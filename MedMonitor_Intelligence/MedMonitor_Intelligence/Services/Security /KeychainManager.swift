//
//  KeychainManager.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//
//  Wraps the iOS Security framework Keychain API.
//  The Keychain is hardware-backed encrypted storage.
//  the correct place to store any sensitive credential in a healthcare app.
//  Conforms to KeychainServiceProtocol so a mock can replace it in tests.

import Foundation
import Security

// - Keychain Keys
// Centralised constants so key strings are never hardcoded across the codebase.
enum KeychainKey {
    static let userId           = "com.medmonitor.userId"
    static let passwordHash     = "com.medmonitor.passwordHash"
    static let biometricEnabled = "com.medmonitor.biometricEnabled"
}

//  - KeychainManager
final class KeychainManager: KeychainServiceProtocol {

    //  Save
    // Stores a string value under the given key.
    // Deletes any existing entry first to avoid duplicate-item errors.
    @discardableResult
    func save(key: String, value: String) -> Bool {
        guard let data = value.data(using: .utf8) else { return false }

        // Remove any existing item for this key before adding the new one.
        delete(key: key)

        let query: [CFString: Any] = [
            kSecClass:          kSecClassGenericPassword,
            kSecAttrAccount:    key,
            kSecValueData:      data,
            // Only accessible when device is unlocked — required for healthcare data.
            kSecAttrAccessible: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]

        return SecItemAdd(query as CFDictionary, nil) == errSecSuccess
    }

    // Retrieve
    // Looks up a previously saved string by key.
    // Returns nil if the item does not exist or cannot be decoded.
    func retrieve(key: String) -> String? {
        let query: [CFString: Any] = [
            kSecClass:       kSecClassGenericPassword,
            kSecAttrAccount: key,
            kSecReturnData:  true,            // return the raw stored data
            kSecMatchLimit:  kSecMatchLimitOne // only return the first match
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess,
              let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return nil
        }
        return value
    }

    //  Delete
    // Removes the item for the given key.
    // Returns true if deleted or item did not exist.
    @discardableResult
    func delete(key: String) -> Bool {
        let query: [CFString: Any] = [
            kSecClass:       kSecClassGenericPassword,
            kSecAttrAccount: key
        ]

        let status = SecItemDelete(query as CFDictionary)
        // errSecItemNotFound is fine — the item simply wasn't there.
        return status == errSecSuccess || status == errSecItemNotFound
    }
}
