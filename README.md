# Атлет — iOS: тренировки, питание, сон

Нативное SwiftUI-приложение для iPhone: программа тренировок в зале с автопрогрессией весов, дневник питания (калории и БЖУ), контроль сна и замеров. Все данные — локально на телефоне, интеграция с Apple Здоровьем.

- Цель проекта и полный дизайн: [спека](docs/superpowers/specs/2026-11-28-atlet-ios-fitness-app-design.md)
- План реализации: [план](docs/superpowers/plans/2026-11-28-atlet-ios-fitness-app.md)

## Структура

- `Atlet/` — исходники приложения (SwiftUI + SwiftData, iOS 17+)
- `AtletCore/` — SwiftPM-пакет с чистой логикой (прогрессия, калории, статистика) и её юнит-тестами
- `AtletTests/` — тесты уровня приложения (SwiftData-модели, сидер, бэкап)
- `project.yml` — описание Xcode-проекта для [XcodeGen](https://github.com/yonaskolb/XcodeGen); `.xcodeproj` генерируется, в git не хранится
- `.github/workflows/ios.yml` — CI: сборка + тесты на macOS-раннере; ручной запуск (`workflow_dispatch`) выгружает неподписанный IPA артефактом

## Сборка

Локально (нужен Mac с Xcode 16+):

```bash
brew install xcodegen
xcodegen generate
open Atlet.xcworkspace
```

В облаке: push в репозиторий → вкладка Actions → job `test` собирает проект и гоняет тесты. Ручной запуск workflow выгружает IPA (без подписи).

## Установка на iPhone (без Mac)

1. Actions → `iOS CI` → Run workflow (или взять IPA из последнего ручного запуска) → скачать артефакт `Atlet-ipa`.
2. На Windows установить [Sideloadly](https://sideloadly.io/).
3. Подключить iPhone по кабелю, в Sideloadly выбрать IPA, ввести свой Apple ID → Start.
4. На телефоне: Настройки → Основные → VPN и управление устройством → доверять своему сертификату.

Ограничения бесплатного Apple ID: приложение переустанавливать каждые 7 дней, максимум 3 sideload-приложения. При платном Apple Developer ($99/год) — подпись и TestFlight без переустановок.

## Bundle ID

По умолчанию `com.example.atlet` (плейсхолдер). Для установки на устройство замените на свой в `project.yml` (`PRODUCT_BUNDLE_IDENTIFIER`) и перегенерируйте проект.

## Тесты

Чистая логика — SwiftPM-пакет `AtletCore` (калории, прогрессия, 1ПМ, статистика, каталоги):

```bash
cd AtletCore && swift test
```

В CI это выполняется автоматически (шаг `AtletCore tests`). Тесты SwiftData-уровня (модели, сидер, бэкап) гоняются через `xcodebuild test` на симуляторе в CI.

## Ограничения

- iOS 17+ (SwiftData, Swift Charts).
- Приложение полностью офлайн; HealthKit необязателен (ручной ввод везде).
- Интерфейс на русском.
