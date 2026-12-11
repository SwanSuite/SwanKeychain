# SwanKeychain

[![Swift 6](https://img.shields.io/badge/Swift-6-52B1F4.svg)](https://www.swift.org/)
[![Swift Package Manager](https://img.shields.io/badge/Swift_Package_Manager-compatible-52B1F4.svg)](https://www.swift.org/documentation/package-manager/)
![Platforms](https://img.shields.io/badge/platforms-macOS_%7C_iOS_%7C_tvOS_%7C_watchOS-lightgrey.svg)
[![MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

[![English](https://img.shields.io/badge/Language-English-EBAC73.svg)](README.md)

SwanKeychain — пакет Swift для хранения секретов приложения в Apple Keychain. Поддерживает записи общего типа для строк UTF-8, двоичных данных `Data`, значений в формате JSON и моделей SwanCore `Storable`.

## Требования

Swift 6.0 или новее. macOS 10.15, iOS 13, tvOS 13 или watchOS 6 и новее. Пакет зависит от SwanCore.

## Подключение

Добавьте пакет в Xcode и подключите продукт `SwanKeychain` либо добавьте его в свой Swift-пакет.

```swift
.package(url: "https://github.com/SwanSuite/SwanKeychain", from: "1.1.0")
```

```swift
.product(name: "SwanKeychain", package: "SwanKeychain")
```

## Использование

```swift
import SwanKeychain

let service = Keychain.Service(id: "com.example.credentials")
try await service.save(account: "session", password: token)
let savedToken = try await service.fetchPassword(account: "session")
try await service.delete(account: "session")
```

- Для двоичных данных используйте `save(account:data:)` и `fetchData(account:)`.
- Для значений в формате JSON используйте `save(account:value:)` и `fetchValue(_:account:)`. Можно передать свой `JSONEncoder` или `JSONDecoder`.
- Для модели SwanCore `Storable` используйте `save(_:)`, `fetch(_:id:)` и `delete(_:id:)`. Составной ключ модели становится аккаунтом записи в Keychain.
- Ошибки Security доступны как `Keychain.Error.security(status)`.

## Доступ и синхронизация

Синхронизация выключена по умолчанию. Для её включения на iOS, macOS и watchOS передайте `synchronizable: true`. tvOS хранит записи приложения локально. Явный `accessGroup` требует соответствующего entitlement Keychain Sharing. Если группа не указана, вставка использует группу по умолчанию там, где группы применимы. Остальные операции могут искать записи во всех доступных приложению группах.

Параметр `accessibility` задаёт политику для новых записей, например `.afterFirstUnlockThisDeviceOnly`. Обновление сохраняет политику существующей записи. Политики `ThisDeviceOnly` несовместимы с синхронизацией. На macOS явная группа или политика доступности выбирает Data Protection Keychain.

Для проверки синхронизации между iPhone, Mac и Apple Watch используйте [демо iCloud Keychain](Demo/README.ru.md).

[Лицензия MIT](LICENSE)
