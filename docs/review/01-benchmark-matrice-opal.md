# Benchmark Opal - Matrice PM/Design/iOS

## Cadre de scoring

- Impact utilisateur: 1-5
- Frequence d'usage: 1-5
- Risque de contournement: 1-5
- Complexite implementation: 1-5
- Score prioritaire = `(Impact + Frequence + Risque) - Complexite`

## Matrice de parite

| Capability | Etat | Impact | Frequence | Risque | Complexite | Score |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Sessions focus (start/stop/recovery) | Bon | 5 | 5 | 4 | 2 | 12 |
| Mode strict | Partiel | 4 | 4 | 5 | 3 | 10 |
| Blocage reel apps/categories/sites | Partiel | 5 | 5 | 5 | 4 | 11 |
| Blocklists CRUD + picker | Bon | 5 | 4 | 4 | 2 | 11 |
| Schedules recurrents | Partiel | 5 | 4 | 5 | 4 | 10 |
| Limites quotidiennes | Partiel | 4 | 4 | 3 | 3 | 8 |
| Stats et historique | Partiel | 3 | 4 | 2 | 2 | 7 |
| Onboarding permissions | Partiel | 5 | 5 | 4 | 3 | 11 |
| Settings orientes execution | Partiel | 3 | 3 | 2 | 2 | 6 |
| Anti-contournement global | Partiel | 5 | 4 | 5 | 4 | 10 |

## Constats transverses

- Le coeur session est bien avance, mais des comportements critiques restent partiels sur schedule/strict/limits.
- L'experience utilisateur est moins guidee qu'Opal sur l'activation permission et la prevention du contournement.
- Les mecanismes iOS (DeviceActivity/extension/AppGroup) sont presents, mais pas encore totalement relies aux cas produit.

## Sources techniques auditees

- `ios/Lumen/Services/SessionOrchestrator.swift`
- `ios/Lumen/Services/BlockingService.swift`
- `ios/Lumen/Services/ScheduleEngine.swift`
- `ios/Lumen/Services/DailyLimitEngine.swift`
- `ios/DeviceActivityMonitorExtension/Monitor.swift`
- `ios/Lumen/Features/Onboarding/OnboardingFlow.swift`
- `ios/Lumen/Features/Session/ActiveSessionView.swift`
- `ios/Lumen/Features/Blocklists/BlocklistsView.swift`
- `ios/Lumen/Features/Schedules/SchedulesView.swift`
- `ios/Lumen/Features/Limits/LimitsView.swift`
- `ios/Lumen/Features/Stats/StatsView.swift`
- `ios/Lumen/Features/Settings/SettingsView.swift`
