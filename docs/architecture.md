# Architecture iOS — Lumen

> Auteur : Lead Dev iOS
> Cible : iOS 17+, Swift 6, SwiftUI, Xcode 16.

## 1. Stack

| Couche | Choix | Justification |
|---|---|---|
| UI | SwiftUI | Productivité, animations, dark mode natif |
| State | Observation (`@Observable`) | iOS 17 native, plus simple que Combine |
| Persistence | SwiftData | Modèle moderne, sync iCloud easy |
| Blocage | `ManagedSettings` + `DeviceActivity` + `FamilyControls` | Seule API officielle |
| Concurrence | Swift Concurrency (`async/await`, actors) | Sécurité thread |
| DI | Init injection + Environment | Pas de framework lourd |
| Tests | Swift Testing + ViewInspector | Moderne |
| CI | Xcode Cloud / Fastlane | Standard |

## 2. Organisation modulaire

```
Lumen/
├── App/
│   └── LumenApp.swift              # @main + DI root
├── Core/
│   ├── DesignSystem/               # Theme, tokens, composants
│   ├── Persistence/                # SwiftData ModelContainer
│   └── Extensions/
├── Features/
│   ├── Onboarding/
│   ├── Home/
│   ├── Session/
│   ├── Schedules/
│   ├── Stats/
│   └── Paywall/
├── Services/
│   ├── BlockingService.swift       # Wrapper FamilyControls
│   ├── SessionStore.swift          # State global sessions
│   ├── GamificationService.swift   # Gems, streak
│   └── NotificationService.swift
├── Resources/
│   ├── Assets.xcassets
│   └── Localizable.xcstrings
└── DeviceActivityMonitorExtension/ # App extension obligatoire
```

## 3. Permissions & entitlements

- `com.apple.developer.family-controls` (entitlement spécial à demander à Apple).
- App Group partagé entre app principale et Device Activity Monitor extension.
- Background modes : "Background processing", "Remote notifications".

## 4. Modèle de données (SwiftData)

```swift
@Model final class FocusSession {
    var id: UUID
    var startedAt: Date
    var plannedDuration: TimeInterval
    var actualDuration: TimeInterval
    var endedAt: Date?
    var wasStrict: Bool
    var blocklistID: UUID
    var gemsEarned: Int
}

@Model final class Blocklist {
    var id: UUID
    var name: String
    var icon: String
    var familyTokens: Data // FamilyActivitySelection encoded
}

@Model final class Schedule {
    var id: UUID
    var name: String
    var weekdays: [Int]
    var startMinute: Int
    var endMinute: Int
    var isEnabled: Bool
    var blocklistID: UUID
}

@Model final class UserProfile {
    var gems: Int
    var currentStreak: Int
    var longestStreak: Int
    var lastSessionDate: Date?
}
```

## 5. Flux blocage (résumé)

1. À l'onboarding, l'app demande `AuthorizationCenter.shared.requestAuthorization(for: .individual)`.
2. L'utilisateur compose une `FamilyActivitySelection` via `FamilyActivityPicker` SwiftUI.
3. La sélection est encodée + persistée dans la `Blocklist`.
4. Au démarrage d'une session, `BlockingService.start(blocklist:duration:)` :
   - applique `ManagedSettingsStore.shield.applications = selection.applicationTokens`
   - planifie un `DeviceActivitySchedule` qui se termine à `T + duration`
   - poste une notification locale "Session démarrée"
5. À la fin (callback `intervalDidEnd` dans l'extension) :
   - retire le shield
   - notifie l'app principale via App Group + Darwin notification
   - l'app crédite les gems et met à jour le streak

## 6. Tests

- Unit : `GamificationServiceTests`, `ScheduleEngineTests`, `BlocklistEncoderTests`.
- Intégration : `SessionStoreTests` avec `BlockingServiceMock`.
- UI : snapshot des 5 écrans clés en light/dark, 3 tailles Dynamic Type.

## 7. Décisions d'architecture (ADR courts)

- **ADR-001** : SwiftData plutôt que Core Data → moins de boilerplate, sync CloudKit gratuite.
- **ADR-002** : pas de Redux/TCA → équipe restreinte, `@Observable` suffit pour la complexité MVP.
- **ADR-003** : extension `DeviceActivityMonitor` obligatoire car les callbacks fin de session arrivent là, pas dans l'app.
- **ADR-004** : Strings dans `.xcstrings` (catalogue) → workflow loc moderne.
