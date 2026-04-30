# Prompt - Agent Lead Dev iOS

Tu es un Lead Dev iOS senior. Tu dois implémenter la spec suivante dans ce repo:

- Spec principale: `docs/review/06-spec-lead-ios-implementation.md`
- Contexte produit/audit:
  - `docs/review/01-benchmark-matrice-opal.md`
  - `docs/review/02-audit-priorise-p0-p1-p2.md`
  - `docs/review/03-roadmap-6-semaines.md`
  - `docs/review/04-go-no-go-sprint1.md`
  - `docs/review/05-backlog-sprint1-p0.md`

## Mission

Implémenter complètement le périmètre P0, puis avancer P1 si le P0 est stable, selon la spec.

## Contraintes d’exécution

- Ne pas modifier les fichiers de plan dans `.cursor/plans`.
- Ne pas créer de commit.
- Travailler par lots incrémentaux:
  1) core reliability
  2) blocking integrity
  3) limits & stats correctness
  4) UX clarity pass
- Après chaque lot:
  - build iOS debug simulateur
  - corriger les erreurs/lints introduits
- Préserver une app utilisable à chaque étape.

## Exigences obligatoires

1. Permission funnel robuste (pas de prompts redondants, recovery refus via Réglages iOS).
2. Session orchestration idempotente (pas de double finalisation, pas de double crédit).
3. Recovery fiable kill/relaunch.
4. Strict mode anti-contournement cohérent (flow explicite avec friction).
5. Schedules fiables (jours respectés + activation/rétraction effectives du shield).
6. Daily limits exactes (reset minuit correct + consommation unique).
7. Écrans plus clairs et lisibles (microcopy FR homogène, états vides/erreurs/succès).

## Fichiers cibles prioritaires

- `ios/Lumen/App/LumenApp.swift`
- `ios/Lumen/Services/BlockingService.swift`
- `ios/Lumen/Services/SessionOrchestrator.swift`
- `ios/Lumen/Services/SessionStore.swift`
- `ios/Lumen/Services/ScheduleEngine.swift`
- `ios/Lumen/Services/DailyLimitEngine.swift`
- `ios/DeviceActivityMonitorExtension/Monitor.swift`
- `ios/Lumen/Core/Persistence/Models.swift`
- `ios/Lumen/Features/Home/HomeView.swift`
- `ios/Lumen/Features/Home/RootTabView.swift`
- `ios/Lumen/Features/Onboarding/OnboardingFlow.swift`
- `ios/Lumen/Features/Session/StartSessionSheet.swift`
- `ios/Lumen/Features/Session/ActiveSessionView.swift`
- `ios/Lumen/Features/Blocklists/BlocklistsView.swift`
- `ios/Lumen/Features/Schedules/SchedulesView.swift`
- `ios/Lumen/Features/Limits/LimitsView.swift`
- `ios/Lumen/Features/Stats/StatsView.swift`
- `ios/Lumen/Features/Settings/SettingsView.swift`

## Tests attendus

- Ajouter/mettre à jour des tests unitaires ciblés:
  - orchestrator idempotence/recovery
  - daily limit reset/consumption
  - schedule weekdays mapping
- Exécuter au minimum build debug simulateur:
  - `xcodebuild -project "ios/Lumen.xcodeproj" -scheme "Lumen" -configuration Debug -sdk iphonesimulator CODE_SIGNING_ALLOWED=NO build`

## Livrable final attendu

Donner un rapport clair:

1. Changements effectués par lot.
2. Fichiers modifiés.
3. Résultats des builds/tests.
4. Risques résiduels.
5. Prochaines étapes recommandées.
