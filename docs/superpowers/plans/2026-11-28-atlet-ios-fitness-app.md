# «Атлет» (iOS fitness app) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Нативное SwiftUI-приложение для iPhone: тренировки с автопрогрессией весов, дневник питания с кольцами КБЖУ, сон и замеры — всё локально, с HealthKit, сборкой на GitHub Actions и установкой на айфон через Sideloadly.

**Architecture:** SwiftUI-приложение (4 вкладки) поверх SwiftData. Слой `Services` — чистые функции над value-типами (прогрессия, калории, 1ПМ, объём), тестируются Swift Testing; SwiftData-модели — тонкие контейнеры данных. HealthKit изолирован в `HealthKitService` с graceful fallback на ручной ввод.

**Tech Stack:** Swift 5.10+, SwiftUI, SwiftData (iOS 17+), Swift Charts, HealthKit, Swift Testing. Ноль сторонних зависимостей. Сборка: XcodeGen (`project.yml`) → GitHub Actions (`macos-15`, Xcode 16).

**Spec:** `docs/superpowers/specs/2026-11-28-atlet-ios-fitness-app-design.md`

## Global Constraints

- iOS deployment target **17.0**; только системные фреймворки, сторонних SPM/CocoaPods-зависимостей нет.
- Scheme и таргеты — латиницей: `Atlet`, `AtletTests`; отображаемое имя «Атлет» в Info.plist (`CFBundleDisplayName`).
- Bundle ID в `project.yml`: `com.example.atlet` (плейсхолдер, замена описана в README).
- Весь UI-текст — русские литералы строк.
- Формулы и значения из спеки, дословно: BMR Миффлин-Сан Жеор (`10·вес + 6.25·рост − 5·возраст + 5`, жен. −161), множители активности `[1.2, 1.375, 1.55, 1.6375, 1.725]`, профицит **+300 ккал**, белок **2 г/кг**, жиры **1 г/кг**, углеводы = `(ккал − 4·Б − 9·Ж)/4`; 1ПМ Эпли `вес × (1 + повторы/30)`; разгрузка **−10%** (округление вниз до 2,5 кг); пересчёт норм при **Δвеса ≥ 2 кг**; отдых по умолчанию **150 с** (низ) / **90 с** (верх).
- **Тесты выполняются только в CI** (на Windows нет Swift-тулчейна): каждый шаг «запустить тест» означает push в `main` и зелёный job `test` в GitHub Actions. Пушить можно батчами по несколько задач, но job должен быть зелёным до перехода к UI-задачам.
- Целевые симуляторы в CI: сборка `generic/platform=iOS Simulator`, тесты на `iPhone 16`.
- Коммит после каждой задачи; сообщение на русском, conventional-префикс (`feat:`, `test:`, `chore:`).

## Review Focus

Классы входов, которые спека подразумевает, но юнит-тесты задач по умолчанию не покрывают. Каждая строка закрыта тестом в своей задаче (или явным требованием к коду, если юнит-тест невозможен):

1. **Сон через полночь** (лёг 23:30, встал 06:40): длительность положительная (7 ч 10 мин), дата ночи = день подъёма. → тест `DurationMathTests` (Task 5).
2. **Прогрессия при пустой истории** (первое выполнение упражнения): использовать `startWeightKg`, действие = `useStart`, не увеличивать. → тест в `ProgressionServiceTests` (Task 4).
3. **Битый/чужой JSON при импорте**: `importData` бросает ошибку ДО изменения контейнера, данные не затронуты. → тест round-trip + corrupt (Task 7).
4. **Повторный сидинг** встроенного контента (каждый запуск приложения): счётчики не растут. → тест идемпотентности (Task 6).
5. **ISO-недели через границу года** (объём/серия): 30 дек → 2 янв — разные недели, серия не ломается. → тесты в `VolumeStatsTests` (Task 5).
6. **HealthKit отказ/недоступность**: `HealthKitService` ловит ошибки и возвращает fallback (nil/[]), UI показывает ручной ввод — юнит-тест невозможен, требование фиксируется код-ревью Task 11/13/14: ни одна строка UI не содержит `try!`/force-unwrap на вызовах HealthKit.

---

### Task 1: Каркас проекта + CI

**Files:**
- Create: `project.yml`
- Create: `.github/workflows/ios.yml`
- Create: `Atlet/AtletApp.swift`
- Create: `Atlet/RootTabView.swift`
- Create: `README.md`

**Interfaces:**
- Produces: `AtletApp` (@main), `RootTabView` с 4 вкладками: «Сегодня» (`house.fill`), «Тренировки» (`dumbbell.fill`), «Питание» (`fork.knife`), «Прогресс» (`chart.line.uptrend.xyaxis`); каждая вкладка — заглушка `ContentUnavailableView`. В `AtletApp`: `.modelContainer(for: [UserProfile.self, Exercise.self, ProgramTemplate.self, ProgramDay.self, PlannedExercise.self, WorkoutSession.self, SetEntry.self, FoodItem.self, MealEntry.self, SleepRecord.self, BodyMeasurement.self])`.
- Produces: CI job `test` (сборка+тесты) — все следующие задачи проверяются им.

- [ ] **Step 1: Написать `project.yml`** — XcodeGen: target `Atlet` (application, iOS 17.0, sources `Atlet`, info-props: `CFBundleDisplayName: Атлет`, `UILaunchScreen: {}`, `NSHealthShareUsageDescription`/`NSHealthUpdateUsageDescription` — русские тексты про чтение сна/веса/шагов и запись веса/тренировок), `PRODUCT_BUNDLE_IDENTIFIER: com.example.atlet`, `TARGETED_DEVICE_FAMILY: "1"`, `SWIFT_VERSION: 5.10`; target `AtletTests` (unit-test bundle, sources `AtletTests`, dependency `Atlet`); scheme `Atlet` (build все, test `AtletTests`).

- [ ] **Step 2: Написать `.github/workflows/ios.yml`** — триггеры push/pull_request/workflow_dispatch; job `test` на `macos-15`: checkout → `brew install xcodegen` → `xcodegen generate` → `xcodebuild build -scheme Atlet -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO` → `xcodebuild test -scheme Atlet -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO`. Job `ipa` только на `workflow_dispatch`: archive `-sdk iphoneos CODE_SIGNING_ALLOWED=NO` → mkdir Payload + zip → `Atlet.ipa` → `actions/upload-artifact`.

- [ ] **Step 3: Написать `Atlet/AtletApp.swift` и `Atlet/RootTabView.swift`** — @main + container из Interfaces + TabView с заглушками.

- [ ] **Step 4: Написать `README.md`** (черновик): что это, как CI собирает, плейсхолдер Bundle ID.

- [ ] **Step 5: Commit + push, убедиться CI зелёный**

```bash
git add project.yml .github Atlet README.md
git commit -m "chore: каркас проекта Atlet + CI (XcodeGen, GitHub Actions)"
git push
```
Expected: job `test` зелёный.

### Task 2: Модели SwiftData

**Files:**
- Create: `Atlet/Models/Enums.swift`, `Atlet/Models/UserProfile.swift`, `Atlet/Models/Exercise.swift`, `Atlet/Models/ProgramModels.swift`, `Atlet/Models/WorkoutModels.swift`, `Atlet/Models/FoodModels.swift`, `Atlet/Models/SleepAndBody.swift`
- Test: `AtletTests/PersistenceSmokeTests.swift`

**Interfaces:**
- Produces (все `@Model final class`, поля по спеке §5, имена фиксированы):
  - `enum MuscleGroup: String, Codable, CaseIterable { case chest, back, legs, shoulders, arms, core }` + `var displayName: String` (Грудь/Спина/Ноги/Плечи/Руки/Пресс).
  - `enum EquipmentType: String, Codable, CaseIterable { case barbell, dumbbell, cable, machine, bodyweight }` + `displayName` (Штанга/Гантели/Блок/Тренажёр/Свой вес).
  - `enum MealType: String, Codable, CaseIterable { case breakfast, lunch, dinner, snack }` + `displayName` (Завтрак/Обед/Ужин/Перекус).
  - `enum SleepSource: String, Codable { case manual, healthKit }`; `enum MeasurementSource: String, Codable { case manual, healthKit }`; `enum MeasurementType: String, Codable, CaseIterable { case weight, chest, waist, hips, arms, shoulders }` + `displayName` (Вес/Грудь/Талия/Бёдра/Руки/Плечи); `enum GoalMode: String, Codable { case auto, manual }`.
  - `UserProfile`: `isMale: Bool`, `birthDate: Date`, `heightCm: Double`, `activityLevel: Int`, `workoutsPerWeek: Int`, `targetKcal: Double`, `targetProteinG: Double`, `targetFatG: Double`, `targetCarbG: Double`, `goalMode: GoalMode`, `lastRecalcWeightKg: Double`.
  - `Exercise`: `name: String`, `muscle: MuscleGroup`, `equipment: EquipmentType`, `techniqueHint: String`, `progressionStepKg: Double`, `isBuiltIn: Bool`.
  - `ProgramTemplate`: `name: String`, `dayDescription: String`, `@Relationship(deleteRule: .cascade, inverse: \ProgramDay.template) days: [ProgramDay]`.
  - `ProgramDay`: `label: String`, `order: Int`, `template: ProgramTemplate?`, `@Relationship(deleteRule: .cascade, inverse: \PlannedExercise.day) planned: [PlannedExercise]`.
  - `PlannedExercise`: `sets: Int`, `repMin: Int`, `repMax: Int`, `startWeightKg: Double`, `day: ProgramDay?`, `exercise: Exercise?`.
  - `WorkoutSession`: `startedAt: Date`, `finishedAt: Date?`, `dayLabel: String?`, `isFinished: Bool`, `note: String`, `@Relationship(deleteRule: .cascade, inverse: \SetEntry.session) sets: [SetEntry]`, computed `var totalVolumeKg: Double` (сумма `weightKg × Double(reps)` по `isCompleted`).
  - `SetEntry`: `index: Int`, `weightKg: Double`, `reps: Int`, `isCompleted: Bool`, `session: WorkoutSession?`, `exercise: Exercise?`.
  - `FoodItem`: `name: String`, `kcal100: Double`, `protein100: Double`, `fat100: Double`, `carb100: Double`, `isPiece: Bool` (КБЖУ на 1 шт.), `isBuiltIn: Bool`, `isFavorite: Bool`.
  - `MealEntry`: `timestamp: Date`, `mealType: MealType`, `grams: Double`, `pieces: Double`, `food: FoodItem?`, computed `var kcal: Double` / `proteinG` / `fatG` / `carbG`: `isPiece ? пищевые × pieces : пищевые × grams / 100`.
  - `SleepRecord`: `nightDate: Date` (день подъёма), `bedTime: Date?`, `wakeTime: Date?`, `durationHours: Double`, `source: SleepSource`, `quality: Int?` (1...5).
  - `BodyMeasurement`: `date: Date`, `type: MeasurementType`, `value: Double`, `source: MeasurementSource`.

- [ ] **Step 1: Написать тест-дымок** `PersistenceSmokeTests.swift`: in-memory `ModelContainer(for: …все 11 моделей…)`, вставить по одному экземпляру каждой с минимальными значениями, `context.save()`, fetch — счётчик каждой = 1; проверка `totalVolumeKg` (2 сета 60 кг × 10 → 1200) и `MealEntry.kcal` (100 ккал/100 г × 150 г → 150).

- [ ] **Step 2: Пуш, CI** — `xcodebuild test` зелёный.

- [ ] **Step 3: Commit**

```bash
git add Atlet/Models AtletTests/PersistenceSmokeTests.swift
git commit -m "feat: SwiftData-модели по спеке §5 + дымок-тесты персистентности"
```

### Task 3: NutritionCalculator

**Files:**
- Create: `Atlet/Services/NutritionCalculator.swift`
- Test: `AtletTests/NutritionCalculatorTests.swift`

**Interfaces:**
- Produces: `struct NutritionTargets: Equatable { let kcal: Double; let proteinG: Double; let fatG: Double; let carbG: Double }`; `enum NutritionCalculator`:
  - `static let activityMultipliers: [Double]` = `[1.2, 1.375, 1.55, 1.6375, 1.725]`
  - `static func ageYears(from birthDate: Date, at date: Date) -> Int`
  - `static func bmr(isMale: Bool, weightKg: Double, heightCm: Double, ageYears: Int) -> Double`
  - `static func targets(isMale: Bool, weightKg: Double, heightCm: Double, ageYears: Int, activityLevel: Int, surplusKcal: Double = 300) -> NutritionTargets` (белок 2 г/кг, жиры 1 г/кг, углеводы `(kcal − 4p − 9f)/4`, clamp ≥ 0; activityLevel вне 0...4 → clamp к границе).
  - `static func shouldRecalcNutrition(lastRecalcWeightKg: Double, currentWeightKg: Double, deltaKg: Double = 2.0) -> Bool`

- [ ] **Step 1: Тесты** — муж 70 кг 175 см 25 лет: bmr = `10·70 + 6.25·175 − 5·25 + 5` = 1648.75; targets при activityLevel=1: kcal = 1648.75×1.375+300, protein = 140, fat = 70, carb = (kcal − 4·140 − 9·70)/4. Жен те же входы: bmr = 1487.75. `ageYears(from: 2000-06-15, at: 2026-11-28) == 26`; день рождения 2026-11-28 → 26 (в день рождения уже +1). `shouldRecalcNutrition(70, 71.9) == false`; `(70, 72.0) == true`; `(70, 68.0) == true`; `(70, 71.0) == false`. `activityLevel: 7` → множитель 1.725.

- [ ] **Step 2: Пуш, CI** — тесты зелёные.

- [ ] **Step 3: Commit**

```bash
git add Atlet/Services/NutritionCalculator.swift AtletTests/NutritionCalculatorTests.swift
git commit -m "feat: расчёт BMR/TDEE/БЖУ (Миффлин-Сан Жеор) + тесты"
```

### Task 4: Прогрессия и 1ПМ

**Files:**
- Create: `Atlet/Services/ProgressionService.swift`, `Atlet/Services/OneRepMax.swift`
- Test: `AtletTests/ProgressionServiceTests.swift`, `AtletTests/OneRepMaxTests.swift`

**Interfaces:**
- Produces: `enum OneRepMax { static func epley(weightKg: Double, reps: Int) -> Double }` — weight ≤ 0 или reps ≤ 0 → 0; reps == 1 → weight; иначе `weight × (1 + Double(reps) / 30)`.
- Produces: `struct ProgressionDecision: Equatable { enum Action { case useStart, increase, repeatWeight, deload }; let action: Action; let newWeightKg: Double }`; `enum ProgressionService`:
  - `static func nextWeight(currentWeightKg: Double, startWeightKg: Double, stepKg: Double, repMax: Int, recentSessions: [Bool], minimumWeightKg: Double = 0) -> ProgressionDecision`
    - `recentSessions` — по одному `Bool` на каждую из последних сессий с этим упражнением, **самая свежая первая**; `true` = все выполненные подходы ≥ repMax.
    - Пустая история → `useStart`, `newWeightKg = startWeightKg`.
    - Первая `true` → `increase`, `newWeightKg = currentWeightKg + stepKg`.
    - Первая `false`, длина ≥ 2 и вторая `false` → `deload`, `newWeightKg = max(minimumWeightKg, (currentWeightKg × 0.9).roundedToNearest(2.5))`.
    - Иначе → `repeatWeight`, `newWeightKg = currentWeightKg`.

- [ ] **Step 1: Тесты** — `epley(100, 1) == 100`; `epley(100, 0) == 0`; `epley(60, 10)` ≈ 80 (accuracy 0.01); пустая история → `useStart`, вес 40; `[true]` → `increase` 40+2.5=42.5; `[false]` → `repeatWeight` 40; `[false, false]` → `deload`: 100→90, 92→82.5, 20→18.0; `[false, true]` → `repeatWeight`; шаг 2 (гантель): `[true]` 20→22.

- [ ] **Step 2: Пуш, CI** — тесты зелёные.

- [ ] **Step 3: Commit**

```bash
git add Atlet/Services AtletTests/ProgressionServiceTests.swift AtletTests/OneRepMaxTests.swift
git commit -m "feat: автопрогрессия весов (спека §6.2) и 1ПМ по Эпли + тесты"
```

### Task 5: Статистика объёма, серия, планировщик, длительность сна

**Files:**
- Create: `Atlet/Services/VolumeStats.swift`, `Atlet/Services/WorkoutPlanner.swift`, `Atlet/Services/DurationMath.swift`
- Test: `AtletTests/VolumeStatsTests.swift`, `AtletTests/WorkoutPlannerTests.swift`, `AtletTests/DurationMathTests.swift`

**Interfaces:**
- Produces: `struct VolumePoint: Equatable { let weekStart: Date; let volumeKg: Double }`; `enum VolumeStats`:
  - `static func weeklyVolume(sessions: [(date: Date, volumeKg: Double)], calendar: Calendar) -> [VolumePoint]` — группировка по `calendar.dateInterval(of: .weekOfYear, for:).start`; результат по возрастанию `weekStart`.
  - `static func streakWeeks(sessionDates: [Date], calendar: Calendar, requiredPerWeek: Int = 2) -> Int` — недели подряд назад от текущей (или предыдущей, если текущая ещё не добрала); первая неделя с < requiredPerWeek останавливает.
- Produces: `enum WorkoutPlanner`:
  - `static func scheduledLabel(for date: Date, trainingWeekdays: Set<Int>, labels: [String] = ["A", "B"], completedToday: Set<String>, calendar: Calendar) -> String?` — если weekday даты не в `trainingWeekdays` или все labels выполнены → nil; иначе первый не-выполненный label по порядку.
- Produces: `enum DurationMath`:
  - `static func sleepHours(bedTime: Date, wakeTime: Date) -> Double` — `wakeTime <= bedTime` → разница + 24 ч (сон через полночь).
  - `static func nightDate(for wakeTime: Date, calendar: Calendar) -> Date` = `calendar.startOfDay(for: wakeTime)`.

- [ ] **Step 1: Тесты** — объём: сессии пн и ср одной недели → один VolumePoint с суммой; 2024-12-30 (пн) и 2025-01-02 (чт) → два разных VolumePoint. Серия: 2 на текущей неделе → 1; 2 текущая + 2 прошлая → 2; 2 текущая + 1 прошлая → 1; пусто → 0. Планировщик: пн при weekdays {2,4,6} → "A"; completedToday {"A"} → "B"; {"A","B"} → nil; вторник → nil. Сон: `sleepHours(23:30, 06:40) == 7.1667` (accuracy 0.01); `sleepHours(22:00, 23:00) == 1`; `nightDate` → startOfDay.

- [ ] **Step 2: Пуш, CI** — тесты зелёные.

- [ ] **Step 3: Commit**

```bash
git add Atlet/Services AtletTests/VolumeStatsTests.swift AtletTests/WorkoutPlannerTests.swift AtletTests/DurationMathTests.swift
git commit -m "feat: недельный объём, серия, планировщик A/B, сон через полночь + тесты"
```

### Task 6: Встроенный контент и сидер

**Files:**
- Create: `Atlet/Services/ContentSeeder.swift`, `Atlet/Services/ExerciseCatalog.swift`, `Atlet/Services/FoodCatalog.swift`
- Test: `AtletTests/ContentSeederTests.swift`

**Interfaces:**
- Produces: `struct ExerciseSeed { let name: String; let muscle: MuscleGroup; let equipment: EquipmentType; let hint: String; let stepKg: Double }`; `enum ExerciseCatalog { static let all: [ExerciseSeed] }` — **≥ 50** записей: штанга (приседания step 5, жим лёжа 2.5, становая на прямых ногах 5, тяга в наклоне 2.5, жим над головой 2.5 и др.), гантели (step 2), блоки/тренажёры (step 2.5), свой вес (step 0); hint 1–2 предложения по-русски.
- Produces: `struct FoodSeed { let name: String; let kcal100: Double; let p100: Double; let f100: Double; let c100: Double; let isPiece: Bool }`; `enum FoodCatalog { static let all: [FoodSeed] }` — **≥ 100** продуктов: крупы, мясо/птица/рыба, яйца (isPiece), молочка, овощи, фрукты, орехи, масла, хлеб, сладкое.
- Produces: `enum ContentSeeder { static func seedIfNeeded(context: ModelContext) }` — идемпотентно: built-in `Exercise` пуст → каталог; built-in `FoodItem` пуст → каталог; нет `ProgramTemplate` с name «Фулбоди A/B» → создать: **A** — приседания 3×8–12 старт 30, жим лёжа 3×8–12 старт 25, тяга верхнего блока 3×10–12 старт 25, сгибания ног 3×12 старт 15, планка 3×0–45 старт 0; **B** — становая на прямых ногах 3×8–12 старт 30, жим над головой 3×8–12 старт 20, тяга штанги в наклоне 3×8–12 старт 25, брусья 3×10–12 старт 0, подъём на носки 3×15 старт 20.

- [ ] **Step 1: Тесты** — in-memory контейнер: после `seedIfNeeded` — built-in упражнения ≥ 50, продукты ≥ 100, template «Фулбоди A/B» с 2 днями по 5 planned; повторный вызов — счётчики не изменились.

- [ ] **Step 2: Пуш, CI** — тесты зелёные.

- [ ] **Step 3: Commit**

```bash
git add Atlet/Services AtletTests/ContentSeederTests.swift
git commit -m "feat: каталоги 50+ упражнений и 100+ продуктов, программа Фулбоди A/B, идемпотентный сидер"
```

### Task 7: Экспорт/импорт JSON

**Files:**
- Create: `Atlet/Services/BackupService.swift`
- Test: `AtletTests/BackupServiceTests.swift`

**Interfaces:**
- Produces: `struct BackupFile: Codable` — `version: Int = 1`, `exportedAt: Date`, массивы-опционалы `profile: [ProfileDTO]?`, `exercises: [ExerciseDTO]?` (только пользовательские), `sessions: [SessionDTO]?` (со вложенными `[SetDTO]`), `meals: [MealDTO]?`, `foods: [FoodDTO]?` (только пользовательские), `sleeps: [SleepDTO]?`, `measurements: [MeasurementDTO]?`; все DTO — `Codable` структуры с полями соответствующих моделей (синтетические значения, без PII); кодирование даты `.iso8601`.
- Produces: `enum BackupService`:
  - `static func exportData(context: ModelContext) throws -> Data`
  - `static func importData(_ data: Data, into context: ModelContext) throws` — сначала полный парс (`JSONDecoder`); при ошибке throw **до любых изменений**; при успехе удаляет пользовательские записи (built-in `Exercise`/`FoodItem` сохраняются, не импортируются) и вставляет DTO.

- [ ] **Step 1: Тесты** — (а) round-trip: контейнер с профилем, 2 сессии по 2 сета, 3 приёма пищи (вкл. штучный), 1 сон, 2 замера → export → новый пустой контейнер → import → счётчики и ключевые поля совпадают; (б) corrupt: `Data([0x00, 0x01])` → `importData` throws, счётчики исходного контейнера не изменились; (в) в экспорте отсутствуют built-in записи.

- [ ] **Step 2: Пуш, CI** — тесты зелёные.

- [ ] **Step 3: Commit**

```bash
git add Atlet/Services/BackupService.swift AtletTests/BackupServiceTests.swift
git commit -m "feat: экспорт/импорт JSON-бэкапа, встроенный контент не дублируется"
```

### Task 8: Онбординг профиля и настройки

**Files:**
- Create: `Atlet/Services/ProfileStore.swift`, `Atlet/Support/Formatters.swift`
- Create: `Atlet/Views/Today/ProfileOnboardingView.swift`, `Atlet/Views/Today/ProfileEditView.swift`, `Atlet/Views/Today/SettingsView.swift`
- Modify: `Atlet/AtletApp.swift` (если `UserProfile` нет — онбординг поверх TabView)

**Interfaces:**
- Consumes: `NutritionCalculator`, модели Task 2, `ContentSeeder`.
- Produces: `@Observable final class ProfileStore` — `init(context: ModelContext)`; `var profile: UserProfile?`; `func ensureProfile() -> UserProfile`; `func completeOnboarding(isMale:birthDate:heightCm:weightKg:activityLevel:workoutsPerWeek:)` (сохраняет профиль, считает targets auto, `lastRecalcWeightKg = weightKg`); `func recalcTargetsIfNeeded(currentWeightKg: Double)` (auto + `shouldRecalcNutrition` → пересчёт, обновить `lastRecalcWeightKg`).
- Produces: `enum Formatters` — `static var dayDate: DateFormatter` («d MMM», ru_RU), `static var time: DateFormatter` («HH:mm»), `static func kg(_ v: Double) -> String` («71,5 кг»), `static func kcal(_ v: Double) -> String` («2 450 ккал»).
- UI-контракт: онбординг — форма (пол `Picker`-сегмент, `DatePicker` даты рождения, рост/вес числовые `TextField`, активность `Picker` 5 подписей: Минимальная/Лёгкая/Средняя/Высокая/Очень высокая, `Stepper` 1–7 тренировок); кнопка «Начать» → `completeOnboarding`. ProfileEditView — правка тех же полей (вызывает `recalcTargetsIfNeeded`). SettingsView — секции: «Профиль» (ссылка на ProfileEditView), «Цели» (`Toggle` авто/вручную + поля КБЖУ при ручном), «Тренировки» (дни недели multi-toggle, дефолт Пн/Ср/Пт; соответствие дней A/B; отдых `Stepper` сек — дефолты 150/90), «HealthKit» (кнопка запроса разрешений, `Toggle` «писать вес в Здоровье»), «Данные» (экспорт `ShareLink`, импорт `fileImporter` с подтверждением, «Удалить все данные» с двойным подтверждением). Настройки хранятся в `UserDefaults` (@AppStorage): ключи `trainingWeekdays` (строка CSV «2,4,6»), `dayAWeekday`/`dayBWeekday`, `restUpperSec` (90), `restLowerSec` (150), `writeWeightToHealth` (false).

- [ ] **Step 1: ProfileStore + Formatters.**
- [ ] **Step 2: Онбординг и настройки по контракту.**
- [ ] **Step 3: Пуш, CI** — сборка зелёная.
- [ ] **Step 4: Commit**

```bash
git add Atlet
git commit -m "feat: онбординг профиля с расчётом норм и настройки приложения"
```

### Task 9: Экран «Сегодня» + кольца

**Files:**
- Create: `Atlet/Components/CalorieRingsView.swift`, `Atlet/Components/StatCard.swift`
- Create: `Atlet/Views/Today/TodayView.swift`
- Modify: `Atlet/RootTabView.swift`

**Interfaces:**
- Consumes: `ProfileStore`, `MealEntry`, `SleepRecord`, `BodyMeasurement`, `WorkoutPlanner.scheduledLabel`, `Formatters`, `@AppStorage` ключи Task 8.
- Produces: `struct CalorieRingsView(eatenKcal: Double, targetKcal: Double, protein: Double, proteinTarget: Double, carbFatKcal: Double, carbFatTarget: Double)` — 3 концентрических кольца (ккал — акцентный, белок — зелёный, Ж+У — синий), `.accessibilityLabel` с остатком («Осталось 1 200 ккал, белка 60 г»).
- Produces: `struct StatCard(title: String, value: String, systemImage: String, detail: String? = nil)`.
- UI-контракт TodayView: карточка тренировки (`scheduledLabel` на сегодня; кнопка «Начать тренировку» → ActiveWorkoutView-заглушка до Task 11), кольца питания за сегодня, карточка сна (часы за прошлую ночь, иконка источника), карточка веса (текущий + Δ за 7 дней через `WeightTrend.delta` из Task 14 — до её реализации локальная свёртка), меню `.toolbar`: «Внести вес» / «Добавить еду» / «Записать сон» → соответствующие экраны задач 12–14 (до их реализации — заглушки).

- [ ] **Step 1: Компоненты + TodayView по контракту.**
- [ ] **Step 2: Пуш, CI** — сборка зелёная.
- [ ] **Step 3: Commit**

```bash
git add Atlet
git commit -m "feat: главный экран «Сегодня» с кольцами калорий и быстрыми действиями"
```

### Task 10: Вкладка «Тренировки» — программа, история, рекорды, библиотека

**Files:**
- Create: `Atlet/Services/WorkoutService.swift`
- Create: `Atlet/Views/Workouts/ProgramView.swift`, `WorkoutHistoryView.swift`, `WorkoutDetailView.swift`, `RecordsView.swift`, `ExerciseLibraryView.swift`, `FreeWorkoutPickerView.swift`
- Modify: `Atlet/RootTabView.swift`

**Interfaces:**
- Produces: `@Observable final class WorkoutService` (`init(context: ModelContext)`):
  - `func startSession(dayLabel: String?, plan: [PlannedExercise]) -> WorkoutSession` — сессия + пустые сеты по плану (или по выбранным упражнениям свободной тренировки).
  - `func finish(_ session: WorkoutSession)` — `isFinished = true`, `finishedAt = .now`.
  - `func lastTwoSessionsAllTop(exercise: Exercise, before: Date) -> [Bool]` — свежая первая (питает `ProgressionService.nextWeight`).
  - `func suggestedWeight(exercise: Exercise, plan: PlannedExercise) -> Double` — `nextWeight(current: последний выполненный вес или plan.startWeightKg, …)`.
  - `func bestSet(exercise: Exercise) -> (weight: Double, reps: Int, date: Date)?`; `func estimated1RM(exercise: Exercise) -> Double` (через `OneRepMax.epley` на bestSet).
- UI-контракт: ProgramView — статус недели (какие A/B завершены), карточка следующего дня со списком упражнений + `suggestedWeight`, «Начать»; WorkoutHistoryView — список завершённых сессий (дата, label, объём `Formatters.kg`, длительность), tap → WorkoutDetailView (все подходы по упражнениям); RecordsView — по упражнениям: bestSet + estimated1RM + дата; ExerciseLibraryView — секции по `MuscleGroup`, поиск по имени, sheet создания своего упражнения (имя, группа, снаряд, шаг прогрессии), кнопка «Свободная тренировка» → FreeWorkoutPickerView (multi-select → старт сессии).

- [ ] **Step 1: WorkoutService.**
- [ ] **Step 2: 6 экранов по контракту**, навигация `NavigationStack`.
- [ ] **Step 3: Пуш, CI** — сборка зелёная.
- [ ] **Step 4: Commit**

```bash
git add Atlet
git commit -m "feat: программа A/B, история, рекорды, библиотека упражнений, свободная тренировка"
```

### Task 11: Режим тренировки (ключевой экран) + HealthKit

**Files:**
- Create: `Atlet/Services/HealthKitService.swift`
- Create: `Atlet/Views/Workouts/ActiveWorkoutView.swift`, `Atlet/Views/Workouts/WorkoutSummaryView.swift`
- Create: `Atlet/Components/RestTimerView.swift`
- Modify: `Atlet/Views/Today/TodayView.swift`, `Atlet/Views/Workouts/ProgramView.swift` (переход на ActiveWorkoutView)

**Interfaces:**
- Consumes: `WorkoutService`, `DurationMath`, `ProgressionService`.
- Produces: `@Observable final class HealthKitService` — `var isAvailable: Bool` (HKHealthStore.isHealthDataAvailable); `func requestAuthorization() async -> Bool`; `func saveWorkout(start: Date, end: Date) async` (`.traditionalStrengthTraining`); `func saveBodyWeight(_ kg: Double, at: Date) async`; `func readSleepLast(days: Int) async -> [(bedTime: Date?, wake: Date?, hours: Double)]`; `func readRecentWeight(limit: Int) async -> [(date: Date, kg: Double)]`. Все вызовы — `do/catch`, ошибки в `Logger`, возвращают fallback (Bool=false / []); **никаких `try!`/force-unwrap** (Review Focus п.6).
- Produces: `struct RestTimerView(seconds: Int, onDone: () -> Void)` — обратный отсчёт (`TimelineView(.periodic)`), кнопки «+30 с», «Пропустить».
- UI-контракт ActiveWorkoutView: header — таймер длительности сессии; упражнения раскрыты секциями; строка сета: чекбокс ≥ 44 pt, `TextField` вес, `TextField` повторы, кнопки ±2.5 кг / ±1 повтор; отметка сета → `RestTimerView` под секцией (150 с для группы «Ноги», иначе 90 с — из `@AppStorage`); после отметки всех сетов упражнения — баннер «Далее: 32,5 кг (+2,5)» из `ProgressionService.nextWeight(recentSessions: [всеТопЭтойСессии])`; `.isIdleTimerDisabled(true)`; «Завершить» → WorkoutSummaryView sheet (длительность, объём, подходы; toggle «Записать в Здоровье») → `WorkoutService.finish` (+ `saveWorkout`); свайп-назад при незавершённой сессии → confirmationDialog «Тренировка идёт. Выйти без сохранения?».

- [ ] **Step 1: HealthKitService по контракту.**
- [ ] **Step 2: ActiveWorkoutView + RestTimerView + WorkoutSummaryView.**
- [ ] **Step 3: Пуш, CI** — сборка зелёная.
- [ ] **Step 4: Commit**

```bash
git add Atlet
git commit -m "feat: режим тренировки с таймером отдыха, прогрессией и записью в Apple Здоровье"
```

### Task 12: Питание — дневник и ввод еды

**Files:**
- Create: `Atlet/Services/MealMath.swift`
- Create: `Atlet/Views/Nutrition/NutritionView.swift`, `AddFoodView.swift`, `CreateFoodView.swift`
- Modify: `Atlet/RootTabView.swift`
- Test: `AtletTests/MealMathTests.swift`

**Interfaces:**
- Produces: `enum MealMath { static func portion(per100: Double, grams: Double, isPiece: Bool, pieces: Double = 1) -> Double }` — isPiece → `per100 × pieces`, иначе `per100 × grams / 100`.
- Consumes: `FoodItem`, `MealEntry`, `CalorieRingsView`, `Formatters`, `ProfileStore`.
- UI-контракт NutritionView: переключение дня (‹ дата ›), кольца + суммы КБЖУ дня, секции по `MealType` с записями (имя, граммовка/штуки, ккал), свайп — удалить; toolbar «+» → AddFoodView; кнопка «Повторить вчерашний день» (если вчера есть записи) — копирует все приёмы предыдущего календарного дня с граммовками, timestamp = сейчас. AddFoodView: поиск по имени, секции «Недавние» (последние 8 использованных FoodItem) и «Избранное» (toggle звезды в строке); выбор → sheet порции: пресеты 50/100/150/200 г (или 1/2/3 шт для isPiece) + своё значение, `Picker` типа приёма, «Добавить». CreateFoodView (sheet из AddFoodView): имя, КБЖУ, `Toggle` «на 100 г / на 1 шт», валидация имени.

- [ ] **Step 1: Тесты MealMath** — `portion(per100: 250, grams: 150) == 375`; `portion(per100: 70, grams: 0, isPiece: true, pieces: 2) == 140`; `portion(per100: 250, grams: 0) == 0`.
- [ ] **Step 2: Пуш, CI** — тесты зелёные.
- [ ] **Step 3: 3 экрана по контракту.**
- [ ] **Step 4: Пуш, CI** — сборка зелёная.
- [ ] **Step 5: Commit**

```bash
git add Atlet AtletTests/MealMathTests.swift
git commit -m "feat: дневник питания с кольцами, база продуктов, штучные позиции, повтор вчерашнего дня"
```

### Task 13: Сон

**Files:**
- Create: `Atlet/Services/SleepStats.swift`
- Create: `Atlet/Views/Sleep/SleepView.swift`, `Atlet/Views/Sleep/SleepLogSheet.swift`
- Modify: `Atlet/RootTabView.swift`, `TodayView` (карточка сна → NavigationLink)
- Test: `AtletTests/SleepStatsTests.swift`

**Interfaces:**
- Produces: `struct SleepPoint { let nightDate: Date; let hours: Double; let source: SleepSource }`; `enum SleepStats`:
  - `static func weeklyAverage(records: [SleepPoint], calendar: Calendar, anchor: Date) -> Double?` — среднее за 7 дней до anchor; пусто → nil.
  - `static func comparison(records: [SleepPoint], trainingDates: [Date], calendar: Calendar) -> String?` — длительность ночи N сравнивается с тем, была ли день N+1 тренировочным; nil если в какой-то группе < 2 записей; текст «Перед тренировками: 7,4 ч · Перед отдыхом: 6,9 ч» (форматирование через Locale ru).
- Consumes: `DurationMath`, `HealthKitService.readSleepLast`, Swift Charts.
- UI-контракт SleepView: «Записать сон» → SleepLogSheet (`DatePicker` «Лёг»/«Встал» + качество 1–5 смайлами, предпросмотр длительности через `DurationMath.sleepHours`, сохранение с `nightDate = nightDate(for: wakeTime)`); график BarMark за 7/30 дней (toggle периода, цвет по source), средняя за неделю; блок сравнения (`comparison`); при открытии экрана — если HealthKit подключён, синхронизация 30 дней: для каждой ночи без существующей записи на эту `nightDate` — вставка `source: .healthKit`.

- [ ] **Step 1: Тесты SleepStats** — weeklyAverage: 3 записи → среднее; пусто → nil. comparison: 2+2 записи → строка с числами; в одной группе 1 → nil.
- [ ] **Step 2: Пуш, CI** — тесты зелёные.
- [ ] **Step 3: Экраны и синхронизация по контракту.**
- [ ] **Step 4: Пуш, CI** — сборка зелёная.
- [ ] **Step 5: Commit**

```bash
git add Atlet AtletTests/SleepStatsTests.swift
git commit -m "feat: дневник сна, график, сравнение сна перед тренировками, синхронизация с Здоровьем"
```

### Task 14: Прогресс — вес, замеры, объём

**Files:**
- Create: `Atlet/Services/WeightTrend.swift`
- Create: `Atlet/Views/Progress/ProgressHomeView.swift`, `WeightView.swift`, `MeasurementsView.swift`
- Modify: `Atlet/RootTabView.swift`; `WeightView` вызывает `ProfileStore.recalcTargetsIfNeeded`
- Test: `AtletTests/WeightTrendTests.swift`

**Interfaces:**
- Produces: `enum WeightTrend`:
  - `static func movingAverage(points: [(date: Date, kg: Double)], windowDays: Int = 7, calendar: Calendar) -> [(date: Date, avg: Double)]` — для каждой точки среднее по точкам в окне [дата − windowDays/2, дата + windowDays/2], сортировка по дате.
  - `static func delta(days: Int, points: [(date: Date, kg: Double)], calendar: Calendar, anchor: Date) -> Double?` — разница «ближайшая к anchor» − «ближайшая к anchor − days»; если одной из точек нет → nil.
- Consumes: `VolumeStats.weeklyVolume/streakWeeks`, `WorkoutService`, `HealthKitService.readRecentWeight/saveBodyWeight`, `BodyMeasurement`, `ProfileStore`.
- UI-контракт ProgressHomeView: секция «Вес» → WeightView (кнопка «+» — ввод веса + `Toggle` «Отправить в Здоровье» (saveBodyWeight при включённом), `Chart`: LineMark точек + LineMark `movingAverage`, Δ за 7 дней, вызов `recalcTargetsIfNeeded`, баннер «Нормы пересчитаны: X ккал» при срабатывании; кнопка «Подтянуть из Здоровья» → вставка недостающих точек `source: .healthKit`, дубликаты ручных за тот же день не создаются); секция «Замеры» → MeasurementsView (`Picker` `MeasurementType`, список с датами, ввод нового); секция «Объём» — Chart BarMark недель (`weeklyVolume`); секция «Рекорды» → RecordsView (Task 10); строка «Серия: N недель» (`streakWeeks`).

- [ ] **Step 1: Тесты WeightTrend** — movingAverage: 3 точки одного дня → все avg = среднему трёх; delta(7): 70 (−8 д) и 72 (сегодня) → 2.0; только одна точка → nil.
- [ ] **Step 2: Пуш, CI** — тесты зелёные.
- [ ] **Step 3: Экраны по контракту.**
- [ ] **Step 4: Пуш, CI** — сборка зелёная.
- [ ] **Step 5: Commit**

```bash
git add Atlet AtletTests/WeightTrendTests.swift
git commit -m "feat: вес с трендом, замеры, недельный объём, серия недель, импорт из Здоровья"
```

### Task 15: README, иконка, финализация

**Files:**
- Modify: `README.md` (полный), `project.yml` (версии `MARKETING_VERSION: 1.0`, `CURRENT_PROJECT_VERSION: 1`, ресурсы)
- Create: `Atlet/Resources/Assets.xcassets/AppIcon.appiconset/Contents.json` + `icon-1024.png`

**Interfaces:** — (финализация, новых интерфейсов нет)

- [ ] **Step 1: README** — разделы: Что это; Как собрать (GitHub Actions, workflow_dispatch → артефакт Atlet.ipa); Установка через Sideloadly на Windows (пошагово: скачать IPA из Actions → Sideloadly → свой Apple ID → подключить айфон → Install; предупреждения: бесплатный сертификат живёт 7 дней, максимум 3 sideload-приложения, переустановка = повторить шаги); Путь с платным Apple Developer $99/год (свой Bundle ID в `project.yml`, TestFlight); Смена Bundle ID (одна строка); Тесты в CI; Структура репозитория; Ограничения (iOS 17+).
- [ ] **Step 2: Иконка** — PNG 1024×1024: акцентный фон, белая пиктограмма гантели, без текста; asset catalog.
- [ ] **Step 3: Финальный пуш** — CI build+test зелёные; workflow_dispatch → артефакт IPA.
- [ ] **Step 4: Commit**

```bash
git add README.md Atlet project.yml
git commit -m "chore: README с установкой через Sideloadly/TestFlight, иконка, версия 1.0"
```

---

## Self-Review (выполнен при написании)

1. **Spec coverage:** §4 → Tasks 1–2; §5 → Task 2; §6.1 → Task 9; §6.2 → Tasks 10–11; §6.3 → Tasks 3, 12; §6.4 → Task 13; §6.5 → Task 14; §6.6 → Task 8; §7 → Tasks 11, 13, 14 (+Settings в 8); §8 — закреплено в UI-контрактах (44 pt, крупные поля Task 11, accessibilityLabel Task 9, нейтральные тексты, подтверждения удаления Task 8); §9 → Tasks 1, 15; §10 → Tasks 3–7, 12–14; §11 — порядок задач соответствует этапам. Пробелов нет.
2. **Step scan:** каждый шаг — одно действие с проверяемым результатом; тела даны только для формул, зафиксированных спекой (BMR, прогрессия, portion, Эпли); UI — контрактами, не копипастом.
3. **Type consistency:** `WorkoutService.lastTwoSessionsAllTop` → `ProgressionService.nextWeight` (Tasks 4→10→11); `CalorieRingsView` (9→12); `Formatters` (8→10/12); `DurationMath` (5→13); `VolumeStats` (5→14); `ProfileStore.recalcTargetsIfNeeded` (8→14); `HealthKitService` (11→13/14). Совпадают.
4. **Review Focus:** 6 строк: 5 закрыты тестами в своих задачах, HealthKit-fallback — явный запрет `try!` в контракте Task 11 + требование к ревью 13/14.
5. **Proportion:** план ≈ 2.5× спеки; доминируют фиксированные интерфейсы и тестовые assertions, транскрипта кода нет.
